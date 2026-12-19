import 'dart:math';
import 'dart:ui' as ui;

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

/// Draws the board and pieces and animates the last move.
///
/// Everything is painted on one canvas, so it stays smooth on cheap phones.
/// The widget only shows what it is given; all rules live in checkers_core.
class BoardView extends StatefulWidget {
  final Position position;

  /// The position before [lastMove]; needed to animate it.
  final Position? previous;
  final Move? lastMove;

  /// Goes up by one each time a new move is played. That starts the animation.
  final int moveSerial;

  /// true = black at the bottom.
  final bool flipped;
  final BoardTheme theme;
  final PieceStyle style;

  /// Time for one sliding step. 0 = no animation.
  final int animMs;
  final SquareNames squareNames;
  final int? selected;
  final Set<int> targets;
  final Set<int> mustMove;
  final void Function(int square)? onTap;

  /// Drag and drop. [onGrab] says whether the piece may be picked up;
  /// [onDrop] gets the square it was dropped on. null = tap only.
  final bool Function(int square)? onGrab;
  final void Function(int square)? onDrop;
  final VoidCallback? onDragCancel;

  /// Landing squares already chosen for a capture (drawn as a trail).
  final List<int> route;

  /// The two squares of a waiting premove.
  final Set<int> premove;

  /// Sponsor names written on the pieces (tournaments only). null = none.
  final String? whiteLabel, blackLabel;

  /// An arrow along a move (the engine's best move in a review, a hint in
  /// puzzles and lessons).
  final Move? arrow;

  /// Squares to ring (lesson goals).
  final Set<int> marked;

  const BoardView({
    super.key,
    required this.position,
    required this.theme,
    required this.style,
    this.previous,
    this.lastMove,
    this.moveSerial = 0,
    this.flipped = false,
    this.animMs = 220,
    this.squareNames = SquareNames.edges,
    this.selected,
    this.targets = const {},
    this.mustMove = const {},
    this.onTap,
    this.onGrab,
    this.onDrop,
    this.onDragCancel,
    this.route = const [],
    this.premove = const {},
    this.whiteLabel,
    this.blackLabel,
    this.arrow,
    this.marked = const {},
  });

  @override
  State<BoardView> createState() => _BoardViewState();
}

class _BoardViewState extends State<BoardView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    value: 1,
  );

  /// Where the finger is while a piece is being dragged (null = no drag).
  final _finger = ValueNotifier<Offset?>(null);
  int? _dragFrom;

  /// The square a piece was just dropped on: that move must not slide in
  /// again from its old square, the player already put it there.
  int? _droppedOn;

  _Sprites? _sprites;
  _Labels? _labels;

  @override
  void didUpdateWidget(BoardView old) {
    super.didUpdateWidget(old);
    final m = widget.lastMove;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final dropped = m != null && m.to == _droppedOn;
    if (widget.moveSerial != old.moveSerial) _droppedOn = null;
    if (widget.moveSerial == old.moveSerial + 1 &&
        m != null &&
        widget.previous != null &&
        widget.animMs > 0 &&
        !reduce &&
        !dropped) {
      _c.duration = Duration(milliseconds: widget.animMs * m.path.length);
      _c.forward(from: 0);
    } else if (widget.moveSerial != old.moveSerial) {
      _c.value = 1;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    _finger.dispose();
    _sprites?.dispose();
    super.dispose();
  }

  /// The square under a point of the board, or null if outside.
  int? _squareAt(Offset p, double side) {
    final n = widget.position.size;
    final cell = side / n;
    var col = (p.dx / cell).floor();
    var row = (p.dy / cell).floor();
    if (row < 0 || col < 0 || row >= n || col >= n) return null;
    if (widget.flipped) {
      row = n - 1 - row;
      col = n - 1 - col;
    }
    return row * n + col;
  }

  void _endDrag(double side) {
    final from = _dragFrom, at = _finger.value;
    _dragFrom = null;
    _finger.value = null;
    if (from == null) return;
    final sq = at == null ? null : _squareAt(at, side);
    if (sq == null) {
      widget.onDragCancel?.call();
    } else {
      if (sq != from) _droppedOn = sq;
      widget.onDrop?.call(sq);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.position.size;
    final scheme = Theme.of(context).colorScheme;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    final canDrag = widget.onGrab != null && widget.onDrop != null;
    // The board never mirrors, even in right-to-left languages like Arabic.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, box) {
            final side = box.biggest.shortestSide;
            final cell = side / n;
            final r = cell * .39;
            _sprites = _Sprites.ensure(
              _sprites,
              widget.style,
              r,
              dpr,
              widget.whiteLabel,
              widget.blackLabel,
            );
            _labels = _Labels.ensure(
              _labels,
              widget.position.rules,
              cell,
              widget.flipped,
              widget.squareNames,
              widget.theme,
            );
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: widget.onTap == null
                  ? null
                  : (d) {
                      final sq = _squareAt(d.localPosition, side);
                      if (sq != null) widget.onTap!(sq);
                    },
              onPanStart: !canDrag
                  ? null
                  : (d) {
                      final sq = _squareAt(d.localPosition, side);
                      if (sq == null || !widget.onGrab!(sq)) return;
                      _dragFrom = sq;
                      _finger.value = d.localPosition;
                      HapticFeedback.selectionClick();
                      setState(() {});
                    },
              onPanUpdate: !canDrag
                  ? null
                  : (d) {
                      if (_dragFrom != null) _finger.value = d.localPosition;
                    },
              onPanEnd: !canDrag ? null : (_) => _endDrag(side),
              onPanCancel: !canDrag
                  ? null
                  : () {
                      if (_dragFrom == null) return;
                      _dragFrom = null;
                      _finger.value = null;
                      widget.onDragCancel?.call();
                      setState(() {});
                    },
              child: Semantics(
                label: '${widget.position.rules.name} board',
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size.square(side),
                    painter: _BoardPainter(
                      widget,
                      _c,
                      _finger,
                      _dragFrom,
                      _sprites!,
                      _labels!,
                      scheme.primary,
                      scheme.secondary,
                      scheme.tertiary,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Each piece drawn once into a small picture, then stamped onto the board.
/// Shadows and gradients are costly; doing them once instead of for every
/// piece on every animation frame keeps cheap phones smooth.
class _Sprites {
  final PieceStyle style;
  final double r, dpr;
  final String? whiteLabel, blackLabel;
  final Map<int, ui.Image> images;
  _Sprites(
    this.style,
    this.r,
    this.dpr,
    this.whiteLabel,
    this.blackLabel,
    this.images,
  );

  /// Half the picture's width, in board pixels (room for the shadow).
  double get half => r * 1.5;

  static _Sprites ensure(
    _Sprites? old,
    PieceStyle style,
    double r,
    double dpr,
    String? wl,
    String? bl,
  ) {
    if (old != null &&
        identical(old.style, style) &&
        (old.r - r).abs() < .5 &&
        old.dpr == dpr &&
        old.whiteLabel == wl &&
        old.blackLabel == bl) {
      return old;
    }
    old?.dispose();
    final images = <int, ui.Image>{};
    final px = (r * 3 * dpr).ceil();
    for (final piece in const [wMan, wKing, bMan, bKing]) {
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec)..scale(dpr);
      paintPiece(
        canvas,
        Offset(r * 1.5, r * 1.5),
        r,
        piece,
        style,
        sideOf(piece) == white ? wl : bl,
      );
      images[piece] = rec.endRecording().toImageSync(px, px);
    }
    return _Sprites(style, r, dpr, wl, bl, images);
  }

  void dispose() {
    for (final i in images.values) {
      i.dispose();
    }
  }
}

/// Square names, laid out once per board size instead of every frame.
class _Labels {
  final String rulesId;
  final double cell;
  final bool flipped;
  final SquareNames show;
  final BoardTheme theme;
  final List<(Offset, TextPainter)> items;
  _Labels(
    this.rulesId,
    this.cell,
    this.flipped,
    this.show,
    this.theme,
    this.items,
  );

  static _Labels ensure(
    _Labels? old,
    VariantRules rules,
    double cell,
    bool flipped,
    SquareNames show,
    BoardTheme theme,
  ) {
    if (old != null &&
        old.rulesId == rules.id &&
        (old.cell - cell).abs() < .5 &&
        old.flipped == flipped &&
        old.show == show &&
        identical(old.theme, theme)) {
      return old;
    }
    final n = rules.size;
    final items = <(Offset, TextPainter)>[];
    // Too small to read on tiny boards (under 30 px squares): skip them.
    if (show != SquareNames.off && cell >= 30) {
      final base = rules.allSquares ? theme.lightA : theme.darkA;
      final ink = (base.computeLuminance() > .5 ? Colors.black : Colors.white)
          .withValues(alpha: .85);
      TextPainter paint(String text, Color colour) => TextPainter(
            text: TextSpan(
              text: text,
              style: TextStyle(
                fontSize: max(10, cell * .2),
                fontWeight: FontWeight.w700,
                color: colour,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
      final pad = Offset(cell * .06, cell * .04);
      for (var sq = 0; sq < n * n; sq++) {
        final r0 = sq ~/ n, c0 = sq % n;
        // Where the square is drawn (the board may be turned around).
        final row = flipped ? n - 1 - r0 : r0, col = flipped ? n - 1 - c0 : c0;
        final at = Offset(col * cell, row * cell);
        if (rules.allSquares && show == SquareNames.edges) {
          // Chess-style: letters along the bottom, numbers up the left.
          final dark = rules.playable(r0, c0);
          final c = (dark ? theme.lightA : theme.darkA).withValues(alpha: .9);
          if (col == 0) items.add((at + pad, paint('${n - r0}', c)));
          if (row == n - 1) {
            final tp = paint(String.fromCharCode(97 + c0), c);
            items.add((at + Offset(cell - tp.width - pad.dx, cell - tp.height - pad.dy), tp));
          }
          continue;
        }
        if (!rules.playable(r0, c0)) continue;
        final edge = row == 0 || row == n - 1 || col == 0 || col == n - 1;
        if (show == SquareNames.edges && !edge) continue;
        items.add((at + pad, paint(squareName(rules, sq), ink)));
      }
    }
    return _Labels(rules.id, cell, flipped, show, theme, items);
  }
}

class _BoardPainter extends CustomPainter {
  final BoardView w;
  final Animation<double> anim;
  final ValueNotifier<Offset?> finger;
  final int? dragFrom;
  final _Sprites sprites;
  final _Labels labels;
  final Color accent, warn, pre;
  _BoardPainter(
    this.w,
    this.anim,
    this.finger,
    this.dragFrom,
    this.sprites,
    this.labels,
    this.accent,
    this.warn,
    this.pre,
  ) : super(repaint: Listenable.merge([anim, finger]));

  @override
  void paint(Canvas canvas, Size size) {
    final rules = w.position.rules, n = rules.size;
    final cell = size.width / n;
    final full = Offset.zero & size;
    final t = w.theme;

    Offset centre(int sq) {
      var row = sq ~/ n, col = sq % n;
      if (w.flipped) {
        row = n - 1 - row;
        col = n - 1 - col;
      }
      return Offset((col + .5) * cell, (row + .5) * cell);
    }

    Rect square(int sq) =>
        Rect.fromCenter(center: centre(sq), width: cell, height: cell);

    // --- Squares: one gradient for light squares, one for dark squares.
    Shader grad(Color a, Color b) => LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [a, b],
    ).createShader(full);
    canvas.clipRRect(
      RRect.fromRectAndRadius(full, Radius.circular(cell * .12)),
    );
    canvas.drawRect(full, Paint()..shader = grad(t.lightA, t.lightB));
    final darkPaint = Paint()..shader = grad(t.darkA, t.darkB);
    final linePaint = Paint()
      ..color = t.frame.withValues(alpha: .35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var sq = 0; sq < n * n; sq++) {
      final row = sq ~/ n, col = sq % n;
      if (rules.allSquares) {
        // Turkish uses every square: draw one colour with thin lines.
        canvas.drawRect(square(sq), linePaint);
      } else if (rules.playable(row, col)) {
        canvas.drawRect(square(sq), darkPaint);
      }
    }

    // --- Highlights: last move, premove, selected piece, chosen way.
    final m = w.lastMove;
    if (m != null) {
      final hl = Paint()..color = warn.withValues(alpha: .32);
      canvas.drawRect(square(m.from), hl);
      canvas.drawRect(square(m.to), hl);
    }
    for (final sq in w.premove) {
      canvas.drawRect(square(sq), Paint()..color = pre.withValues(alpha: .45));
    }
    if (w.selected != null) {
      canvas.drawRect(
        square(w.selected!),
        Paint()..color = accent.withValues(alpha: .55),
      );
    }
    if (w.route.length > 1) {
      final trail = Paint()..color = accent.withValues(alpha: .30);
      for (final sq in w.route.skip(1)) {
        canvas.drawRect(square(sq), trail);
      }
      canvas.drawPath(
        Path()..addPolygon([for (final sq in w.route) centre(sq)], false),
        Paint()
          ..color = accent.withValues(alpha: .7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = cell * .06
          ..strokeCap = StrokeCap.round,
      );
    }

    // --- Square names (laid out once, see _Labels).
    for (final (at, tp) in labels.items) {
      tp.paint(canvas, at);
    }

    // --- Pieces.
    final r = cell * .39;
    final animating = anim.value < 1 && m != null && w.previous != null;
    if (!animating) {
      final b = w.position.board;
      for (var sq = 0; sq < b.length; sq++) {
        if (b[sq] != 0 && sq != dragFrom) _piece(canvas, centre(sq), r, b[sq]);
      }
    } else {
      final b = w.previous!.board;
      final stops = [m.from, ...m.path];
      final segs = m.path.length;
      final x = anim.value * segs;
      final seg = min(x.floor(), segs - 1);
      final local = Curves.easeInOut.transform((x - seg).clamp(0.0, 1.0));
      for (var sq = 0; sq < b.length; sq++) {
        if (b[sq] == 0 || sq == m.from) continue;
        final ci = m.captured.indexOf(sq);
        // Some variants lift captured pieces only when the move is over.
        // There a jumped piece turns into a faint "ghost" until the end.
        final ghost = rules.removeAsJumped ? 0.0 : .35;
        if (ci < 0 || ci > seg) {
          _piece(canvas, centre(sq), r, b[sq]);
        } else if (ci == seg) {
          // Being jumped right now: fade and shrink.
          _piece(
            canvas,
            centre(sq),
            r * (1 - .3 * local),
            b[sq],
            opacity: 1 - (1 - ghost) * local,
          );
        } else if (ghost > 0) {
          _piece(canvas, centre(sq), r * .7, b[sq], opacity: ghost);
        }
      }
      // The moving piece hops from stop to stop.
      final a = centre(stops[seg]), z = centre(stops[seg + 1]);
      final hop = sin(pi * local);
      var piece = b[m.from];
      if (m.promote && seg == segs - 1 && local > .6) {
        piece = sideOf(piece) == white ? wKing : bKing;
      }
      _piece(
        canvas,
        Offset.lerp(a, z, local)!,
        r * (1 + .14 * hop),
        piece,
        lift: hop * cell * .12,
      );
    }

    // --- Hints drawn above the pieces.
    if (!animating) {
      for (final sq in w.marked) {
        canvas.drawRect(
          square(sq).deflate(cell * .04),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = cell * .07
            ..color = accent,
        );
      }
      final a = w.arrow;
      if (a != null)
        _arrow(canvas, [a.from, ...a.path].map(centre).toList(), cell);
      for (final sq in w.mustMove) {
        if (sq == w.selected) continue;
        canvas.drawCircle(
          centre(sq),
          r * 1.08,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = cell * .05
            ..color = warn,
        );
      }
      for (final sq in w.targets) {
        canvas.drawCircle(
          centre(sq),
          cell * .15,
          Paint()..color = accent.withValues(alpha: .85),
        );
        canvas.drawCircle(
          centre(sq),
          cell * .15,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = Colors.white.withValues(alpha: .7),
        );
      }
    }

    // --- The piece being dragged follows the finger, a little bigger, and
    // the square under it lights up if the piece may land there.
    final f = finger.value, from = dragFrom;
    if (f != null && from != null) {
      final piece = w.position.board[from];
      final col = (f.dx / cell).floor(), row = (f.dy / cell).floor();
      if (row >= 0 && col >= 0 && row < n && col < n) {
        var sq = row * n + col;
        if (w.flipped) sq = (n - 1 - row) * n + (n - 1 - col);
        if (w.targets.contains(sq)) {
          canvas.drawRect(
            square(sq),
            Paint()
              ..color = accent.withValues(alpha: .9)
              ..style = PaintingStyle.stroke
              ..strokeWidth = cell * .08,
          );
        }
      }
      if (piece != 0) _piece(canvas, f, r * 1.18, piece, lift: cell * .1);
    }
  }

  /// Stamp a ready-made piece picture (see _Sprites).
  void _piece(
    Canvas canvas,
    Offset c,
    double r,
    int piece, {
    double opacity = 1,
    double lift = 0,
  }) {
    final img = sprites.images[piece];
    if (img == null) return;
    final scale = r / sprites.r;
    final half = sprites.half * scale;
    final dst = Rect.fromCenter(
      center: c - Offset(0, lift * .5),
      width: half * 2,
      height: half * 2,
    );
    final src = Rect.fromLTWH(
      0,
      0,
      img.width.toDouble(),
      img.height.toDouble(),
    );
    canvas.drawImageRect(
      img,
      src,
      dst,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(0, 0, 0, opacity),
    );
  }

  /// A bold green arrow that follows every hop of a move.
  void _arrow(Canvas canvas, List<Offset> pts, double cell) {
    const color = Color(0xE62E9E52);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = cell * .16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final head = cell * .32;
    final last = pts.last, prev = pts[pts.length - 2];
    final dirV = last - prev;
    final unit = dirV / dirV.distance;
    final tip = last - unit * (cell * .08);
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1).take(pts.length - 2)) {
      path.lineTo(p.dx, p.dy);
    }
    final shaftEnd = tip - unit * head * .8;
    path.lineTo(shaftEnd.dx, shaftEnd.dy);
    canvas.drawPath(path, paint);
    final normal = Offset(-unit.dy, unit.dx);
    final tri = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(
        (tip - unit * head + normal * head * .6).dx,
        (tip - unit * head + normal * head * .6).dy,
      )
      ..lineTo(
        (tip - unit * head - normal * head * .6).dx,
        (tip - unit * head - normal * head * .6).dy,
      )
      ..close();
    canvas.drawPath(tri, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BoardPainter old) => true;
}

/// Draw one piece (used once per piece type to make the sprites).
void paintPiece(
  Canvas canvas,
  Offset c,
  double r,
  int piece,
  PieceStyle s,
  String? label,
) {
  final isWhite = sideOf(piece) == white;
  final a = isWhite ? s.whiteA : s.blackA, b = isWhite ? s.whiteB : s.blackB;
  if (!s.flat) {
    // Soft shadow on the board, then the coin's edge.
    canvas.drawCircle(
      c + Offset(0, r * .16),
      r,
      Paint()
        ..color = Colors.black.withValues(alpha: .35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .18),
    );
    canvas.drawCircle(
      c + Offset(0, r * .10),
      r,
      Paint()..color = Color.lerp(b, Colors.black, .35)!,
    );
  }
  final top = Rect.fromCircle(center: c, radius: r);
  canvas.drawCircle(
    c,
    r,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.35, -.45),
        radius: 1.1,
        colors: [a, b],
      ).createShader(top),
  );
  final ring = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = r * .07
    ..color = (isWhite ? Colors.black : Colors.white).withValues(
      alpha: s.flat ? .25 : .16,
    );
  canvas.drawCircle(c, r * .96, ring);
  canvas.drawCircle(c, r * .68, ring);
  if (s.glossy) {
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(0, -r * .45),
        width: r * 1.1,
        height: r * .5,
      ),
      Paint()..color = Colors.white.withValues(alpha: .35),
    );
  }
  if (label != null && label.trim().isNotEmpty) {
    _label(canvas, c, r, label.trim().toUpperCase(), a, b, isKing(piece));
  }
  if (isKing(piece)) _crown(canvas, c, r * .52, s.crown);
}

/// A short sponsor name on the coin. On a king it sits low, under the crown.
void _label(
  Canvas canvas,
  Offset c,
  double r,
  String text,
  Color a,
  Color b,
  bool king,
) {
  final fill = Color.lerp(a, b, .5)!;
  final ink = fill.computeLuminance() > .4 ? Colors.black : Colors.white;
  var tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontSize: r * .62,
        fontWeight: FontWeight.w800,
        color: ink,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final maxW = r * 1.45;
  if (tp.width > maxW) {
    tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: r * .62 * maxW / tp.width,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }
  final at = c + Offset(0, king ? r * .5 : 0);
  tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
}

void _crown(Canvas canvas, Offset c, double h, Color color) {
  final p = Path()
    ..moveTo(c.dx - h, c.dy + h * .6)
    ..lineTo(c.dx - h, c.dy - h * .45)
    ..lineTo(c.dx - h * .45, c.dy + h * .05)
    ..lineTo(c.dx, c.dy - h * .75)
    ..lineTo(c.dx + h * .45, c.dy + h * .05)
    ..lineTo(c.dx + h, c.dy - h * .45)
    ..lineTo(c.dx + h, c.dy + h * .6)
    ..close();
  canvas.drawPath(p.shift(Offset(0, h * .08)), Paint()..color = Colors.black38);
  canvas.drawPath(p, Paint()..color = color);
  canvas.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * .12
      ..strokeJoin = StrokeJoin.round
      ..color = Color.lerp(color, Colors.black, .45)!,
  );
}
