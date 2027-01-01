import 'dart:async';
import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../board_view.dart';
import '../engine_runner.dart';
import '../i18n.dart';
import '../layout.dart';
import '../places.dart';
import '../settings.dart';

/// Open the review of a finished game.
void openReview(BuildContext context, Game game,
    {required String white, required String black, GameResult? result}) {
  // A copy, so the review never changes the game it came from.
  final copy = Game(game.rules);
  for (final m in game.moves) {
    copy.play(m);
  }
  Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ReviewScreen(
          game: copy, white: white, black: black, result: result ?? game.result)));
}

/// Reviews every move in the background, one at a time, so the screen can
/// show progress and the first results right away.
class ReviewController extends ChangeNotifier {
  final Game game;
  final List<MoveReview?> reviews;

  /// The move being looked at (index into game.moves).
  int selected;

  /// Show the position before the selected move with the best move's arrow.
  bool showBest = false;
  bool _closed = false;

  ReviewController(this.game, {bool start = true})
      : reviews = List.filled(game.moves.length, null),
        selected = max(0, game.moves.length - 1) {
    if (start) unawaited(_run());
  }

  int get done => reviews.where((r) => r != null).length;
  bool get finished => done == reviews.length;

  GameReview get summary =>
      GameReview([for (final r in reviews) ?r]);

  Future<void> _run() async {
    for (var i = 0; i < game.moves.length && !_closed; i++) {
      try {
        reviews[i] = await reviewPly(game, i);
      } catch (_) {
        return; // stopped (screen closed) or the engine is not available
      }
      if (!_closed) notifyListeners();
    }
  }

  void select(int i) {
    if (game.moves.isEmpty) return;
    selected = i.clamp(0, game.moves.length - 1);
    showBest = false;
    notifyListeners();
  }

  void toggleBest() {
    showBest = !showBest;
    notifyListeners();
  }

  /// Jump to the next mistake or blunder of either player.
  void nextMistake() {
    for (var i = selected + 1; i < reviews.length; i++) {
      final q = reviews[i]?.quality;
      if (q == MoveQuality.mistake || q == MoveQuality.blunder) {
        select(i);
        return;
      }
    }
  }

  @override
  void dispose() {
    _closed = true;
    cancelEngine(EngineGroup.review);
    super.dispose();
  }
}

Color qualityColor(MoveQuality q) => switch (q) {
      MoveQuality.best => const Color(0xFF2E9E52),
      MoveQuality.good => const Color(0xFF6B8F71),
      MoveQuality.inaccuracy => const Color(0xFFD9A400),
      MoveQuality.mistake => const Color(0xFFE07A1F),
      MoveQuality.blunder => const Color(0xFFD13B3B),
    };

String qualityName(L l, MoveQuality q) => switch (q) {
      MoveQuality.best => l.qBest,
      MoveQuality.good => l.qGood,
      MoveQuality.inaccuracy => l.qInaccuracy,
      MoveQuality.mistake => l.qMistake,
      MoveQuality.blunder => l.qBlunder,
    };

class ReviewScreen extends ConsumerStatefulWidget {
  final Game game;
  final String white, black;
  final GameResult result;
  const ReviewScreen(
      {super.key,
      required this.game,
      required this.white,
      required this.black,
      required this.result});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  late final ReviewController c = ReviewController(widget.game);

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.reviewGame)),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) => LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= kWideBreakpoint;
          final board = OnTable(
              place: ref.watch(settingsProvider).shownPlace, child: _board(context));
          final panel = _panel(context);
          if (wide) {
            final side = min(box.maxHeight - 32, box.maxWidth - 420);
            return Center(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                SizedBox.square(dimension: side, child: board),
                const SizedBox(width: 24),
                SizedBox(width: 360, height: side, child: panel),
              ]),
            );
          }
          return ListView(padding: const EdgeInsets.all(12), children: [
            Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: board),
            ),
            const SizedBox(height: 8),
            SizedBox(height: 460, child: panel),
          ]);
        }),
      ),
    );
  }

  Widget _board(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final g = widget.game;
    if (g.moves.isEmpty) {
      return BoardView(
          position: Position.initial(g.rules),
          theme: s.shownBoard,
          style: s.shownPieces, view3d: s.shown3d);
    }
    final i = c.selected;
    final r = c.reviews[i];
    final before = g.history[i];
    final after = i + 1 < g.history.length ? g.history[i + 1] : g.position;
    final best = c.showBest && r != null;
    return BoardView(
      position: best ? before : after,
      lastMove: best ? null : g.moves[i],
      arrow: best ? r.best : null,
      theme: s.shownBoard,
      style: s.shownPieces, view3d: s.shown3d,
      squareNames: s.squareNames,
      animMs: 0,
    );
  }

  Widget _panel(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    final g = widget.game;
    final first = g.rules.firstMover;
    final sum = c.summary;
    final r = g.moves.isEmpty ? null : c.reviews[c.selected];

    Widget side(String name, int sd) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.titleSmall),
            Text(l.accuracy(sum.accuracy(sd, first)),
                style: t.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            for (final q in [
              MoveQuality.inaccuracy,
              MoveQuality.mistake,
              MoveQuality.blunder
            ])
              Text('${sum.count(sd, first, q)} ${qualityName(l, q)}',
                  style: t.textTheme.bodySmall
                      ?.copyWith(color: qualityColor(q))),
          ]),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (!c.finished)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(children: [
                LinearProgressIndicator(
                    value: g.moves.isEmpty ? 1 : c.done / g.moves.length),
                const SizedBox(height: 4),
                Text(l.reviewing(c.done, g.moves.length),
                    style: t.textTheme.bodySmall),
              ]),
            ),
          Row(children: [
            side(widget.white, white),
            side(widget.black, black),
          ]),
          const SizedBox(height: 8),
          SizedBox(
            height: 64,
            child: _EvalGraph(controller: c),
          ),
          const SizedBox(height: 8),
          if (r != null)
            _MoveNote(game: g, index: c.selected, review: r, controller: c),
          const SizedBox(height: 4),
          Expanded(child: _ReviewMoves(controller: c)),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton(
                  tooltip: l.prevMove,
                  onPressed: () => c.select(c.selected - 1),
                  icon: const Icon(Icons.chevron_left)),
              Flexible(
                child: TextButton.icon(
                  onPressed: c.nextMistake,
                  icon: const Icon(Icons.skip_next),
                  label: Text(l.nextMistake, overflow: TextOverflow.ellipsis),
                ),
              ),
              IconButton(
                  tooltip: l.nextMove,
                  onPressed: () => c.select(c.selected + 1),
                  icon: const Icon(Icons.chevron_right)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _MoveNote extends StatelessWidget {
  final Game game;
  final int index;
  final MoveReview review;
  final ReviewController controller;
  const _MoveNote(
      {required this.game,
      required this.index,
      required this.review,
      required this.controller});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    final q = review.quality;
    final played = moveText(game.rules, review.played);
    final best = moveText(game.rules, review.best);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: qualityColor(q).withValues(alpha: .12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: qualityColor(q)),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${index ~/ 2 + 1}. $played  ·  ${qualityName(l, q)}',
                textDirection: TextDirection.ltr,
                style: t.textTheme.titleSmall
                    ?.copyWith(color: qualityColor(q), fontWeight: FontWeight.w700)),
            if (review.forced)
              Text(l.onlyMove, style: t.textTheme.bodySmall)
            else if (q.index > MoveQuality.good.index)
              Text(l.bestWas(best), style: t.textTheme.bodySmall),
          ]),
        ),
        if (!review.forced && q.index > MoveQuality.good.index)
          FilledButton.tonal(
            onPressed: controller.toggleBest,
            child: Text(controller.showBest ? l.showPlayed : l.showBest),
          ),
      ]),
    );
  }
}

class _ReviewMoves extends StatelessWidget {
  final ReviewController controller;
  const _ReviewMoves({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller, g = c.game;
    final t = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisExtent: 30),
        itemCount: g.moves.length,
        itemBuilder: (_, i) {
          final r = c.reviews[i];
          final on = i == c.selected;
          return InkWell(
            onTap: () => c.select(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              color: on ? t.colorScheme.primaryContainer : null,
              child: Row(children: [
                SizedBox(
                  width: 30,
                  child: Text(i.isEven ? '${i ~/ 2 + 1}.' : '',
                      style: t.textTheme.bodySmall),
                ),
                Expanded(
                    child: Text(moveText(g.rules, g.moves[i]),
                        overflow: TextOverflow.ellipsis)),
                if (r != null && r.quality.index >= MoveQuality.inaccuracy.index)
                  Icon(Icons.circle, size: 10, color: qualityColor(r.quality)),
              ]),
            ),
          );
        },
      ),
    );
  }
}

/// The game's story as a line: above the middle white was better, below
/// black. Tap to jump to that moment.
class _EvalGraph extends StatelessWidget {
  final ReviewController controller;
  const _EvalGraph({required this.controller});

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return LayoutBuilder(builder: (context, box) {
      final n = controller.game.moves.length;
      return GestureDetector(
        onTapDown: n == 0
            ? null
            : (d) => controller
                .select((d.localPosition.dx / box.maxWidth * n).floor()),
        child: CustomPaint(
          size: Size(box.maxWidth, box.maxHeight),
          painter: _GraphPainter(controller, s.onSurface, s.surfaceContainerHighest,
              s.primary),
        ),
      );
    });
  }
}

class _GraphPainter extends CustomPainter {
  final ReviewController c;
  final Color ink, back, accent;
  _GraphPainter(this.c, this.ink, this.back, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final n = c.game.moves.length;
    final rect = Offset.zero & size;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        Paint()..color = back);
    final mid = size.height / 2;
    canvas.drawLine(Offset(0, mid), Offset(size.width, mid),
        Paint()..color = ink.withValues(alpha: .25));
    if (n == 0) return;
    double y(int e) => mid - (e.clamp(-600, 600) / 600) * (mid - 4);
    final path = Path()..moveTo(0, mid);
    for (var i = 0; i < n; i++) {
      final r = c.reviews[i];
      if (r == null) break;
      path.lineTo((i + 1) / n * size.width, y(r.evalAfter));
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    for (var i = 0; i < n; i++) {
      final r = c.reviews[i];
      if (r == null || r.quality.index < MoveQuality.mistake.index) continue;
      canvas.drawCircle(Offset((i + 1) / n * size.width, y(r.evalAfter)), 3.5,
          Paint()..color = qualityColor(r.quality));
    }
    final x = (c.selected + 1) / n * size.width;
    canvas.drawLine(Offset(x, 0), Offset(x, size.height),
        Paint()
          ..color = accent
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_GraphPainter old) => true;
}
