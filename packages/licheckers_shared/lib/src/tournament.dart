/// Tournament maths shared by the app (previews) and the server (the real
/// thing): points, the standings table with tie-breaks, and pairing.
///
/// Points: win 3, draw 1, loss 0 (agreed in the tournament spec).
/// There is never a shared first place: tie-breaks go down a fixed list
/// until two players differ, and the last one (who reached the score
/// first) can never be equal.
library;

const winPoints = 3, drawPoints = 1, lossPoints = 0;

enum Outcome { win, draw, loss }

int pointsFor(Outcome o) => switch (o) {
      Outcome.win => winPoints,
      Outcome.draw => drawPoints,
      Outcome.loss => lossPoints,
    };

/// One finished tournament game from one player's point of view.
class PlayedGame {
  /// null = a bye (no opponent this round).
  final String? opponent;
  final Outcome outcome;
  final bool asWhite;

  /// When the game ended (milliseconds since 1970), for the last tie-break.
  final int endedAt;
  const PlayedGame(this.opponent, this.outcome,
      {this.asWhite = true, this.endedAt = 0});
}

class Entrant {
  final String id;
  final String name;
  final int rating;

  /// Order of joining (used only when everything else is equal).
  final int joinedAt;
  final List<PlayedGame> games;
  Entrant(this.id, this.name, this.rating,
      {this.joinedAt = 0, List<PlayedGame>? games})
      : games = games ?? [];

  int get points => games.fold(0, (s, g) => s + pointsFor(g.outcome));
  int get wins => games.where((g) => g.outcome == Outcome.win).length;
  int get whites => games.where((g) => g.opponent != null && g.asWhite).length;
  int get blacks => games.where((g) => g.opponent != null && !g.asWhite).length;
  bool get hadBye => games.any((g) => g.opponent == null);
  Set<String> get opponents => {for (final g in games) ?g.opponent};

  /// When this player's score last changed: reaching a score earlier
  /// breaks the final tie.
  int get reachedScoreAt {
    var t = 0;
    for (final g in games) {
      if (g.outcome != Outcome.loss && g.endedAt > t) t = g.endedAt;
    }
    return t;
  }
}

/// A row of the standings table.
class Standing {
  final Entrant entrant;
  final int rank; // 1 = first; never shared
  final int points, buchholz, sonnebornBerger, wins;
  const Standing(this.entrant, this.rank, this.points, this.buchholz,
      this.sonnebornBerger, this.wins);
}

/// The table, best first. Tie-breaks, in order:
///  1. points
///  2. Buchholz: the total points of everyone you played (harder opponents)
///  3. Sonneborn-Berger: points of the players you beat, plus a third of
///     those you drew with
///  4. number of wins
///  5. reached the score earlier
///  6. joined earlier
List<Standing> standings(List<Entrant> entrants) {
  final byId = {for (final e in entrants) e.id: e};
  int pointsOf(String? id) => id == null ? 0 : (byId[id]?.points ?? 0);
  final rows = [
    for (final e in entrants)
      (
        e: e,
        p: e.points,
        bh: e.games.fold(0, (s, g) => s + pointsOf(g.opponent)),
        // Scaled by 3 so a third of a draw stays a whole number.
        sb: e.games.fold(
            0,
            (s, g) =>
                s +
                switch (g.outcome) {
                  Outcome.win => 3 * pointsOf(g.opponent),
                  Outcome.draw => pointsOf(g.opponent),
                  Outcome.loss => 0,
                }),
        w: e.wins,
      )
  ];
  rows.sort((a, b) {
    for (final d in [
      b.p - a.p,
      b.bh - a.bh,
      b.sb - a.sb,
      b.w - a.w,
      a.e.reachedScoreAt - b.e.reachedScoreAt,
      a.e.joinedAt - b.e.joinedAt,
    ]) {
      if (d != 0) return d;
    }
    return a.e.id.compareTo(b.e.id);
  });
  return [
    for (var i = 0; i < rows.length; i++)
      Standing(rows[i].e, i + 1, rows[i].p, rows[i].bh, rows[i].sb, rows[i].w)
  ];
}

/// One board in a round: [white] plays [black]. [black] == null is a bye.
class Pairing {
  final String white;
  final String? black;
  const Pairing(this.white, this.black);
  bool get isBye => black == null;
  @override
  String toString() => isBye ? '$white (bye)' : '$white - $black';
}

/// Swiss pairing for the next round.
///
/// Players with the same points meet each other (top half against bottom
/// half, by rating), nobody meets the same opponent twice, and with an odd
/// number of players the lowest player who has not had a bye gets one
/// (worth a win). Colours alternate so nobody gets too many of one colour.
List<Pairing> swissPairings(List<Entrant> entrants) {
  final order = [...entrants]..sort((a, b) {
      final d = b.points - a.points;
      return d != 0 ? d : b.rating - a.rating;
    });
  String? bye;
  if (order.length.isOdd) {
    final pick = order.lastWhere((e) => !e.hadBye, orElse: () => order.last);
    bye = pick.id;
    order.remove(pick);
  }
  // Search for pairings with no repeat games; with very few players late
  // in an event that can be impossible, then repeats are allowed.
  final pairs = _pair(order, {}, _Budget()) ??
      _pair(order, {}, _Budget(), allowRepeat: true)!;
  return [
    for (final (a, b) in pairs) _colours(a, b),
    if (bye != null) Pairing(bye, null),
  ];
}

/// Backtracking: the best-ranked unpaired player takes the most suitable
/// opponent; if that leads to a dead end, try the next one.
class _Budget {
  int steps = 20000; // keeps big events fast; then repeats are allowed
}

List<(Entrant, Entrant)>? _pair(
    List<Entrant> left, Set<String> used, _Budget budget,
    {bool allowRepeat = false}) {
  if (--budget.steps < 0 && !allowRepeat) return null;
  final free = [for (final e in left) if (!used.contains(e.id)) e];
  if (free.isEmpty) return [];
  final p = free.first;
  final group = [for (final e in free) if (e.points == p.points) e];
  // Dutch-style preference: the player half a score group below first.
  final half = group.length ~/ 2;
  final prefer = <Entrant>[
    if (half < group.length) ...group.skip(half),
    ...group.skip(1).take(half > 0 ? half - 1 : 0),
    ...free.where((e) => e.points != p.points),
  ];
  for (final o in prefer) {
    if (o.id == p.id) continue;
    if (!allowRepeat && p.opponents.contains(o.id)) continue;
    final rest = _pair(left, {...used, p.id, o.id}, budget,
        allowRepeat: allowRepeat);
    if (rest != null) return [(p, o), ...rest];
  }
  return null;
}

Pairing _colours(Entrant a, Entrant b) {
  final aBalance = a.whites - a.blacks, bBalance = b.whites - b.blacks;
  if (aBalance != bBalance) {
    return aBalance < bBalance ? Pairing(a.id, b.id) : Pairing(b.id, a.id);
  }
  // Same balance: whoever had black last time gets white.
  final aLastWhite = a.games.lastOrNull?.asWhite ?? false;
  return aLastWhite ? Pairing(b.id, a.id) : Pairing(a.id, b.id);
}

/// Arena pairing (lichess style): there are no rounds. As soon as players
/// are free they are paired with someone close in the standings, avoiding
/// the opponent they just played when possible. An odd player waits a few
/// seconds for the next free player instead of getting a bye.
List<Pairing> arenaPairings(List<Entrant> waiting) {
  final order = [...waiting]..sort((a, b) {
      final d = b.points - a.points;
      return d != 0 ? d : b.rating - a.rating;
    });
  final out = <Pairing>[];
  while (order.length >= 2) {
    final p = order.removeAt(0);
    final last = p.games.lastOrNull?.opponent;
    var i = order.indexWhere((o) => o.id != last);
    if (i < 0) i = 0;
    out.add(_colours(p, order.removeAt(i)));
  }
  return out;
}
