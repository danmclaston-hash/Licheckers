import 'dart:io';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/l10n/app_localizations.dart';
import 'package:licheckers/main.dart';
import 'package:licheckers/src/board_input.dart';
import 'package:licheckers/src/online/account_screen.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers/src/settings_pages/about_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

class _Board extends ChangeNotifier with BoardInput {
  final game = Game(Variants.english);
  @override
  Game get inputGame => game;
  @override
  bool get canMove => true;
  @override
  void commit(Move m) {
    game.play(m);
    notifyListeners();
  }
}

Future<void> _start(WidgetTester tester, Size size, {bool opening = false}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'settings.v1': '{"locale":"en"}'});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: LicheckersApp(opening: opening),
  ));
}

void main() {
  test('confirm each move: nothing is played until you say yes', () {
    final b = _Board()..confirmMoves = true;
    final m = b.game.legal.first;
    b.tap(m.from);
    b.tap(m.to);
    expect(b.game.moves, isEmpty);
    expect(b.waiting, isNotNull);
    b.cancelMove();
    expect(b.waiting, isNull);
    b.tap(m.from);
    b.tap(m.to);
    b.confirmMove();
    expect(b.game.moves, hasLength(1));
    expect(b.waiting, isNull);
  });

  test('confirm each move: the target square again means yes, another square no', () {
    final b = _Board()..confirmMoves = true;
    final m = b.game.legal.first, other = b.game.legal.last;
    b.tap(m.from);
    b.tap(m.to);
    b.tap(other.from); // changed my mind: this picks another piece up
    expect(b.waiting, isNull);
    expect(b.selected, other.from);
    b.tap(other.to);
    b.tap(other.to);
    expect(b.game.moves.single.sameAs(other), isTrue);
  });

  test('high contrast and less motion win over the chosen look', () {
    const s = AppSettings(boardTheme: 'walnut', animMs: 220);
    expect(s.shownBoard.id, 'walnut');
    expect(s.copyWith(highContrast: true).shownBoard.id, 'contrast');
    expect(s.copyWith(reduceMotion: true).shownAnimMs, 0);
    // The choice itself is kept for when they are turned off again.
    expect(s.copyWith(highContrast: true).boardTheme, 'walnut');
    final again = AppSettings.fromJson(
        s.copyWith(highContrast: true, chat: false, vibration: false, confirmMoves: true).toJson());
    expect((again.highContrast, again.chat, again.vibration, again.confirmMoves),
        (true, false, false, true));
  });

  test('everybody starts with Russian; an old save moves along once', () async {
    expect(const AppSettings().variant, 'russian');
    expect(Variants.standard.id, 'russian');
    // English in a save from before was the start game of that time.
    expect(AppSettings.fromJson(const {'variant': 'english'}).variant, 'russian');
    expect(AppSettings.fromJson(const {'variant': 'turkish'}).variant, 'turkish');
    // Chosen from now on, English stays.
    final english = const AppSettings().copyWith(variant: 'english');
    expect(AppSettings.fromJson(english.toJson()).variant, 'english');
    // The account of another device does not change it.
    expect(english.withAccount(const {'sound': false}).variant, 'english');
    expect(english.toAccount().containsKey('version'), isFalse);
  });

  test('the version shown in About is the real one', () {
    final spec = File('pubspec.yaml').readAsStringSync();
    expect(spec, contains('version: $appVersion+'));
  });

  test('every reason to refuse a deletion has its own message', () {
    final l = lookupL(const Locale('en'));
    String say(String m, [String? code]) =>
        deletionProblem(l, PostgrestException(message: m, code: code));
    expect({
      say('withdraw your money first'),
      say('a payment is still in progress'),
      say('finish or cancel your tournaments first'),
      say('leave your tournaments first'),
      say('Could not find the function', 'PGRST202'),
      say('anything else'),
    }, hasLength(6));
  });

  testWidgets('phone: settings opens as a menu; languages are one tap away', (tester) async {
    await _start(tester, const Size(412, 915));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(NavigationDestination).last);
    await tester.pumpAndSettle();
    expect(find.text('Kiswahili'), findsNothing);
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kiswahili'));
    await tester.pumpAndSettle();
    expect(find.text('Lugha'), findsWidgets); // the page itself changed language
  });

  testWidgets('computer: the menu stays and the page opens beside it', (tester) async {
    await _start(tester, const Size(1366, 768));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Accessibility'), 100,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accessibility'));
    await tester.pumpAndSettle();
    expect(find.text('High contrast'), findsOneWidget);
    expect(find.text('Privacy and data'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the opening plays once, then gets out of the way', (tester) async {
    await _start(tester, const Size(412, 915), opening: true);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.image(const AssetImage('assets/logo/piece.webp')), findsOneWidget);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(find.image(const AssetImage('assets/logo/piece.webp')), findsNothing);
    expect(find.text('Easy'), findsOneWidget);
  });
}
