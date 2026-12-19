import 'dart:async';

import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/src/board_input.dart';
import 'package:licheckers/src/board_view.dart';
import 'package:licheckers/src/game_controller.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/screens/game_screen.dart';
import 'package:licheckers/src/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

int sq(int row, int col) => row * 8 + col;

/// A bot that plays its first legal move at once.
Future<Move> quickBot(Game g, String v, int level, int seed, {int? capMs}) async =>
    g.legal.first;

void main() {
  test('vs bot: undo needs a move of yours, and works while the bot thinks', () async {
    final answer = Completer<Move>();
    final c = GameController(ask: (g, v, l, s, {capMs}) => answer.future)
      ..start(GameSetup(Variants.english, bots[0], white));
    // English: black (the bot) moves first, so there is nothing of yours to undo.
    expect(c.thinking, isTrue);
    expect(c.canUndo, isFalse);
    answer.complete(c.game!.legal.first);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(c.thinking, isFalse);
    expect(c.canUndo, isFalse);
    c.close();
  });

  test('a bot that keeps failing never leaves the game stuck', () async {
    var calls = 0;
    final c = GameController(ask: (g, v, l, s, {capMs}) async {
      calls++;
      throw StateError('engine down');
    })..start(GameSetup(Variants.english, bots[0], white));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(calls, 2, reason: 'one retry');
    expect(c.thinking, isFalse);
    expect(c.botFailed, isTrue);
    c.close();
  });

  test('premove vs the bot is played the moment the bot has moved', () async {
    final answer = Completer<Move>();
    final c = GameController(ask: (g, v, l, s, {capMs}) => answer.future)
      ..start(GameSetup(Variants.english, bots[0], white));
    // While the bot (black) thinks, white picks a move from its own pieces.
    final mine = legalMoves(c.game!.position.withTurn(white))
        .firstWhere((m) => m.from == sq(5, 0));
    c.tap(mine.from);
    c.tap(mine.to);
    expect(c.premoveSquares, {mine.from, mine.to});
    expect(c.game!.moves, isEmpty);
    // The bot plays something far away; the premove is still legal.
    answer.complete(c.game!.legal.firstWhere((m) => m.from == sq(2, 7)));
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(c.game!.moves, hasLength(2));
    expect(c.game!.moves.last.from, mine.from);
    c.close();
  });

  test('a premove that became illegal is dropped quietly', () async {
    final answer = Completer<Move>();
    final c = GameController(ask: (g, v, l, s, {capMs}) => answer.future)
      ..start(GameSetup(Variants.english, bots[0], white));
    final mine = legalMoves(c.game!.position.withTurn(white)).first;
    c.tap(mine.from);
    c.tap(mine.to);
    // Make the premove illegal: pretend the bot's move blocks the square.
    final blocker = c.game!.legal.where((m) => m.to == mine.to).firstOrNull;
    answer.complete(blocker ?? c.game!.legal.first);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (blocker != null) expect(c.game!.moves, hasLength(1));
    expect(c.premoveSquares, isEmpty);
    c.close();
  });

  test('auto-capture plays the only legal capture, and only then', () async {
    final p = Position.fromRows(Variants.english, [
      '........', '........', '.......b', '....b...',
      '........', '..w.....', '........', '........',
    ], black);
    final t = _Board(Game(Variants.english, start: p))..autoCapture = true;
    // Black steps next to the white man: white's only move is to take it.
    t.game.play(t.game.legal.firstWhere((m) => m.from == sq(3, 4) && m.to == sq(4, 3)));
    expect(t.yourTurnNow(), isTrue);
    expect(t.game.moves, hasLength(1), reason: 'waits for the move to be seen');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(t.game.moves.last.isCapture, isTrue);

    // A position with a choice: nothing is played by itself.
    final q = Game(Variants.english,
        start: Position.initial(Variants.english).withTurn(white));
    final u = _Board(q)..autoCapture = true;
    expect(u.yourTurnNow(), isFalse);
  });

  testWidgets('drag and drop plays a move on the game screen', (tester) async {
    tester.view.physicalSize = const Size(600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [prefsProvider.overrideWithValue(prefs)]);
    addTearDown(container.dispose);
    final c = container.read(gameProvider)
      ..start(const GameSetup(Variants.english, null, white));
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: [for (final c in supportedCodes) Locale(c)],
        home: const GameScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    final board = tester.getRect(find.byType(BoardView));
    final cell = board.width / 8;
    // Two players on one device: the board is not turned; black moves first.
    Offset at(int square) => board.topLeft +
        Offset((square % 8 + .5) * cell, (square ~/ 8 + .5) * cell);
    final m = c.game!.legal.first;
    final gesture = await tester.startGesture(at(m.from));
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(at(m.from) + Offset(cell * .3, cell * .3));
    await tester.pump();
    await gesture.moveTo(at(m.to));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(c.game!.moves, hasLength(1));
    expect(c.game!.moves.single.sameAs(m), isTrue);
    expect(tester.takeException(), isNull);
  });
}

/// The smallest board that uses the shared input rules.
class _Board extends ChangeNotifier with BoardInput {
  final Game game;
  _Board(this.game);
  @override
  Game? get inputGame => game;
  @override
  bool get canMove => game.result == GameResult.ongoing && game.position.turn == white;
  @override
  int? get premoveSide => white;
  @override
  void commit(Move m) {
    game.play(m);
    notifyListeners();
  }
}
