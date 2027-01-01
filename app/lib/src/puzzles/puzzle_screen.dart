import 'dart:async';

import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../board_view.dart';
import '../i18n.dart';
import '../places.dart';
import '../settings.dart';
import '../sounds.dart';
import '../game_controller.dart' show GameSound;
import '../trainer.dart';
import 'puzzle_store.dart';

enum PuzzleState { playing, wrong, solved, shown }

/// One puzzle being solved. Your moves must follow the solution line; the
/// trainer plays the opponent's answers.
class PuzzleTrainer extends Trainer {
  final Puzzle puzzle;
  PuzzleState state = PuzzleState.playing;

  /// Index of the next step of the line.
  int step = 0;

  /// The player made a mistake at least once (only the first try counts).
  bool missed = false;

  /// Called once when the puzzle is decided: solved on the first try or not.
  final void Function(bool solvedFirstTry)? onDecided;
  bool _decided = false;

  PuzzleTrainer(this.puzzle, {this.onDecided}) {
    reset(puzzle.position);
  }

  /// The move the player should make now (for the hint arrow).
  Move? get hint => state == PuzzleState.playing && step < puzzle.line.length
      ? game.legal
          .where((m) => moveMatches(m, puzzle.line[step]))
          .firstOrNull
      : null;

  void _decide(bool ok) {
    if (_decided) return;
    _decided = true;
    onDecided?.call(ok);
  }

  @override
  void onPlayed(Move m) {
    if (!moveMatches(m, puzzle.line[step])) {
      missed = true;
      state = PuzzleState.wrong;
      locked = true;
      _decide(false);
      changed();
      return;
    }
    step++;
    if (step >= puzzle.line.length) {
      state = PuzzleState.solved;
      locked = true;
      _decide(!missed);
      changed();
      return;
    }
    final reply = game.legal.firstWhere((x) => moveMatches(x, puzzle.line[step]));
    step++;
    unawaited(answer(reply));
  }

  /// Take back the wrong move and try again.
  void retry() {
    final keep = game.moves.take(game.moves.length - 1).toList();
    reset(puzzle.position);
    for (final m in keep) {
      play(m);
    }
    state = PuzzleState.playing;
    changed();
  }

  /// Show the whole solution, move by move.
  Future<void> showSolution() async {
    _decide(false);
    reset(puzzle.position);
    state = PuzzleState.shown;
    locked = true;
    changed();
    for (final s in puzzle.line) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      final m = game.legal.where((x) => moveMatches(x, s)).firstOrNull;
      if (m == null) return;
      play(m);
    }
  }
}

/// Puzzles: the daily puzzle, then practice at your level.
class PuzzleScreen extends ConsumerStatefulWidget {
  final String variant;
  final bool daily;
  const PuzzleScreen({super.key, required this.variant, this.daily = false});

  @override
  ConsumerState<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends ConsumerState<PuzzleScreen> {
  PuzzleTrainer? _t;
  late bool _daily = widget.daily;
  int? _delta;
  bool _hint = false;

  @override
  void dispose() {
    _t?.dispose();
    super.dispose();
  }

  void _load(List<Puzzle> all) {
    final progress = ref.read(puzzleProgressProvider);
    final z = _daily
        ? dailyPuzzle(all, DateTime.now())
        : nextPuzzle(all, progress, skip: _t?.puzzle.id);
    _t?.dispose();
    _delta = null;
    _hint = false;
    _t = z == null
        ? null
        : PuzzleTrainer(z, onDecided: (ok) {
            Sounds.instance.play(ok ? GameSound.king : GameSound.end);
            final d = ref
                .read(puzzleProgressProvider.notifier)
                .record(z, solved: ok, daily: _daily);
            if (mounted) setState(() => _delta = d);
          });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final all = ref.watch(puzzlesProvider(widget.variant));
    return Scaffold(
      appBar: AppBar(
          title: Text(_daily ? l.dailyPuzzle : l.puzzles),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(18),
            child: Text(variantName(l, widget.variant),
                style: Theme.of(context).textTheme.bodySmall),
          )),
      body: all.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l.noPuzzles)),
        data: (list) {
          if (list.isEmpty) return Center(child: Text(l.noPuzzles));
          if (_t == null) _load(list);
          final t = _t!;
          return ListenableBuilder(
              listenable: t, builder: (context, _) => _body(context, t, list));
        },
      ),
    );
  }

  Widget _body(BuildContext context, PuzzleTrainer t, List<Puzzle> all) {
    final l = context.l;
    final s = ref.watch(settingsProvider);
    final p = ref.watch(puzzleProgressProvider);
    final theme = Theme.of(context);
    final z = t.puzzle;
    final side = z.turn == white ? l.white : l.black;

    final (String msg, Color? color) = switch (t.state) {
      PuzzleState.playing => (
          t.step == 0 ? l.findBest(side) : l.keepGoing,
          null
        ),
      PuzzleState.wrong => (l.notBest, theme.colorScheme.error),
      PuzzleState.solved => (l.solved, const Color(0xFF2E9E52)),
      PuzzleState.shown => (l.solutionShown, null),
    };

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Wrap(spacing: 8, runSpacing: 4, children: [
            Chip(label: Text(l.puzzleRating(p.rating.toString()))),
            Chip(label: Text(l.streak(p.streak))),
            Chip(
                avatar: const Icon(Icons.signal_cellular_alt, size: 16),
                label: Text(l.puzzleLevel(z.rating))),
          ]),
          const SizedBox(height: 8),
          OnTable(
            place: s.shownPlace,
            beat: t.moveSerial,
            child: BoardView(
            position: t.game.position,
            previous: t.prevPosition,
            lastMove: t.lastMove,
            moveSerial: t.moveSerial,
            flipped: z.turn == black,
            theme: s.shownBoard,
            style: s.shownPieces, view3d: s.shown3d,
            animMs: s.shownAnimMs,
            squareNames: s.squareNames,
            selected: t.selected,
            targets: s.showLegalMoves || t.choosingWay ? t.targets : const {},
            mustMove: s.showLegalMoves ? t.mustMove : const {},
            arrow: _hint ? t.hint : null,
            onTap: t.state == PuzzleState.playing ? t.tap : null,
            onGrab: t.state == PuzzleState.playing ? t.grab : null,
            onDrop: t.state == PuzzleState.playing ? t.drop : null,
            onDragCancel: t.cancelDrag,
            route: t.route,
          ),
          ),
          const SizedBox(height: 12),
          Text(msg,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.w700)),
          if (_delta != null && _delta != 0)
            Text(
              _delta! > 0 ? '+$_delta' : '$_delta',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                  color: _delta! > 0
                      ? const Color(0xFF2E9E52)
                      : theme.colorScheme.error),
            ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (t.state == PuzzleState.playing)
                OutlinedButton.icon(
                  onPressed: () => setState(() => _hint = true),
                  icon: const Icon(Icons.lightbulb_outline),
                  label: Text(l.hint),
                ),
              if (t.state == PuzzleState.wrong)
                FilledButton.tonalIcon(
                  onPressed: t.retry,
                  icon: const Icon(Icons.undo),
                  label: Text(l.tryAgain),
                ),
              if (t.state == PuzzleState.wrong || t.state == PuzzleState.playing)
                OutlinedButton.icon(
                  onPressed: t.showSolution,
                  icon: const Icon(Icons.visibility_outlined),
                  label: Text(l.showSolution),
                ),
              if (t.state == PuzzleState.solved || t.state == PuzzleState.shown)
                FilledButton.icon(
                  onPressed: () => setState(() {
                    _daily = false;
                    _load(all);
                  }),
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(l.nextPuzzle),
                ),
            ],
          ),
        ]),
      ),
    );
  }
}
