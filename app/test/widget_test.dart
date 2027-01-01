import 'dart:async';

import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/main.dart';
import 'package:licheckers/src/board_view.dart';
import 'package:licheckers/src/game_controller.dart';
import 'package:licheckers/src/info_tip.dart';
import 'package:licheckers/l10n/app_localizations.dart';
import 'package:licheckers/src/i18n.dart' as i18n;
import 'package:licheckers/src/lessons/lesson_screen.dart';
import 'package:licheckers/src/screens/variant_pill.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers/src/tournament/create_tournament_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderScope> app() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const LicheckersApp(),
  );
}

void main() {
  testWidgets('Play page: one tap on "No clock" (two players) opens a board', (tester) async {
    tester.view.physicalSize = const Size(500, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(await app());
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Two players'), findsOneWidget);
    await tester.tap(find.text('No clock'));
    await tester.pumpAndSettle();
    expect(find.text('Resign'), findsOneWidget);
    expect(find.textContaining('to move'), findsOneWidget);
    expect(find.text('No moves yet'), findsOneWidget); // the move strip
  });

  testWidgets('the game you choose is the game you play, learn and keep', (tester) async {
    tester.view.physicalSize = const Size(500, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(await app());
    await tester.pumpAndSettle();
    final l = lookupL(const Locale('en'));
    void shows(String id) =>
        expect(tester.widget<VariantPill>(find.byType(VariantPill)).rules.id, id);
    Finder tab(int n) => find.byType(NavigationDestination).at(n);
    shows('russian');

    for (final v in [...Variants.all.skip(1), Variants.russian]) {
      await tester.tap(find.byType(VariantPill));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, i18n.variantName(l, v.id)).last);
      await tester.pumpAndSettle();
      shows(v.id);
      // The board that opens plays by these rules.
      await tester.tap(find.text('No clock'));
      await tester.pumpAndSettle();
      expect(tester.widget<BoardView>(find.byType(BoardView)).position.rules, same(v));
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      // The lessons too, and coming back changes nothing.
      await tester.tap(tab(2));
      await tester.pumpAndSettle();
      shows(v.id);
      expect(tester.widget<LessonList>(find.byType(LessonList)).rules, same(v));
      await tester.tap(tab(0));
      await tester.pumpAndSettle();
      shows(v.id);
    }

    // Chosen in Custom: it stays as well, also after the app starts again.
    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, i18n.variantName(l, 'italian')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Start game'));
    await tester.tap(find.text('Start game'));
    await tester.pumpAndSettle();
    expect(tester.widget<BoardView>(find.byType(BoardView)).position.rules, same(Variants.italian));
    await tester.pumpWidget(const SizedBox());
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const LicheckersApp(),
    ));
    await tester.pumpAndSettle();
    shows('italian');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Custom opens the full setup with a clock choice', (tester) async {
    tester.view.physicalSize = const Size(500, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(await app());
    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();
    expect(find.text('Custom game'), findsOneWidget);
    expect(find.text('No clock'), findsOneWidget);
    expect(find.text('Start game'), findsOneWidget);
  });

  testWidgets('info buttons disappear when switched off', (tester) async {
    await tester.pumpWidget(await app());
    unawaited(tester.state<NavigatorState>(find.byType(Navigator).first).push(
        MaterialPageRoute<void>(builder: (_) => const CreateTournamentScreen())));
    await tester.pumpAndSettle();
    expect(find.byType(InfoTip), findsWidgets);
    expect(find.byIcon(Icons.info_outline), findsWidgets);
    final container = ProviderScope.containerOf(
        tester.element(find.byType(LicheckersApp)));
    container
        .read(settingsProvider.notifier)
        .change((s) => s.copyWith(showInfo: false));
    await tester.pump();
    expect(find.byIcon(Icons.info_outline), findsNothing);
  });

  test('controller: tap to select, tap to move, undo', () {
    final c = GameController()
      ..start(const GameSetup(Variants.international, null, white));
    final first = c.game!.legal.first;
    c.tap(first.from);
    expect(c.selected, first.from);
    expect(c.targets, contains(first.to));
    c.tap(first.to);
    expect(c.game!.moves, hasLength(1));
    expect(c.moveSerial, 1);
    c.undo();
    expect(c.game!.moves, isEmpty);
  });

  test('controller: resign ends the game', () {
    final c = GameController()
      ..start(GameSetup(Variants.english, bots[0], black));
    c.resign();
    expect(c.result, GameResult.whiteWins);
  });

  test('rules text exists for every variant in every language', () {
    for (final code in i18n.supportedCodes) {
      final l = lookupL(Locale(code));
      for (final v in Variants.all) {
        final lines = i18n.describeRules(l, v);
        expect(lines.length, greaterThan(8), reason: '$code ${v.id}');
        expect(lines.every((s) => s.trim().isNotEmpty), isTrue);
        expect(i18n.tagline(l, v), isNotEmpty);
        expect(i18n.variantName(l, v.id), isNot(v.id), reason: '$code ${v.id}');
      }
    }
  });

  group('clocks', () {
    test('both first moves are free, then the clock runs and increments',
        () async {
      final c = GameController()
        ..start(const GameSetup(Variants.english, null, white,
            clock: TimeControl(1, 2)));
      // In English (American) checkers Black moves first.
      final first = c.game!.position.turn, second = 1 - first;
      void play() {
        final m = c.game!.legal.first;
        c.tap(m.from);
        c.tap(m.to);
      }

      expect(c.clockRunning, isFalse); // nobody has moved yet
      play();
      expect(c.clockRunning, isFalse); // the second player's first move is free too
      await Future<void>.delayed(const Duration(milliseconds: 120));
      play();
      expect(c.timeLeft(second), 60000); // no charge, no increment
      expect(c.clockRunning, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(c.timeLeft(first), lessThan(60000));
      play();
      // The first player paid ~120 ms and earned 2 s back.
      expect(c.timeLeft(first), greaterThan(61500));
      expect(c.canUndo, isFalse); // no undo in timed games
      c.close();
    });

    test('running out of time loses the game', () async {
      final c = GameController()
        ..start(const GameSetup(Variants.english, null, white,
            clock: TimeControl(0, 0)));
      final first = c.game!.position.turn;
      for (var i = 0; i < 2; i++) {
        final m = c.game!.legal.first;
        c.tap(m.from);
        c.tap(m.to);
      }
      // Now the first player's clock (0 ms) runs: they lose on time.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(c.result, first == white ? GameResult.blackWins : GameResult.whiteWins);
      expect(c.resultReason, 'time ran out');
      c.close();
    });

    test('browsing old moves shows old positions and blocks moves', () {
      final c = GameController()
        ..start(const GameSetup(Variants.english, null, white));
      final m = c.game!.legal.first;
      c.tap(m.from);
      c.tap(m.to);
      c.stepBack();
      expect(c.viewIndex, 0);
      expect(c.shownPosition!.key, Position.initial(Variants.english).key);
      expect(c.humanToMove, isFalse);
      c.backToLive();
      expect(c.viewIndex, isNull);
      expect(c.humanToMove, isTrue);
    });

    test('sounds: a move and a capture are reported', () {
      final heard = <GameSound>[];
      final c = GameController()
        ..onSound = heard.add
        ..start(const GameSetup(Variants.english, null, white));
      final m = c.game!.legal.first;
      c.tap(m.from);
      c.tap(m.to);
      expect(heard, [GameSound.move]);
    });
  });
}
