import 'move.dart';

/// Picking a move on the board, by tapping or by drag and drop.
///
/// The usual way: tap (or pick up) a piece, then tap (or drop on) the
/// square where it should end. When two different captures end on the same
/// square, the player chooses the way: the board then shows the landing
/// squares where the two ways split, and one more tap decides. A player may
/// also tap the landing squares one by one, like moving the piece by hand.
///
/// One class for every board in the app (games on the device, online games,
/// puzzles, lessons), so they all behave the same.
class MoveInput {
  /// The piece being moved, or null.
  int? from;

  /// Landing squares chosen so far, in order.
  final List<int> hops = [];

  /// The end square the player chose, while the way there is still open.
  int? _end;

  bool get active => from != null;

  /// [from] and the landing squares chosen so far (to draw the way).
  List<int> get route => from == null ? const [] : [from!, ...hops];

  /// The player must still choose which way to capture.
  bool get choosingWay => _end != null;

  void clear() {
    from = null;
    hops.clear();
    _end = null;
  }

  /// Moves that still fit what has been chosen.
  List<Move> candidates(List<Move> legal) {
    final f = from;
    if (f == null) return const [];
    return [
      for (final m in legal)
        if (m.from == f && _fits(m) && (_end == null || m.to == _end)) m
    ];
  }

  bool _fits(Move m) {
    if (m.path.length < hops.length) return false;
    for (var i = 0; i < hops.length; i++) {
      if (m.path[i] != hops[i]) return false;
    }
    return true;
  }

  /// Squares to mark with a dot.
  Set<int> targets(List<Move> legal) {
    final c = candidates(legal);
    if (_end != null) {
      // Where the ways split: one of these must be chosen.
      return {
        for (final m in c)
          if (m.path.length > hops.length) m.path[hops.length]
      };
    }
    return {for (final m in c) m.to};
  }

  /// Moves that are really different for the game (two ways of a flying
  /// king over the same pieces count as one).
  static List<Move> distinct(Iterable<Move> moves) {
    final out = <Move>[];
    for (final m in moves) {
      if (!out.any((o) => o.sameAs(m))) out.add(m);
    }
    return out;
  }

  /// Pick up the piece on [sq] (start of a drag, or a tap on a piece).
  /// Returns false if that piece has no move.
  bool grab(List<Move> legal, int sq) {
    if (sq == from && hops.isEmpty && _end == null) return true;
    if (!legal.any((m) => m.from == sq)) return false;
    clear();
    from = sq;
    return true;
  }

  /// A tap on [sq]. Returns the move once it is fully decided.
  Move? tap(List<Move> legal, int sq) => _choose(legal, sq, dropped: false);

  /// A piece dropped on [sq] at the end of a drag. Dropping it back where
  /// it started keeps it picked up (a tap there would put it down).
  Move? drop(List<Move> legal, int sq) => _choose(legal, sq, dropped: true);

  Move? _choose(List<Move> legal, int sq, {required bool dropped}) {
    final f = from;
    if (f == null) {
      grab(legal, sq);
      return null;
    }
    if (sq == f && hops.isEmpty) {
      if (!dropped) clear();
      return null;
    }
    final c = candidates(legal);

    // The square where the move ends.
    final ending = distinct(c.where((m) => m.to == sq));
    if (ending.length == 1) {
      clear();
      return ending.first;
    }
    if (ending.length > 1) {
      _end = sq;
      _followCommonWay(ending);
      return null;
    }

    // A landing square along the way.
    final via = c.where((m) => m.path.length > hops.length && m.path[hops.length] == sq);
    if (via.isNotEmpty) {
      hops.add(sq);
      final left = distinct(candidates(legal));
      if (left.length == 1) {
        clear();
        return left.first;
      }
      if (_end != null) _followCommonWay(left);
      return null;
    }

    // Another of your pieces: switch to it. Anything else: put it down.
    if (!grab(legal, sq)) clear();
    return null;
  }

  /// Walk along the landing squares every remaining way shares, so the
  /// board only asks where the ways really split.
  void _followCommonWay(List<Move> ways) {
    while (true) {
      final i = hops.length;
      if (ways.any((m) => m.path.length <= i + 1)) return;
      final next = ways.first.path[i];
      if (ways.any((m) => m.path[i] != next)) return;
      hops.add(next);
    }
  }
}
