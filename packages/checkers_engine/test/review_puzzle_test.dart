import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';
import 'package:test/test.dart';

void main() {
  test('giving away a man for nothing is a blunder', () {
    // White to move. 5,2 -> 4,3 walks into black's capture; 5,2 -> 4,1 is safe.
    final p = Position.fromRows(Variants.english, [
      '........', '........', '........', '....b...',
      '........', '..w.....', '........', '........',
    ], white);
    final g = Game(Variants.english, start: p);
    final bad = g.legal.firstWhere((m) => m.to == 4 * 8 + 3);
    final r = reviewMove(g, bad, timeMs: 200);
    expect(r.quality, anyOf(MoveQuality.mistake, MoveQuality.blunder));
    expect(r.best.to, isNot(bad.to));
  });

  test('the engine\'s own move is judged best', () {
    final g = Game(Variants.international);
    for (var i = 0; i < 6; i++) {
      g.play(g.legal.first);
    }
    final best = Searcher()
        .search(g.position, maxDepth: 20, timeMs: 200, history: g.seenKeys)
        .best;
    final r = reviewMove(g, best, timeMs: 200);
    expect(r.loss, lessThanOrEqualTo(45));
  });

  test('review job round-trips through text (worker format)', () {
    final g = Game(Variants.russian);
    for (var i = 0; i < 8; i++) {
      g.play(g.legal[i % g.legal.length]);
    }
    final text = runEngineJob(encodeReviewJob(g, 5, timeMs: 80));
    final r = decodeReview(g, 5, text);
    expect(r.played.sameAs(g.moves[5]), isTrue);
  });

  test('accuracy is 100 when every move is best', () {
    const m = Move(0, 1, path: [1]);
    final review = GameReview([
      for (var i = 0; i < 4; i++)
        const MoveReview(m, m, 0, 0, MoveQuality.best, false)
    ]);
    expect(review.accuracy(white, white), 100);
  });

  test('a found puzzle replays and its first move wins material', () {
    // White sacrifices nothing here: 2-for-1 shot. Search the position.
    final rules = Variants.english;
    Puzzle? p;
    final s = Searcher();
    for (var seed = 1; seed < 40 && p == null; seed++) {
      final list = generatePuzzles(rules, 1, seed: seed, maxGames: 3);
      if (list.isNotEmpty) p = list.first;
    }
    expect(p, isNotNull);
    final pz = p!;
    var pos = pz.position;
    for (final step in pz.line) {
      final m = legalMoves(pos).firstWhere((m) => moveMatches(m, step));
      pos = pos.apply(m);
    }
    expect(material(pos, pz.turn) - material(pz.position, pz.turn),
        greaterThanOrEqualTo(100));
    expect(Puzzle.fromJson(pz.toJson()).line, pz.line);
    s.search(pos, maxDepth: 1); // still a legal, playable position
  }, timeout: const Timeout(Duration(minutes: 3)));
}
