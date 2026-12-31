import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../i18n.dart';
import '../online/account.dart' show validUsername;
import '../online/client.dart';
import '../online/online_providers.dart';
import '../online/online_screens.dart';
import '../push/push.dart';
import '../settings.dart';
import '../settings_pages/parts.dart';
import 'friends_api.dart';
import 'plan_game_sheet.dart';

/// Friends: find a player, answer requests, and play a friend now or later.
class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  late final Timer _timer;
  final _search = TextEditingController();
  Timer? _typing;
  List<(String, String)>? _found;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => ref.invalidate(socialProvider));
  }

  @override
  void dispose() {
    _timer.cancel();
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  FriendsApi get _api => ref.read(friendsApiProvider);

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  /// Run something that changes the lists, then load them again.
  Future<bool> _do(Future<void> Function() f, [String? done]) async {
    final l = context.l;
    var ok = true;
    try {
      await f();
      if (done != null && mounted) _say(done);
    } catch (e) {
      ok = false;
      if (mounted) _say(socialError(l, e));
    }
    ref.invalidate(socialProvider);
    return ok;
  }

  void _typed(String text) {
    _typing?.cancel();
    final start = text.trim();
    if (!validUsername(start)) {
      setState(() => _found = null);
      return;
    }
    _typing = Timer(const Duration(milliseconds: 400), () async {
      try {
        final found = await _api.find(start);
        if (mounted && _search.text.trim() == start) setState(() => _found = found);
      } catch (_) {
        if (mounted) _say(context.l.errGeneric);
      }
    });
  }

  Future<void> _plan(Friend f, {required bool now}) async {
    final game = await showPlanGame(context, f.name,
        now: now, variant: ref.read(settingsProvider).variant);
    if (game == null || !mounted) return;
    ref.read(settingsProvider.notifier).change((x) => x.copyWith(variant: game.variant));
    final l = context.l;
    await _do(() => _api.askGame(f.id, game.variant, game.pool, game.rated, game.at),
        l.requestSent);
  }

  void _enter(PlannedGame g) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => PlannedGameScreen(game: g)));

  Future<void> _block(Friend f) async {
    final l = context.l;
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('${l.blockPlayer}: ${f.name}'),
        content: Text(l.blockWhy),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.blockPlayer)),
        ],
      ),
    );
    if (yes == true) await _do(() => _api.block(f.id, true));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    ref.listen(socialProvider, (before, now) {
      // My "play now" was accepted while I look at this page: go there.
      final waited = {for (final g in before?.valueOrNull?.games ?? const <PlannedGame>[]) if (!g.accepted) g.id};
      for (final g in now.valueOrNull?.games ?? const <PlannedGame>[]) {
        if (g.mine && g.atOnce && g.accepted && waited.contains(g.id)) return _enter(g);
      }
    });
    final social = ref.watch(socialProvider);
    final s = social.valueOrNull ?? Social.none;
    final known = {for (final p in s.people) p.id};
    final friends = s.of(FriendState.friend).toList();
    final asked = [...s.of(FriendState.askedMe), ...s.of(FriendState.askedThem)];
    final blocked = s.of(FriendState.blocked).toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.friends)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: RefreshIndicator(
            onRefresh: () => ref.refresh(socialProvider.future),
            child: ListView(padding: const EdgeInsets.all(16), children: [
              if (social.isLoading && !social.hasValue) const LinearProgressIndicator(),
              if (social.hasError && !social.hasValue) Text(l.errGeneric),
              const _NotifyRow(),
              if (s.games.isNotEmpty)
                SettingsGroup(title: l.plannedGames, children: [
                  for (final g in s.games)
                    _GameTile(
                      game: g,
                      onAnswer: (yes) async {
                        final ok = await _do(() => _api.answerGame(g.id, yes));
                        if (ok && yes && g.atOnce) _enter(g);
                      },
                      onCancel: () => _do(() => _api.cancelGame(g.id)),
                      onEnter: () => _enter(g),
                    ),
                ]),
              TextField(
                controller: _search,
                onChanged: _typed,
                autocorrect: false,
                decoration: InputDecoration(
                    labelText: l.findPlayer, prefixIcon: const Icon(Icons.search)),
              ),
              const SizedBox(height: 8),
              if (_found case final found?)
                SettingsGroup(children: [
                  if (found.isEmpty) ListTile(title: Text(l.noPlayerFound)),
                  for (final (id, name) in found)
                    ListTile(
                      leading: _Initial(name),
                      title: Text(name),
                      trailing: known.contains(id)
                          ? const Icon(Icons.check)
                          : FilledButton.tonal(
                              onPressed: () => _do(() => _api.ask(id), l.requestSent),
                              child: Text(l.askFriend)),
                    ),
                ]),
              if (asked.isNotEmpty)
                SettingsGroup(children: [
                  for (final f in asked)
                    ListTile(
                      leading: _Initial(f.name),
                      title: Text(f.name),
                      subtitle: Text(
                          f.state == FriendState.askedMe ? l.wantsFriend : l.waitingAnswer),
                      trailing: f.state == FriendState.askedMe
                          ? _YesNo(onAnswer: (yes) => _do(() => _api.answer(f.id, yes)))
                          : IconButton(
                              tooltip: l.cancel,
                              onPressed: () => _do(() => _api.remove(f.id)),
                              icon: const Icon(Icons.close)),
                    ),
                ]),
              if (friends.isEmpty && social.hasValue)
                Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(l.noFriends, textAlign: TextAlign.center))
              else if (friends.isNotEmpty)
                SettingsGroup(title: l.friends, children: [
                  for (final f in friends)
                    ListTile(
                      leading: _Initial(f.name),
                      title: Text(f.name),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton.filledTonal(
                            tooltip: l.playNow,
                            onPressed: () => _plan(f, now: true),
                            icon: const Icon(Icons.sports_esports_outlined)),
                        IconButton(
                            tooltip: l.planGame,
                            onPressed: () => _plan(f, now: false),
                            icon: const Icon(Icons.event_outlined)),
                        PopupMenuButton<void Function()>(
                          onSelected: (f) => f(),
                          itemBuilder: (_) => [
                            PopupMenuItem(
                                value: () => _do(() => _api.remove(f.id)),
                                child: Text(l.unfriend)),
                            PopupMenuItem(value: () => _block(f), child: Text(l.blockPlayer)),
                          ],
                        ),
                      ]),
                    ),
                ]),
              if (blocked.isNotEmpty)
                ExpansionTile(title: Text(l.blockedPlayers), children: [
                  for (final f in blocked)
                    ListTile(
                      title: Text(f.name),
                      trailing: TextButton(
                          onPressed: () => _do(() => _api.block(f.id, false)),
                          child: Text(l.unblock)),
                    ),
                ]),
            ]),
          ),
        ),
      ),
    );
  }
}

/// A refusal of the database in the player's language.
String socialError(L l, Object e) {
  final m = e is PostgrestException ? e.message : '';
  if (m.contains('choose a time')) return l.errTimeWindow;
  if (m.contains('too many')) return l.errTooManyAsks;
  if (m.contains('no such') || m.contains('too late')) return l.errNoChallenge;
  return l.errGeneric;
}

class _Initial extends StatelessWidget {
  final String name;
  const _Initial(this.name);

  @override
  Widget build(BuildContext context) => CircleAvatar(
      child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.w800)));
}

class _YesNo extends StatelessWidget {
  final void Function(bool yes) onAnswer;
  const _YesNo({required this.onAnswer});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(
            tooltip: context.l.decline,
            onPressed: () => onAnswer(false),
            icon: const Icon(Icons.close)),
        IconButton.filled(
            style: IconButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onPrimary),
            tooltip: context.l.accept,
            onPressed: () => onAnswer(true),
            icon: const Icon(Icons.check)),
      ]);
}

/// Day and time in the player's own language and time zone.
String dayAndTime(BuildContext context, DateTime at) {
  final m = MaterialLocalizations.of(context);
  return '${m.formatMediumDate(at)}, ${m.formatTimeOfDay(TimeOfDay.fromDateTime(at), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}';
}

class _GameTile extends StatelessWidget {
  final PlannedGame game;
  final void Function(bool yes) onAnswer;
  final VoidCallback onCancel, onEnter;
  const _GameTile(
      {required this.game, required this.onAnswer, required this.onCancel, required this.onEnter});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final g = game;
    final what = '${variantName(l, g.variant)} · ${g.pool.id}';
    final asksMe = !g.accepted && !g.mine;
    return ListTile(
      isThreeLine: true,
      title: Text(asksMe && g.atOnce ? l.wantsPlayNow(g.name) : l.gameWith(g.name)),
      subtitle: Text([
        what,
        if (!g.atOnce) dayAndTime(context, g.startsAt),
        if (!g.accepted && g.mine) l.waitingAnswer,
      ].join('\n')),
      trailing: asksMe
          ? _YesNo(onAnswer: onAnswer)
          : Row(mainAxisSize: MainAxisSize.min, children: [
              if (g.canStart(DateTime.now()))
                FilledButton(onPressed: onEnter, child: Text(l.goPlay)),
              IconButton(
                  tooltip: l.cancelGame, onPressed: onCancel, icon: const Icon(Icons.close)),
            ]),
    );
  }
}

/// Offers notifications once, says when they are blocked, and stays away
/// where they are not possible.
class _NotifyRow extends ConsumerWidget {
  const _NotifyRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final say = ScaffoldMessenger.of(context);
    return switch (ref.watch(pushProvider).valueOrNull) {
      PushState.off => SettingsGroup(children: [
          SettingsRow(
            icon: Icons.notifications_outlined,
            title: l.notifyOn,
            sub: l.notifySub,
            onTap: () async {
              try {
                await ref.read(pushProvider.notifier).enable();
              } catch (_) {
                say.showSnackBar(SnackBar(content: Text(l.errGeneric)));
              }
            },
          ),
        ]),
      PushState.on => SettingsNote(icon: Icons.notifications_active_outlined, text: l.notifyActive),
      PushState.blocked => SettingsNote(icon: Icons.notifications_off_outlined, text: l.notifyBlocked),
      PushState.needsInstall => SettingsNote(icon: Icons.ios_share, text: l.notifyInstall),
      PushState.unsupported || null => const SizedBox.shrink(),
    };
  }
}

/// The waiting room of a planned game. The game opens by itself as soon as
/// both friends are here (OnlineGameOpener).
class PlannedGameScreen extends ConsumerStatefulWidget {
  final PlannedGame game;
  const PlannedGameScreen({super.key, required this.game});

  @override
  ConsumerState<PlannedGameScreen> createState() => _PlannedGameScreenState();
}

class _PlannedGameScreenState extends ConsumerState<PlannedGameScreen> {
  OnlineClient? _client;

  @override
  void initState() {
    super.initState();
    _client = ref.read(onlineClientProvider);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _client?.readyForMatch(widget.game.id));
  }

  @override
  void dispose() {
    _client?.leaveMatch(widget.game.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    final g = widget.game;
    final error = ref.watch(onlineClientProvider)?.error;
    return Scaffold(
      appBar: AppBar(title: Text(l.gameWith(g.name))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (error == null) ...[
              const SizedBox(width: 56, height: 56, child: CircularProgressIndicator()),
              const SizedBox(height: 24),
              Text(l.waitingFor(g.name),
                  textAlign: TextAlign.center, style: t.textTheme.titleMedium),
            ] else
              Text(onlineError(l, error),
                  textAlign: TextAlign.center,
                  style: t.textTheme.titleMedium?.copyWith(color: t.colorScheme.error)),
            const SizedBox(height: 8),
            Text('${variantName(l, g.variant)} · ${g.pool.id}'),
          ]),
        ),
      ),
    );
  }
}
