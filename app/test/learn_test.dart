import 'dart:convert';
import 'dart:io';

import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/l10n/app_localizations.dart';
import 'package:licheckers/src/fonts.dart';
import 'package:licheckers/src/game_archive.dart';
import 'package:licheckers/src/game_controller.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/lessons/lesson_screen.dart';
import 'package:licheckers/src/lessons/lessons.dart';
import 'package:licheckers/src/puzzles/puzzle_screen.dart';
import 'package:licheckers/src/puzzles/puzzle_store.dart';
import 'package:licheckers/src/screens/learn_screen.dart';
import 'package:licheckers/src/screens/games_screen.dart';
import 'package:licheckers/src/screens/review_screen.dart';
import 'package:licheckers/src/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The two-for-one shot from the lessons, as a puzzle.
const testPuzzle = Puzzle('english-t1', 'english', [
  '........', '........', '...b....', 'w.b.....',
  '.b......', 'w...w...', '........', '........',
], white, [
  [44, 35],
  [26, 44],
  [40, 26, 12],
], 1300);

Future<ProviderContainer> container([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final p = await SharedPreferences.getInstance();
  return ProviderContainer(overrides: [prefsProvider.overrideWithValue(p)]);
}

Widget wrap(Widget child, SharedPreferences prefs, {String code = 'en'}) =>
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        puzzlesProvider.overrideWith((ref, v) async => [testPuzzle]),
      ],
      child: MaterialApp(
        locale: Locale(code),
        supportedLocales: [for (final c in supportedCodes) Locale(c)],
        localizationsDelegates: appLocalizationsDelegates,
        home: child,
      ),
    );

void main() {
  group('lessons', () {
    for (final v in Variants.all) {
      test('${v.id}: every step can be done, by the rules of this game', () {
        for (final lesson in lessonsFor(v)) {
          for (final (i, step) in lesson.steps.indexed) {
            final why = '${lesson.id} step ${i + 1}';
            expect(step.rules, same(v), reason: why);
            final moves = legalMoves(step.position);
            expect(moves, isNotEmpty, reason: why);
            if (step.goal != Goal.line) {
              expect(moves.any(step.done), isTrue, reason: why);
              continue;
            }
            // The tactic is the best move by far, and every answer is forced.
            final best = Searcher().search(step.position, maxDepth: 9, timeMs: 20000, scoreAllMoves: true);
            expect(moveMatches(best.best, step.line.first), isTrue, reason: why);
            expect(best.score - best.root[1].score, greaterThan(100), reason: why);
            var pos = step.position;
            for (final (n, s) in step.line.indexed) {
              final legal = legalMoves(pos);
              if (n > 0) expect(legal, hasLength(1), reason: why);
              pos = pos.apply(legal.firstWhere((m) => moveMatches(m, s)));
            }
          }
        }
      });
    }

    test('lessons teach what is special in each game', () {
      final l = lookupL(const Locale('en'));
      Set<String> texts(VariantRules v) =>
          {for (final x in lessonsFor(v)) for (final s in x.steps) s.text(l)};
      final teaches = {
        l.lsCapture3: {'russian', 'brazilian', 'international', 'canadian', 'frisian'},
        l.lsCaptureForward: {'english', 'italian', 'spanish'},
        l.lsCaptureSide: {'turkish'},
        l.lsCapture8: {'frisian'},
        l.lsCaptureNoKing: {'italian'},
        l.lsChoiceFree: {'russian', 'english'},
        l.lsMostRule: {'brazilian', 'international', 'canadian', 'turkish', 'italian', 'spanish'},
        l.lsMostKings: {'spanish'},
        l.lsKingFirst: {'italian'},
        l.lsHighestValue: {'frisian'},
        l.lsKingShort: {'english', 'italian'},
        l.lsFlyRule: {'russian', 'brazilian', 'international', 'canadian', 'frisian', 'spanish', 'turkish'},
        l.lsPromoStop: {'english', 'italian', 'spanish'},
        l.lsPromoAsMan: {'brazilian', 'international', 'canadian', 'frisian'},
        l.lsPromoAsKing: {'russian', 'turkish'},
      };
      for (final MapEntry(key: text, value: games) in teaches.entries) {
        expect({for (final v in Variants.all) if (texts(v).contains(text)) v.id}, games,
            reason: text);
      }
    });

    test('what the promotion lesson says is what happens', () {
      for (final v in Variants.all) {
        final step = lessonsFor(v).firstWhere((x) => x.id.endsWith('king')).steps.last;
        final m = legalMoves(step.position).firstWhere(step.done);
        expect((m.promote, m.captured.length), switch (v.midPromo) {
          MidPromo.stop => (true, 1),
          MidPromo.asMan => (false, 2),
          MidPromo.asKing => (true, 2),
        }, reason: v.id);
      }
    });

    test('a wrong move is caught, retry starts over', () {
      final t = LessonTrainer(lessonsFor(Variants.standard).first.steps[1]); // reach the marked square
      final wrong = t.game.legal.firstWhere((m) => !t.step.squares.contains(m.to));
      t.tap(wrong.from);
      t.tap(wrong.to);
      expect(t.state, LessonState.wrong);
      t.retry();
      expect(t.state, LessonState.trying);
      final right = t.game.legal.firstWhere((m) => t.step.squares.contains(m.to));
      t.tap(right.from);
      t.tap(right.to);
      expect(t.state, LessonState.done);
    });
  });

  group('puzzles', () {
    test('the right line solves it; rating rises on the first try', () async {
      final c = await container();
      bool? first;
      final t = PuzzleTrainer(testPuzzle, onDecided: (ok) => first = ok);
      t.tap(44);
      t.tap(35);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      t.tap(40);
      t.tap(12);
      expect(t.state, PuzzleState.solved);
      expect(first, isTrue);
      final d = c.read(puzzleProgressProvider.notifier).record(testPuzzle, solved: true);
      expect(d, greaterThan(0));
      expect(c.read(puzzleProgressProvider).streak, 1);
      // Solving it again does not change the rating.
      expect(c.read(puzzleProgressProvider.notifier).record(testPuzzle, solved: true), 0);
    });

    test('a wrong move fails; retry lets you continue', () {
      final t = PuzzleTrainer(testPuzzle);
      final wrong = t.game.legal.firstWhere((m) => !moveMatches(m, testPuzzle.line[0]));
      t.tap(wrong.from);
      t.tap(wrong.to);
      expect(t.state, PuzzleState.wrong);
      t.retry();
      expect(t.state, PuzzleState.playing);
      expect(t.game.moves, isEmpty);
    });

    test('daily puzzle is the same all day and changes the next day', () {
      final list = [
        for (var i = 0; i < 50; i++)
          Puzzle('p$i', 'english', testPuzzle.rows, white, testPuzzle.line, 1000 + i)
      ];
      final a = dailyPuzzle(list, DateTime(2026, 12, 3, 8));
      final b = dailyPuzzle(list, DateTime(2026, 12, 3, 22));
      final c = dailyPuzzle(list, DateTime(2026, 12, 4, 8));
      expect(a!.id, b!.id);
      expect(a.id, isNot(c!.id));
    });
  });

  test('every shipped puzzle is legal and wins material', () {
    final dir = Directory('assets/puzzles');
    var count = 0;
    for (final f in dir.listSync().whereType<File>()) {
      if (!f.path.endsWith('.json')) continue;
      final list = Puzzle.listFromJson(f.readAsStringSync());
      expect(list, isNotEmpty, reason: f.path);
      final ids = <String>{};
      for (final z in list) {
        expect(ids.add(z.id), isTrue, reason: 'duplicate id ${z.id}');
        expect(z.line.length.isOdd, isTrue, reason: '${z.id} must end with your move');
        var pos = z.position;
        for (final step in z.line) {
          final m = legalMoves(pos).where((m) => moveMatches(m, step)).firstOrNull;
          expect(m, isNotNull, reason: '${z.id}: illegal step $step');
          pos = pos.apply(m!);
        }
        expect(material(pos, z.turn) - material(z.position, z.turn),
            greaterThanOrEqualTo(100), reason: '${z.id} wins nothing');
        count++;
      }
    }
    expect(count, greaterThanOrEqualTo(8 * 50));
  });

  group('saved games', () {
    test('a finished game is saved and can be read back', () async {
      final c = await container();
      final g = c.read(gameProvider);
      g.start(GameSetup(Variants.english, null, white));
      for (var i = 0; i < 4; i++) {
        final m = g.game!.legal.first;
        g.tap(m.from);
        g.tap(m.to);
      }
      g.resign();
      final saved = c.read(archiveProvider);
      expect(saved, hasLength(1));
      expect(saved.first.game.moves, hasLength(4));
      expect(saved.first.result, isNot(GameResult.ongoing));
    });

    test('PDN import adds a game; bad text is refused', () async {
      final c = await container();
      final game = Game(Variants.russian);
      for (var i = 0; i < 10; i++) {
        game.play(game.legal.first);
      }
      final a = c.read(archiveProvider.notifier);
      a.import(toPdn(game, tags: {'White': 'Amina'}));
      expect(c.read(archiveProvider).first.whiteName, 'Amina');
      expect(() => a.import('[Variant "english"]\n1. 1-2'), throwsA(isA<PdnError>()));
    });

    test('damaged storage does not crash', () async {
      final c = await container({'games.v1': '{not json'});
      expect(c.read(archiveProvider), isEmpty);
    });
  });

  for (final code in supportedCodes) {
    testWidgets('learn screens fit on a phone in "$code"', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => ensureFontsFor(code));
      SharedPreferences.setMockInitialValues({
        'settings.v1': jsonEncode({'locale': code}),
      });
      final prefs = await SharedPreferences.getInstance();
      final l = lookupL(Locale(code));

      for (final lesson in [for (final v in Variants.all) ...lessonsFor(v)]) {
        await tester.pumpWidget(wrap(LessonScreen(lesson: lesson), prefs, code: code));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: lesson.id);
      }

      await tester.pumpWidget(wrap(const Scaffold(body: LearnScreen()), prefs, code: code));
      await tester.pumpAndSettle();
      expect(find.text(variantName(l, 'russian')), findsWidgets);
      expect(tester.takeException(), isNull, reason: 'learn');

      await tester.pumpWidget(wrap(const PuzzleScreen(variant: 'english'), prefs, code: code));
      await tester.pumpAndSettle();
      expect(find.text(l.findBest(l.white)), findsOneWidget);
      await tester.tap(find.text(l.showSolution));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text(l.nextPuzzle), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'puzzle');

      final g = Game(Variants.english);
      for (var i = 0; i < 6; i++) {
        g.play(g.legal.first);
      }
      await tester.pumpWidget(wrap(
          ReviewScreen(game: g, white: 'A', black: 'B', result: GameResult.draw),
          prefs,
          code: code));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(l.reviewGame), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'review');

      await tester.pumpWidget(wrap(const GamesScreen(), prefs, code: code));
      await tester.pumpAndSettle();
      expect(find.text(l.noGamesYet), findsOneWidget);
      // Unmount so background review work is cancelled before the test ends.
      await tester.pumpWidget(const SizedBox());
    });
  }
}
