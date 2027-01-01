import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart';

import '../i18n.dart';
import '../info_tip.dart';
import '../screens/home.dart' show SectionCard;
import '../settings.dart' show prefsProvider;
import '../settings_pages/parts.dart' show SettingsNote;
import '../tournament/tournament_rules.dart';
import '../tournament/widgets.dart';
import 'account.dart';
import 'account_screen.dart';
import 'client.dart';
import 'config.dart';
import 'live_screen.dart';
import 'online_providers.dart';
import 'online_screens.dart';
import 'online_tournaments.dart';
import 'sponsor.dart';
import 'wallet.dart';

/// The tournament somebody wanted to enter when we asked them to sign in.
/// Signing in with Google leaves the page; afterwards the app opens it again.
const pendingTournamentKey = 'online.tour';

/// The state of one tournament as its page shows it.
enum TourPhase { before, starting, running, finished, cancelled }

/// One tournament, from the first entry to the final table. The database
/// knows who entered and the results; the game server tells what happens now.
///
/// Whoever entered is ready as soon as the page opens: the games then open by
/// themselves, wherever they are in the app.
class TournamentPage extends ConsumerStatefulWidget {
  final String id;
  const TournamentPage({super.key, required this.id});

  @override
  ConsumerState<TournamentPage> createState() => _TournamentPageState();
}

class _TournamentPageState extends ConsumerState<TournamentPage> {
  /// The table of the game server: names, points, who is here.
  Map<String, dynamic>? _live;
  OnlineClient? _client;
  StreamSubscription<Map<String, dynamic>>? _sub;
  late final Timer _timer;
  DateTime _read = DateTime.now();
  bool _busy = false, _ready = false;

  String get _id => widget.id;

  @override
  void initState() {
    super.initState();
    // At the start the page changes by itself, and once a minute it asks who
    // else entered.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
      final t = ref.read(tournamentInfoProvider(_id)).valueOrNull?.tour;
      if (t == null || t.over) return;
      final now = DateTime.now();
      final started = _read.isBefore(t.startsAt) && !now.isBefore(t.startsAt);
      if (started || now.difference(_read) > const Duration(minutes: 1)) _reload();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _sub?.cancel();
    super.dispose();
  }

  void _reload() {
    _read = DateTime.now();
    ref.invalidate(tournamentInfoProvider(_id));
  }

  void _attach(OnlineClient? c) {
    if (identical(c, _client)) return;
    _sub?.cancel();
    _client = c;
    _live = null;
    _ready = false;
    if (c == null) return;
    _sub = c.messages.listen(_onMessage);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(c, _client)) c.watchTournament(_id);
    });
  }

  void _onMessage(Map<String, dynamic> m) {
    if (m['t'] == Msg.error && m['for'] == Msg.tourJoin && m['id'] == _id) {
      if (m['code'] != ErrorCode.busy && m['code'] != ErrorCode.tooFast) {
        _say(onlineError(context.l, m['code'] as String));
      }
      return;
    }
    if (m['t'] != Msg.tourState || (m['tour'] as Map)['id'] != _id) return;
    final before = _live;
    setState(() => _live = m['tour'] as Map<String, dynamic>);
    // The database has something new: the start, the end, the prizes.
    if (before != null &&
        (before['status'] != _live!['status'] || before['recorded'] != _live!['recorded'])) {
      _reload();
    }
  }

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _run(Future<void> Function() f, String done) async {
    final l = context.l;
    setState(() => _busy = true);
    String said = done;
    try {
      await f();
    } catch (e) {
      said = tournamentError(l, e);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _reload();
    ref.invalidate(onlineTournamentsProvider);
    ref.invalidate(balanceProvider);
    _say(said);
  }

  Future<bool> _ask(String title, String text, String yes) async =>
      await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: Text(context.l.back)),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(yes)),
          ],
        ),
      ) ??
      false;

  Future<void> _enter(OnlineTournament t) async {
    final l = context.l;
    if (t.fee > 0 && !await _ask(l.enterTournament, l.enterPays(ugx(t.fee)), l.join)) return;
    await _run(() => ref.read(tournamentApiProvider).join(_id), l.youAreIn);
  }

  Future<void> _leave(OnlineTournament t) async {
    final l = context.l;
    _client?.leaveTournament(_id);
    await _run(() => ref.read(tournamentApiProvider).leave(_id), t.fee > 0 ? l.refunded : l.tourLeft);
    _ready = false;
  }

  Future<void> _cancel() async {
    final l = context.l;
    if (!await _ask(l.tourCancel, l.tourCancelAsk, l.tourCancel)) return;
    await _run(() => ref.read(tournamentApiProvider).cancel(_id), l.tourCancelled);
  }

  Future<void> _signIn() async {
    await ref.read(prefsProvider).setString(pendingTournamentKey, _id);
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SignInScreen()));
  }

  TourPhase _phase(OnlineTournament t) {
    if (t.status == 'cancelled' || _live?['cancelled'] == true) return TourPhase.cancelled;
    if (t.status == 'finished' || _live?['status'] == 'finished') return TourPhase.finished;
    if (t.status == 'running' || _live?['status'] == 'running') return TourPhase.running;
    return DateTime.now().isBefore(t.startsAt) ? TourPhase.before : TourPhase.starting;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    _attach(ref.watch(onlineClientProvider));
    final me = ref.watch(accountProvider)?.id;
    if (me != null) ref.read(prefsProvider).remove(pendingTournamentKey);
    final info = ref.watch(tournamentInfoProvider(_id));
    return SponsorLook(
      tournament: _id,
      child: Scaffold(
        appBar: AppBar(title: Text(info.valueOrNull?.tour.name ?? l.navTournaments)),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: info.when(
              // Keep showing what we know while it is read again.
              skipLoadingOnRefresh: true,
              skipLoadingOnReload: true,
              skipError: true,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => LoadFailed(text: l.tourLoadError, again: _reload),
              data: (i) => i == null
                  ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.tourGone)))
                  : _page(i, me),
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(TournamentInfo i, String? me) {
    final l = context.l;
    final text = Theme.of(context).textTheme;
    final t = i.tour, phase = _phase(t);
    final standings = ((_live?['standings'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final mine = standings.where((s) => s['id'] == me).firstOrNull;
    final entered = me != null && t.entered;
    if (entered && !_ready && phase != TourPhase.finished && phase != TourPhase.cancelled) {
      _ready = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _client?.joinTournament(_id));
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (me != null && me == t.hostId) _SponsorForHost(_id),
      SectionCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(spacing: 6, runSpacing: 6, children: [
            Tag(t.clock(l), icon: Icons.timer_outlined),
            Tag(t.swiss ? l.swiss : l.arena, icon: Icons.groups_outlined),
            Tag(variantName(l, t.variant), icon: Icons.grid_on),
          ]),
          const SizedBox(height: 12),
          ..._now(i, phase, mine, me),
        ]),
      ),
      if (phase == TourPhase.finished)
        SectionCard(title: l.tourFinalTable, child: _results(i, standings, me))
      else if (phase == TourPhase.running)
        SectionCard(
          title: l.standings,
          trailing: t.swiss && (_live?['round'] as num? ?? 0) > 0
              ? Text(l.tourRound((_live!['round'] as num).toInt(), t.rounds), style: text.labelLarge)
              : null,
          child: standings.isEmpty
              ? Text(l.noStandingsYet)
              : Column(children: [for (final s in standings) _row(
                    place: (s['rank'] as num).toInt(),
                    name: '${s['name']}',
                    sub: l.gamesPlayed((s['games'] as num).toInt()),
                    points: (s['points'] as num).toInt(),
                    me: s['id'] == me,
                    dim: s['here'] != true && s['playing'] == null)]),
        ),
      if (phase == TourPhase.running)
        SectionCard(title: l.livePlaying, child: LiveGames(tour: _id)),
      if (phase == TourPhase.before || phase == TourPhase.starting || i.entryOpen) _share(l),
      if (phase != TourPhase.finished && phase != TourPhase.cancelled)
        SectionCard(
          title: l.tourWho(t.joined),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.joinedCount(t.joined, t.minPlayers, t.maxPlayers), style: text.bodySmall),
            if (i.players.isNotEmpty) const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final p in i.players) Tag(p.name, icon: Icons.person_outline),
            ]),
          ]),
        ),
      SectionCard(title: l.prizes, child: _prizes(t)),
      SectionCard(
        title: l.howItWorks,
        trailing: InfoTip(title: l.pointsTitle, text: l.pointsInfo),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.swiss ? l.swissShort(t.rounds) : l.arenaShort),
          const SizedBox(height: 6),
          Text(l.pointsLine),
          const SizedBox(height: 6),
          Text(watchLine(l, t.fee)),
          const SizedBox(height: 6),
          Text(l.hostedBy(i.host)),
        ]),
      ),
      if (me != null && me == t.hostId && phase == TourPhase.before)
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          onPressed: _busy ? null : _cancel,
          icon: const Icon(Icons.cancel_outlined),
          label: Text(l.tourCancel),
        ),
    ]);
  }

  /// What is going on now, and the one thing to do about it.
  List<Widget> _now(TournamentInfo i, TourPhase phase, Map<String, dynamic>? mine, String? me) {
    final l = context.l;
    final theme = Theme.of(context);
    final t = i.tour;
    Widget line(String s, {Color? colour}) => Text(s,
        style: theme.textTheme.titleMedium?.copyWith(color: colour, fontWeight: FontWeight.w600));
    if (phase == TourPhase.cancelled) return [line(l.tourCalledOff)];
    if (phase == TourPhase.finished) {
      final won = i.results.where((r) => r.id == me).firstOrNull;
      return [
        line(l.finished),
        if (won != null) ...[
          const SizedBox(height: 4),
          line(l.tourPlace(won.rank), colour: theme.colorScheme.primary),
          if (won.prize > 0) line(ugx(won.prize), colour: theme.colorScheme.primary),
        ],
      ];
    }
    final entered = me != null && t.entered;
    final playing = mine?['playing'] as String?, here = mine?['here'] == true;
    final offline = _client?.link != Link.online;
    Widget button(String text, IconData icon, VoidCallback f) => FilledButton.icon(
        style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
        onPressed: _busy ? null : f,
        icon: Icon(icon),
        label: Text(text));
    return [
      if (phase == TourPhase.starting)
        line(l.tourStarting)
      else
        Countdown(
            start: t.startsAt,
            end: t.endsAt,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.primary)),
      if (phase == TourPhase.before)
        Text(l.fromTo(dayTime(context, t.startsAt), dayTime(context, t.endsAt), duration(l, t.durationMin)),
            style: theme.textTheme.bodySmall),
      const SizedBox(height: 12),
      if (!entered && i.entryOpen) ...[
        if (me == null)
          button(l.signInToEnter, Icons.login, _signIn)
        else
          button(t.fee == 0 ? l.joinForFree : l.joinFor(ugx(t.fee)), Icons.how_to_reg, () => _enter(t)),
        if (phase == TourPhase.running) ...[
          const SizedBox(height: 6),
          Text(l.tourLate, style: theme.textTheme.bodySmall),
        ],
      ] else if (!entered)
        Text(l.tourShut)
      else if (phase == TourPhase.before) ...[
        Text(l.tourInBefore),
        TextButton(
            onPressed: _busy ? null : () => _leave(t),
            child: Text(t.fee > 0 ? l.leaveRefund : l.tourLeave)),
      ] else if (playing != null) ...[
        Text(l.tourPlaying),
        const SizedBox(height: 8),
        button(l.tourOpenGame, Icons.sports_esports, () => _client?.watch(playing)),
      ] else if (offline || mine == null)
        Row(children: [
          const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 10),
          Expanded(child: Text(l.connecting)),
        ])
      else if (here) ...[
        Row(children: [
          const Icon(Icons.check_circle, color: Colors.green),
          const SizedBox(width: 10),
          Expanded(child: Text(l.tourReady)),
        ]),
        const SizedBox(height: 4),
        TextButton.icon(
            onPressed: () => _client?.leaveTournament(_id),
            icon: const Icon(Icons.pause_circle_outline),
            label: Text(l.tourBreak)),
      ] else ...[
        Text(l.tourOnBreak),
        const SizedBox(height: 8),
        button(l.tourBack, Icons.sports_esports, () => _client?.joinTournament(_id)),
      ],
    ];
  }

  Widget _row({
    required int place,
    required String name,
    required int points,
    String? sub,
    bool me = false,
    bool dim = false,
  }) {
    final t = Theme.of(context);
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      selected: me,
      selectedTileColor: t.colorScheme.primary.withValues(alpha: .10),
      leading: SizedBox(
          width: 28,
          child: Text('$place', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
      title: Text(name,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontWeight: FontWeight.w600,
              color: dim ? t.colorScheme.onSurfaceVariant : null)),
      subtitle: sub == null ? null : Text(sub),
      trailing: Text(context.l.points(points), style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }

  Widget _results(TournamentInfo i, List<Map<String, dynamic>> live, String? me) {
    if (i.results.isNotEmpty) {
      return Column(children: [
        for (final r in i.results)
          _row(place: r.rank, name: r.name, points: r.points, me: r.id == me,
              sub: r.prize > 0 ? ugx(r.prize) : null)
      ]);
    }
    // The server is still giving the table to the database.
    return Column(children: [
      const LinearProgressIndicator(),
      for (final s in live.where((s) => (s['games'] as num) > 0))
        _row(place: (s['rank'] as num).toInt(), name: '${s['name']}',
            points: (s['points'] as num).toInt(), me: s['id'] == me)
    ]);
  }

  Widget _prizes(OnlineTournament t) {
    final l = context.l;
    Widget line(String a, String b) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Expanded(child: Text(a)),
            Text(b, style: const TextStyle(fontWeight: FontWeight.w700)),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (t.pool == 0)
        Text(l.tourNoPrize)
      else
        for (final (n, p) in prizeAmounts(t.pool, t.prizes).indexed) line(placeLabel(l, n + 1), ugx(p)),
      const Divider(),
      line(l.entryFee, t.fee == 0 ? l.free : ugx(t.fee)),
    ]);
  }

  Widget _share(L l) {
    final link = '${OnlineConfig.siteUrl}?t=$_id';
    final t = Theme.of(context);
    return SectionCard(
      title: l.invitePeople,
      trailing: InfoTip(title: l.shareLinkTitle, text: l.shareLinkInfo),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: t.colorScheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(8)),
          // A web address always reads left to right.
          child: SelectableText(link,
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: link));
            _say(l.linkCopied);
          },
          icon: const Icon(Icons.copy),
          label: Text(l.copyLink),
        ),
      ]),
    );
  }
}

/// What the host needs to know about the sponsor: still waiting, refused and
/// why, or how many players saw it.
class _SponsorForHost extends ConsumerWidget {
  final String id;
  const _SponsorForHost(this.id);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final s = ref.watch(sponsorProvider(id)).valueOrNull;
    if (s == null) return const SizedBox.shrink();
    final numbers = s.approved ? ref.watch(sponsorReportProvider(id)).valueOrNull : null;
    return switch (s.state) {
      SponsorState.waiting =>
        SettingsNote(icon: Icons.hourglass_top, text: l.sponsorWaiting),
      SponsorState.refused =>
        SettingsNote(icon: Icons.block, text: l.sponsorRefused(s.note ?? '')),
      SponsorState.approved => numbers == null
          ? const SizedBox.shrink()
          : SettingsNote(
              icon: Icons.visibility_outlined,
              text: l.sponsorNumbers('${numbers.seen}', '${numbers.tapped}')),
    };
  }
}
