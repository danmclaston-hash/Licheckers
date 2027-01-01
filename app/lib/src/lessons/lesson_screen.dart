import 'dart:async';
import 'dart:convert';

import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart' show moveMatches;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../board_view.dart';
import '../game_controller.dart' show GameSound;
import '../i18n.dart';
import '../places.dart';
import '../settings.dart';
import '../sounds.dart';
import '../trainer.dart';
import 'lessons.dart';

/// Lessons you have finished, kept on this device (and in the account).
class LessonProgress extends Notifier<Set<String>> {
  static const _key = 'lessons.v1';
  @override
  Set<String> build() {
    final raw = ref.read(prefsProvider).getString(_key);
    if (raw == null) return const {};
    try {
      return {for (final s in jsonDecode(raw) as List) s as String};
    } catch (_) {
      return const {};
    }
  }

  void finish(String id) => replace({...state, id});

  void replace(Set<String> done) {
    state = done;
    ref.read(prefsProvider).setString(_key, jsonEncode(state.toList()));
  }
}

final lessonProgressProvider =
    NotifierProvider<LessonProgress, Set<String>>(LessonProgress.new);

enum LessonState { trying, wrong, done }

class LessonTrainer extends Trainer {
  final LessonStep step;
  LessonState state = LessonState.trying;
  int _lineAt = 0;
  final void Function(bool ok)? onResult;
  LessonTrainer(this.step, {this.onResult}) {
    reset(step.position);
  }

  @override
  void onPlayed(Move m) {
    if (step.goal != Goal.line) {
      state = step.done(m) ? LessonState.done : LessonState.wrong;
      locked = true;
      onResult?.call(state == LessonState.done);
      changed();
      return;
    }
    if (!moveMatches(m, step.line[_lineAt])) {
      state = LessonState.wrong;
      locked = true;
      onResult?.call(false);
      changed();
      return;
    }
    _lineAt++;
    if (_lineAt >= step.line.length) {
      state = LessonState.done;
      locked = true;
      onResult?.call(true);
      changed();
      return;
    }
    final reply = game.legal.firstWhere((x) => moveMatches(x, step.line[_lineAt]));
    _lineAt++;
    unawaited(answer(reply, delayMs: 600));
  }

  void retry() {
    _lineAt = 0;
    state = LessonState.trying;
    reset(step.position);
  }
}

class LessonScreen extends ConsumerStatefulWidget {
  final Lesson lesson;
  const LessonScreen({super.key, required this.lesson});

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  int _i = 0;
  late LessonTrainer _t = _make();

  LessonTrainer _make() => LessonTrainer(widget.lesson.steps[_i], onResult: (ok) {
        Sounds.instance.play(ok ? GameSound.king : GameSound.capture);
      });

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  void _next() {
    if (_i + 1 >= widget.lesson.steps.length) {
      ref.read(lessonProgressProvider.notifier).finish(widget.lesson.id);
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _t.dispose();
      _i++;
      _t = _make();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = ref.watch(settingsProvider);
    final theme = Theme.of(context);
    final steps = widget.lesson.steps;
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.lesson.title(l), overflow: TextOverflow.ellipsis),
          Text(variantName(l, widget.lesson.rules.id), style: theme.textTheme.bodySmall),
        ]),
      ),
      body: ListenableBuilder(
        listenable: _t,
        builder: (context, _) {
          final st = _t.step;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                LinearProgressIndicator(value: (_i + 1) / steps.length),
                const SizedBox(height: 6),
                Text(l.stepOf(_i + 1, steps.length),
                    style: theme.textTheme.bodySmall),
                const SizedBox(height: 10),
                Text(st.text(l), style: theme.textTheme.bodyLarge),
                const SizedBox(height: 12),
                OnTable(
            place: s.shownPlace,
            beat: _t.moveSerial,
            child: BoardView(
                  position: _t.game.position,
                  previous: _t.prevPosition,
                  lastMove: _t.lastMove,
                  moveSerial: _t.moveSerial,
                  theme: s.shownBoard,
                  style: s.shownPieces, view3d: s.shown3d,
                  animMs: s.shownAnimMs,
                  squareNames: s.squareNames,
                  selected: _t.selected,
                  // Lessons always show where pieces can go: that is the point.
                  targets: _t.targets,
                  mustMove: _t.mustMove,
                  marked: _t.state == LessonState.trying ? st.squares : const {},
                  onTap: _t.state == LessonState.trying ? _t.tap : null,
            onGrab: _t.state == LessonState.trying ? _t.grab : null,
            onDrop: _t.state == LessonState.trying ? _t.drop : null,
            onDragCancel: _t.cancelDrag,
            route: _t.route,
                ),
          ),
                const SizedBox(height: 12),
                if (_t.state == LessonState.done)
                  Text(l.lessonWellDone,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                          color: const Color(0xFF2E9E52),
                          fontWeight: FontWeight.w700)),
                if (_t.state == LessonState.wrong)
                  Text(l.lessonNotQuite,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                if (_t.state == LessonState.wrong)
                  FilledButton.tonalIcon(
                    onPressed: _t.retry,
                    icon: const Icon(Icons.undo),
                    label: Text(l.tryAgain),
                  ),
                if (_t.state == LessonState.done)
                  FilledButton.icon(
                    onPressed: _next,
                    icon: Icon(_i + 1 >= steps.length
                        ? Icons.check
                        : Icons.arrow_forward),
                    label: Text(_i + 1 >= steps.length ? l.finish : l.next),
                  ),
              ]),
            ),
          );
        },
      ),
    );
  }
}

/// The lessons of one game, with a tick on the finished ones.
class LessonList extends ConsumerWidget {
  final VariantRules rules;
  const LessonList({super.key, required this.rules});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final done = ref.watch(lessonProgressProvider);
    return Column(children: [
      for (final (i, lesson) in lessonsFor(rules).indexed)
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: done.contains(lesson.id)
                  ? const Color(0xFF2E9E52)
                  : Theme.of(context).colorScheme.secondaryContainer,
              foregroundColor: done.contains(lesson.id) ? Colors.white : null,
              child: done.contains(lesson.id)
                  ? const Icon(Icons.check)
                  : Text('${i + 1}'),
            ),
            title: Text(lesson.title(l)),
            subtitle: Text(l.stepsCount(lesson.steps.length)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => LessonScreen(lesson: lesson))),
          ),
        ),
    ]);
  }
}
