import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../lessons/lesson_screen.dart' show lessonProgressProvider;
import '../puzzles/puzzle_store.dart';
import '../settings.dart';
import 'account.dart';
import 'config.dart';

/// Where the account keeps a player's settings and progress (the
/// player_data table). The database only ever returns the player's own rows.
abstract interface class PlayerStore {
  Future<Map<String, Object?>> load();
  Future<void> save(String key, Object? value);
}

class _SupabaseStore implements PlayerStore {
  SupabaseQueryBuilder get _table => Supabase.instance.client.from('player_data');

  @override
  Future<Map<String, Object?>> load() async => {
        for (final r in await _table.select('key, value')) r['key'] as String: r['value'],
      };

  @override
  Future<void> save(String key, Object? value) =>
      _table.upsert({'key': key, 'value': value}, onConflict: 'user_id,key');
}

/// Null when accounts are not switched on in this build.
final playerStoreProvider =
    Provider<PlayerStore?>((_) => OnlineConfig.accounts ? _SupabaseStore() : null);

/// Keeps settings, finished lessons and puzzle progress in the player's
/// account, so they are there on the next device.
///
/// The device always has its own copy and never waits for the internet.
///  - On sign-in: the account's settings win, unless this same player
///    changed them here while offline. Lessons and puzzles are put together.
///  - After that every change is sent, a moment later and in one go.
///  - Another player signing in on a shared phone gets their own progress,
///    never the progress of the player before them.
class CloudSync {
  static const wait = Duration(seconds: 2);
  static const _ownerKey = 'sync.owner', _changedKey = 'sync.settingsChanged';

  final Ref _ref;
  final PlayerStore _store;
  String? _player; // whose data is loaded, so changes may be sent
  bool _applying = false;
  final _toSend = <String>{};
  Timer? _timer;

  CloudSync(this._ref, this._store) {
    _ref.listen(accountProvider.select((a) => a?.id), (_, id) => _signedIn(id),
        fireImmediately: true);
    _ref.listen(settingsProvider, (a, b) {
      if (a == null || mapEquals(a.toAccount(), b.toAccount())) return;
      if (!_applying) _ref.read(prefsProvider).setBool(_changedKey, true);
      _changed('settings');
    });
    _ref.listen(lessonProgressProvider, (_, _) => _changed('lessons'));
    _ref.listen(puzzleProgressProvider, (_, _) => _changed('puzzles'));
    _ref.onDispose(() => _timer?.cancel());
  }

  Object? _value(String key) => switch (key) {
        'settings' => _ref.read(settingsProvider).toAccount(),
        'lessons' => _ref.read(lessonProgressProvider).toList(),
        _ => _ref.read(puzzleProgressProvider).toJson(),
      };

  Future<void> _signedIn(String? id) async {
    _timer?.cancel();
    _toSend.clear();
    _player = null;
    if (id == null) return;
    final Map<String, Object?> saved;
    try {
      saved = await _store.load();
    } catch (_) {
      if (_ref.read(accountProvider)?.id != id) return; // signed out meanwhile
      // No internet: try again later; everything keeps working meanwhile.
      _timer = Timer(const Duration(minutes: 1), () => _signedIn(id));
      return;
    }
    if (_ref.read(accountProvider)?.id != id) return; // signed out meanwhile
    final prefs = _ref.read(prefsProvider);
    final owner = prefs.getString(_ownerKey);
    final other = owner != null && owner != id;
    final keepMine = owner == id && (prefs.getBool(_changedKey) ?? false);

    _applying = true;
    try {
      if (!keepMine) {
        final s = saved['settings'];
        _ref.read(settingsProvider.notifier).change((mine) => mine.withAccount({
              // Another player used this device: start fresh, not with their
              // game and look. Only the language stays.
              if (other) ...const AppSettings().toAccount()..remove('locale'),
              if (s is Map<String, dynamic>) ...s,
            }));
      }
      final lessons = {
        if (saved['lessons'] case final List<dynamic> l) ...l.whereType<String>(),
        if (!other) ..._ref.read(lessonProgressProvider),
      };
      _ref.read(lessonProgressProvider.notifier).replace(lessons);
      final theirs = PuzzleProgress.read(saved['puzzles']);
      _ref.read(puzzleProgressProvider.notifier).replace(
          other ? theirs : _ref.read(puzzleProgressProvider).merge(theirs));
    } finally {
      _applying = false;
    }
    await prefs.setString(_ownerKey, id);
    _player = id;
    // Send only what the account does not have yet.
    for (final key in const ['settings', 'lessons', 'puzzles']) {
      if (!_same(saved[key], _value(key))) _changed(key);
    }
    if (!_toSend.contains('settings')) await prefs.setBool(_changedKey, false);
  }

  void _changed(String key) {
    if (_applying || _player == null) return;
    _toSend.add(key);
    _timer?.cancel();
    _timer = Timer(wait, _send);
  }

  Future<void> _send() async {
    final player = _player;
    for (final key in _toSend.toList()) {
      if (player == null || player != _player) return;
      _toSend.remove(key);
      try {
        await _store.save(key, _value(key));
        if (key == 'settings' && !_toSend.contains(key)) {
          await _ref.read(prefsProvider).setBool(_changedKey, false);
        }
      } catch (_) {
        if (player != _player) return;
        _toSend.add(key);
        _timer?.cancel();
        _timer = Timer(const Duration(minutes: 1), _send);
        return;
      }
    }
  }

  /// The same content, whatever the order of the keys (the database sorts
  /// them) or of the finished lessons.
  static bool _same(Object? a, Object? b) => _plain(a) == _plain(b);
  static String _plain(Object? v) => jsonEncode(_sorted(v));
  static Object? _sorted(Object? v) => switch (v) {
        final Map<dynamic, dynamic> m => {
            for (final k in m.keys.cast<String>().toList()..sort()) k: _sorted(m[k])
          },
        final List<dynamic> l => [for (final e in l) jsonEncode(_sorted(e))]..sort(),
        final num n => n.toDouble(),
        _ => v,
      };
}

final cloudSyncProvider = Provider<CloudSync?>((ref) {
  final store = ref.watch(playerStoreProvider);
  return store == null ? null : CloudSync(ref, store);
});
