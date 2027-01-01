import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../i18n.dart';
import '../tournament/tournament_rules.dart';
import '../tournament/widgets.dart';
import 'account.dart';
import 'config.dart';
import 'sponsor.dart';
import 'tournament_page.dart';

/// A tournament as the database gives it.
class OnlineTournament {
  final String id, name, variant, format, status;
  final int base, inc, durationMin, rounds, fee, pool, joined, minPlayers, maxPlayers;
  final DateTime startsAt;
  final List<int> prizes;
  final String? hostId;

  /// We have a place in it.
  final bool entered;

  /// The approved sponsor: one brand, or two.
  final List<Brand> brands;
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
    this.rounds = 5,
    this.joined = 0,
    this.minPlayers = 2,
    this.maxPlayers = 200,
    this.hostId,
    this.entered = false,
    this.brands = const [],
  });

  factory OnlineTournament.fromRow(Map<String, dynamic> r) {
    int n(String key) => (r[key] as num).toInt();
    return OnlineTournament(
      id: r['id'] as String,
      name: r['name'] as String,
      variant: r['variant'] as String,
      format: r['format'] as String,
      status: r['status'] as String,
      base: n('base_min'),
      inc: n('inc_sec'),
      durationMin: n('duration_min'),
      rounds: n('rounds'),
      fee: n('fee_ugx'),
      pool: n('pool_ugx'),
      joined: n('joined'),
      minPlayers: n('min_players'),
      maxPlayers: n('max_players'),
      startsAt: DateTime.parse(r['starts_at'] as String).toLocal(),
      prizes: [for (final p in (r['prize_percents'] as List)) (p as num).toInt()],
      hostId: r['host_id'] as String?,
      entered: r['entered'] == true,
      brands: [
        for (final x in const ['a', 'b'])
          ?Brand.fromJson((r['brands'] as Map<String, dynamic>?)?[x] as Map<String, dynamic>?)
      ],
    );
  }

  bool get swiss => format == 'swiss';
  bool get over => status == 'finished' || status == 'cancelled';
  DateTime get endsAt => startsAt.add(Duration(minutes: durationMin));

  /// "3+2 Blitz"
  String clock(L l) => '$base+$inc ${clockName(l, clockOf(base))}';
}

typedef TourPlayer = ({String id, String name, String? avatar});
typedef TourPlace = ({String id, String name, int rank, int points, int prize});

/// Everything the page of one tournament shows.
class TournamentInfo {
  final OnlineTournament tour;
  final String host;
  final bool entryOpen;
  final List<TourPlayer> players;
  final List<TourPlace> results;
  const TournamentInfo(this.tour,
      {required this.host, required this.entryOpen, this.players = const [], this.results = const []});

  factory TournamentInfo.fromJson(Map<String, dynamic> j) => TournamentInfo(
        OnlineTournament.fromRow(j),
        host: j['host'] as String? ?? '',
        entryOpen: j['entry_open'] == true,
        players: [
          for (final p in (j['players'] as List).cast<Map<String, dynamic>>())
            (id: p['id'] as String, name: p['name'] as String, avatar: p['avatar'] as String?)
        ],
        results: [
          for (final r in (j['results'] as List).cast<Map<String, dynamic>>())
            (
              id: r['id'] as String,
              name: r['name'] as String,
              rank: (r['rank'] as num).toInt(),
              points: (r['points'] as num).toInt(),
              prize: (r['prize'] as num).toInt(),
            )
        ],
      );
}

class TournamentApi {
  final SponsorApi _sponsors;
  const TournamentApi(this._sponsors);
  SupabaseClient get _sb => Supabase.instance.client;

  /// The open ones, the soonest first, then a few finished ones.
  Future<List<OnlineTournament>> list() async => [
        for (final r in (await _sb.rpc('tournament_list') as List).cast<Map<String, dynamic>>())
          OnlineTournament.fromRow(r)
      ];

  /// Null: there is no such tournament.
  Future<TournamentInfo?> info(String id) async {
    final j = await _sb.rpc('tournament_page', params: {'p_tournament': id});
    return j == null ? null : TournamentInfo.fromJson(j as Map<String, dynamic>);
  }

  Future<void> join(String id) => _sb.rpc('join_tournament', params: {'p_tournament': id});
  Future<void> leave(String id) => _sb.rpc('leave_tournament', params: {'p_tournament': id});
  Future<void> cancel(String id) => _sb.rpc('cancel_tournament', params: {'p_tournament': id});

  /// Create from the form. The database charges the host's wallet (pool,
  /// creation fee and sponsor fee, worked out there).
  Future<void> create(String id, TournamentDraft d) async {
    final sponsor = await _sponsors.prepare(d.advert);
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
      'p_min': d.minPlayers,
    });
    if (!d.voiceAllowed) {
      await _sb.rpc('set_tournament_voice', params: {'p_tournament': id, 'p_on': false});
    }
  }
}

/// What the database refuses, in the words of the user's language.
String tournamentError(L l, Object e) {
  final m = e is PostgrestException ? e.message : '';
  if (m.contains('not enough money')) return l.notEnoughMoney;
  if (m.contains('tournament is full')) return l.errTournamentFull;
  if (m.contains('not open') || m.contains('too late') || m.contains('before the start')) return l.tourShut;
  if (m.contains('sign in')) return l.errNeedsAccount;
  if (m.contains('paused')) return l.accountPaused;
  if (m.contains('30 minutes')) return l.p_startSoon;
  if (m.contains('6 hours')) return l.p_sponsoredStartSoon;
  return l.errGeneric;
}

final tournamentApiProvider = Provider<TournamentApi>((ref) => TournamentApi(ref.read(sponsorApiProvider)));

/// Read again after signing in or out: "entered" is about us.
final onlineTournamentsProvider = FutureProvider.autoDispose<List<OnlineTournament>>((ref) {
  if (!OnlineConfig.accounts) return const [];
  ref.watch(accountProvider.select((a) => a?.id));
  return ref.read(tournamentApiProvider).list();
});

final tournamentInfoProvider = FutureProvider.autoDispose.family<TournamentInfo?, String>((ref, id) {
  ref.watch(accountProvider.select((a) => a?.id));
  return ref.read(tournamentApiProvider).info(id);
});

void openTournament(NavigatorState nav, String id) =>
    nav.push(MaterialPageRoute<void>(builder: (_) => TournamentPage(id: id)));

/// The list on the Tournaments tab.
class OnlineTournamentList extends ConsumerWidget {
  const OnlineTournamentList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return ref.watch(onlineTournamentsProvider).when(
          skipLoadingOnReload: true,
          loading: () => const Padding(
              padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
          error: (_, _) => LoadFailed(
              text: l.tourLoadError, again: () => ref.invalidate(onlineTournamentsProvider)),
          data: (all) {
            final open = [for (final t in all) if (!t.over) t];
            final over = [for (final t in all) if (t.over) t];
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (open.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                  child: Text(l.tourNone, textAlign: TextAlign.center),
                ),
              for (final t in open) _TourCard(t),
              if (over.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: Text(l.tourOver, style: Theme.of(context).textTheme.titleMedium),
                ),
                for (final t in over) _TourCard(t),
              ],
            ]);
          },
        );
  }
}

/// "We could not load it", with a button to try again.
class LoadFailed extends StatelessWidget {
  final String text;
  final VoidCallback again;
  const LoadFailed({super.key, required this.text, required this.again});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton.icon(
              onPressed: again, icon: const Icon(Icons.refresh), label: Text(context.l.tryAgain)),
        ]),
      );
}

class _TourCard extends StatelessWidget {
  final OnlineTournament x;
  const _TourCard(this.x);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final l = context.l;
    Widget fact(String label, String value) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            Text(value, style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
          ]),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openTournament(Navigator.of(context), x.id),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (x.brands.isNotEmpty) ...[BrandStrips(x.brands), const SizedBox(height: 10)],
              Row(children: [
                Expanded(
                  child: Text(x.name,
                      style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ),
                if (x.entered) Tag(l.joinedTag, icon: Icons.check, colour: Colors.green),
              ]),
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, children: [
                Tag(x.clock(l), icon: Icons.timer_outlined),
                Tag(x.swiss ? l.swiss : l.arena, icon: Icons.groups_outlined),
                Tag(variantName(l, x.variant), icon: Icons.grid_on),
                Tag(duration(l, x.durationMin), icon: Icons.hourglass_bottom),
              ]),
              const SizedBox(height: 12),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                fact(l.entry, x.fee == 0 ? l.free : ugx(x.fee)),
                if (x.pool > 0) fact(l.prizePool, ugx(x.pool)),
                fact(l.players, '${x.joined}/${x.maxPlayers}'),
              ]),
              if (!x.over) ...[
                const SizedBox(height: 10),
                Row(children: [
                  Icon(Icons.schedule, size: 16, color: t.colorScheme.primary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Countdown(
                      start: x.startsAt,
                      end: x.endsAt,
                      style: t.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w700, color: t.colorScheme.primary),
                    ),
                  ),
                ]),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
