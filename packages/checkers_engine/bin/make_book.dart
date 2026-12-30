import 'dart:io';

import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';

/// Builds the opening book from a PDN file of real games.
///
///   dart run bin/make_book.dart games.pdn > lib/src/book_english.dart
///
/// Only the numbers are kept (which move was played, how often, how it
/// scored), never the games. Every move is then checked by our own engine,
/// so a popular but losing move does not get in.
const plies = 16, minGames = 5, checkMs = 250, maxLoss = 30;

class _Stat {
  int games = 0;
  double score = 0; // for the side that played the move
}

void main(List<String> args) {
  final rules = Variants.english;
  final text = File(args[0]).readAsStringSync();
  final seen = <String, Map<int, _Stat>>{};
  final at = <String, Position>{};
  var used = 0, skipped = 0;
  for (final raw in text.split(RegExp(r'\n\s*\n(?=\[Event)'))) {
    if (raw.contains('[FEN') || raw.contains('[SetUp')) continue;
    final result = RegExp(r'\[Result "([^"]*)"').firstMatch(raw)?.group(1);
    final whiteScore = switch (result) { '1-0' => 1.0, '0-1' => 0.0, '1/2-1/2' => .5, _ => null };
    if (whiteScore == null) continue;
    final moves = raw
        .replaceAll(RegExp(r'\[[^\]]*\]'), ' ')
        .replaceAll(RegExp(r'\{[^}]*\}'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => RegExp(r'^\d+[-x]\d+(x\d+)*$').hasMatch(w))
        .take(plies)
        .join(' ');
    try {
      final g = parsePdn(moves).game;
      final replay = Game(rules);
      for (final m in g.moves) {
        final key = bookKey(replay.position);
        final i = replay.legal.indexWhere((l) => l.sameAs(m));
        if (key == null || i < 0) break;
        final s = seen.putIfAbsent(key, () => {}).putIfAbsent(i, _Stat.new);
        at[key] = replay.position;
        s.games++;
        s.score += replay.position.turn == white ? whiteScore : 1 - whiteScore;
        replay.play(replay.legal[i]);
      }
      used++;
    } catch (_) {
      skipped++;
    }
  }
  stderr.writeln('games used $used, skipped $skipped, positions ${seen.length}');

  final out = StringBuffer();
  var positions = 0, kept = 0, dropped = 0;
  for (final e in seen.entries) {
    final cands = e.value.entries.where((m) => m.value.games >= minGames).toList();
    if (cands.isEmpty) continue;
    final legal = legalMoves(at[e.key]!);
    if (legal.length < 2) continue; // forced: nothing to look up
    final res = Searcher().search(at[e.key]!, timeMs: checkMs, scoreAllMoves: true);
    final parts = <String>[];
    for (final c in cands) {
      final score = res.root.firstWhere((r) => r.move.sameAs(legal[c.key])).score;
      final rate = (c.value.score + 2) / (c.value.games + 4); // small samples pull to 50%
      if (res.score - score > maxLoss || rate < .40) {
        dropped++;
        continue;
      }
      // Weight: how often strong players chose it, times how it scored.
      final w = (c.value.games * rate * rate * 4).round().clamp(1, 999);
      parts.add('${c.key}:$w');
      kept++;
    }
    if (parts.isEmpty) continue;
    positions++;
    out.write('${e.key}=${parts.join(',')};');
  }
  stderr.writeln('book: $positions positions, $kept moves ($dropped dropped by the engine check)');
  stdout.write('''
// Made by bin/make_book.dart. Do not edit by hand.
// Move statistics from the Open Checkers Archive 2.0 ($used games).
// Format: position=moveIndex:weight,...;  (see book.dart)
const englishBook =
    '$out';
''');
}
