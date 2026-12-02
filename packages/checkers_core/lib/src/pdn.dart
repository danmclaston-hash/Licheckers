import 'game.dart';
import 'move.dart';
import 'notation.dart';
import 'position.dart';
import 'rules.dart';
import 'variants.dart';

/// PDN ("Portable Draughts Notation"): the standard text format for saving
/// and sharing checkers games, like PGN in chess.
///
/// Example:
/// ```
/// [Event "Casual game"]
/// [White "Amina"]
/// [Black "Kato"]
/// [Result "1-0"]
/// [GameType "21"]
/// 1. 9-14 22-17 2. 11-15 ...  1-0
/// ```

/// Official PDN GameType numbers for our variants.
const pdnGameTypes = <String, int>{
  'international': 20,
  'english': 21,
  'italian': 22,
  'spanish': 24,
  'russian': 25,
  'brazilian': 26,
  'canadian': 27,
  'turkish': 30,
  'frisian': 40,
};

String pdnResult(GameResult r) => switch (r) {
      GameResult.whiteWins => '1-0',
      GameResult.blackWins => '0-1',
      GameResult.draw => '1/2-1/2',
      GameResult.ongoing => '*',
    };

/// The rows of a position as text ('.', 'w', 'W', 'b', 'B'), top row first.
/// [Position.fromRows] reads them back.
List<String> positionRows(Position p) {
  final n = p.size;
  return [
    for (var r = 0; r < n; r++)
      String.fromCharCodes([
        for (var c = 0; c < n; c++) '.wWbB'.codeUnitAt(p.board[r * n + c])
      ])
  ];
}

/// Write a finished (or unfinished) game as PDN text.
String toPdn(
  Game game, {
  Map<String, String> tags = const {},
  GameResult? result,
}) {
  final r = result ?? game.result;
  final all = <String, String>{
    'Event': 'Licheckers game',
    ...tags,
    'Result': pdnResult(r),
    'GameType': '${pdnGameTypes[game.rules.id] ?? 0}',
    'Variant': game.rules.id,
  };
  final sb = StringBuffer();
  all.forEach((k, v) => sb.writeln('[$k "${v.replaceAll('"', "'")}"]'));
  final moves = <String>[];
  for (var i = 0; i < game.moves.length; i++) {
    final text = moveText(game.rules, game.moves[i]);
    moves.add(i.isEven ? '${i ~/ 2 + 1}. $text' : text);
  }
  moves.add(pdnResult(r));
  // Wrap lines at about 80 characters, as PDN files usually do.
  var line = StringBuffer();
  for (final w in moves) {
    if (line.length + w.length + 1 > 80) {
      sb.writeln(line.toString().trimRight());
      line = StringBuffer();
    }
    line.write('$w ');
  }
  sb.writeln(line.toString().trimRight());
  return sb.toString();
}

class PdnError implements Exception {
  final String message;

  /// Index (0 = first move) of the move that could not be played, if any.
  final int? ply;
  PdnError(this.message, {this.ply});
  @override
  String toString() {
    final p = ply;
    return p == null ? message : '$message (move ${p + 1})';
  }
}

/// A game read from PDN text.
class PdnGame {
  final Map<String, String> tags;
  final Game game;

  /// The result written in the file (the game may have ended differently,
  /// e.g. by resignation, so the written result is kept).
  final GameResult result;
  PdnGame(this.tags, this.game, this.result);
}

/// Read one PDN game. Every move is checked against the rules, so a broken
/// or cheating file is refused instead of shown.
///
/// [variantId] is used when the file has no Variant or GameType tag.
PdnGame parsePdn(String text, {String variantId = 'english'}) {
  final tags = <String, String>{};
  for (final m in RegExp(r'\[(\w+)\s+"([^"]*)"\]').allMatches(text)) {
    tags[m.group(1)!] = m.group(2)!;
  }
  var body = text.replaceAll(RegExp(r'\[[^\]]*\]'), ' ');
  body = body.replaceAll(RegExp(r'\{[^}]*\}'), ' '); // comments
  body = body.replaceAll(RegExp(r'\([^)]*\)'), ' '); // side lines

  var id = tags['Variant'];
  if (id == null || !Variants.all.any((v) => v.id == id)) {
    final type = int.tryParse(tags['GameType']?.split(',').first ?? '');
    id = pdnGameTypes.entries
            .where((e) => e.value == type)
            .map((e) => e.key)
            .firstOrNull ??
        variantId;
  }
  final rules = Variants.byId(id);
  final game = Game(rules);

  var written = GameResult.ongoing;
  final tokens = body.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
  for (var tok in tokens) {
    switch (tok) {
      case '1-0' || '2-0':
        written = GameResult.whiteWins;
        continue;
      case '0-1' || '0-2':
        written = GameResult.blackWins;
        continue;
      case '1/2-1/2' || '1-1':
        written = GameResult.draw;
        continue;
      case '*':
        continue;
    }
    tok = tok.replaceFirst(RegExp(r'^\d+\.+'), ''); // "12." or "12..."
    tok = tok.replaceAll(RegExp(r'[!?]+$'), '');
    if (tok.isEmpty) continue;
    final move = _findMove(game, tok);
    if (move == null) {
      throw PdnError('Move "$tok" is not legal here', ply: game.moves.length);
    }
    game.play(move);
  }
  if (written == GameResult.ongoing) written = game.result;
  return PdnGame(tags, game, written);
}

Move? _findMove(Game game, String tok) {
  final capture = tok.contains('x') || tok.contains(':');
  final parts = tok.split(RegExp(r'[-x:]')).where((p) => p.isNotEmpty).toList();
  if (parts.length < 2) return null;
  final rules = game.rules;
  int? sq(String name) => _square(rules, name);
  final squares = [for (final p in parts) sq(p)];
  if (squares.contains(null)) return null;
  final from = squares.first!, to = squares.last!;
  final candidates = [
    for (final m in game.legal)
      if (m.from == from && m.to == to && m.isCapture == capture) m
  ];
  if (candidates.length <= 1) return candidates.firstOrNull;
  // Several chains end on the same square: the landing squares written in
  // the file pick one. Short notation ("11x27") picks the biggest chain,
  // the same choice the app makes when you tap.
  final path = squares.skip(1).toList();
  for (final m in candidates) {
    if (_samePath(m.path, path)) return m;
  }
  candidates.sort((a, b) => b.captured.length - a.captured.length);
  return candidates.first;
}

bool _samePath(List<int> path, List<int?> given) {
  if (given.length != path.length) return false;
  for (var i = 0; i < given.length; i++) {
    if (path[i] != given[i]) return false;
  }
  return true;
}

final Map<String, Map<String, int>> _names = {};

int? _square(VariantRules rules, String name) {
  final map = _names.putIfAbsent(rules.id, () {
    final m = <String, int>{};
    for (var i = 0; i < rules.size * rules.size; i++) {
      if (rules.playable(i ~/ rules.size, i % rules.size)) {
        m[squareName(rules, i)] = i;
      }
    }
    return m;
  });
  return map[name.toLowerCase()];
}
