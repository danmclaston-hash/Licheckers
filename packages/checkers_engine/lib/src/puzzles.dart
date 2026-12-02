import 'dart:convert';
import 'dart:math';

import 'package:checkers_core/checkers_core.dart';

import 'bots.dart';
import 'search.dart';

/// A puzzle: a position where the side to move has exactly one move that
/// wins material, and the line that proves it.
///
/// [line] alternates: your move, the opponent's answer, your move... and
/// always ends with your move. Moves are stored as [from, landing squares].
class Puzzle {
  final String id, variant;
  final List<String> rows;
  final int turn;
  final List<List<int>> line;

  /// Difficulty on the same scale as player ratings (1500 = average).
  final int rating;
  const Puzzle(this.id, this.variant, this.rows, this.turn, this.line, this.rating);

  VariantRules get rules => Variants.byId(variant);
  Position get position => Position.fromRows(rules, rows, turn);

  /// How many moves the solver must find.
  int get moves => (line.length + 1) ~/ 2;

  Map<String, Object> toJson() =>
      {'id': id, 'v': variant, 'r': rows, 't': turn, 'l': line, 'rt': rating};

  factory Puzzle.fromJson(Map<String, dynamic> j) => Puzzle(
        j['id'] as String,
        j['v'] as String,
        [for (final r in j['r'] as List) r as String],
        j['t'] as int,
        [
          for (final m in j['l'] as List) [for (final s in m as List) s as int]
        ],
        j['rt'] as int,
      );

  static List<Puzzle> listFromJson(String text) => [
        for (final p in jsonDecode(text) as List)
          Puzzle.fromJson(p as Map<String, dynamic>)
      ];
}

/// True if [m] is the move written as [step] ([from, landing squares]).
bool moveMatches(Move m, List<int> step) {
  if (m.from != step.first || m.to != step.last) return false;
  final path = step.sublist(1);
  if (m.path.length != path.length) return false;
  for (var i = 0; i < path.length; i++) {
    if (m.path[i] != path[i]) return false;
  }
  return true;
}

List<int> _enc(Move m) => [m.from, ...m.path];

/// Material for [side]: men 100, kings 250 (a fixed scale, so puzzles are
/// judged the same in every variant).
int material(Position p, int side) {
  var s = 0;
  for (final pc in p.board) {
    if (pc == 0) continue;
    final v = isKing(pc) ? 250 : 100;
    s += sideOf(pc) == side ? v : -v;
  }
  return s;
}

/// Looks for a puzzle in [game]'s current position. Returns null if the
/// position has no single clearly-winning move.
///
/// A puzzle must:
///  - start with roughly equal material (nobody is already winning big)
///  - have one move that is at least 1.5 men better than any other
///  - win at least one man within [maxMoves] of your moves, with every
///    one of your moves being the only good one
Puzzle? findPuzzle(Game game, Searcher s,
    {int timeMs = 250, int maxMoves = 4, String? id}) {
  final start = game.position;
  final me = start.turn;
  final legal = game.legal;
  if (legal.length < 2) return null;
  final m0 = material(start, me);
  if (m0.abs() > 100) return null;

  final seen = game.seenKeys.toList();
  // Quick look first: most positions have no puzzle, so a shallow search
  // throws them out fast; only promising ones get the full check.
  final quick = s.search(start,
      maxDepth: 8, timeMs: timeMs ~/ 6, history: seen, scoreAllMoves: true);
  if (quick.score < 100 || quick.score - quick.root[1].score < 100) {
    return null;
  }

  final line = <List<int>>[];
  var pos = start;
  var quietFirst = false, sacrifice = false;
  for (var step = 0; step < maxMoves; step++) {
    final moves = legalMoves(pos);
    if (moves.isEmpty) break;
    final res = s.search(pos,
        maxDepth: 24, timeMs: timeMs, history: seen, scoreAllMoves: true);
    if (moves.length > 1) {
      final gap = res.score - res.root[1].score;
      if (res.score < 150 || gap < (step == 0 ? 150 : 120)) return null;
    }
    final mine = res.best;
    if (step == 0) {
      quietFirst = !mine.isCapture;
      final after = mine.isCapture ? null : pos.apply(mine);
      // A quiet first move that lets the opponent capture is a sacrifice.
      sacrifice = after != null &&
          legalMoves(after).any((m) => m.isCapture);
    }
    line.add(_enc(mine));
    pos = pos.apply(mine);
    final replies = legalMoves(pos);
    final gained = material(pos, me) - m0;
    // Done when a man is won and the opponent cannot take anything back.
    if (gained >= 100 && (replies.isEmpty || !replies.first.isCapture)) {
      final rating = 900 +
          200 * (step) +
          (quietFirst ? 250 : 0) +
          (sacrifice ? 200 : 0) +
          (start.size >= 10 ? 100 : 0);
      return Puzzle(id ?? '${start.rules.id}-${start.key}', start.rules.id,
          positionRows(start), me, line, rating);
    }
    if (replies.isEmpty) return null;
    final answer = s
        .search(pos, maxDepth: 24, timeMs: timeMs, history: seen)
        .best;
    line.add(_enc(answer));
    pos = pos.apply(answer);
  }
  return null;
}

/// Plays bot games and collects up to [count] puzzles of [rules].
/// [onFound] is called for each one (the command-line tool prints progress).
List<Puzzle> generatePuzzles(VariantRules rules, int count,
    {int seed = 1, int maxGames = 400, void Function(Puzzle)? onFound}) {
  final rng = Random(seed);
  final out = <Puzzle>[];
  final keys = <int>{};
  final s = Searcher();
  for (var g = 0; g < maxGames && out.length < count; g++) {
    final game = Game(rules);
    // Mid-level bots make realistic, slightly imperfect games.
    final a = bots[4 + rng.nextInt(5)], b = bots[4 + rng.nextInt(5)];
    var quick = BotProfile(a.level, a.name, a.description, min(a.depth, 6), 60,
        a.mistakeRate, a.mistakeSize);
    var other = BotProfile(b.level, b.name, b.description, min(b.depth, 6), 60,
        b.mistakeRate, b.mistakeSize);
    for (var ply = 0; ply < 160 && game.legal.isNotEmpty; ply++) {
      if (ply >= 8 && !keys.contains(game.position.key)) {
        final p = findPuzzle(game, s, id: '${rules.id}-${out.length + 1}');
        if (p != null) {
          keys.add(game.position.key);
          out.add(p);
          onFound?.call(p);
          if (out.length >= count) break;
          break; // one puzzle per game keeps them varied
        }
      }
      final m = pickBotMove(game.position, quick,
          history: game.seenKeys.toList(), seed: rng.nextInt(1 << 30), searcher: s);
      game.play(m);
      final t = quick;
      quick = other;
      other = t;
    }
  }
  return out;
}
