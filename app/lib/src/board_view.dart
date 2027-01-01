import 'dart:math';
import 'dart:ui' as ui;

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'art.dart';
import 'places.dart';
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

  /// Look from the player's seat (see BoardCamera) and not from above.
  final bool view3d;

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
    this.view3d = false,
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

  void _artReady() {
    if (mounted) setState(() {});
  }

  /// The square under a point of the board, or null if outside.
  int? _squareAt(Offset p, double side) {
    final n = widget.position.size;
    final cell = side / n;
    if (widget.view3d) p = BoardCamera(side).unproject(p, lift: .12 / n);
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
        aspectRatio: widget.view3d ? 1 / BoardCamera.height : 1,
        child: LayoutBuilder(
          builder: (context, box) {
            final tall = widget.view3d ? BoardCamera.height : 1.0;
            final side = min(box.maxWidth, box.maxHeight / tall);
            final cell = side / n;
            final r = cell * .39;
            _sprites = _Sprites.ensure(
              _sprites,
              widget.style,
              widget.view3d || widget.style.rendered
                  ? Art.get(widget.style.art, _artReady)
                  : null,
              widget.view3d,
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
            // On a table the frame is in the picture of the place.
            final framed = !PlaceScene.around(context);
            final material = widget.theme.art;
            final board = material == null
                ? null
                : Art.get(material, _artReady);
            // A parent may give more room than the 3D board needs.
            return Center(
              child: SizedBox(
                width: side,
                height: side * tall,
                child: GestureDetector(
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
                          if (_dragFrom != null)
                            _finger.value = d.localPosition;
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
                    child: BoardSpot(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          size: Size(side, side * tall),
                          painter: _BoardPainter(
                            widget,
                            _c,
                            _finger,
                            _dragFrom,
                            _sprites!,
                            _labels!,
                            board,
                            framed,
                            scheme.primary,
                            scheme.secondary,
                            scheme.tertiary,
                          ),
                        ),
                      ),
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

  /// The rendered set, when it is used and loaded (see art.dart).
  final ui.Image? art;
  final bool view3d;
  final double r, dpr;
  final String? whiteLabel, blackLabel;
  final Map<int, ui.Image> images;
  _Sprites(
    this.style,
    this.art,
    this.view3d,
    this.r,
    this.dpr,
    this.whiteLabel,
    this.blackLabel,
    this.images,
  );

  /// Half the picture's width, in board pixels (room for the shadow).
  double get half => r * 1.5;

  /// Where the middle of the square is in the picture (from its top): from
  /// the seat a piece stands up, so it needs more room above.
  double get foot => view3d ? .68 : .5;

  static _Sprites ensure(
    _Sprites? old,
    PieceStyle style,
    ui.Image? art,
    bool view3d,
    double r,
    double dpr,
    String? wl,
    String? bl,
  ) {
    if (old != null &&
        identical(old.style, style) &&
        identical(old.art, art) &&
        old.view3d == view3d &&
        (old.r - r).abs() < .5 &&
        old.dpr == dpr &&
        old.whiteLabel == wl &&
        old.blackLabel == bl) {
      return old;
    }
    old?.dispose();
    final images = <int, ui.Image>{};
    final px = (r * 3 * dpr).ceil();
    for (final (i, piece) in const [wMan, wKing, bMan, bKing].indexed) {
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec)..scale(dpr);
      final label = sideOf(piece) == white ? wl : bl;
      if (art != null) {
        _stamp(canvas, art, i, view3d, r, style, label, isKing(piece));
        images[piece] = rec.endRecording().toImageSync(px, px);
        continue;
      }
      paintPiece(
        canvas,
        // While the 3D picture loads, the drawing stands at the same foot.
        Offset(r * 1.5, r * 3 * (view3d ? .68 : .5)),
        r,
        piece,
        style,
        label,
      );
      images[piece] = rec.endRecording().toImageSync(px, px);
    }
    return _Sprites(style, art, view3d, r, dpr, wl, bl, images);
  }

  /// One piece of a rendered set, with the sponsor's name on it.
  static void _stamp(
    Canvas canvas,
    ui.Image art,
    int column,
    bool view3d,
    double r,
    PieceStyle s,
    String? label,
    bool king,
  ) {
    final from = art.width / 4;
    canvas.drawImageRect(
      art,
      // From the seat is the last row (a place has no other).
      Rect.fromLTWH(column * from, view3d ? art.height - from : 0, from, from),
      Rect.fromLTWH(0, 0, r * 3, r * 3),
      Paint()..filterQuality = FilterQuality.medium,
    );
    // From the seat the standing crown covers the top of a king.
    if (label == null || label.trim().isEmpty || (view3d && king)) return;
    canvas
      ..save()
      ..translate(r * 1.5, r * (view3d ? 1.83 : 1.5));
    if (view3d) canvas.scale(1, .79);
    final light = column < 2;
    _label(
      canvas,
      Offset.zero,
      r,
      label.trim().toUpperCase(),
      light ? s.whiteA : s.blackA,
      light ? s.whiteB : s.blackB,
      king,
    );
    canvas.restore();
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
      final base = rules.allSquares && !theme.darkPlain
          ? theme.lightA
          : theme.darkA;
      final ink = (base.computeLuminance() > .5 ? Colors.black : Colors.white)
          .withValues(alpha: .85);
      TextPainter paint(String text, Color colour) => TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
              fontFamily: appFont,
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
          final c = (theme.darkPlain ? theme.lightA : theme.darkA).withValues(
            alpha: .9,
          );
          if (col == 0) items.add((at + pad, paint('${n - r0}', c)));
          if (row == n - 1) {
            final tp = paint(String.fromCharCode(97 + c0), c);
            items.add((
              at + Offset(cell - tp.width - pad.dx, cell - tp.height - pad.dy),
              tp,
            ));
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

  /// The rendered material of the board (see BoardTheme.art), once loaded.
  final ui.Image? board;

  /// Draw the edge of the 3D board too.
  final bool framed;
  final Color accent, warn, pre;
  _BoardPainter(
    this.w,
    this.anim,
    this.finger,
    this.dragFrom,
    this.sprites,
    this.labels,
    this.board,
    this.framed,
    this.accent,
    this.warn,
    this.pre,
  ) : super(repaint: Listenable.merge([anim, finger]));

  @override
  void paint(Canvas canvas, Size size) {
    final rules = w.position.rules, n = rules.size;
    final cell = size.width / n;
    final full = Offset.zero & Size.square(size.width);
    final t = w.theme;
    final camera = w.view3d ? BoardCamera(size.width) : null;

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
    Paint material(Color a, Color b, int half) {
      final art = board;
      if (art == null) return Paint()..shader = grad(a, b);
      final k = full.width / art.height;
      final place = Matrix4.diagonal3Values(k, k, 1)
        ..setTranslationRaw(-half * full.width, 0, 0);
      return Paint()
        ..filterQuality = FilterQuality.medium
        ..shader = ImageShader(
          art,
          TileMode.clamp,
          TileMode.clamp,
          place.storage,
        );
    }

    // Everything lying on the board is drawn flat; the camera tilts it.
    canvas.save();
    if (camera != null) {
      if (framed) _frame(canvas, camera);
      canvas.transform(camera.matrix);
    } else {
      canvas.clipRRect(
        RRect.fromRectAndRadius(full, Radius.circular(cell * .12)),
      );
    }
    final darkPaint = material(t.darkA, t.darkB, 1);
    canvas.drawRect(
      full,
      rules.allSquares && t.darkPlain
          ? darkPaint
          : material(t.lightA, t.lightB, 0),
    );
    final linePaint = Paint()
      ..color = t.darkPlain
          ? t.lightA.withValues(alpha: .45)
          : t.frame.withValues(alpha: .35)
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

    final r = cell * .39;
    final animating = anim.value < 1 && m != null && w.previous != null;
    if (camera != null) {
      if (!animating) _hints(canvas, centre, square, cell, r);
      canvas.restore();
    }

    // --- Pieces.
    final standing = <(double, void Function())>[];
    void piece(
      Offset at,
      double r,
      int p, {
      double opacity = 1,
      double lift = 0,
    }) {
      if (camera == null) {
        return _piece(canvas, at, r, p, opacity: opacity, lift: lift);
      }
      // Far ones first, so near pieces stand in front of them.
      final k = camera.scale(at);
      standing.add((
        at.dy,
        () => _piece(
          canvas,
          camera.project(at),
          r * k,
          p,
          opacity: opacity,
          lift: lift * 3 * k,
        ),
      ));
    }

    if (!animating) {
      final b = w.position.board;
      for (var sq = 0; sq < b.length; sq++) {
        if (b[sq] != 0 && sq != dragFrom) piece(centre(sq), r, b[sq]);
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
          piece(centre(sq), r, b[sq]);
        } else if (ci == seg) {
          // Being jumped right now: fade and shrink.
          piece(
            centre(sq),
            r * (1 - .3 * local),
            b[sq],
            opacity: 1 - (1 - ghost) * local,
          );
        } else if (ghost > 0) {
          piece(centre(sq), r * .7, b[sq], opacity: ghost);
        }
      }
      // The moving piece hops from stop to stop.
      final a = centre(stops[seg]), z = centre(stops[seg + 1]);
      final hop = sin(pi * local);
      var moving = b[m.from];
      if (m.promote && seg == segs - 1 && local > .6) {
        moving = sideOf(moving) == white ? wKing : bKing;
      }
      piece(
        Offset.lerp(a, z, local)!,
        r * (1 + .14 * hop),
        moving,
        lift: hop * cell * .12,
      );
    }

    standing.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (_, draw) in standing) {
      draw();
    }

    // --- Hints drawn above the pieces (in 3D the rings lie under them).
    if (!animating) {
      if (camera == null) _hints(canvas, centre, square, cell, r);
      final a = w.arrow;
      if (a != null) {
        canvas.save();
        if (camera != null) canvas.transform(camera.matrix);
        _arrow(canvas, [a.from, ...a.path].map(centre).toList(), cell);
        canvas.restore();
      }
    }

    // --- The piece being dragged follows the finger, a little bigger, and
    // the square under it lights up if the piece may land there.
    final at = finger.value, from = dragFrom;
    if (at != null && from != null) {
      final f = camera == null ? at : camera.unproject(at, lift: .12 / n);
      final held = w.position.board[from];
      final col = (f.dx / cell).floor(), row = (f.dy / cell).floor();
      if (row >= 0 && col >= 0 && row < n && col < n) {
        var sq = row * n + col;
        if (w.flipped) sq = (n - 1 - row) * n + (n - 1 - col);
        if (w.targets.contains(sq)) {
          canvas.save();
          if (camera != null) canvas.transform(camera.matrix);
          canvas.drawRect(
            square(sq),
            Paint()
              ..color = accent.withValues(alpha: .9)
              ..style = PaintingStyle.stroke
              ..strokeWidth = cell * .08,
          );
          canvas.restore();
        }
      }
      if (held != 0) {
        final k = camera?.scale(f) ?? 1;
        _piece(
          canvas,
          camera?.project(f) ?? f,
          r * 1.18 * k,
          held,
          lift: cell * (camera == null ? .1 : .4) * k,
        );
      }
    }
    if (camera == null) canvas.restore();
  }

  /// The wooden edge of the 3D board, and its shadow on the table.
  void _frame(Canvas canvas, BoardCamera c) {
    const e = BoardCamera.frame;
    final s = c.side;
    Offset at(double x, double y) => c.project(Offset(x * s, y * s));
    final top = [at(-e, -e), at(1 + e, -e), at(1 + e, 1 + e), at(-e, 1 + e)];
    final down = Offset(0, BoardCamera.thickness * s);
    final front = [top[3], top[2], top[2] + down, top[3] + down];
    final edge = w.theme.frame;
    canvas
      ..drawPath(
        Path()..addPolygon([...top.take(3), front[2], front[3]], true),
        Paint()
          ..color = Colors.black.withValues(alpha: .35)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * .012),
      )
      ..drawPath(
        Path()..addPolygon(top, true),
        Paint()..color = Color.lerp(edge, Colors.white, .12)!,
      )
      ..drawPath(
        Path()..addPolygon(front, true),
        Paint()..color = Color.lerp(edge, Colors.black, .25)!,
      );
  }

  /// Rings and dots: goals, pieces that must move, where a piece may go.
  void _hints(
    Canvas canvas,
    Offset Function(int) centre,
    Rect Function(int) square,
    double cell,
    double r,
  ) {
    for (final sq in w.marked) {
      canvas.drawRect(
        square(sq).deflate(cell * .04),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = cell * .07
          ..color = accent,
      );
    }
    for (final sq in w.mustMove) {
      if (sq == w.selected) continue;
      canvas.drawCircle(
        centre(sq),
        r * (w.view3d ? 1.2 : 1.08),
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
    final dst = Rect.fromLTWH(
      c.dx - half,
      c.dy - lift * .5 - half * 2 * sprites.foot,
      half * 2,
      half * 2,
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
        fontFamily: appFont,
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
          fontFamily: appFont,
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
