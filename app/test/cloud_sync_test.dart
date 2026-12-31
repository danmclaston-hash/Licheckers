import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/src/lessons/lesson_screen.dart';
import 'package:licheckers/src/online/account.dart';
import 'package:licheckers/src/online/cloud_sync.dart';
import 'package:licheckers/src/puzzles/puzzle_store.dart';
import 'package:licheckers/src/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Who extends AccountNotifier {
  @override
  Account? build() => null;
  void become(String? id) => state = id == null ? null : Account(id, '$id@x.ug', id);
}

/// The database: what each player saved.
class _Server {
  final data = <String, Map<String, Object?>>{};
  bool online = true;
  int saves = 0;
}

class _Store implements PlayerStore {
  final _Server server;
  final String? Function() who;
  _Store(this.server, this.who);

  @override
  Future<Map<String, Object?>> load() async {
    if (!server.online) throw Exception('no internet');
    return {...?server.data[who()]};
  }

  @override
  Future<void> save(String key, Object? value) async {
    if (!server.online) throw Exception('no internet');
    server.saves++;
    (server.data[who()!] ??= {})[key] = jsonDecode(jsonEncode(value));
  }
}

/// One phone or computer with the app on it.
Future<ProviderContainer> _device(_Server server) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [
    prefsProvider.overrideWithValue(prefs),
    accountProvider.overrideWith(_Who.new),
    playerStoreProvider
        .overrideWith((ref) => _Store(server, () => ref.read(accountProvider)?.id)),
  ]);
  addTearDown(c.dispose);
  c.read(cloudSyncProvider);
  return c;
}

extension on ProviderContainer {
  void signIn(String? id) => (read(accountProvider.notifier) as _Who).become(id);
  AppSettings get settings => read(settingsProvider);
  void set(AppSettings Function(AppSettings) f) => read(settingsProvider.notifier).change(f);
  Set<String> get lessons => read(lessonProgressProvider);
  void finish(String id) => read(lessonProgressProvider.notifier).finish(id);
}

void main() {
  const settle = Duration(seconds: 5);

  testWidgets('settings and progress follow the player to a new device', (tester) async {
    final server = _Server();
    final phone = await _device(server);
    phone.signIn('amina');
    await tester.pump(settle);
    phone.set((s) => s.copyWith(boardTheme: 'ocean', themeMode: ThemeMode.dark, sound: false));
    phone.finish('english-1');
    await tester.pump(settle);

    final laptop = await _device(server);
    laptop.finish('english-2'); // before signing in
    laptop.signIn('amina');
    await tester.pump(settle);
    expect(laptop.settings.boardTheme, 'ocean');
    expect(laptop.settings.themeMode, ThemeMode.dark);
    expect(laptop.settings.sound, isTrue, reason: 'sound belongs to the device');
    expect(laptop.lessons, {'english-1', 'english-2'});
    expect(server.data['amina']!['lessons'], unorderedEquals(['english-1', 'english-2']));
  });

  testWidgets('the chosen game stays, on every device, until another is chosen', (tester) async {
    final server = _Server();
    final phone = await _device(server);
    phone.signIn('amina');
    await tester.pump(settle);
    expect(phone.settings.variant, 'russian'); // a new account
    phone.set((s) => s.copyWith(variant: 'italian'));
    await tester.pump(settle);
    phone.set((s) => s.copyWith(boardTheme: 'ocean')); // other choices do not touch it
    await tester.pump(settle);
    expect(phone.settings.variant, 'italian');

    final laptop = await _device(server);
    laptop.signIn('amina');
    await tester.pump(settle);
    expect(laptop.settings.variant, 'italian');

    // A new player on Amina's phone starts with Russian, and hers comes back.
    phone.signIn(null);
    phone.signIn('kato');
    await tester.pump(settle);
    expect((phone.settings.variant, phone.settings.boardTheme), ('russian', 'timber'));
    phone.signIn(null);
    phone.signIn('amina');
    await tester.pump(settle);
    expect((phone.settings.variant, phone.settings.boardTheme), ('italian', 'ocean'));
  });

  testWidgets('an account from before keeps the game of this device', (tester) async {
    final server = _Server()..data['amina'] = {'settings': {'boardTheme': 'ocean'}};
    final phone = await _device(server);
    phone.set((s) => s.copyWith(variant: 'turkish'));
    phone.signIn('amina');
    await tester.pump(settle);
    expect((phone.settings.variant, phone.settings.boardTheme), ('turkish', 'ocean'));
  });

  testWidgets('many quick changes are sent once; no change sends nothing', (tester) async {
    final server = _Server();
    final phone = await _device(server);
    phone.signIn('amina');
    await tester.pump(settle);
    final before = server.saves;
    for (var ms = 0; ms < 400; ms += 20) {
      phone.set((s) => s.copyWith(animMs: ms));
    }
    phone.set((s) => s.copyWith(sound: false)); // stays on the device
    await tester.pump(settle);
    expect(server.saves, before + 1);
    phone.signIn(null);
    phone.signIn('amina');
    await tester.pump(settle);
    expect(server.saves, before + 1);
  });

  testWidgets('a change made offline is kept and sent later', (tester) async {
    final server = _Server();
    final phone = await _device(server);
    phone.signIn('amina');
    await tester.pump(settle);
    server.online = false;
    phone.set((s) => s.copyWith(boardTheme: 'ocean'));
    phone.finish('english-1');
    await tester.pump(settle);
    server.online = true;
    await tester.pump(const Duration(minutes: 2));
    expect((server.data['amina']!['settings'] as Map)['boardTheme'], 'ocean');
    expect(server.data['amina']!['lessons'], ['english-1']);

    // Offline, then signed out and in again: the newer choice still wins.
    server.online = false;
    phone.set((s) => s.copyWith(boardTheme: 'walnut'));
    phone.signIn(null);
    server.online = true;
    phone.signIn('amina');
    await tester.pump(settle);
    expect(phone.settings.boardTheme, 'walnut');
    expect((server.data['amina']!['settings'] as Map)['boardTheme'], 'walnut');
  });

  testWidgets('two players on one phone do not share progress', (tester) async {
    final server = _Server();
    final phone = await _device(server);
    phone.signIn('amina');
    phone.finish('english-1');
    await tester.pump(settle);
    phone.signIn(null);
    phone.signIn('kato');
    await tester.pump(settle);
    expect(phone.lessons, isEmpty);
    phone.signIn('amina');
    await tester.pump(settle);
    expect(phone.lessons, {'english-1'});
    expect(server.data['kato']?['lessons'] ?? [], isEmpty);
  });

  testWidgets('damaged account data does not break the app', (tester) async {
    final server = _Server()
      ..data['amina'] = {'settings': 5, 'lessons': {'a': 1}, 'puzzles': {'x': 1}};
    final phone = await _device(server);
    phone.signIn('amina');
    await tester.pump(settle);
    expect(phone.settings.boardTheme, const AppSettings().boardTheme);
    expect(phone.lessons, isEmpty);
  });

  test('puzzle progress of two devices is put together', () {
    const a = PuzzleProgress(solved: {'p1', 'p2'}, failed: {'p3'}, streak: 0, bestStreak: 2,
        dailyDone: '2026-12-30');
    const b = PuzzleProgress(solved: {'p3'}, streak: 1, bestStreak: 1, dailyDone: '2026-12-31');
    for (final m in [a.merge(b), b.merge(a)]) {
      expect(m.solved, {'p1', 'p2', 'p3'});
      expect(m.failed, {'p3'});
      expect(m.streak, 0);
      expect(m.bestStreak, 2);
      expect(m.dailyDone, '2026-12-31');
    }
  });
}
