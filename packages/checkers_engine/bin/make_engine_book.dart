import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';

/// Builds an opening book without any games: our own engine looks at every
/// opening position and keeps each move that is about as good as the best.
/// For variants with no free archive of real games (see make_book.dart).
///
///   dart run bin/make_engine_book.dart russian > lib/src/book_russian.dart
const plies = 8, checkMs = 400, maxLoss = 6, maxPositions = 2400;

/// For one position: the moves worth playing, as move index -> weight.
Map<int, int> goodMoves(Position p) {
  final legal = legalMoves(p);
  if (legal.length < 2) return {if (legal.isNotEmpty) 0: 1}; // forced
  final res = Searcher().search(p, timeMs: checkMs, scoreAllMoves: true);
  return {
    for (final (i, m) in legal.indexed)
      if (res.score - res.root.firstWhere((r) => r.move.sameAs(m)).score case final loss
          when loss <= maxLoss)
        i: max(1, (100 * exp(-loss / 3)).round()) // the best move most often
  };
}

Future<void> main(List<String> args) async {
  final rules = Variants.byId(args[0]);
  final out = StringBuffer();
  final seen = <String>{};
  var level = [Game(rules).position];
  var positions = 0, moves = 0;
  for (var ply = 0; ply < plies && level.isNotEmpty; ply++) {
    level = level.take(maxPositions - positions).toList();
    final cores = Platform.numberOfProcessors;
    final now = level; // what the isolates read
    final parts = await Future.wait([
      for (var c = 0; c < cores; c++)
        Isolate.run(() => {
              for (var i = c; i < now.length; i += cores) i: goodMoves(now[i])
            })
    ]);
    final next = <Position>[];
    for (final (i, p) in level.indexed) {
      final good = parts[i % cores][i]!;
      final legal = legalMoves(p);
      if (legal.length > 1) {
        out.write('${bookKey(p)}=${good.entries.map((e) => '${e.key}:${e.value}').join(',')};');
        positions++;
        moves += good.length;
      }
      for (final m in good.keys) {
        final after = p.apply(legal[m]);
        final key = bookKey(after);
        if (key != null && seen.add(key)) next.add(after);
      }
    }
    stderr.writeln('ply ${ply + 1}: ${level.length} positions, $positions in the book');
    level = next;
  }
  stdout.write('''
// Made by bin/make_engine_book.dart. Do not edit by hand.
// Opening moves that our own engine finds good ($positions positions, $moves moves).
// Format: position=moveIndex:weight,...;  (see book.dart)
const ${rules.id}Book =
    '$out';
''');
}
