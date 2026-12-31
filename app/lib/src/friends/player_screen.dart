import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../avatar.dart';
import '../i18n.dart';
import '../online/account.dart';
import '../settings_pages/parts.dart';
import 'friends_api.dart';
import 'friends_screen.dart' show socialError;

/// What everybody may know about a player.
class PlayerCard {
  final String id, name;
  final String? avatar;
  final DateTime since;
  final int won, drawn, lost;

  /// "russian/blitz" -> the rating, is it still uncertain, games.
  final Map<String, (int, bool, int)> ratings;
  PlayerCard.fromJson(Map<String, dynamic> j)
      : id = j['id'] as String,
        name = j['name'] as String,
        avatar = j['avatar'] as String?,
        since = DateTime.parse(j['since'] as String).toLocal(),
        won = (j['won'] as num).toInt(),
        drawn = (j['drawn'] as num).toInt(),
        lost = (j['lost'] as num).toInt(),
        ratings = {
          for (final MapEntry(:key, :value) in (j['ratings'] as Map<String, dynamic>).entries)
            key: ((value as List)[0].round() as int, value[1] as bool, (value[2] as num).toInt())
        };
}

/// Null: this player is not here (any more).
final playerCardProvider =
    FutureProvider.autoDispose.family<PlayerCard?, String>((ref, id) async {
  final j = await Supabase.instance.client.rpc('player_card', params: {'p_user': id});
  return j == null ? null : PlayerCard.fromJson(j as Map<String, dynamic>);
});

/// The public page of a player: picture, results, ratings, and what I can do.
class PlayerScreen extends ConsumerWidget {
  final String id;
  const PlayerScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.player)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ref.watch(playerCardProvider(id)).when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(child: Text(l.errGeneric)),
                data: (p) => p == null
                    ? Center(child: Text(l.playerGone))
                    : _Page(player: p),
              ),
        ),
      ),
    );
  }
}

class _Page extends ConsumerWidget {
  final PlayerCard player;
  const _Page({required this.player});

  Future<void> _do(BuildContext context, WidgetRef ref, Future<void> Function() call,
      String done) async {
    final l = context.l;
    final say = ScaffoldMessenger.of(context);
    try {
      await call();
      ref.invalidate(socialProvider);
      say.showSnackBar(SnackBar(content: Text(done)));
    } catch (e) {
      say.showSnackBar(SnackBar(content: Text(socialError(l, e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final t = Theme.of(context);
    final p = player;
    final me = ref.watch(accountProvider)?.id;
    final state = (ref.watch(socialProvider).valueOrNull ?? Social.none)
        .people
        .where((x) => x.id == p.id)
        .map((x) => x.state)
        .firstOrNull;
    final api = ref.read(friendsApiProvider);
    Widget number(int n, String what) => Expanded(
          child: Column(children: [
            Text('$n', style: t.textTheme.headlineSmall),
            Text(what, style: t.textTheme.bodySmall),
          ]),
        );
    return ListView(padding: const EdgeInsets.all(16), children: [
      Center(child: Avatar(p.name, path: p.avatar, radius: 56)),
      const SizedBox(height: 12),
      Text(p.name, textAlign: TextAlign.center, style: t.textTheme.headlineSmall),
      Text(l.memberSince(MaterialLocalizations.of(context).formatMonthYear(p.since)),
          textAlign: TextAlign.center, style: t.textTheme.bodySmall),
      const SizedBox(height: 20),
      Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(children: [
            number(p.won, l.gamesWon),
            number(p.drawn, l.gamesDrawn),
            number(p.lost, l.gamesLost),
          ]),
        ),
      ),
      const SizedBox(height: 20),
      SettingsGroup(title: l.ratings, children: [
        if (p.ratings.isEmpty) ListTile(title: Text(l.noRatingsYet)),
        for (final MapEntry(:key, value: (rating, unsure, games)) in p.ratings.entries)
          ListTile(
            title: Text(perfName(l, key)),
            subtitle: Text(l.gamesPlayed(games)),
            trailing: Text(unsure ? '$rating?' : '$rating', style: t.textTheme.titleMedium),
          ),
      ]),
      if (me != null && me != p.id) ...[
        SettingsGroup(children: [
          if (state == null)
            SettingsRow(
              icon: Icons.person_add_alt_outlined,
              title: l.askFriend,
              onTap: () => _do(context, ref, () => api.ask(p.id), l.requestSent),
            )
          else if (state == FriendState.friend)
            SettingsRow(icon: Icons.how_to_reg_outlined, title: l.isFriend)
          else if (state != FriendState.blocked)
            SettingsRow(icon: Icons.hourglass_empty, title: l.waitingAnswer),
          if (state == FriendState.blocked)
            SettingsRow(
              icon: Icons.lock_open_outlined,
              title: l.unblock,
              onTap: () => _do(context, ref, () => api.block(p.id, false), l.done),
            )
          else
            SettingsRow(
              icon: Icons.block,
              title: l.blockPlayer,
              sub: l.blockWhy,
              onTap: () => _do(context, ref, () => api.block(p.id, true), l.done),
            ),
        ]),
        SettingsGroup(children: [
          if (p.avatar != null)
            SettingsRow(
              icon: Icons.outlined_flag,
              title: l.reportPicture,
              onTap: () => _report(context, ref, 'picture'),
            ),
          SettingsRow(
            icon: Icons.outlined_flag,
            title: l.reportName,
            onTap: () => _report(context, ref, 'name'),
          ),
        ]),
      ],
    ]);
  }

  Future<void> _report(BuildContext context, WidgetRef ref, String what) => _do(context, ref,
      () => ref.read(accountProvider.notifier).reportProfile(player.id, what), context.l.reportSent);
}

/// "russian/blitz" -> "Russian · Blitz".
String perfName(L l, String perf) {
  final p = perf.split('/');
  if (p.length != 2) return perf;
  final speed = switch (p[1]) {
    'bullet' => l.clock_bullet,
    'blitz' => l.clock_blitz,
    'rapid' => l.clock_rapid,
    _ => l.clock_classic,
  };
  return '${variantName(l, p[0])} · $speed';
}
