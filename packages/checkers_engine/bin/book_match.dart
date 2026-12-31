import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';

/// Does the opening book help? The same bot plays itself, with the book on
/// one side only. Usage: dart run bin/book_match.dart <variant> <games> <ms per move> <seed>
void main(List<String> args) {
  final games = int.parse(args[1]), ms = int.parse(args[2]);
  final rng = Random(int.parse(args[3]));
  final bot = BotProfile(18, 'x', '', 64, ms, 0, 0);
  var won = 0, lost = 0, drawn = 0;
  for (var i = 0; i < games; i++) {
    final g = Game(Variants.byId(args[0]));
    final bookSide = i.isEven ? white : black;
    // One random first move each, so games without the book differ too.
    g.play(g.legal[rng.nextInt(g.legal.length)]);
    final a = Searcher(), b = Searcher();
    while (g.result == GameResult.ongoing && g.moves.length < 240) {
      final mine = g.position.turn == bookSide;
      g.play(pickBotMove(g.position, bot,
          history: g.seenKeys, seed: rng.nextInt(1 << 30), searcher: mine ? a : b, useBook: mine));
    }
    final w = g.result == GameResult.whiteWins, bl = g.result == GameResult.blackWins;
    if (!w && !bl) {
      drawn++;
    } else if (w == (bookSide == white)) {
      won++;
    } else {
      lost++;
    }
  }
  print('with the book: +$won -$lost =$drawn '
      '(${(100 * (won + drawn / 2) / games).toStringAsFixed(1)}%)');
}
