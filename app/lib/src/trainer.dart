import 'dart:async';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/foundation.dart';

/// A board you practise on (puzzles and lessons): tap a piece, tap where it
/// goes. Subclasses decide what a move means ([onPlayed]).
abstract class Trainer extends ChangeNotifier {
  late Game game;
  int? selected;
  Position? prevPosition;
  Move? lastMove;
  int moveSerial = 0;

  /// Taps are ignored (e.g. while the opponent's answer is on its way).
  bool locked = false;
  bool _disposed = false;

  void reset(Position start) {
    game = Game(start.rules, start: start);
    selected = null;
    prevPosition = null;
    lastMove = null;
    locked = false;
    moveSerial++;
    _notify();
  }

  Set<int> get targets {
    final sel = selected;
    if (sel == null) return const {};
    return {for (final m in game.movesFrom(sel)) m.to};
  }

  Set<int> get mustMove {
    final l = game.legal;
    if (locked || l.isEmpty || !l.first.isCapture) return const {};
    return {for (final m in l) m.from};
  }

  void tap(int sq) {
    if (locked) return;
    final sel = selected;
    if (sel != null) {
      final options = [for (final m in game.movesFrom(sel)) if (m.to == sq) m];
      if (options.isNotEmpty) {
        options.sort((a, b) => b.captured.length - a.captured.length);
        final m = options.first;
        play(m);
        onPlayed(m);
        return;
      }
    }
    selected = game.movesFrom(sq).isNotEmpty && sq != sel ? sq : null;
    _notify();
  }

  /// Play a move on the board (yours or the trainer's answer).
  void play(Move m) {
    final before = game.position;
    if (!game.play(m)) return;
    prevPosition = before;
    lastMove = game.moves.last;
    moveSerial++;
    selected = null;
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
