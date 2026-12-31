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

  /// The game this lesson teaches.
  VariantRules get rules => steps.first.rules;
}

/// Makes the steps of one game. Positions are drawn on 8x8 with the dark
/// corner on the left; bigger boards get empty rows and columns after them,
/// and mirrored boards (Italian, Spanish) turn the drawing around.
class _Course {
  final VariantRules r;
  const _Course(this.r);

  int _at(int row, int col) => row * r.size + (r.mirrored ? 7 - col : col);

  List<String> _fit(List<String> rows) => [
        for (var i = 0; i < r.size; i++)
          if (i >= rows.length)
            '.' * r.size
          else
            (r.mirrored ? rows[i].split('').reversed.join() : rows[i]).padRight(r.size, '.')
      ];

  LessonStep step(String Function(L l) text, List<String> rows, Goal goal,
          {(int, int)? reach, int take = 1, List<List<(int, int)>> line = const []}) =>
      LessonStep(text, r, _fit(rows), goal,
          squares: {if (reach case (final a, final b)) _at(a, b)},
          minCaptures: take,
          line: [
            for (final move in line) [for (final (a, b) in move) _at(a, b)]
          ]);

  // English keeps the plain names: they are the ones already in the saves
  // of players who finished the first lessons.
  Lesson lesson(String id, String Function(L l) title, List<LessonStep> steps) =>
      Lesson(r.id == 'english' ? id : '${r.id}-$id', title, steps);
}

final _courses = <String, List<Lesson>>{};

/// The course of one game, from the first move to the first tactic. It is
/// made from the same rules the game plays by, so a lesson never teaches
/// something this game does not do. Every step is checked by a test.
List<Lesson> lessonsFor(VariantRules r) =>
    _courses.putIfAbsent(r.id, () => r.allSquares ? _straight(_Course(r)) : _diagonal(_Course(r)));

List<Lesson> _diagonal(_Course c) {
  final r = c.r;
  final menBack = r.manCaptureDirs.any((d) => d.dr == 1);
  final straightToo = r.manCaptureDirs.any((d) => d.dr == 0);
  return [
    c.lesson('move', (l) => l.lsMoveTitle, [
      c.step((l) => l.lsMove1, const [
        '........', '........', '........', '........',
        '........', '..w.....',
      ], Goal.anyMove),
      c.step((l) => l.lsMove2, const [
        '........', '........', '........', '........',
        '........', '....w...',
      ], Goal.reach, reach: (4, 5)),
    ]),
    c.lesson('capture', (l) => l.lsCaptureTitle, [
      c.step((l) => l.lsCapture1, const [
        '........', '......b.', '........', '........',
        '...b....', '..w.....',
      ], Goal.capture),
      c.step((l) => l.lsCapture2, const [
        '........', '........', '........', '........',
        '...b....', '..w.....', '.....w..',
      ], Goal.capture),
      if (menBack)
        c.step((l) => l.lsCapture3, const [
          '........', '........', '........', '..w.....',
          '...b....',
        ], Goal.capture)
      else
        c.step((l) => l.lsCaptureForward, const [
          '........', '........', '...b....', '..w.....',
          '.b......',
        ], Goal.capture),
      if (straightToo)
        c.step((l) => l.lsCapture8, const [
          '........', '........', '........', '..b.....',
          '........', '..w.....',
        ], Goal.capture),
      if (!r.menCanCaptureKings)
        c.step((l) => l.lsCaptureNoKing, const [
          '........', '........', '........', '........',
          '.B.b....', '..w.....',
        ], Goal.capture),
    ]),
    c.lesson('multi', (l) => l.lsMultiTitle, [
      c.step((l) => l.lsMulti1, const [
        '........', '........', '........', '........',
        '...b....', '........', '.b......', 'w.......',
      ], Goal.capture, take: 2),
      c.step((l) => l.lsMulti2, const [
        '........', '........', '...b....', '........',
        '...b....', '........', '.b......', 'w.......',
      ], Goal.capture, take: 3),
    ]),
    c.lesson('choice', (l) => l.lsChoiceTitle, [
      if (r.priority == Priority.frisian)
        c.step((l) => l.lsHighestValue, const [
          '........', '........', '........', '....b...',
          '........', '..B.b...', '...w....',
        ], Goal.capture, take: 2)
      else
        c.step(r.priority == Priority.none ? (l) => l.lsChoiceFree : (l) => l.lsMostRule,
            _oneOrTwo, Goal.capture, take: 2),
      if (r.priority == Priority.spanish)
        c.step((l) => l.lsMostKings, const [
          '........', '........', '........', '........',
          '.b.B....', '..w.....',
        ], Goal.capture),
      if (r.priority == Priority.italian)
        c.step((l) => l.lsKingFirst, const [
          '........', '........', '........', '........',
          '.b...b..', '..w.W...',
        ], Goal.capture),
    ]),
    c.lesson('king', (l) => l.lsKingTitle, [
      c.step((l) => l.lsKing1, const [
        '........', '..w.....', '.......b',
      ], Goal.promote),
      if (!r.flyingKings)
        c.step((l) => l.lsKingShort, const [
          '........', '........', '...W....',
        ], Goal.reach, reach: (3, 4)),
      c.step((l) => l.lsKing2, const [
        '........', '........', '...W....', '....b...',
      ], Goal.capture),
      switch (r.midPromo) {
        MidPromo.stop => c.step((l) => l.lsPromoStop, const [
            '........', '..b.b...', '.w......',
          ], Goal.promote),
        MidPromo.asMan => c.step((l) => l.lsPromoAsMan, const [
            '........', '..b.b...', '.w......',
          ], Goal.capture, take: 2),
        MidPromo.asKing => c.step((l) => l.lsPromoAsKing, const [
            '........', '..b.....', '.w...b..',
          ], Goal.capture, take: 2),
      },
    ]),
    if (r.flyingKings)
      c.lesson('flying', (l) => l.lsFlyTitle, [
        c.step((l) => l.lsFlyRule, const [
          '........', '........', '........', '........',
          '...b....', '........', '........', 'W.......',
        ], Goal.capture),
      ]),
    c.lesson('shot', (l) => l.lsShotTitle, [
      if (straightToo)
        // Men also capture straight ahead here, so the usual one fails.
        LessonStep((l) => l.lsShot1, r, const [
          '..........', '..........', '...b...b..', '..........',
          '.....w....', 'b...w.....', '...w......', '..........',
          '..........', '..........',
        ], Goal.line, line: const [
          [45, 34],
          [23, 45],
          [54, 36, 18],
        ])
      else
        c.step((l) => l.lsShot1, const [
          '........', '........', '...b....', '..b.....',
          '.b......', 'w...w...', '........', '....w...',
        ], Goal.line, line: const [
          [(5, 4), (4, 3)], // give a man...
          [(3, 2), (5, 4)], // ...black must take it...
          [(5, 0), (3, 2), (1, 4)], // ...and you take two.
        ]),
    ]),
    c.lesson('win', (l) => l.lsWinTitle, [
      c.step((l) => l.lsWin1, const [
        '........', '........', '........', '........',
        '...b....', '..w.....',
      ], Goal.capture),
    ]),
  ];
}

/// Turkish: every square is used, and everything goes in straight lines.
List<Lesson> _straight(_Course c) => [
      c.lesson('move', (l) => l.lsMoveTitle, [
        c.step((l) => l.lsMoveStraight, const [
          '........', '........', '........', '........',
          '........', '...w....',
        ], Goal.anyMove),
        c.step((l) => l.lsMove2, const [
          '........', '........', '........', '........',
          '........', '...w....',
        ], Goal.reach, reach: (5, 4)),
      ]),
      c.lesson('capture', (l) => l.lsCaptureTitle, [
        c.step((l) => l.lsCapture1, const [
          '........', '......b.', '........', '........',
          '...b....', '...w....',
        ], Goal.capture),
        c.step((l) => l.lsCapture2, const [
          '........', '........', '........', '........',
          '...b....', '...w....', '......w.',
        ], Goal.capture),
        c.step((l) => l.lsCaptureSide, const [
          '........', '........', '........', '........',
          '........', '..wb....', '..b.....',
        ], Goal.capture),
      ]),
      c.lesson('multi', (l) => l.lsMultiTitle, [
        c.step((l) => l.lsMulti1, const [
          '........', '........', '........', '........',
          '........', '..b.....', 'wb......', '........',
        ], Goal.capture, take: 2),
        c.step((l) => l.lsMulti2, const [
          '........', '........', '...b....', '..b.....',
          '........', '..b.....', '..w.....',
        ], Goal.capture, take: 3),
      ]),
      c.lesson('choice', (l) => l.lsChoiceTitle, [
        c.step((l) => l.lsMostRule, const [
          '........', '........', '...b....', '........',
          '...b....', '...wb...',
        ], Goal.capture, take: 2),
      ]),
      c.lesson('king', (l) => l.lsKingTitle, [
        c.step((l) => l.lsKing1, const [
          '........', '..w.....', '.......b',
        ], Goal.promote),
        c.step((l) => l.lsKing2, const [
          '........', '........', '...W....', '...b....',
        ], Goal.capture),
        c.step((l) => l.lsPromoAsKing, const [
          '......b.', '..b.....', '..w.....',
        ], Goal.capture, take: 2),
      ]),
      c.lesson('flying', (l) => l.lsFlyTitle, [
        c.step((l) => l.lsFlyRule, const [
          '........', '........', '........', '...b....',
          '........', '........', '........', '...W....',
        ], Goal.capture),
      ]),
      c.lesson('shot', (l) => l.lsShotTitle, [
        c.step((l) => l.lsShot1, const [
          '........', '........', 'b......b', '........',
          'w.b.....', 'w.......', 'w.......',
        ], Goal.line, line: const [
          [(4, 0), (4, 1)],
          [(4, 2), (4, 0)],
          [(5, 0), (3, 0), (1, 0)],
        ]),
      ]),
      c.lesson('win', (l) => l.lsWinTitle, [
        c.step((l) => l.lsWin1, const [
          '........', '........', '........', '........',
          '...b....', '...w....',
        ], Goal.capture),
      ]),
    ];

/// One man, two captures: one takes a single piece, the other two.
const _oneOrTwo = [
  '........', '........', '........', '....b...',
  '........', '..b.b...', '...w....',
];
