import 'dart:math';

import 'package:checkers_core/checkers_core.dart';

import 'book_english.dart';
import 'book_russian.dart';

/// The opening books. English: moves that strong players chose in real
/// games, checked by the engine. Russian: moves the engine itself finds
/// good. A book gives the club and master bots real openings,
/// a different one each time (see bookFrom in bots.dart).

/// A short, stable name for a position with men only (openings have no
/// kings), or null when it cannot be in the book. Three dark squares per
/// letter, so it does not depend on the platform's integers.
String? bookKey(Position p) {
  final n = p.rules.size;
  final sb = StringBuffer(p.turn == white ? 'w' : 'b');
  var acc = 0, count = 0;
  for (var sq = 0; sq < n * n; sq++) {
    if (!p.rules.playable(sq ~/ n, sq % n)) continue;
    final v = p.board[sq];
    if (v != 0 && isKing(v)) return null;
    acc = acc * 3 + (v == 0 ? 0 : (sideOf(v) == white ? 1 : 2));
    if (++count == 3) {
      sb.writeCharCode(65 + acc + (acc >= 26 ? 6 : 0)); // A-Z then a
      acc = count = 0;
    }
  }
  if (count > 0) sb.writeCharCode(65 + acc);
  return sb.toString();
}

final Map<String, Map<String, String>> _books = {};

Map<String, String> _book(String variant) => _books.putIfAbsent(variant, () {
      final text = switch (variant) {
        'english' => englishBook,
        'russian' => russianBook,
        _ => '',
      };
      return {
        for (final e in text.split(';'))
          if (e.isNotEmpty) e.substring(0, e.indexOf('=')): e.substring(e.indexOf('=') + 1)
      };
    });

/// A book move for [p], chosen by weight, or null when out of the book.
Move? bookMove(Position p, Random rng) {
  final book = _book(p.rules.id);
  if (book.isEmpty) return null;
  final entry = book[bookKey(p)];
  if (entry == null) return null;
  final legal = legalMoves(p);
  final options = [
    for (final part in entry.split(','))
      (int.parse(part.split(':')[0]), int.parse(part.split(':')[1]))
  ].where((o) => o.$1 < legal.length).toList();
  if (options.isEmpty) return null;
  var pick = rng.nextInt(options.fold<int>(0, (a, o) => a + o.$2));
  for (final o in options) {
    pick -= o.$2;
    if (pick < 0) return legal[o.$1];
  }
  return legal[options.last.$1];
}
