import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';
import 'package:test/test.dart';

void main() {
  for (final v in [Variants.english, Variants.russian]) {
    test('${v.id}: the book knows the start and varies its choice', () {
      final p = Game(v).position;
      final chosen = {for (var i = 0; i < 60; i++) bookMove(p, Random(i))!.toString()};
      expect(chosen.length, greaterThan(2));
    });

    test('${v.id}: every book move is legal, for whole openings played by the book', () {
      var deep = 0;
      for (var seed = 0; seed < 200; seed++) {
        final rng = Random(seed);
        final g = Game(v);
        for (;;) {
          final m = bookMove(g.position, rng);
          if (m == null) break;
          expect(g.play(m), isTrue);
        }
        deep = max(deep, g.moves.length);
      }
      expect(deep, greaterThanOrEqualTo(7));
    });
  }

  test('other games have no book, and positions with kings are never in it', () {
    for (final v in Variants.all.where((v) => v.id != 'english' && v.id != 'russian')) {
      expect(bookMove(Game(v).position, Random(1)), isNull, reason: v.id);
    }
    final kings = Position.fromRows(Variants.english, const [
      '.b.b.b.b', 'b.b.b.b.', '.b.B.b.b', '........',
      '........', 'w.w.w.w.', '.w.w.w.w', 'w.w.w.w.',
    ], white);
    expect(bookKey(kings), isNull);
  });

  test('club and master bots answer from the book at once', () {
    final p = Game(Variants.english).position;
    final watch = Stopwatch()..start();
    pickBotMove(p, bots[bookTo - 1], seed: 1); // would think for 3 seconds
    expect(watch.elapsedMilliseconds, lessThan(1000));
    expect(bookTo, lessThan(bots.length)); // the strongest think for themselves
  });
}
