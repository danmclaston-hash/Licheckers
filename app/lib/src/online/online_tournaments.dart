import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../i18n.dart';
import '../settings_pages/parts.dart' show SettingsNote;
import '../tournament/tournament_rules.dart';
import '../tournament/widgets.dart' show Countdown;
import 'account.dart';
import 'live_screen.dart';
import 'account_screen.dart';
import 'config.dart';
import 'online_providers.dart';
import 'sponsor.dart';
import 'wallet.dart';

/// A tournament stored online (real entries, real prizes).
class OnlineTournament {
  final String id, name, variant, format, status;
  final int base, inc, durationMin, fee, pool;
  final DateTime startsAt;
  final List<int> prizes;
  final String? hostId;
  const OnlineTournament({
    required this.id,
    required this.name,
    required this.variant,
    required this.format,
    required this.status,
    required this.base,
    required this.inc,
    required this.durationMin,
    required this.fee,
    required this.pool,
    required this.startsAt,
    required this.prizes,
    this.hostId,
  });

  factory OnlineTournament.fromRow(Map<String, dynamic> r) => OnlineTournament(
        id: r['id'] as String,
        name: r['name'] as String,
        variant: r['variant'] as String,
        format: r['format'] as String,
        status: r['status'] as String,
        base: (r['base_min'] as num).toInt(),
        inc: (r['inc_sec'] as num).toInt(),
        durationMin: (r['duration_min'] as num).toInt(),
        fee: (r['fee_ugx'] as num).toInt(),
        pool: (r['pool_ugx'] as num).toInt(),
        startsAt: DateTime.parse(r['starts_at'] as String).toLocal(),
        prizes: [for (final p in (r['prize_percents'] as List)) (p as num).toInt()],
        hostId: r['host_id'] as String?,
      );
}

class TournamentApi {
  final SponsorApi _sponsors;
  const TournamentApi(this._sponsors);
  SupabaseClient get _sb => Supabase.instance.client;

  Future<List<OnlineTournament>> upcoming() async {
    final rows = await _sb
        .from('tournaments')
        .select()
        .inFilter('status', ['scheduled', 'running'])
        .order('starts_at')
        .limit(50);
    return [for (final r in rows) OnlineTournament.fromRow(r)];
  }

  Future<Set<String>> myEntries() async {
    final me = _sb.auth.currentUser?.id;
    if (me == null) return {};
    final rows = await _sb
        .from('tournament_entries')
        .select('tournament_id')
        .eq('user_id', me)
        .eq('status', 'paid');
    return {for (final r in rows) r['tournament_id'] as String};
  }

  Future<int> entrants(String id) async {
    final rows = await _sb
        .from('tournament_entries')
        .select('user_id')
        .eq('tournament_id', id)
        .eq('status', 'paid');
    return rows.length;
  }

  Future<void> join(String id) => _sb.rpc('join_tournament', params: {'p_tournament': id});
  Future<void> leave(String id) => _sb.rpc('leave_tournament', params: {'p_tournament': id});

  /// Create from the form. The database charges the host's wallet (pool,
  /// creation fee and sponsor fee, worked out there).
  Future<void> create(String id, TournamentDraft d) async {
    final sponsor = await _sponsors.prepare(d);
    await _sb.rpc('create_tournament', params: {
      'p_id': id,
      'p_name': d.name.trim(),
      'p_variant': d.variantId,
      'p_format': d.format == TFormat.swiss ? 'swiss' : 'arena',
      'p_base': d.baseMin,
      'p_inc': d.incSec,
      'p_starts': d.start.toUtc().toIso8601String(),
      'p_duration': d.durationMin,
      'p_rounds': d.rounds,
      'p_max': d.maxPlayers,
      'p_fee': d.feeUgx,
      'p_pool': d.poolUgx,
      'p_prizes': d.percents,
      'p_sponsor': sponsor,
    });
    if (!d.voiceAllowed) {
      await _sb.rpc('set_tournament_voice', params: {'p_tournament': id, 'p_on': false});
    }
  }
}

final tournamentApiProvider = Provider<TournamentApi>((ref) => TournamentApi(ref.read(sponsorApiProvider)));

final onlineTournamentsProvider = FutureProvider.autoDispose<List<OnlineTournament>>((ref) {
  if (!OnlineConfig.accounts) return const [];
  return ref.read(tournamentApiProvider).upcoming();
});

final myEntriesProvider = FutureProvider.autoDispose<Set<String>>((ref) {
  if (!OnlineConfig.accounts || ref.watch(accountProvider) == null) return const {};
  return ref.read(tournamentApiProvider).myEntries();
});

/// The list on the Tournaments tab (only when accounts are switched on).
class OnlineTournamentList extends ConsumerWidget {
  const OnlineTournamentList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!OnlineConfig.accounts) return const SizedBox.shrink();
    final l = context.l;
    final list = ref.watch(onlineTournamentsProvider);
    final mine = ref.watch(myEntriesProvider).maybeWhen(data: (s) => s, orElse: () => const <String>{});
    return list.when(
      loading: () => const LinearProgressIndicator(),
      error: (_, _) => const SizedBox.shrink(),
      data: (ts) => ts.isEmpty
          ? const SizedBox.shrink()
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.liveTournaments, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              for (final t in ts)
                Card(
                  child: ListTile(
                    leading: Icon(t.status == 'running' ? Icons.play_circle : Icons.emoji_events_outlined),
                    title: Text(t.name),
                    subtitle: Text(
                        '${variantName(l, t.variant)} · ${t.base}+${t.inc} · ${t.fee == 0 ? l.free : ugx(t.fee)}'),
                    trailing: mine.contains(t.id) ? const Icon(Icons.check_circle, color: Color(0xFF2E9E52)) : null,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => OnlineTournamentScreen(tournament: t))),
                  ),
                ),
              const SizedBox(height: 12),
            ]),
    );
  }
}

/// One online tournament: enter (paying from the wallet), leave before the
/// start with a full refund, and follow the live table.
class OnlineTournamentScreen extends ConsumerStatefulWidget {
  final OnlineTournament tournament;
  const OnlineTournamentScreen({super.key, required this.tournament});

  @override
  ConsumerState<OnlineTournamentScreen> createState() => _OnlineTournamentScreenState();
}

class _OnlineTournamentScreenState extends ConsumerState<OnlineTournamentScreen> {
  Map<String, dynamic>? _live;
  StreamSubscription<Map<String, dynamic>>? _sub;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final c = ref.read(onlineClientProvider);
    if (c != null) {
      c.connect();
      c.watchTournament(widget.tournament.id);
      _sub = c.messages.listen((m) {
        if (m['t'] == Msg.tourState && (m['tour'] as Map)['id'] == widget.tournament.id) {
          setState(() => _live = m['tour'] as Map<String, dynamic>);
        }
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() f, String done) async {
    final l = context.l;
    setState(() => _busy = true);
    String msg = done;
    try {
      await f();
    } on PostgrestException catch (e) {
      msg = e.message.contains('not enough money') ? l.notEnoughMoney : e.message;
    } catch (_) {
      msg = l.errGeneric;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    ref.invalidate(myEntriesProvider);
    ref.invalidate(balanceProvider);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    final tour = widget.tournament;
    final signedIn = ref.watch(accountProvider) != null;
    // Entering and leaving with a refund stop at the start.
    final open = tour.status == 'scheduled' && tour.startsAt.isAfter(DateTime.now());
    final entered = ref.watch(myEntriesProvider).maybeWhen(
        data: (s) => s.contains(tour.id), orElse: () => false);
    final client = ref.watch(onlineClientProvider);
    final standings = (_live?['standings'] as List?) ?? const [];
    final prizes = prizeAmounts(tour.pool, tour.prizes);
    final host = tour.hostId != null && ref.watch(accountProvider)?.id == tour.hostId;
    return SponsorLook(tournament: tour.id, child: Scaffold(
      appBar: AppBar(title: Text(tour.name)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            if (host) _SponsorForHost(tour.id),
            Text('${variantName(l, tour.variant)} · ${tour.base}+${tour.inc} · '
                '${tour.format == 'swiss' ? l.swiss : l.arena}'),
            const SizedBox(height: 6),
            if (tour.status == 'scheduled')
              Countdown(
                  start: tour.startsAt,
                  end: tour.startsAt.add(Duration(minutes: tour.durationMin))),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              Chip(label: Text('${l.entryFee}: ${tour.fee == 0 ? l.free : ugx(tour.fee)}')),
              Chip(label: Text('${l.prizePool}: ${ugx(tour.pool)}')),
              for (final (i, p) in prizes.indexed) Chip(label: Text('#${i + 1}: ${ugx(p)}')),
            ]),
            const SizedBox(height: 16),
            if (!signedIn)
              FilledButton(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => const SignInScreen())),
                child: Text(l.signInToEnter),
              )
            else if (!entered && open)
              FilledButton.icon(
                onPressed: _busy
                    ? null
                    : () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (d) => AlertDialog(
                            title: Text(l.enterTournament),
                            content: Text(tour.fee == 0
                                ? l.enterFree
                                : l.enterPays(ugx(tour.fee))),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
                              FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.join)),
                            ],
                          ),
                        );
                        if (ok == true) {
                          await _run(() => ref.read(tournamentApiProvider).join(tour.id), l.youAreIn);
                        }
                      },
                icon: const Icon(Icons.how_to_reg),
                label: Text(l.enterTournament),
              )
            else if (entered) ...[
              FilledButton.icon(
                onPressed: client == null ? null : () => client.joinTournament(tour.id),
                icon: const Icon(Icons.sports_esports),
                label: Text(l.readyToPlay),
              ),
              if (open)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _run(() => ref.read(tournamentApiProvider).leave(tour.id), l.refunded),
                  child: Text(l.leaveRefund),
                ),
            ],
            if (_live?['status'] == 'running') ...[
              const SizedBox(height: 16),
              Text(l.livePlaying, style: t.textTheme.titleMedium),
              const SizedBox(height: 6),
              LiveGames(tour: tour.id),
            ],
            const SizedBox(height: 16),
            Text(l.standings, style: t.textTheme.titleMedium),
            const SizedBox(height: 6),
            if (standings.isEmpty)
              Text(l.noStandingsYet, style: t.textTheme.bodySmall)
            else
              for (final s in standings.cast<Map<String, dynamic>>())
                ListTile(
                  dense: true,
                  leading: Text('${s['rank']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  title: Text('${s['name']}'),
                  subtitle: Text(l.gamesPlayed((s['games'] as num).toInt())),
                  trailing: Text(l.points((s['points'] as num).toInt()),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
          ]),
        ),
      ),
    ));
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
