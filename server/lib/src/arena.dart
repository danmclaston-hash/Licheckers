import 'package:licheckers_shared/licheckers_shared.dart';

/// A tournament as created in the app (stored in the database).
class TournamentSpec {
  final String id, name, variant;

  /// 'arena' or 'swiss'.
  final String format;
  final int baseMin, incSec;
  final bool rated;
  final DateTime startsAt;
  final int durationMin;

  /// Swiss only: how many rounds.
  final int rounds;
  final int maxPlayers;

  /// May the players use voice (after both allow it)?
  final bool voice;

  /// Entry fee in UGX (0 = free). Paid events need a paid entry row.
  final int feeUgx;
  const TournamentSpec({
    required this.id,
    required this.name,
    required this.variant,
    required this.format,
    required this.baseMin,
    required this.incSec,
    required this.startsAt,
    required this.durationMin,
    this.rated = true,
    this.rounds = 5,
    this.maxPlayers = 500,
    this.feeUgx = 0,
    this.voice = true,
  });

  DateTime get endsAt => startsAt.add(Duration(minutes: durationMin));
  bool get isSwiss => format == 'swiss';

  factory TournamentSpec.fromRow(Map<String, dynamic> r) => TournamentSpec(
        id: r['id'] as String,
        name: r['name'] as String,
        variant: r['variant'] as String,
        format: r['format'] as String,
        baseMin: (r['base_min'] as num).toInt(),
        incSec: (r['inc_sec'] as num).toInt(),
        rated: r['rated'] as bool? ?? true,
        startsAt: DateTime.parse(r['starts_at'] as String),
        durationMin: (r['duration_min'] as num).toInt(),
        rounds: (r['rounds'] as num?)?.toInt() ?? 5,
        maxPlayers: (r['max_players'] as num?)?.toInt() ?? 500,
        feeUgx: (r['fee_ugx'] as num?)?.toInt() ?? 0,
        voice: r['voice'] != false,
      );

  /// The same shape as the database row.
  Map<String, Object?> toRow() => {
        'id': id,
        'name': name,
        'variant': variant,
        'format': format,
        'base_min': baseMin,
        'inc_sec': incSec,
        'rated': rated,
        'starts_at': startsAt.toUtc().toIso8601String(),
        'duration_min': durationMin,
        'rounds': rounds,
        'max_players': maxPlayers,
        'fee_ugx': feeUgx,
        'voice': voice,
      };
}

enum TourStatus { waiting, running, finished }

/// A tournament being played right now. The hub calls [due] every second
/// and starts the games it returns.
class LiveTournament {
  /// May still change before the start.
  TournamentSpec spec;

  /// Time for the players to see their result before the next game.
  final Duration pause;
  TourStatus status = TourStatus.waiting;
  final entrants = <String, Entrant>{};

  /// Players who are here and ready to be paired (they may step away).
  final present = <String>{};

  /// Player id -> the game they are in.
  final playing = <String, String>{};

  /// Drawn, but the game is not open yet.
  final drawn = <Pairing>[];
  int round = 0;
  DateTime _lastPairing = DateTime.fromMillisecondsSinceEpoch(0);

  /// The final table is safely in the database.
  bool recorded = false;

  /// It did not take place (too few players, or the host cancelled it).
  bool cancelled = false;

  /// The hub is waiting for the database about this tournament. Nothing new
  /// starts in that time, or a slow answer would make two rounds at once.
  bool busy = false;

  /// Failed questions in a row: the next try waits longer.
  int failures = 0;

  /// Swiss: how long a round waits for somebody who should be here (a phone
  /// that lost the network for a moment must not cost a round).
  final Duration patience;
  final expected = <String>{};
  DateTime? _waitingSince;

  LiveTournament(this.spec, {this.pause = Duration.zero, this.patience = Duration.zero});

  /// [entered]: who the database has on the list (null: not checked). People
  /// who took their place back do not play.
  void begin(Set<String>? entered) {
    if (entered != null) {
      entrants.removeWhere((id, _) => !entered.contains(id));
      present.retainAll(entered);
    }
    expected
      ..clear()
      ..addAll(entered ?? entrants.keys);
    status = TourStatus.running;
  }

  void callOff() {
    status = TourStatus.finished;
    cancelled = recorded = true;
  }

  /// Everything needed to go on after the server restarts (every new
  /// release restarts it). The games being played are saved by themselves
  /// (Room.save).
  Map<String, Object?> save() => {
        'spec': spec.toRow(),
        'status': status.name,
        'round': round,
        'drawn': [for (final p in drawn) [p.white, p.black]],
        'entrants': [
          for (final e in entrants.values)
            [e.id, e.name, e.rating, e.joinedAt,
              [for (final g in e.games) [g.opponent, g.outcome.index, g.asWhite, g.endedAt]]]
        ],
      };

  void restore(Map<String, dynamic> m) {
    status = TourStatus.values.byName(m['status'] as String);
    round = m['round'] as int;
    for (final e in (m['entrants'] as List).cast<List<dynamic>>()) {
      entrants[e[0] as String] = Entrant(e[0] as String, e[1] as String, e[2] as int,
          joinedAt: e[3] as int,
          games: [
            for (final g in (e[4] as List).cast<List<dynamic>>())
              PlayedGame(g[0] as String?, Outcome.values[g[1] as int],
                  asWhite: g[2] as bool, endedAt: g[3] as int)
          ]);
    }
    for (final p in ((m['drawn'] as List?) ?? const []).cast<List<dynamic>>()) {
      drawn.add(Pairing(p[0] as String, p[1] as String));
    }
    expected.addAll(entrants.keys);
  }

  /// A game of this tournament that goes on after a restart.
  void resume(String white, String black, String game) {
    playing[white] = playing[black] = game;
    drawn.removeWhere((p) => p.white == white || p.black == white);
  }

  /// The drawn games to open now. After a restart they wait a moment for the
  /// two players to come back.
  List<Pairing> toOpen(DateTime now) => [
        for (final p in drawn)
          if ((present.contains(p.white) && present.contains(p.black)) ||
              now.difference(_since) >= patience)
            p
      ];
  final _since = DateTime.now();

  /// The final places: only players who really played (or had a bye).
  List<Standing> finalPlaces() =>
      standings([for (final e in entrants.values) if (e.games.isNotEmpty) e]);

  bool join(String id, String name, int rating, DateTime now) {
    if (status == TourStatus.finished) return false;
    if (!entrants.containsKey(id) && entrants.length >= spec.maxPlayers) {
      return false;
    }
    entrants.putIfAbsent(
        id, () => Entrant(id, name, rating, joinedAt: now.millisecondsSinceEpoch));
    present.add(id);
    expected.add(id);
    return true;
  }

  /// Takes a break, or did not show up.
  void leave(String id) {
    present.remove(id);
    expected.remove(id);
  }

  /// Saw the result of the last game long enough?
  bool _rested(Entrant e, DateTime now) =>
      e.games.isEmpty ||
      now.millisecondsSinceEpoch - e.games.last.endedAt >= pause.inMilliseconds;

  /// Pairings to start now (empty most of the time).
  List<Pairing> due(DateTime now) {
    if (status != TourStatus.running || drawn.isNotEmpty) return const [];
    if (spec.isSwiss) {
      if (playing.isNotEmpty || round >= spec.rounds) return const [];
      final list = [
        for (final e in entrants.values)
          if (present.contains(e.id)) e
      ];
      if (list.length < 2 || expected.any((id) => !present.contains(id))) {
        final since = _waitingSince ??= now;
        // The first round waits longer: people are still opening the app.
        final limit = round == 0 ? patience * 3 : patience;
        if (list.length < 2 || now.difference(since) < limit) return const [];
      }
      if (!list.every((e) => _rested(e, now))) return const [];
      _waitingSince = null;
      expected
        ..clear()
        ..addAll(present);
      round++;
      return swissPairings(list);
    }
    // Arena: keep pairing free players until the end time.
    if (!now.isBefore(spec.endsAt)) return const [];
    if (now.difference(_lastPairing) < const Duration(seconds: 3)) return const [];
    final free = [
      for (final id in present)
        if (!playing.containsKey(id) && _rested(entrants[id]!, now)) entrants[id]!
    ];
    if (free.length < 2) return const [];
    _lastPairing = now;
    return arenaPairings(free);
  }

  /// A bye counts as a win (Swiss with an odd number of players).
  void bye(String id, DateTime now) => entrants[id]?.games.add(
      PlayedGame(null, Outcome.win, endedAt: now.millisecondsSinceEpoch));

  void gameEnded(String whiteId, String blackId, double whiteScore, DateTime at) {
    playing.remove(whiteId);
    playing.remove(blackId);
    Outcome o(double s) => s == 1
        ? Outcome.win
        : s == 0
            ? Outcome.loss
            : Outcome.draw;
    final t = at.millisecondsSinceEpoch;
    entrants[whiteId]?.games
        .add(PlayedGame(blackId, o(whiteScore), asWhite: true, endedAt: t));
    entrants[blackId]?.games
        .add(PlayedGame(whiteId, o(1 - whiteScore), asWhite: false, endedAt: t));
  }

  /// Finished when time is up (arena) or all rounds are played (Swiss),
  /// and no game is still running.
  bool shouldFinish(DateTime now) {
    if (status != TourStatus.running || playing.isNotEmpty || drawn.isNotEmpty) return false;
    if (spec.isSwiss) {
      final since = _waitingSince;
      return round >= spec.rounds ||
          // Nobody left to play against.
          (since != null && now.difference(since) > const Duration(minutes: 10));
    }
    return !now.isBefore(spec.endsAt);
  }

  Map<String, Object?> toJson() => {
        'id': spec.id,
        'name': spec.name,
        'variant': spec.variant,
        'format': spec.format,
        'base': spec.baseMin,
        'inc': spec.incSec,
        'startsAt': spec.startsAt.millisecondsSinceEpoch,
        'endsAt': spec.endsAt.millisecondsSinceEpoch,
        'status': status.name,
        'cancelled': cancelled,
        // The final table can be read from the database now.
        'recorded': recorded,
        'round': round,
        'rounds': spec.rounds,
        'standings': [
          for (final s in standings(entrants.values.toList()))
            {
              'id': s.entrant.id,
              'name': s.entrant.name,
              'rating': s.entrant.rating,
              'rank': s.rank,
              'points': s.points,
              'games': s.entrant.games.length,
              'playing': playing[s.entrant.id],
              'here': present.contains(s.entrant.id),
            }
        ],
      };
}
