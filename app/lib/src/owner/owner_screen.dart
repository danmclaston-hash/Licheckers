import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../avatar.dart';
import '../i18n.dart';
import '../online/prove.dart';
import '../online/sponsor.dart';
import '../online/wallet_api.dart' show networkName;
import '../settings_pages/parts.dart';
import '../tournament/advert_screen.dart' show AdvertLook;
import '../tournament/tournament_rules.dart' show ugx;
import 'owner_api.dart';

// The owner's pages. Only one person ever sees them, so they are in English
// and not in the translations. The database refuses everybody else.

class OwnerScreen extends StatelessWidget {
  const OwnerScreen({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 5,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Owner'),
            bottom: const TabBar(isScrollable: true, tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Fair play'),
              Tab(text: 'Pictures'),
              Tab(text: 'Sponsors'),
              Tab(text: 'Payments'),
            ]),
          ),
          body: const TabBarView(children: [_Overview(), _FairPlay(), _Pictures(), _Sponsors(), _Payments()]),
        ),
      );
}

/// Loading, error and pull-to-refresh around one owner page.
class _Page<T> extends ConsumerWidget {
  final AutoDisposeFutureProvider<T> data;
  final List<Widget> Function(T) build_;
  const _Page(this.data, this.build_);

  @override
  Widget build(BuildContext context, WidgetRef ref) => RefreshIndicator(
        onRefresh: () => ref.refresh(data.future),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: ref.watch(data).when(
                    loading: () => const [LinearProgressIndicator()],
                    error: (e, _) => needsProof(e)
                        ? [
                            const SettingsNote(
                                icon: Icons.verified_user_outlined,
                                text: 'These pages show the data and the money of other people. '
                                    'So once a day you show that it is you.'),
                            FilledButton(
                                onPressed: () async {
                                  if (await proveItsMe(context, ref)) ref.invalidate(data);
                                },
                                child: const Text('It is me')),
                          ]
                        : const [
                            SettingsNote(
                                icon: Icons.cloud_off_outlined,
                                text: 'Could not load this. Check the internet and pull down to try again.')
                          ],
                    data: build_,
                  ),
            ),
          ),
        ),
      );
}

class _Overview extends StatelessWidget {
  const _Overview();

  @override
  Widget build(BuildContext context) => _Page(ownerOverviewProvider, (m) {
        int n(String k) => (m[k] as num).toInt();
        SettingsRow row(IconData i, String title, String value, {String? sub, bool bad = false}) =>
            SettingsRow(
                icon: i,
                title: title,
                sub: sub,
                danger: bad,
                trailing: Text(value,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)));
        return [
          if (m['money'] == 'test')
            const SettingsNote(
                icon: Icons.science_outlined,
                text: 'Test mode. All money here is pretend. Going live erases it first.'),
          SettingsGroup(title: 'Needs you', children: [
            row(Icons.flag_outlined, 'Open reports', '${n('reports')}', bad: n('reports') > 0),
            row(Icons.pause_circle_outline, 'Paused accounts', '${n('paused')}'),
            row(Icons.hourglass_empty, 'Payments waiting', '${n('pending')}',
                sub: 'Settled by themselves; look if one stays for hours'),
            row(Icons.mail_outline, 'Emails waiting', '${n('emails_waiting')}',
                sub: 'Sent once the email service is connected'),
          ]),
          SettingsGroup(title: 'Players', children: [
            row(Icons.people_outline, 'Players', '${n('players')}', sub: '${n('new_week')} new this week'),
            row(Icons.sports_esports_outlined, 'Games', '${n('games_all')}',
                sub: '${n('games_day')} in the last 24 hours'),
            row(Icons.emoji_events_outlined, 'Open tournaments', '${n('tournaments_open')}'),
            row(Icons.person_off_outlined, 'Leaving', '${n('leaving')}', sub: 'Waiting to be deleted'),
          ]),
          SettingsGroup(title: 'Money', children: [
            row(Icons.account_balance_outlined, 'Belongs to players', ugx(n('owed')),
                sub: 'Must always be in the MTN and Airtel accounts'),
            row(Icons.savings_outlined, 'Earned by Licheckers', ugx(n('earned')),
                sub: 'Fees, minus the prizes you paid yourself'),
            row(Icons.south_west, 'All deposits', ugx(n('deposits'))),
            row(Icons.north_east, 'All withdrawals', ugx(n('withdrawals'))),
          ]),
        ];
      });
}

class _Payments extends StatelessWidget {
  const _Payments();

  @override
  Widget build(BuildContext context) => _Page(ownerPaymentsProvider, (list) {
        final scheme = Theme.of(context).colorScheme;
        if (list.isEmpty) return const [Text('No payments yet.')];
        return [
          SettingsGroup(children: [
            for (final p in list)
              ListTile(
                leading: Icon(p['direction'] == 'in' ? Icons.south_west : Icons.north_east),
                title: Text('${ugx((p['amount'] as num).toInt())} · ${p['username'] ?? 'deleted'}'),
                subtitle: Text([
                  networkName(context.l, p['provider'] as String),
                  p['number'],
                  MaterialLocalizations.of(context)
                      .formatMediumDate(DateTime.parse(p['created_at'] as String).toLocal()),
                  ?p['failure'],
                ].join(', ')),
                trailing: Text(p['status'] as String,
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: switch (p['status']) {
                          'success' => scheme.primary,
                          'failed' => scheme.error,
                          _ => scheme.onSurfaceVariant,
                        })),
              ),
          ]),
        ];
      });
}

class _Sponsors extends ConsumerWidget {
  const _Sponsors();

  Future<void> _answer(BuildContext context, WidgetRef ref, SponsorToCheck c, bool yes) async {
    final say = ScaffoldMessenger.of(context);
    String? why;
    if (!yes) {
      final text = TextEditingController();
      why = await showDialog<String>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text('Refuse ${c.sponsor.a.name}?'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('The host reads this reason and gets the sponsor fee back.'),
            const SizedBox(height: 12),
            TextField(
                controller: text,
                maxLength: 300,
                decoration: const InputDecoration(labelText: 'Why')),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
            FilledButton(
                onPressed: () => Navigator.pop(d, text.text.trim()), child: const Text('Refuse')),
          ],
        ),
      );
      if (why == null || why.length < 3) return;
    }
    try {
      await ref.read(ownerApiProvider).answerSponsor(c.id, yes, why);
      ref
        ..invalidate(ownerSponsorsProvider)
        ..invalidate(sponsorProvider(c.id));
    } catch (_) {
      say.showSnackBar(const SnackBar(content: Text('That did not work. Try again.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Page(ownerSponsorsProvider, (list) => [
        const SettingsNote(
            icon: Icons.verified_outlined,
            text: 'Open the link and look at the picture. Refuse betting, alcohol, tobacco, adult '
                'content, and brands that the host may not use.'),
        if (list.isEmpty) const Text('No sponsors yet.'),
        for (final c in list)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(c.name, style: Theme.of(context).textTheme.titleMedium),
                Text('Host: ${c.host}. Starts '
                    '${MaterialLocalizations.of(context).formatMediumDate(c.startsAt)}'),
                const SizedBox(height: 10),
                BrandStrips(c.sponsor.brands),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => AdvertLook(c.name, c.sponsor, c.variant))),
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: Text('See it as a player (paid ${ugx(c.fee)})')),
                for (final b in c.sponsor.brands)
                  if (b.link != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                          onPressed: () => launchUrl(b.link!, mode: LaunchMode.externalApplication),
                          icon: const Icon(Icons.open_in_new, size: 18),
                          label: Text('${b.link}')),
                    ),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: Text(switch (c.sponsor.state) {
                      SponsorState.waiting => 'Waiting for you',
                      SponsorState.approved => 'Approved',
                      SponsorState.refused => 'Refused: ${c.sponsor.note}',
                    }),
                  ),
                  if (c.sponsor.state != SponsorState.refused)
                    TextButton(
                        onPressed: () => _answer(context, ref, c, false),
                        child: const Text('Refuse')),
                  if (c.sponsor.state == SponsorState.waiting) ...[
                    const SizedBox(width: 8),
                    FilledButton(
                        onPressed: () => _answer(context, ref, c, true),
                        child: const Text('Approve')),
                  ],
                ]),
              ]),
            ),
          ),
      ]);
}

class _FairPlay extends StatelessWidget {
  const _FairPlay();

  @override
  Widget build(BuildContext context) => _Page(fairPlayProvider, (list) => [
        const SettingsNote(
            icon: Icons.balance_outlined,
            text: 'These are hints, not proof. Strong honest players also win a lot. '
                'Compare the games with the engine, look at them yourself, and only then decide.'),
        if (list.isEmpty)
          const Text('Nobody looks unusual right now.')
        else
          for (final s in list) _SuspectCard(key: ValueKey(s.id), s),
      ]);
}

class _SuspectCard extends ConsumerStatefulWidget {
  final Suspect who;
  const _SuspectCard(this.who, {super.key});

  @override
  ConsumerState<_SuspectCard> createState() => _SuspectCardState();
}

class _SuspectCardState extends ConsumerState<_SuspectCard> {
  double? _part;
  EngineMatch? _match;

  Future<void> _compare() async {
    setState(() => _part = 0);
    final m = await compareWithEngine(widget.who.last,
        stop: () => !mounted,
        progress: (p) {
          if (mounted) setState(() => _part = p);
        });
    if (mounted) {
      setState(() {
        _part = null;
        _match = m;
      });
    }
  }

  Future<void> _do(Future<void> Function(OwnerApi) f) async {
    final say = ScaffoldMessenger.of(context);
    try {
      await f(ref.read(ownerApiProvider));
      ref
        ..invalidate(fairPlayProvider)
        ..invalidate(ownerOverviewProvider);
    } catch (_) {
      say.showSnackBar(const SnackBar(content: Text('That did not work. Try again.')));
    }
  }

  Future<void> _pause() async {
    final reason = TextEditingController(text: 'Fair play check');
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Pause ${widget.who.name}?'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('No paid tournaments and no withdrawals until you clear the account. '
              'Nothing is taken from the wallet, and playing for fun still works.'),
          const SizedBox(height: 12),
          TextField(
              controller: reason,
              maxLength: 300,
              decoration: const InputDecoration(labelText: 'Why')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Pause')),
        ],
      ),
    );
    if (yes == true && reason.text.trim().length >= 3) {
      await _do((api) => api.pause(widget.who.id, reason.text.trim()));
    }
  }

  static String _flag(Suspect s, String f) => switch (f) {
        'steady' => 'Thinks almost the same time on every move (${s.spread})',
        'winrate' => 'Wins ${s.winPercent}% of ${s.rated} rated games',
        'pair' => 'Plays most rated games against one same player',
        'reported' => '${s.reports} report${s.reports == 1 ? '' : 's'} from players',
        _ => f,
      };

  @override
  Widget build(BuildContext context) {
    final s = widget.who;
    final t = Theme.of(context);
    final m = _match;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(s.name, style: t.textTheme.titleMedium)),
            if (s.paused) const Chip(label: Text('Paused')),
          ]),
          for (final f in s.flags)
            Padding(padding: const EdgeInsets.only(top: 4), child: Text(_flag(s, f))),
          const SizedBox(height: 10),
          if (_part != null)
            LinearProgressIndicator(value: _part)
          else if (m != null)
            Text(
              !m.enough
                  ? 'Only ${m.moves} free moves to compare: too few to say anything.'
                  : '${(m.bestShare * 100).round()}% of ${m.moves} free moves are the engine\'s own '
                      'choice, and ${m.loss.toStringAsFixed(1)} hundredths of a man lost per move. '
                      '${m.veryClose ? 'Very close to a computer.' : 'This looks human.'}',
              style: TextStyle(
                  fontWeight: FontWeight.w600, color: m.veryClose ? t.colorScheme.error : null),
            ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(
                onPressed: _part != null || s.last.isEmpty ? null : _compare,
                icon: const Icon(Icons.memory),
                label: Text(s.last.length == 1
                    ? 'Compare the last game with the engine'
                    : 'Compare the last ${s.last.length} games with the engine')),
            if (!s.paused)
              FilledButton.tonal(onPressed: _pause, child: const Text('Pause account')),
            TextButton(
                onPressed: () => _do((api) => api.clear(s.id)),
                child: Text(s.paused ? 'Clear and unpause' : 'All fine')),
          ]),
        ]),
      ),
    );
  }
}

/// Reported names and pictures first, then the newest pictures.
class _Pictures extends ConsumerWidget {
  const _Pictures();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> answer(PictureToCheck p, bool remove) async {
      final say = ScaffoldMessenger.of(context);
      try {
        await ref.read(ownerApiProvider).answerPicture(p.id, remove: remove);
        ref.invalidate(ownerPicturesProvider);
        ref.invalidate(ownerOverviewProvider);
      } catch (_) {
        say.showSnackBar(const SnackBar(content: Text('That did not work. Try again.')));
      }
    }

    return _Page(ownerPicturesProvider, (list) {
      if (list.isEmpty) return const [Text('No pictures yet.')];
      return [
        const SettingsNote(
            icon: Icons.info_outline,
            text: 'Remove nudity, hate, and pictures of somebody else. The player cannot add a '
                'new one for 30 days. For a bad name, pause the player in Fair play.'),
        for (final p in list)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                Avatar(p.name, path: p.avatar, radius: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: Theme.of(context).textTheme.titleMedium),
                    if (p.pictureReports > 0) Text('Picture reported: ${p.pictureReports}'),
                    if (p.nameReports > 0) Text('Name reported: ${p.nameReports}'),
                    Wrap(spacing: 8, children: [
                      if (p.avatar != null)
                        TextButton(
                            onPressed: () => answer(p, true), child: const Text('Remove picture')),
                      if (p.pictureReports + p.nameReports > 0)
                        TextButton(onPressed: () => answer(p, false), child: const Text('It is fine')),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
      ];
    });
  }
}
