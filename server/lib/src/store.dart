import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:licheckers_shared/licheckers_shared.dart';

import 'arena.dart';

/// A finished online game, as saved in the database.
class GameRecord {
  final String id, variant, white, black;
  final String whiteName, blackName;
  final int baseMin, incSec;
  final bool rated;
  final String result, reason;
  final String pdn;
  final String? tournament;
  final int? whiteRatingBefore, blackRatingBefore;
  final int? whiteRatingAfter, blackRatingAfter;
  final List<int> whiteTimes, blackTimes;
  final DateTime endedAt;
  const GameRecord({
    required this.id,
    required this.variant,
    required this.white,
    required this.black,
    required this.whiteName,
    required this.blackName,
    required this.baseMin,
    required this.incSec,
    required this.rated,
    required this.result,
    required this.reason,
    required this.pdn,
    required this.endedAt,
    this.tournament,
    this.whiteRatingBefore,
    this.blackRatingBefore,
    this.whiteRatingAfter,
    this.blackRatingAfter,
    this.whiteTimes = const [],
    this.blackTimes = const [],
  });

  Map<String, Object?> toRow() => {
        'id': id,
        'variant': variant,
        'white_id': white,
        'black_id': black,
        'white_name': whiteName,
        'black_name': blackName,
        'base_min': baseMin,
        'inc_sec': incSec,
        'rated': rated,
        'result': result,
        'reason': reason,
        'pdn': pdn,
        'tournament_id': tournament,
        'white_rating_before': whiteRatingBefore,
        'black_rating_before': blackRatingBefore,
        'white_rating_after': whiteRatingAfter,
        'black_rating_after': blackRatingAfter,
        'white_times': whiteTimes,
        'black_times': blackTimes,
        'ended_at': endedAt.toUtc().toIso8601String(),
      };

  factory GameRecord.fromRow(Map<String, dynamic> r) => GameRecord(
        id: r['id'] as String,
        variant: r['variant'] as String,
        white: r['white_id'] as String,
        black: r['black_id'] as String,
        whiteName: r['white_name'] as String,
        blackName: r['black_name'] as String,
        baseMin: r['base_min'] as int,
        incSec: r['inc_sec'] as int,
        rated: r['rated'] as bool,
        result: r['result'] as String,
        reason: r['reason'] as String,
        pdn: r['pdn'] as String,
        tournament: r['tournament_id'] as String?,
        whiteRatingBefore: r['white_rating_before'] as int?,
        blackRatingBefore: r['black_rating_before'] as int?,
        whiteRatingAfter: r['white_rating_after'] as int?,
        blackRatingAfter: r['black_rating_after'] as int?,
        whiteTimes: (r['white_times'] as List).cast<int>(),
        blackTimes: (r['black_times'] as List).cast<int>(),
        endedAt: DateTime.parse(r['ended_at'] as String),
      );
}

/// One player's final place in a tournament.
class TournamentPlace {
  final String userId;
  final int rank, points;
  const TournamentPlace(this.userId, this.rank, this.points);
}

/// A game two friends agreed to play (table matches).
class PlannedMatch {
  final String id, from, to, variant;
  final int baseMin, incSec;
  final bool rated;
  final DateTime startsAt;
  const PlannedMatch(this.id, this.from, this.to, this.variant, this.baseMin,
      this.incSec, this.rated, this.startsAt);

  factory PlannedMatch.fromRow(Map<String, dynamic> r) => PlannedMatch(
      r['id'] as String, r['from_user'] as String, r['to_user'] as String,
      r['variant'] as String, (r['base_min'] as num).toInt(), (r['inc_sec'] as num).toInt(),
      r['rated'] == true, DateTime.parse(r['starts_at'] as String));
}

/// Where the server keeps ratings and finished games.
abstract interface class Store {
  Future<Rating> rating(String userId, String key);
  Future<void> saveRating(String userId, String key, Rating r);
  Future<void> saveGame(GameRecord g);

  /// Is [userId] entered (and, for paid events, has paid)?
  Future<bool> isEntered(String tournamentId, String userId);

  /// Its start time has come. false = called off: the host cancelled it, or
  /// too few players entered (the database gives everything back then).
  Future<bool> startTournament(String tournamentId);

  /// Everybody who has a place in it (null: no list is kept).
  Future<Set<String>?> entered(String tournamentId);

  /// Final standings: the database pays prizes from these places.
  Future<void> finishTournament(String tournamentId, List<TournamentPlace> places);

  /// A planned game both friends said yes to, not played yet.
  Future<PlannedMatch?> match(String id);
  Future<void> matchPlayed(String id, String gameId);

  /// A notification: [name] waits in the room of the link [code].
  Future<void> tellInvite(String userId, String name, String code);

  /// Tournaments starting within a day, or running now.
  Future<List<TournamentSpec>> upcomingTournaments();
}

/// Everything in memory: for tests and local development.
class MemoryStore implements Store {
  final ratings = <String, Rating>{};
  final games = <GameRecord>[];
  final entries = <String, Set<String>>{};
  final finished = <String, List<TournamentPlace>>{};
  final calledOff = <String>{};
  final tournaments = <TournamentSpec>[];
  final matches = <String, PlannedMatch>{};
  final played = <String, String>{};
  final told = <(String user, String name, String code)>[];

  @override
  Future<void> tellInvite(String userId, String name, String code) async =>
      told.add((userId, name, code));

  @override
  Future<PlannedMatch?> match(String id) async => played.containsKey(id) ? null : matches[id];

  @override
  Future<void> matchPlayed(String id, String gameId) async => played[id] = gameId;

  @override
  Future<List<TournamentSpec>> upcomingTournaments() async => tournaments;

  @override
  Future<Rating> rating(String userId, String key) async =>
      ratings['$userId|$key'] ?? const Rating();

  @override
  Future<void> saveRating(String userId, String key, Rating r) async =>
      ratings['$userId|$key'] = r;

  @override
  Future<void> saveGame(GameRecord g) async => games.add(g);

  @override
  Future<bool> isEntered(String tournamentId, String userId) async =>
      entries[tournamentId]?.contains(userId) ?? true;

  @override
  Future<bool> startTournament(String tournamentId) async => !calledOff.contains(tournamentId);

  @override
  Future<Set<String>?> entered(String tournamentId) async => entries[tournamentId];

  @override
  Future<void> finishTournament(
          String tournamentId, List<TournamentPlace> places) async =>
      finished[tournamentId] = places;
}

/// Gives up on a question without an answer, so the one who asked can try
/// again and never waits for ever.
class PatientClient extends http.BaseClient {
  final http.Client _inner;
  final Duration limit;
  PatientClient(this._inner, [this.limit = const Duration(seconds: 10)]);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      _inner.send(request).timeout(limit);
}

/// Supabase (Postgres) through its REST API, with the service key. The
/// tables and the prize function are in supabase/migrations.
class SupabaseStore implements Store {
  final Uri base;
  final String serviceKey;
  final http.Client _http;
  SupabaseStore(String url, this.serviceKey, {http.Client? client})
      : base = Uri.parse(url),
        _http = PatientClient(client ?? http.Client());

  Map<String, String> get _h => {
        'apikey': serviceKey,
        'Authorization': 'Bearer $serviceKey',
        'Content-Type': 'application/json',
      };

  Uri _rest(String path, [Map<String, String>? q]) =>
      base.resolve('/rest/v1/$path').replace(queryParameters: q);

  void _check(http.Response r, String what) {
    if (r.statusCode >= 300) {
      throw StateError('$what failed: ${r.statusCode} ${r.body}');
    }
  }

  @override
  Future<Rating> rating(String userId, String key) async {
    final r = await _http.get(
        _rest('ratings', {
          'user_id': 'eq.$userId',
          'perf': 'eq.$key',
          'select': 'rating,deviation,volatility,games',
        }),
        headers: _h);
    _check(r, 'read rating');
    final rows = jsonDecode(r.body) as List;
    if (rows.isEmpty) return const Rating();
    final j = rows.first as Map<String, dynamic>;
    return Rating(
      rating: (j['rating'] as num).toDouble(),
      deviation: (j['deviation'] as num).toDouble(),
      volatility: (j['volatility'] as num).toDouble(),
      games: (j['games'] as num).toInt(),
    );
  }

  @override
  Future<void> saveRating(String userId, String key, Rating r) async {
    final res = await _http.post(_rest('ratings', {'on_conflict': 'user_id,perf'}),
        headers: {..._h, 'Prefer': 'resolution=merge-duplicates'},
        body: jsonEncode({
          'user_id': userId,
          'perf': key,
          'rating': r.rating,
          'deviation': r.deviation,
          'volatility': r.volatility,
          'games': r.games,
        }));
    _check(res, 'save rating');
  }

  @override
  Future<void> saveGame(GameRecord g) async {
    // Asked twice (the first answer was lost): one game.
    final res = await _http.post(_rest('games', {'on_conflict': 'id'}),
        headers: {..._h, 'Prefer': 'resolution=ignore-duplicates,return=minimal'},
        body: jsonEncode(g.toRow()));
    _check(res, 'save game');
  }

  @override
  Future<PlannedMatch?> match(String id) async {
    if (!RegExp(r'^[0-9a-f-]{36}$').hasMatch(id)) return null;
    final r = await _http.get(
        _rest('matches', {'id': 'eq.$id', 'status': 'eq.accepted', 'select': '*'}),
        headers: _h);
    _check(r, 'read match');
    final rows = jsonDecode(r.body) as List;
    return rows.isEmpty ? null : PlannedMatch.fromRow(rows.first as Map<String, dynamic>);
  }

  @override
  Future<void> matchPlayed(String id, String gameId) async {
    final r = await _http.patch(_rest('matches', {'id': 'eq.$id'}),
        headers: _h, body: jsonEncode({'status': 'played', 'game_id': gameId}));
    _check(r, 'close match');
  }

  @override
  Future<void> tellInvite(String userId, String name, String code) async {
    final r = await _http.post(_rest('notices'),
        headers: _h,
        body: jsonEncode({
          'user_id': userId,
          'kind': 'invite_here',
          'data': {'name': name, 'code': code},
        }));
    _check(r, 'tell invite');
  }

  @override
  Future<List<TournamentSpec>> upcomingTournaments() async {
    final until = DateTime.now().toUtc().add(const Duration(days: 1));
    final r = await _http.get(
        _rest('tournaments', {
          'status': 'in.(scheduled,running)',
          'starts_at': 'lt.${until.toIso8601String()}',
          'select': '*',
        }),
        headers: _h);
    _check(r, 'list tournaments');
    return [
      for (final row in jsonDecode(r.body) as List)
        TournamentSpec.fromRow(row as Map<String, dynamic>)
    ];
  }

  @override
  Future<bool> isEntered(String tournamentId, String userId) async {
    final r = await _http.get(
        _rest('tournament_entries', {
          'tournament_id': 'eq.$tournamentId',
          'user_id': 'eq.$userId',
          'status': 'eq.paid',
          'select': 'user_id',
        }),
        headers: _h);
    _check(r, 'check entry');
    return (jsonDecode(r.body) as List).isNotEmpty;
  }

  @override
  Future<bool> startTournament(String tournamentId) async {
    final r = await _http.post(_rest('rpc/start_tournament'),
        headers: _h, body: jsonEncode({'p_tournament': tournamentId}));
    _check(r, 'start tournament');
    return switch (jsonDecode(r.body)) {
      'running' => true,
      'scheduled' => throw StateError('the clock of the database is a little behind'),
      _ => false,
    };
  }

  @override
  Future<Set<String>?> entered(String tournamentId) async {
    final r = await _http.get(
        _rest('tournament_entries', {
          'tournament_id': 'eq.$tournamentId',
          'status': 'eq.paid',
          'select': 'user_id',
        }),
        headers: _h);
    _check(r, 'read entries');
    return {for (final row in jsonDecode(r.body) as List) (row as Map)['user_id'] as String};
  }

  @override
  Future<void> finishTournament(
      String tournamentId, List<TournamentPlace> places) async {
    final res = await _http.post(_rest('rpc/finish_tournament'),
        headers: _h,
        body: jsonEncode({
          'p_tournament': tournamentId,
          'p_places': [
            for (final p in places)
              {'user_id': p.userId, 'rank': p.rank, 'points': p.points}
          ],
        }));
    _check(res, 'finish tournament');
  }
}
