import 'package:checkers_core/checkers_core.dart';
import 'package:test/test.dart';

int sq(int row, int col, [int n = 8]) => row * n + col;

void main() {
  group('MoveInput', () {
    test('tap a piece, tap its end square: the move is played', () {
      final g = Game(Variants.english);
      final m = g.legal.first;
      final input = MoveInput();
      expect(input.tap(g.legal, m.from), isNull);
      expect(input.targets(g.legal), contains(m.to));
      expect(input.tap(g.legal, m.to)!.sameAs(m), isTrue);
      expect(input.active, isFalse);
    });

    test('tapping the piece again puts it down; dropping it back keeps it', () {
      final g = Game(Variants.english);
      final from = g.legal.first.from;
      final input = MoveInput()..grab(g.legal, from);
      expect(input.drop(g.legal, from), isNull);
      expect(input.from, from);
      expect(input.tap(g.legal, from), isNull);
      expect(input.active, isFalse);
    });

    test('tapping another own piece switches to it', () {
      final g = Game(Variants.english);
      final froms = {for (final m in g.legal) m.from}.toList();
      final input = MoveInput()..tap(g.legal, froms[0]);
      input.tap(g.legal, froms[1]);
      expect(input.from, froms[1]);
    });

    // English: a man on (7,2) can take two pieces and end on (3,2) by two
    // different ways: via (5,0) or via (5,4). The player must choose.
    final twoWays = Position.fromRows(Variants.english, [
      '........', '........', '........', '........',
      '.b.b....', '........', '.b.b....', '..w.....',
    ], white);

    test('two captures ending on the same square: the player chooses the way', () {
      final g = Game(Variants.english, start: twoWays);
      final ends = g.legal.where((m) => m.to == sq(3, 2)).toList();
      expect(ends, hasLength(2), reason: 'test position must have two ways');
      final input = MoveInput()..tap(g.legal, sq(7, 2));
      expect(input.tap(g.legal, sq(3, 2)), isNull, reason: 'not decided yet');
      expect(input.choosingWay, isTrue);
      expect(input.targets(g.legal), {sq(5, 0), sq(5, 4)});
      final m = input.tap(g.legal, sq(5, 4))!;
      expect(m.path, [sq(5, 4), sq(3, 2)]);
      expect(m.captured, [sq(6, 3), sq(4, 3)]);
    });

    test('tapping the landing squares one by one also works', () {
      final g = Game(Variants.english, start: twoWays);
      final input = MoveInput()..tap(g.legal, sq(7, 2));
      // (5,0) leads to only one chain: it is played at once.
      final m = input.tap(g.legal, sq(5, 0))!;
      expect(m.path, [sq(5, 0), sq(3, 2)]);
    });

    test('flying king: ways over the same pieces count as one move', () {
      final p = Position.fromRows(Variants.international, [
        '..........', '..........', '..........', '..........',
        '..........', '....b.....', '..........', '..........',
        '..........', 'W.........',
      ], white);
      final g = Game(Variants.international, start: p);
      final input = MoveInput()..tap(g.legal, sq(9, 0, 10));
      // Every square behind the man is a legal end square.
      final m = input.tap(g.legal, sq(3, 6, 10));
      expect(m, isNotNull);
      expect(m!.captured, [sq(5, 4, 10)]);
    });
  });

  group('short endgame draw (FMJD)', () {
    test('two kings against one king: draw after 5 moves each', () {
      final p = Position.fromRows(Variants.international, [
        '.B........', '..........', '..........', '..........',
        '..........', '..........', '..........', '..........',
        '.......W..', '......W...',
      ], white);
      final g = Game(Variants.international, start: p);
      var plies = 0;
      while (g.result == GameResult.ongoing && plies < 40) {
        // Quiet moves that leave nothing to capture, to test the counter.
        final safe = g.legal.where((m) =>
            !m.isCapture &&
            !legalMoves(g.position.apply(m)).any((r) => r.isCapture));
        g.play(safe.isEmpty ? g.legal.first : safe.first);
        plies++;
      }
      expect(g.result, GameResult.draw);
      expect(g.reason, 'short endgame not won in time');
      expect(plies, lessThanOrEqualTo(10));
    });

    test('English has no such rule', () {
      expect(Variants.english.kingEndgame, isNull);
    });
  });

  test('withTurn gives the other side\'s moves on the same board', () {
    final p = Position.initial(Variants.english);
    final other = p.withTurn(1 - p.turn);
    expect(other.turn, 1 - p.turn);
    expect(legalMoves(other).every((m) => sideOf(other.board[m.from]) == other.turn), isTrue);
  });
}
