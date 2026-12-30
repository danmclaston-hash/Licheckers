import 'dart:async';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/foundation.dart';

/// How a player moves pieces on any board in the app: tap, or drag and
/// drop; choosing the way when two captures end on the same square; and
/// (in games against someone) a premove made while the other side thinks.
///
/// Games on the device, online games, puzzles and lessons all mix this in,
/// so the board feels the same everywhere.
mixin BoardInput on ChangeNotifier {
  final input = MoveInput();

  /// A move chosen during the opponent's turn, played the moment it is
  /// your turn if it is still legal.
  Move? premove;

  /// Settings, copied in by the screen.
  bool premoveEnabled = true;
  bool autoCapture = false;
  bool confirmMoves = false;

  /// With "confirm each move": the chosen move, waiting for a yes.
  Move? waiting;

  // ---- what the game behind the board must say ----

  /// The game being played (null while there is none).
  Game? get inputGame;

  /// It is your turn and the board accepts moves now.
  bool get canMove;

  /// Your side, if premoves make sense here (games against someone).
  int? get premoveSide => null;

  /// Play [m] for real.
  void commit(Move m);

  // ---- what the board uses ----

  /// The moves the board is choosing from right now.
  List<Move> get _choices {
    final g = inputGame;
    if (g == null) return const [];
    if (canMove) return g.legal;
    final side = premoveSide;
    if (premoveEnabled && side != null && g.result == GameResult.ongoing &&
        g.position.turn != side) {
      return legalMoves(g.position.withTurn(side));
    }
    return const [];
  }

  bool get _premoving => !canMove && _choices.isNotEmpty;

  int? get selected => input.from;

  /// Two captures end on the chosen square: the player picks the way.
  bool get choosingWay => input.choosingWay;

  /// The way chosen so far (start square and landing squares).
  List<int> get route => input.route;

  Set<int> get targets => input.targets(_choices);

  /// When a capture is forced: the pieces that may move.
  Set<int> get mustMove {
    if (!canMove) return const {};
    final l = inputGame?.legal ?? const <Move>[];
    if (l.isEmpty || !l.first.isCapture) return const {};
    return {for (final m in l) m.from};
  }

  /// The two squares of a premove, or of a move waiting for a yes (tinted).
  Set<int> get premoveSquares {
    final p = premove ?? waiting;
    return p == null ? const {} : {p.from, p.to};
  }

  /// Yes, play the waiting move.
  void confirmMove() {
    final m = waiting;
    waiting = null;
    if (m != null && canMove) {
      commit(m);
    } else {
      notifyListeners();
    }
  }

  /// No, choose again.
  void cancelMove() {
    waiting = null;
    notifyListeners();
  }

  void tap(int square) {
    final w = waiting;
    if (w != null && input.from == null) {
      // The target square again means yes; anywhere else starts over.
      if (square == w.to) return confirmMove();
      waiting = null;
    }
    if (premove != null && input.from == null) {
      // Any tap while a premove waits cancels it (like lichess).
      premove = null;
      notifyListeners();
      return;
    }
    _decided(input.tap(_choices, square));
  }

  /// Start of a drag: may this piece be picked up?
  bool grab(int square) {
    final ok = input.grab(_choices, square);
    if (ok) {
      premove = waiting = null;
      notifyListeners();
    }
    return ok;
  }

  void drop(int square) => _decided(input.drop(_choices, square));

  /// A drag that ended off the board, or a cancelled drag.
  void cancelDrag() {
    input.clear();
    notifyListeners();
  }

  void _decided(Move? m) {
    if (m != null) {
      if (_premoving) {
        premove = m;
      } else if (confirmMoves) {
        waiting = m;
      } else {
        commit(m);
        return; // commit notifies
      }
    }
    notifyListeners();
  }

  /// Forget the half-chosen move (new game, takeback, position loaded).
  void resetInput() {
    input.clear();
    premove = waiting = null;
  }

  /// Call when it has just become your turn: plays the premove if it is
  /// still legal, or the only capture if [autoCapture] is on.
  /// Returns true if a move was played.
  bool yourTurnNow() {
    final g = inputGame;
    if (g == null || !canMove) return false;
    input.clear();
    final p = premove;
    premove = waiting = null;
    if (p != null) {
      for (final m in g.legal) {
        if (m.from == p.from && listEquals(m.path, p.path)) {
          commit(m);
          return true;
        }
      }
    }
    if (autoCapture) {
      final only = MoveInput.distinct(g.legal);
      if (only.length == 1 && only.first.isCapture) {
        // Wait until the opponent's move has been seen sliding in.
        final ply = g.moves.length;
        Future<void>.delayed(Duration(milliseconds: autoDelayMs), () {
          final now = inputGame;
          if (identical(now, g) && g.moves.length == ply && canMove) {
            commit(only.first);
          }
        });
        return true;
      }
    }
    return false;
  }

  /// How long the board takes to show the opponent's move.
  int get autoDelayMs => 450;
}
