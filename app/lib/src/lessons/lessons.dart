import 'package:checkers_core/checkers_core.dart';

import '../i18n.dart';

/// What the learner must do in a lesson step.
enum Goal {
  /// Any legal move.
  anyMove,

  /// Move a piece onto one of the marked squares.
  reach,

  /// Capture at least [LessonStep.minCaptures] pieces in one move.
  capture,

  /// Make a king.
  promote,

  /// Play the moves of [LessonStep.line]; the lesson answers in between.
  line,
}

class LessonStep {
  final String Function(L l) text;
  final VariantRules rules;
  final List<String> rows;
  final Goal goal;
  final Set<int> squares;
  final int minCaptures;

  /// For [Goal.line]: [from, landing squares] for each move, yours first.
  final List<List<int>> line;
  const LessonStep(
    this.text,
    this.rules,
    this.rows,
    this.goal, {
    this.squares = const {},
    this.minCaptures = 1,
    this.line = const [],
  });

  /// Lessons always start with white to move (the learner's side).
  Position get position => Position.fromRows(rules, rows, white);

  /// Does the learner's move [m] reach this step's goal?
  bool done(Move m) => switch (goal) {
        Goal.anyMove => true,
        Goal.reach => squares.contains(m.to),
        Goal.capture => m.captured.length >= minCaptures,
        Goal.promote => m.promote,
        Goal.line => false, // checked step by step by the trainer
      };
}

class Lesson {
  final String id;
  final String Function(L l) title;
  final List<LessonStep> steps;
  const Lesson(this.id, this.title, this.steps);
}

int _sq(int size, int row, int col) => row * size + col;

final _r = Variants.standard;
const _i = Variants.international;

/// The course, from the first move to the first tactic. Every position is
/// checked by a test, so a lesson can never ask for something impossible.
final List<Lesson> lessons = [
  Lesson('move', (l) => l.lsMoveTitle, [
    LessonStep((l) => l.lsMove1, _r, const [
      '........', '........', '........', '........',
      '........', '..w.....', '........', '........',
    ], Goal.anyMove),
    LessonStep((l) => l.lsMove2, _r, const [
      '........', '........', '........', '........',
      '........', '....w...', '........', '........',
    ], Goal.reach, squares: {_sq(8, 4, 5)}),
  ]),
  Lesson('capture', (l) => l.lsCaptureTitle, [
    LessonStep((l) => l.lsCapture1, _r, const [
      '........', '......b.', '........', '........',
      '...b....', '..w.....', '........', '........',
    ], Goal.capture),
    LessonStep((l) => l.lsCapture2, _r, const [
      '........', '........', '........', '........',
      '...b....', '..w.....', '.....w..', '........',
    ], Goal.capture),
    LessonStep((l) => l.lsCapture3, _r, const [
      '........', '........', '........', '..w.....',
      '...b....', '........', '........', '........',
    ], Goal.capture),
  ]),
  Lesson('multi', (l) => l.lsMultiTitle, [
    LessonStep((l) => l.lsMulti1, _r, const [
      '........', '........', '........', '........',
      '...b....', '........', '.b......', 'w.......',
    ], Goal.capture, minCaptures: 2),
    LessonStep((l) => l.lsMulti2, _r, const [
      '........', '........', '...b....', '........',
      '...b....', '........', '.b......', 'w.......',
    ], Goal.capture, minCaptures: 3),
  ]),
  Lesson('king', (l) => l.lsKingTitle, [
    LessonStep((l) => l.lsKing1, _r, const [
      '........', '..w.....', '.......b', '........',
      '........', '........', '........', '........',
    ], Goal.promote),
    LessonStep((l) => l.lsKing2, _r, const [
      '........', '........', '...W....', '....b...',
      '........', '........', '........', '........',
    ], Goal.capture),
  ]),
  Lesson('flying', (l) => l.lsFlyTitle, [
    LessonStep((l) => l.lsFly1, _i, const [
      '..........', '..........', '..........', '..........',
      '..........', '....b.....', '..........', '..........',
      '..........', 'W.........',
    ], Goal.capture),
    LessonStep((l) => l.lsMost1, _i, const [
      '..........', '..........', '..........', '....b.....',
      '..........', '..b.b.....', '...w......', '..........',
      '..........', '..........',
    ], Goal.capture, minCaptures: 2),
  ]),
  Lesson('shot', (l) => l.lsShotTitle, [
    LessonStep((l) => l.lsShot1, _r, const [
      '........', '........', '...b....', '..b.....',
      '.b......', 'w...w...', '.......w', '........',
    ], Goal.line, line: const [
      [44, 35], // give a man...
      [26, 44], // ...black must take it...
      [40, 26, 12], // ...and you take two.
    ]),
  ]),
  Lesson('win', (l) => l.lsWinTitle, [
    LessonStep((l) => l.lsWin1, _r, const [
      '........', '........', '........', '........',
      '...b....', '..w.....', '........', '........',
    ], Goal.capture),
  ]),
];
