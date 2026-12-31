import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../online/account.dart';
import '../online/config.dart';

/// friend; askedMe / askedThem: a request waiting for an answer.
enum FriendState { friend, askedMe, askedThem, blocked }

class Friend {
  final String id, name;
  final String? avatar;
  final FriendState state;
  const Friend(this.id, this.name, this.state, {this.avatar});
}

/// A game planned with a friend, or a request for one.
class PlannedGame {
  final String id, otherId, name, variant;

  /// I asked for it (and wait for the answer).
  final bool mine;
  final Pool pool;
  final bool rated, atOnce, accepted;
  final DateTime startsAt;
  const PlannedGame({
    required this.id,
    required this.otherId,
    required this.name,
    required this.variant,
    required this.mine,
    required this.pool,
    required this.rated,
    required this.atOnce,
    required this.accepted,
    required this.startsAt,
  });

  factory PlannedGame.fromRow(Map<String, dynamic> r) => PlannedGame(
        id: r['id'] as String,
        otherId: r['other'] as String,
        name: r['username'] as String,
        variant: r['variant'] as String,
        mine: r['mine'] == true,
        pool: Pool((r['base_min'] as num).toInt(), (r['inc_sec'] as num).toInt()),
        rated: r['rated'] == true,
        atOnce: r['at_once'] == true,
        accepted: r['status'] == 'accepted',
        startsAt: DateTime.parse(r['starts_at'] as String).toLocal(),
      );

  /// The game server opens a planned game 10 minutes before its time.
  bool canStart(DateTime now) =>
      accepted && !now.isBefore(startsAt.subtract(const Duration(minutes: 10)));
}

/// Friends and planned games together: they are always shown together.
class Social {
  final List<Friend> people;
  final List<PlannedGame> games;
  const Social(this.people, this.games);
  static const none = Social([], []);

  Iterable<Friend> of(FriendState s) => people.where((p) => p.state == s);

  /// How many things wait for me: the number on the Friends button.
  int waiting(DateTime now) =>
      of(FriendState.askedMe).length +
      games.where((g) => (!g.mine && !g.accepted) || g.canStart(now)).length;
}

class Leader {
  final int place, rating, games;
  final String id, name;
  final String? avatar;
  const Leader(this.place, this.id, this.name, this.rating, this.games, {this.avatar});
}

/// Every call is checked by the database (friends_matches_notices.sql).
class FriendsApi {
  SupabaseClient get _sb => Supabase.instance.client;

  Future<Social> load() async {
    final [people, games] = await Future.wait([_sb.rpc('my_friends'), _sb.rpc('my_matches')]);
    return Social([
      for (final r in (people as List).cast<Map<String, dynamic>>())
        Friend(
            r['id'] as String,
            r['username'] as String,
            switch (r['state']) {
              'friend' => FriendState.friend,
              'asked_me' => FriendState.askedMe,
              'asked_them' => FriendState.askedThem,
              _ => FriendState.blocked,
            },
            avatar: r['avatar'] as String?),
    ], [
      for (final r in (games as List).cast<Map<String, dynamic>>()) PlannedGame.fromRow(r),
    ]);
  }

  Future<List<(String id, String name, String? avatar)>> find(String start) async => [
        for (final r in (await _sb.rpc('find_players', params: {'p_start': start}) as List)
            .cast<Map<String, dynamic>>())
          (r['id'] as String, r['username'] as String, r['avatar'] as String?)
      ];

  Future<void> ask(String user) => _sb.rpc('friend_ask', params: {'p_user': user});
  Future<void> answer(String user, bool yes) =>
      _sb.rpc('friend_answer', params: {'p_user': user, 'p_yes': yes});
  Future<void> remove(String user) => _sb.rpc('friend_remove', params: {'p_user': user});
  Future<void> block(String user, bool on) =>
      _sb.rpc('player_block', params: {'p_user': user, 'p_on': on});

  /// [at] null: now.
  Future<void> askGame(String user, String variant, Pool pool, bool rated, DateTime? at) =>
      _sb.rpc('ask_match', params: {
        'p_user': user,
        'p_variant': variant,
        'p_base': pool.base,
        'p_inc': pool.inc,
        'p_rated': rated,
        'p_starts': at?.toUtc().toIso8601String(),
      });
  Future<void> answerGame(String id, bool yes) =>
      _sb.rpc('answer_match', params: {'p_match': id, 'p_yes': yes});
  Future<void> cancelGame(String id) => _sb.rpc('cancel_match', params: {'p_match': id});

  Future<List<Leader>> leaders(String perf) async => [
        for (final r in (await _sb.rpc('leaderboard', params: {'p_perf': perf}) as List)
            .cast<Map<String, dynamic>>())
          Leader((r['place'] as num).toInt(), r['id'] as String, r['username'] as String,
              (r['rating'] as num).toInt(), (r['games'] as num).toInt(),
              avatar: r['avatar'] as String?)
      ];
}

final friendsApiProvider = Provider<FriendsApi>((_) => FriendsApi());

final socialProvider = FutureProvider<Social>((ref) async {
  final me = ref.watch(accountProvider.select((a) => a?.id));
  if (!OnlineConfig.accounts || me == null) return Social.none;
  return ref.read(friendsApiProvider).load();
});

/// "english/blitz" -> the best players. Kept for five minutes: a place does
/// not change every second, and many people look at it.
final leadersProvider = FutureProvider.autoDispose.family<List<Leader>, String>((ref, perf) async {
  final list = await ref.read(friendsApiProvider).leaders(perf);
  final keep = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 5), keep.close);
  ref.onDispose(timer.cancel);
  return list;
});
