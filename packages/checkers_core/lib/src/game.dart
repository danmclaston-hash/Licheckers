import 'move.dart';
import 'movegen.dart';
import 'position.dart';
import 'rules.dart';

enum GameResult { ongoing, whiteWins, blackWins, draw }

/// A whole game: the position, the moves played, and the result.
/// The app and the server both use this class, so they always agree.
class Game {
  final VariantRules rules;
  Position position;
  final List<Move> moves = [];
  final List<Position> history = [];
  final Map<int, int> _seen = {};
  GameResult result = GameResult.ongoing;
  String? reason;
  late List<Move> _legal;

  /// Plies played in the current short endgame (see [KingEndgameRule]).
  int _endgamePlies = 0;
  String? _endgameShape;

  Game(this.rules, {Position? start})
      : position = start ?? Position.initial(rules) {
    _seen[position.key] = 1;
    _legal = legalMoves(position);
    _checkEnd();
  }

  List<Move> get legal => result == GameResult.ongoing ? _legal : const [];

  /// Legal moves that start on [square] (for highlighting in the app).
  List<Move> movesFrom(int square) =>
      [for (final m in legal) if (m.from == square) m];

  /// Play a move. Returns false (and changes nothing) if it is not legal.
  /// The server calls this for every move a player sends.
  bool play(Move move) {
    if (result != GameResult.ongoing) return false;
    Move? real;
    for (final m in _legal) {
      if (m.sameAs(move)) {
        real = m;
        break;
      }
    }
    if (real == null) return false;
    history.add(position);
    moves.add(real);
    position = position.apply(real);
    _seen[position.key] = (_seen[position.key] ?? 0) + 1;
    _legal = legalMoves(position);
    _checkEnd();
    return true;
  }

  /// Keys of all positions so far (the engine uses this to avoid repeating).
  Iterable<int> get seenKeys => _seen.keys;

  void _checkEnd() {
    if (_legal.isEmpty) {
      result = position.turn == white
          ? GameResult.blackWins
          : GameResult.whiteWins;
      reason = 'no legal moves';
    } else if ((_seen[position.key] ?? 0) >= 3) {
      result = GameResult.draw;
      reason = 'same position three times';
    } else if (position.noProgress >= rules.drawPlies) {
      result = GameResult.draw;
      reason = '${rules.drawPlies ~/ 2} moves each without progress';
    } else if (_shortEndgameOver()) {
      result = GameResult.draw;
      reason = 'short endgame not won in time';
    }
  }

  /// Counts plies while the same short endgame lasts (a capture changes
  /// the shape and starts the count again).
  bool _shortEndgameOver() {
    final rule = rules.kingEndgame;
    if (rule == null) return false;
    final wm = position.count(wMan), wk = position.count(wKing);
    final bm = position.count(bMan), bk = position.count(bKing);
    int? limit;
    for (final (lm, lk, om, ok) in [(bm, bk, wm, wk), (wm, wk, bm, bk)]) {
      final strong = om + ok;
      if (lm == 0 && lk == 1 && ok >= 1 && strong <= 3) {
        limit = strong == 3 ? rule.threePieces : rule.fewerPieces;
      }
    }
    if (limit == null) {
      _endgamePlies = 0;
      _endgameShape = null;
      return false;
    }
    final shape = '$wm,$wk,$bm,$bk';
    if (shape != _endgameShape) {
      _endgameShape = shape;
      _endgamePlies = 0;
    } else {
      _endgamePlies++;
    }
    return _endgamePlies >= limit * 2;
  }
}
