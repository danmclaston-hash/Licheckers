import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n.dart';
import '../info_tip.dart';
import '../screens/home.dart';
import '../online/online_tournaments.dart';
import '../online/sponsor.dart';
import '../owner/owner_api.dart';
import 'advert.dart';
import 'advert_screen.dart';
import 'sponsor_logo.dart';
import 'tournament_rules.dart';
import 'widgets.dart';

const _defaults = {
  ClockType.bullet: (1, 0),
  ClockType.blitz: (3, 2),
  ClockType.rapid: (10, 5),
  ClockType.classic: (20, 10),
};

/// Create a tournament: one scrolling form, a live preview of the board, and
/// a bar at the bottom that always shows what you will pay.
class CreateTournamentScreen extends ConsumerStatefulWidget {
  const CreateTournamentScreen({super.key});

  @override
  ConsumerState<CreateTournamentScreen> createState() => _CreateState();
}

class _CreateState extends ConsumerState<CreateTournamentScreen> {
  final d = TournamentDraft();
  final _name = TextEditingController();
  final _min = TextEditingController(text: '8');
  final _max = TextEditingController(text: '200');
  final _fee = TextEditingController(text: '5000');
  final _pool = TextEditingController(text: '100000');
  double _whatIf = 30;

  @override
  void initState() {
    super.initState();
    // The owner starts with a free tournament for a few friends.
    ref.read(isOwnerProvider.future).then((owner) {
      if (!owner || !mounted) return;
      _min.text = '4';
      _fee.text = _pool.text = '0';
      _sync();
    }, onError: (_) {});
  }

  @override
  void dispose() {
    for (final c in [_name, _min, _max, _fee, _pool]) {
      c.dispose();
    }
    super.dispose();
  }

  int _n(TextEditingController c) => int.tryParse(c.text.replaceAll(',', '').trim()) ?? 0;

  void _sync() => setState(() {
        d.name = _name.text;
        d.minPlayers = _n(_min);
        d.maxPlayers = _n(_max);
        d.feeUgx = _n(_fee);
        d.poolUgx = _n(_pool);
        if (d.format == TFormat.swiss) {
          final m = d.maxRounds;
          if (m >= 3 && d.rounds > m) d.rounds = m;
        }
      });

  void _setClock(ClockType c) => setState(() {
        d.clock = c;
        d.baseMin = _defaults[c]!.$1;
        d.incSec = _defaults[c]!.$2;
      });

  Future<void> _pickStart() async {
    final now = DateTime.now();
    final day = await showDatePicker(
        context: context,
        initialDate: d.start,
        firstDate: now,
        lastDate: now.add(const Duration(days: 60)));
    if (day == null || !mounted) return;
    final time = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(d.start));
    if (time == null) return;
    setState(() => d.start =
        DateTime(day.year, day.month, day.day, time.hour, time.minute));
  }

  bool _busy = false;

  Future<void> _run(Future<void> Function() job) async {
    final l = context.l; // read before waiting: the page may change after
    setState(() => _busy = true);
    try {
      await job();
    } on LogoError catch (e) {
      _say(logoErrorText(l, e));
    } catch (e) {
      _say(l.somethingWrong('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _say(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(m), duration: const Duration(seconds: 6)));
  }

  /// Opens the page where the look is made. Leaving it without "Use this
  /// look" changes nothing.
  Future<void> _design() async {
    final done = await Navigator.of(context).push<Advert>(
        MaterialPageRoute(builder: (_) => AdvertScreen(d.advert, d, free: _owner)));
    if (done != null && mounted) setState(() => d.advert = done);
  }

  bool get _owner => ref.read(isOwnerProvider).valueOrNull ?? false;

  Future<void> _create() async {
    final pay = d.totalToPay(isOwner: _owner);
    final l = context.l;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(pay == 0 ? d.name.trim() : l.confirmTitle),
        content: Text(pay == 0
            ? '${l.startsAt(dayTime(context, d.start))}\n${l.confirmPay(ugx(0)).replaceAll(':', '.')}'
            : '${l.confirmPay(ugx(pay))}\n'
                '  ${l.confirmPool(ugx(d.poolUgx))}\n'
                '  ${l.confirmFee(ugx(creationFeeUgx))}\n'
                '${d.sponsorFee > 0 ? '  ${l.adCost(ugx(d.sponsorFee))}\n' : ''}'
                '\n${d.sponsorFee > 0 ? '${l.adRules}\n\n' : ''}${l.confirmRules}\n\n${l.paidFromWallet}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.back)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.create)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    final id = List.generate(8, (_) => chars[r.nextInt(chars.length)]).join();
    var done = false;
    await _run(() async {
      try {
        await ref.read(tournamentApiProvider).create(id, d);
        done = true;
      } on LogoError {
        rethrow;
      } catch (e) {
        _say(tournamentError(l, e));
      }
    });
    if (!done || !mounted) return;
    ref.invalidate(onlineTournamentsProvider);
    final nav = Navigator.of(context);
    nav.pop();
    openTournament(nav, id); // with the link to share
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final l = context.l;
    final owner = ref.watch(isOwnerProvider).valueOrNull ?? false;
    final problems = [for (final p in d.problems(isOwner: owner)) problemText(l, p, d)];
    final pay = d.totalToPay(isOwner: owner);
    final range = clockRanges[d.clock]!;

    final form = ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        // ---- 1. About
        SectionCard(title: l.secAbout, child: Column(children: [
          TextField(
            controller: _name,
            maxLength: 40,
            decoration: InputDecoration(
                labelText: l.tournamentName, border: const OutlineInputBorder()),
            onChanged: (_) => _sync(),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final v in Variants.all)
                ChoiceChip(
                  label: Text(variantName(l, v.id)),
                  selected: v.id == d.variantId,
                  onSelected: (_) => setState(() => d.variantId = v.id),
                ),
            ]),
          ),
        ])),

        // ---- 2. Format
        SectionCard(
          title: l.secFormat,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 12, runSpacing: 4, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
              ChoiceChip(
                label: Text(l.arena),
                selected: d.format == TFormat.arena,
                onSelected: (_) => setState(() => d.format = TFormat.arena),
              ),
              InfoTip(title: l.arena, text: l.arenaInfo),
              ]),
              Row(mainAxisSize: MainAxisSize.min, children: [
              ChoiceChip(
                label: Text(l.swiss),
                selected: d.format == TFormat.swiss,
                onSelected: (_) => setState(() {
                  d.format = TFormat.swiss;
                  d.rounds = max(3, min(d.rounds, d.maxRounds));
                }),
              ),
              InfoTip(title: l.swiss, text: l.swissInfo),
              ]),
            ]),
            if (d.format == TFormat.swiss) ...[
              const SizedBox(height: 8),
              if (d.maxRounds < 3)
                Text(l.notEnoughRounds,
                    style: TextStyle(color: t.colorScheme.error))
              else ...[
                Text(l.roundsFit(min(d.rounds, d.maxRounds), d.maxRounds)),
                Slider(
                  min: 3,
                  max: d.maxRounds.toDouble().clamp(4, 40),
                  divisions: max(1, d.maxRounds - 3),
                  value: d.rounds.clamp(3, d.maxRounds).toDouble(),
                  onChanged: (v) => setState(() => d.rounds = v.round()),
                ),
              ],
            ],
          ]),
        ),

        // ---- 3. Clock
        SectionCard(
          title: l.secClock,
          trailing: InfoTip(title: l.clockTitle, text: l.clockInfo),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 8, children: [
              for (final c in ClockType.values)
                ChoiceChip(
                  label: Text(clockName(l, c)),
                  selected: d.clock == c,
                  onSelected: (_) => _setClock(c),
                ),
            ]),
            const SizedBox(height: 8),
            Text(l.minutesPerPlayer(d.baseMin)),
            Slider(
              min: range.minBase.toDouble(),
              max: range.maxBase.toDouble(),
              divisions: max(1, range.maxBase - range.minBase),
              value: d.baseMin.clamp(range.minBase, range.maxBase).toDouble(),
              onChanged: (v) => setState(() => d.baseMin = v.round()),
            ),
            Text(l.secondsAdded(d.incSec)),
            Slider(
              min: range.minInc.toDouble(),
              max: range.maxInc.toDouble(),
              divisions: max(1, range.maxInc - range.minInc),
              value: d.incSec.clamp(range.minInc, range.maxInc).toDouble(),
              onChanged: (v) => setState(() => d.incSec = v.round()),
            ),
            Text(l.longGame(clockText(l, d), gameMinutes(d.baseMin, d.incSec).round()),
                style: t.textTheme.bodySmall),
          ]),
        ),

        // ---- 4. When
        SectionCard(
          title: l.secWhen,
          trailing: InfoTip(title: l.whenTitle, text: l.whenInfo),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 8, runSpacing: 8, children: [
              ActionChip(
                  label: Text(l.in1h),
                  onPressed: () => setState(() =>
                      d.start = DateTime.now().add(const Duration(hours: 1)))),
              ActionChip(
                  label: Text(l.in3h),
                  onPressed: () => setState(() =>
                      d.start = DateTime.now().add(const Duration(hours: 3)))),
              ActionChip(
                  label: Text(l.in8h),
                  onPressed: () => setState(() =>
                      d.start = DateTime.now().add(const Duration(hours: 8)))),
              ActionChip(
                  avatar: const Icon(Icons.edit_calendar, size: 16),
                  label: Text(l.pickDateTime),
                  onPressed: _pickStart),
            ]),
            const SizedBox(height: 8),
            Text(l.startsAt(dayTime(context, d.start)),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(l.lengthIs(duration(l, d.durationMin))),
            Slider(
              min: minDurationMin.toDouble(),
              max: maxDurationMin.toDouble(),
              divisions: (maxDurationMin - minDurationMin) ~/ 15,
              value: d.durationMin.toDouble(),
              onChanged: (v) => setState(() {
                d.durationMin = v.round();
                if (d.format == TFormat.swiss && d.maxRounds >= 3) {
                  d.rounds = min(d.rounds, d.maxRounds);
                }
              }),
            ),
            Text(l.endsAt(dayTime(context, d.end)),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            if (d.format == TFormat.swiss)
              Text(l.roundsFitIn(d.maxRounds, duration(l, d.durationMin)),
                  style: t.textTheme.bodySmall),
          ]),
        ),

        // ---- 5. Players and money
        SectionCard(
          title: l.secMoney,
          trailing: InfoTip(title: l.moneyTitle, text: l.moneyInfo(platformCutPercent)),
          child: _money(t),
        ),

        // ---- 6. Advertising
        SectionCard(
          title: l.secSponsor,
          trailing: InfoTip(
              title: l.adWith,
              text: l.adInfo(ugx(themeFeeUgx), ugx(piecesAddOnUgx), ugx(wallAddOnUgx))),
          child: _advert(t, owner),
        ),

        // ---- 7. Options
        SectionCard(
          title: l.secOptions,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.allowVoice),
              subtitle: Text(l.allowVoiceSub),
              value: d.voiceAllowed,
              onChanged: (v) => setState(() => d.voiceAllowed = v),
            ),
            Row(children: [
              Flexible(child: Text(l.watchDelay)),
              InfoTip(title: l.watchDelayTitle, text: l.watchDelayInfo),
            ]),
            Text(watchLine(l, d.feeUgx), style: t.textTheme.bodySmall),
          ]),
        ),
      ],
    );

    final bottom = Container(
      decoration: BoxDecoration(
        color: t.colorScheme.surfaceContainer,
        border: Border(top: BorderSide(color: t.dividerColor)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (problems.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  problems.length == 1
                      ? problems.first
                      : l.moreProblems(problems.first, problems.length - 1),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: t.colorScheme.error, fontSize: 13),
                ),
              ),
            ),
          if (_busy) const Padding(padding: EdgeInsets.only(bottom: 8), child: LinearProgressIndicator()),
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.youPayNow, style: t.textTheme.labelSmall),
                Text(ugx(pay),
                    style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              ]),
            ),
            const SizedBox(width: 12),
            // Long translations wrap onto two lines instead of spilling off.
            Flexible(
              flex: 2,
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                // Once only: uploading the pictures takes a moment.
                onPressed: problems.isEmpty && !_busy ? _create : null,
                child: Text(pay == 0 ? l.create : l.lockAndCreate,
                    textAlign: TextAlign.center, maxLines: 2),
              ),
            ),
          ]),
        ]),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.createTitle)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: form),
      ),
      bottomNavigationBar: bottom,
    );
  }

  Widget _num2(TextEditingController c, String label, {String? prefix}) => TextField(
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
            labelText: label, prefixText: prefix, border: const OutlineInputBorder()),
        onChanged: (_) => _sync(),
      );

  Widget _money(ThemeData t) {
    final l = context.l;
    final lo = d.minPlayers.clamp(1, 100000), hi = max(d.maxPlayers, lo + 1);
    final players = _whatIf.clamp(lo.toDouble(), hi.toDouble());
    final m = moneySummary(players: players.round(), fee: d.feeUgx, pool: d.poolUgx);
    final prizes = prizeAmounts(d.poolUgx, d.percents);
    Widget line(String a, String b, {bool bold = false, Color? colour}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [
            Expanded(child: Text(a)),
            Text(b, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500, color: colour)),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: _num2(_min, l.minPlayers)),
        const SizedBox(width: 12),
        Expanded(child: _num2(_max, l.maxPlayers)),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _num2(_fee, l.entryFee, prefix: 'UGX ')),
        const SizedBox(width: 12),
        Expanded(child: _num2(_pool, l.prizePool, prefix: 'UGX ')),
      ]),
      if (d.poolUgx > 0 || d.feeUgx > 0) ...[
      const SizedBox(height: 12),
      Row(children: [
        Flexible(child: Text(l.winnerSplit, style: t.textTheme.labelLarge)),
        InfoTip(title: l.winnerSplit, text: l.winnerSplitInfo),
      ]),
      Wrap(spacing: 8, children: [
        for (final s in splitPresets.keys)
          ChoiceChip(
            label: Text(splitName(l, s)),
            selected: d.split == s,
            onSelected: (_) => setState(() => d.split = s),
          ),
      ]),
      const SizedBox(height: 6),
      Text(
          [for (var i = 0; i < prizes.length; i++) '${placeLabel(l, i + 1)} ${ugx(prizes[i])}']
              .join('  ·  '),
          style: t.textTheme.bodySmall),
      const Divider(height: 28),
      Row(children: [
        Expanded(
            child: Text(l.whatIf,
                style: t.textTheme.labelLarge)),
        InfoTip(title: l.whatIfTitle, text: l.whatIfInfo),
      ]),
      Slider(
        min: lo.toDouble(),
        max: hi.toDouble(),
        value: players,
        onChanged: (v) => setState(() => _whatIf = v),
      ),
      line(l.players, '${players.round()}', bold: true),
      line(l.feesCollected, ugx(m.collected)),
      line(l.poolYouLocked, '-${ugx(d.poolUgx)}'),
      line(l.platformShare(platformCutPercent), '-${ugx(m.platformCut)}'),
      const Divider(),
      line(l.youEndWith, ugx(m.hostResult),
          bold: true,
          colour: m.hostResult < 0 ? t.colorScheme.error : null),
      if (m.breakEvenPlayers != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
              l.breakEven(m.breakEvenPlayers!),
              style: t.textTheme.bodySmall),
        ),
      ],
    ]);
  }

  Widget _advert(ThemeData t, bool owner) {
    final l = context.l, ad = d.advert;
    final on = ad.mode != SponsorMode.none;
    final sponsor = Sponsor.preview(ad, placeholder: l.adBrand);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      RadioGroup<bool>(
        groupValue: on,
        onChanged: (v) => v == true ? _design() : setState(() => d.advert.mode = SponsorMode.none),
        child: Column(children: [
          RadioListTile<bool>(
              value: false,
              contentPadding: EdgeInsets.zero,
              title: Text(l.adPlain),
              subtitle: Text(l.adPlainSub)),
          RadioListTile<bool>(
              value: true,
              contentPadding: EdgeInsets.zero,
              title: Text(l.adWith),
              subtitle: Text(l.adWithSub(ugx(owner ? 0 : themeFeeUgx)))),
        ]),
      ),
      if (sponsor != null) ...[
        const SizedBox(height: 10),
        BrandStrips(sponsor.brands),
        const SizedBox(height: 10),
        OutlinedButton.icon(
            onPressed: _design, icon: const Icon(Icons.brush_outlined, size: 18), label: Text(l.adDesign)),
        if (!owner) ...[
          const SizedBox(height: 10),
          Text(l.adCost(ugx(d.sponsorFee)), style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(l.adRules, style: t.textTheme.bodySmall),
        ],
      ],
    ]);
  }
}
