import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../board_view.dart';
import '../game_archive.dart';
import '../game_controller.dart';
import '../i18n.dart';
import '../online/online_screens.dart';
import '../puzzles/puzzle_screen.dart';
import '../puzzles/puzzle_store.dart';
import '../settings.dart';
import '../theme.dart';
import '../top_bar.dart';
import '../widgets.dart';
import '../tournament/tournament_detail_screen.dart';
import '../tournament/tournament_store.dart';
import '../tournament/widgets.dart';
import 'game_screen.dart';
import 'games_screen.dart';
import 'home.dart';
import 'play_setup.dart';

/// The Play page. The ways to play are grouped by kind, biggest first:
/// online (when the game server is on), against the computer, and on one
/// device. Beside them: the daily puzzle on a real board, the next
/// tournament and your last games. Phones get one column; wider screens
/// get two or three, so the whole screen is used.
class PlayHome extends ConsumerWidget {
  const PlayHome({super.key});

  // Bot levels behind the quick buttons.
  static const easy = 3, medium = 8, hard = 13;

  static VariantRules variantOf(String id) =>
      Variants.all.firstWhere((v) => v.id == id, orElse: () => Variants.english);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final rules = variantOf(ref.watch(settingsProvider).variant);

    final play = <Widget>[
      _VariantPill(rules),
      const SizedBox(height: 12),
      OnlineSection(variant: rules.id),
      _ComputerCard(rules: rules),
      const SizedBox(height: 12),
      _SameDeviceCard(rules: rules),
    ];
    const side = <Widget>[
      _PracticeCard(),
      NextTournamentCard(),
      RecentGames(),
    ];

    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      if (w < 760) {
        return PageBody(title: l.appTitle, brand: true, children: [
          ...play,
          const SizedBox(height: 12),
          const DailyPuzzleCard(),
          const SizedBox(height: 12),
          ...side,
        ]);
      }
      Widget column(List<Widget> c) =>
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: c);
      final three = w >= 1180;
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: three ? 1440 : 1040),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            children: [
              TopBar(title: l.appTitle, brand: true),
              const SizedBox(height: 16),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: three ? 400 : null, child: three ? column(play) : null),
                if (!three) Expanded(child: column(play)),
                const SizedBox(width: 20),
                // Three columns: the puzzle board gets the middle, big.
                if (three)
                  const Expanded(child: DailyPuzzleCard(big: true))
                else
                  Expanded(
                      child: column(
                          [const DailyPuzzleCard(), const SizedBox(height: 12), ...side])),
                if (three) ...[
                  const SizedBox(width: 20),
                  SizedBox(width: 340, child: column(side)),
                ],
              ]),
            ],
          ),
        ),
      );
    });
  }
}

void _startLocal(BuildContext context, WidgetRef ref, VariantRules rules, BotProfile? bot,
    {TimeControl? clock}) {
  final side = Random().nextBool() ? white : black; // fair: random colour
  ref.read(gameProvider).start(GameSetup(rules, bot, side, clock: clock));
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const GameScreen()));
}

/// Play the computer: three levels, one tap each. More in "Custom".
class _ComputerCard extends ConsumerWidget {
  final VariantRules rules;
  const _ComputerCard({required this.rules});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    BotProfile bot(int level) => bots[level - 1];
    Widget level(String label, int n) => ChoiceTile(
          label: label,
          sub: bot(n).name,
          onTap: () => _startLocal(context, ref, rules, bot(n)),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          CardHeading(
            icon: Icons.smart_toy_outlined,
            title: l.computer,
            trailing: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const PlaySetupScreen())),
              icon: const Icon(Icons.tune, size: 18),
              label: Text(l.customTile, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
          const SizedBox(height: 12),
          ChoiceGrid(children: [
            level(l.quickEasy, PlayHome.easy),
            level(l.quickMedium, PlayHome.medium),
            level(l.quickHard, PlayHome.hard),
          ]),
        ]),
      ),
    );
  }
}

/// Two people on one phone or computer, with or without a clock.
class _SameDeviceCard extends ConsumerWidget {
  final VariantRules rules;
  const _SameDeviceCard({required this.rules});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          CardHeading(icon: Icons.people_outline, title: l.twoPlayers, sub: l.twoPlayersSub),
          const SizedBox(height: 12),
          ChoiceGrid(columns: 2, children: [
            ChoiceTile(label: l.noClock, onTap: () => _startLocal(context, ref, rules, null)),
            ChoiceTile(
                label: '5+3',
                sub: l.clock_blitz,
                onTap: () =>
                    _startLocal(context, ref, rules, null, clock: const TimeControl(5, 3))),
          ]),
        ]),
      ),
    );
  }
}

/// Puzzle practice at your level: your puzzle rating and how many solved.
class _PracticeCard extends ConsumerWidget {
  const _PracticeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final variant = ref.watch(settingsProvider).variant;
    final p = ref.watch(puzzleProgressProvider);
    void open() => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => PuzzleScreen(variant: variant)));
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: CardHeading(
              icon: Icons.psychology_alt_outlined,
              title: l.puzzles,
              sub: l.puzzlesSub(p.rating.toString(), p.solved.length),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
        ),
      ),
    );
  }
}

/// Today's puzzle on a real board. Tap to solve it. [big] fills the middle
/// column on wide screens.
class DailyPuzzleCard extends ConsumerWidget {
  final bool big;
  const DailyPuzzleCard({super.key, this.big = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final t = Theme.of(context);
    final s = ref.watch(settingsProvider);
    final all = ref.watch(puzzlesProvider(s.variant)).value ?? const [];
    final z = dailyPuzzle(all, DateTime.now());
    if (z == null) return const SizedBox.shrink();
    final done = ref.watch(puzzleProgressProvider).dailyDone == dayKey(DateTime.now());
    void open() => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => PuzzleScreen(variant: s.variant, daily: true)));
    final board = BoardView(
      position: z.position,
      theme: boardThemeById(s.boardTheme),
      style: pieceStyleById(s.pieceStyle),
      squareNames: SquareNames.off,
      // Seen from the side that must find the moves.
      flipped: z.turn == black,
      onTap: (_) => open(),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            CardHeading(
              icon: done ? Icons.check_circle_outline : Icons.extension_outlined,
              colour: t.colorScheme.secondary,
              title: l.dailyPuzzle,
              sub: done
                  ? l.dailyDone
                  : '${l.puzzleRating('${z.rating}')} · ${l.toMove(z.turn == white ? l.white : l.black)}',
            ),
            const SizedBox(height: 12),
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: big ? 620 : 420),
                child: ClipRRect(borderRadius: BorderRadius.circular(10), child: board),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: open,
              icon: Icon(done ? Icons.replay : Icons.play_arrow_rounded),
              label: Text(done ? l.nextPuzzle : l.solvePuzzle),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Shows the chosen variant; tap to pick another (remembered next time).
class _VariantPill extends ConsumerWidget {
  final VariantRules rules;
  const _VariantPill(this.rules);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final t = Theme.of(context);
    return Material(
      color: t.colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: t.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (sheet) => SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * .8),
              child: ListView(shrinkWrap: true, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text(l.chooseVariant, style: t.textTheme.titleMedium),
                ),
                for (final v in Variants.all)
                  ListTile(
                    title: Text(variantName(l, v.id),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(tagline(l, v)),
                    trailing: v.id == rules.id
                        ? Icon(Icons.check, color: t.colorScheme.primary)
                        : null,
                    onTap: () {
                      ref
                          .read(settingsProvider.notifier)
                          .change((x) => x.copyWith(variant: v.id));
                      Navigator.pop(sheet);
                    },
                  ),
              ]),
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            Icon(Icons.grid_on, color: t.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(variantName(l, rules.id),
                    style: t.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                Text(tagline(l, rules),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.bodySmall
                        ?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ]),
            ),
            const Icon(Icons.expand_more),
          ]),
        ),
      ),
    );
  }
}

/// The soonest tournament that has not finished, with its live countdown.
class NextTournamentCard extends ConsumerWidget {
  const NextTournamentCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final t = Theme.of(context);
    final now = DateTime.now();
    final open = [
      for (final x in ref.watch(tournamentsProvider))
        if (x.d.end.isAfter(now)) x
    ]..sort((a, b) => a.d.start.compareTo(b.d.start));
    if (open.isEmpty) return const SizedBox.shrink();
    final x = open.first;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => TournamentDetailScreen(id: x.id))),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: CardHeading(
              icon: Icons.emoji_events_outlined,
              colour: t.colorScheme.secondary,
              title: x.d.name,
              sub: '${l.nextTournament} · ${clockText(l, x.d)}',
              trailing: Countdown(
                start: x.d.start,
                end: x.d.end,
                style: t.textTheme.labelLarge?.copyWith(
                    color: t.colorScheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Your last three games, one tap from a review.
class RecentGames extends ConsumerWidget {
  const RecentGames({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final games = ref.watch(archiveProvider);
    if (games.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(
            child: Text(l.recentGames,
                style: Theme.of(context).textTheme.titleMedium)),
        TextButton(
          onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const GamesScreen())),
          child: Text(l.seeAll),
        ),
      ]),
      for (final g in games.take(3)) GameTile(game: g),
    ]);
  }
}
