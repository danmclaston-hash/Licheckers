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
}

enum TourStatus { waiting, running, finished }

/// A tournament being played right now. The hub calls [due] every second
/// and starts the games it returns.
class LiveTournament {
  final TournamentSpec spec;
  TourStatus status = TourStatus.waiting;
  final entrants = <String, Entrant>{};

  /// Players who are here and ready to be paired (they may step away).
  final present = <String>{};

  /// Player id -> the game they are in.
  final playing = <String, String>{};
  int round = 0;
  DateTime _lastPairing = DateTime.fromMillisecondsSinceEpoch(0);

  /// The final table is safely in the database.
  bool recorded = false;

  LiveTournament(this.spec);

  /// Everything needed to go on after the server restarts (every new
  /// release restarts it). The games being played are saved by themselves
  /// (Room.save).
  Map<String, Object?> save() => {
        'status': status.name,
        'round': round,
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
  }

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
    return true;
  }

  void leave(String id) => present.remove(id);

  /// Pairings to start now (empty most of the time).
  List<Pairing> due(DateTime now) {
    if (status == TourStatus.finished) return const [];
    if (status == TourStatus.waiting) {
      if (now.isBefore(spec.startsAt)) return const [];
      status = TourStatus.running;
    }
    if (spec.isSwiss) {
      if (playing.isNotEmpty || round >= spec.rounds) return const [];
      final list = [
        for (final e in entrants.values)
          if (present.contains(e.id)) e
      ];
      if (list.length < 2) return const [];
      round++;
      return swissPairings(list);
    }
    // Arena: keep pairing free players until the end time.
    if (!now.isBefore(spec.endsAt)) return const [];
    if (now.difference(_lastPairing) < const Duration(seconds: 3)) return const [];
    final free = [
      for (final id in present)
        if (!playing.containsKey(id)) entrants[id]!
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
    if (status != TourStatus.running || playing.isNotEmpty) return false;
    if (spec.isSwiss) {
      return round >= spec.rounds ||
          (now.isAfter(spec.endsAt.add(const Duration(minutes: 30))));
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
