import 'package:checkers_core/checkers_core.dart';
import 'package:test/test.dart';

/// Plays [plies] moves, always the first legal one, so every variant gets
/// captures and (often) kings into the saved text.
Game playSome(VariantRules r, int plies) {
  final g = Game(r);
  for (var i = 0; i < plies && g.legal.isNotEmpty; i++) {
    final l = g.legal;
    g.play(l[(i * 7) % l.length]);
  }
  return g;
}

void main() {
  for (final v in Variants.all) {
    test('${v.id}: PDN round trip gives the same game', () {
      final g = playSome(v, 60);
      final text = toPdn(g, tags: {'White': 'Amina', 'Black': 'Kato'});
      final back = parsePdn(text);
      expect(back.game.rules.id, v.id);
      expect(back.game.moves.length, g.moves.length);
      expect(back.game.position.key, g.position.key);
      expect(back.tags['White'], 'Amina');
    });
  }

  test('an illegal move is refused with its move number', () {
    final text = '[Variant "english"]\n1. 9-14 9-14 *';
    expect(() => parsePdn(text),
        throwsA(isA<PdnError>().having((e) => e.ply, 'ply', 1)));
  });

  test('GameType picks the variant when Variant is missing', () {
    final g = playSome(Variants.russian, 10);
    final text = toPdn(g).replaceAll(RegExp(r'\[Variant[^\]]*\]\n'), '');
    expect(parsePdn(text).game.rules.id, 'russian');
  });

  test('written result is kept (e.g. a resignation)', () {
    final g = playSome(Variants.english, 6);
    final text = toPdn(g, result: GameResult.blackWins);
    expect(parsePdn(text).result, GameResult.blackWins);
  });

  test('positionRows reads back with Position.fromRows', () {
    final g = playSome(Variants.international, 30);
    final p = g.position;
    final back = Position.fromRows(p.rules, positionRows(p), p.turn);
    expect(back.key, p.key);
  });
}
