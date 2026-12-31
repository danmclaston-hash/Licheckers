import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../board_view.dart';
import '../i18n.dart';
import '../lessons/lesson_screen.dart';
import '../puzzles/puzzle_screen.dart';
import '../puzzles/puzzle_store.dart';
import '../settings.dart';
import 'home.dart';
import 'play_home.dart';
import 'variant_pill.dart';

/// Learn: the daily puzzle, puzzle practice and step-by-step lessons of the
/// chosen game, and the rules of every variant. Everything works offline.
class LearnScreen extends ConsumerWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final s = ref.watch(settingsProvider);
    final p = ref.watch(puzzleProgressProvider);
    final doneToday = p.dailyDone == dayKey(DateTime.now());
    final t = Theme.of(context);
    void open(bool daily) => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => PuzzleScreen(variant: s.variant, daily: daily)));
    final rules = PlayHome.variantOf(s.variant);
    return PageBody(title: l.navLearn, children: [
      VariantPill(rules),
      const SizedBox(height: 12),
      Card(
        color: t.colorScheme.primaryContainer,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Icon(doneToday ? Icons.check_circle : Icons.extension,
              size: 36, color: t.colorScheme.onPrimaryContainer),
          title: Text(l.dailyPuzzle,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(doneToday ? l.dailyDone : l.dailySub),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => open(true),
        ),
      ),
      Card(
        child: ListTile(
          leading: const Icon(Icons.psychology_alt_outlined),
          title: Text(l.puzzles),
          subtitle: Text(l.puzzlesSub(p.rating.toString(), p.solved.length)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => open(false),
        ),
      ),
      const SizedBox(height: 16),
      Text(l.lessons, style: t.textTheme.titleMedium),
      const SizedBox(height: 8),
      LessonList(rules: rules),
      const SizedBox(height: 16),
      Text(l.rulesTitle, style: t.textTheme.titleMedium),
      const SizedBox(height: 8),
      const VariantList(),
    ]);
  }
}

/// The 9 variants; tap one to read its rules. Used in Learn and in Settings.
class VariantList extends StatelessWidget {
  const VariantList({super.key});

  @override
  Widget build(BuildContext context) => Column(children: [
        for (final v in Variants.all)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                title: Text(variantName(context.l, v.id),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(tagline(context.l, v)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => VariantRulesScreen(rules: v))),
              ),
            ),
          ),
      ]);
}

class VariantRulesScreen extends ConsumerWidget {
  final VariantRules rules;
  const VariantRulesScreen({super.key, required this.rules});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final t = Theme.of(context);
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(variantName(l, rules.id))),
      body: PageBody(title: l.howToPlay, children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: BoardView(
              position: Position.initial(rules),
              theme: s.shownBoard,
              style: s.shownPieces, view3d: s.shown3d,
              squareNames: s.squareNames,
            ),
          ),
        ),
        const SizedBox(height: 20),
        for (final (i, line) in describeRules(l, rules).indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 28,
                child: Text('${i + 1}.',
                    style: t.textTheme.bodyMedium?.copyWith(
                        color: t.colorScheme.primary,
                        fontWeight: FontWeight.w700)),
              ),
              Expanded(child: Text(line)),
            ]),
          ),
      ]),
    );
  }
}
