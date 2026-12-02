import 'dart:math';

import 'package:checkers_core/checkers_core.dart';

import 'eval.dart';
import 'search.dart';

/// How good a move was, compared with the engine's best move.
enum MoveQuality { best, good, inaccuracy, mistake, blunder }

/// The engine's opinion of one move.
class MoveReview {
  /// The move played and the best move the engine found.
  final Move played, best;

  /// Position value after the move, from WHITE's side (100 = one man up;
  /// big numbers mean a forced win).
  final int evalAfter;

  /// How much worse the played move was than the best (0 = it was best).
  final int loss;
  final MoveQuality quality;

  /// Only one move was legal (nothing to judge).
  final bool forced;
  const MoveReview(this.played, this.best, this.evalAfter, this.loss,
      this.quality, this.forced);

  Map<String, Object> toJson() => {
        'p': [played.from, played.to, played.captured],
        'b': [best.from, best.to, best.captured],
        'e': evalAfter,
        'l': loss,
        'q': quality.index,
        'f': forced,
      };

  static MoveReview fromJson(Map<String, dynamic> j, List<Move> legal) {
    Move pick(List raw) {
      final probe = Move(raw[0] as int, raw[1] as int,
          captured: [for (final c in raw[2] as List) c as int]);
      return legal.firstWhere((m) => m.sameAs(probe));
    }

    return MoveReview(
      pick(j['p'] as List),
      pick(j['b'] as List),
      j['e'] as int,
      j['l'] as int,
      MoveQuality.values[j['q'] as int],
      j['f'] as bool,
    );
  }
}

/// Thresholds in "hundredths of a man". Losing a whole man for nothing is
/// a blunder; a fifth of a man is just an inaccuracy.
MoveQuality qualityOf(int loss) {
  if (loss <= 15) return MoveQuality.best;
  if (loss <= 45) return MoveQuality.good;
  if (loss <= 110) return MoveQuality.inaccuracy;
  if (loss <= 250) return MoveQuality.mistake;
  return MoveQuality.blunder;
}

/// Big search scores (forced wins) are squeezed so one missed win does
/// not count like ten lost men.
int _clip(int score) => max(-1500, min(1500, score));

/// Judge the move [played] in [game]'s current position. [game] holds the
/// moves before it (so repetition is seen correctly). [timeMs] per move:
/// about 300 ms gives a useful review on a phone.
MoveReview reviewMove(Game game, Move played,
    {int timeMs = 300, int maxDepth = 20, Searcher? searcher}) {
  final pos = game.position;
  final legal = game.legal;
  final forced = legal.length == 1;
  final res = (searcher ?? Searcher()).search(pos,
      maxDepth: maxDepth,
      timeMs: timeMs,
      history: game.seenKeys.toList(),
      scoreAllMoves: true);
  final bestScore = res.score;
  final playedScore = forced
      ? bestScore
      : res.root.firstWhere((r) => r.move.sameAs(played)).score;
  final loss = forced ? 0 : max(0, _clip(bestScore) - _clip(playedScore));
  final mover = pos.turn;
  final afterForWhite = mover == white ? playedScore : -playedScore;
  return MoveReview(played, res.best, afterForWhite, loss,
      forced ? MoveQuality.best : qualityOf(loss), forced);
}

/// A whole game reviewed: one [MoveReview] per move.
class GameReview {
  final List<MoveReview> moves;
  const GameReview(this.moves);

  /// Accuracy in percent for [side] (like lichess): 100 = always the best
  /// move. Forced moves are not counted.
  int accuracy(int side, int firstMover) {
    var sum = 0.0, n = 0;
    for (var i = 0; i < moves.length; i++) {
      final mover = i.isEven ? firstMover : 1 - firstMover;
      if (mover != side || moves[i].forced) continue;
      // Each lost man costs about a third of the score for that move.
      sum += 100 * exp(-moves[i].loss / 260);
      n++;
    }
    return n == 0 ? 100 : (sum / n).round();
  }

  int count(int side, int firstMover, MoveQuality q) {
    var k = 0;
    for (var i = 0; i < moves.length; i++) {
      final mover = i.isEven ? firstMover : 1 - firstMover;
      if (mover == side && moves[i].quality == q) k++;
    }
    return k;
  }
}

/// Review every move of [game] (used on the server and in tests; the app
/// reviews move by move in the background so it can show progress).
GameReview reviewGame(Game game, {int timeMs = 300}) {
  final replay = Game(game.rules);
  final out = <MoveReview>[];
  final s = Searcher();
  for (final m in game.moves) {
    out.add(reviewMove(replay, m, timeMs: timeMs, searcher: s));
    replay.play(m);
  }
  return GameReview(out);
}

/// The static evaluation for white (no search), for a quick eval bar.
int quickEvalForWhite(Position p) {
  final e = evaluate(p);
  return p.turn == white ? e : -e;
}
