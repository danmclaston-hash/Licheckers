import 'dart:async';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/foundation.dart';

import 'board_input.dart';

/// A board you practise on (puzzles and lessons): tap or drag pieces like in
/// a game. Subclasses decide what a move means ([onPlayed]).
abstract class Trainer extends ChangeNotifier with BoardInput {
  late Game game;
  Position? prevPosition;
  Move? lastMove;
  int moveSerial = 0;

  /// Taps are ignored (e.g. while the opponent's answer is on its way).
  bool locked = false;
  bool _disposed = false;

  void reset(Position start) {
    game = Game(start.rules, start: start);
    resetInput();
    prevPosition = null;
    lastMove = null;
    locked = false;
    moveSerial++;
    _notify();
  }

  @override
  Game? get inputGame => game;

  @override
  bool get canMove => !locked;

  @override
  void commit(Move m) {
    play(m);
    onPlayed(m);
  }

  /// Play a move on the board (yours or the trainer's answer).
  void play(Move m) {
    final before = game.position;
    if (!game.play(m)) return;
    prevPosition = before;
    lastMove = game.moves.last;
    moveSerial++;
    input.clear();
    _notify();
  }

  /// Play [m] after a short pause, so the player sees it happen.
  Future<void> answer(Move m, {int delayMs = 450}) async {
    locked = true;
    _notify();
    await Future<void>.delayed(Duration(milliseconds: delayMs));
    if (_disposed) return;
    play(m);
    locked = false;
    _notify();
  }

  /// What the player's move means. Called after it is on the board.
  void onPlayed(Move m);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @protected
  void changed() => _notify();

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
