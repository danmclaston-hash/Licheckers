import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import 'art.dart';
import 'theme.dart';

/// What moves a little in a place after each move.
enum PlaceLife { leaves, lamp, steam, none }

/// A table to play at. The board, the pieces, the light and the sound belong
/// together, so a player chooses the place and not its parts. The pictures
/// are made by tools/places.
class Place {
  final BoardTheme board;
  final PieceStyle pieces;

  /// The sound of a piece here: cap, wood or stone (see Sounds).
  final String material;
  final PlaceLife life;

  /// Shown while the picture of the place loads.
  final Color ground;
  const Place(this.board, this.pieces, this.material, this.life, this.ground);

  String get id => board.id;
  String get scene => 'place_$id';
  String? get shade => life == PlaceLife.leaves ? '${scene}_shade' : null;
}

const places = [
  Place(
    BoardTheme(
      'bench',
      'Village bench',
      Color(0xFFDDCCB0),
      Color(0xFFD2BFA1),
      Color(0xFF8A5E43),
      Color(0xFF7D543B),
      Color(0xFF6E4630),
      art: 'board_bench',
      darkPlain: true,
    ),
    PieceStyle(
      'bench',
      'Bottle tops',
      Color(0xFFEFEFED),
      Color(0xFFB9BBBD),
      Color(0xFFC2382F),
      Color(0xFF8E1E1A),
      Color(0xFFE2B33C),
      rendered: true,
    ),
    'cap',
    PlaceLife.leaves,
    Color(0xFF8A7862),
  ),
  Place(
    BoardTheme(
      'stage',
      'Boda stage',
      Color(0xFFE0DED9),
      Color(0xFFD9D6D0),
      Color(0xFF5E9A76),
      Color(0xFF568E6C),
      Color(0xFF8C7454),
      art: 'board_stage',
      darkPlain: true,
    ),
    PieceStyle(
      'stage',
      'Bottle tops',
      Color(0xFFF2D98A),
      Color(0xFFD9B04E),
      Color(0xFF3F6BC4),
      Color(0xFF274A96),
      Color(0xFFE2B33C),
      rendered: true,
    ),
    'cap',
    PlaceLife.none,
    Color(0xFF4E8FA0),
  ),
  Place(
    BoardTheme(
      'veranda',
      'Veranda at night',
      Color(0xFFD9A074),
      Color(0xFFB9784C),
      Color(0xFF9C4E1C),
      Color(0xFF6E3210),
      Color(0xFF4A2A18),
      art: 'board_veranda',
      darkPlain: true,
    ),
    PieceStyle(
      'veranda',
      'Carved wood',
      Color(0xFFC8864E),
      Color(0xFF9A5E30),
      Color(0xFF3A2418),
      Color(0xFF1C100A),
      Color(0xFFE2B33C),
      rendered: true,
    ),
    'wood',
    PlaceLife.lamp,
    Color(0xFF3A2413),
  ),
  Place(
    BoardTheme(
      'desk',
      'Study desk',
      Color(0xFFE2DED6),
      Color(0xFFD6D2C9),
      Color(0xFF3B6B55),
      Color(0xFF32604B),
      Color(0xFF7A4F2E),
      art: 'board_desk',
      darkPlain: true,
    ),
    PieceStyle(
      'desk',
      'Marble and gold',
      Color(0xFFEDEBE6),
      Color(0xFFCFCCC5),
      Color(0xFF34363A),
      Color(0xFF16171A),
      Color(0xFFE2B33C),
      rendered: true,
    ),
    'stone',
    PlaceLife.steam,
    Color(0xFF33211A),
  ),
];

Place placeById(String id) =>
    places.firstWhere((p) => p.id == id, orElse: () => places.first);

/// The table behind a page. The board anywhere in [child] lies in its frame
/// in the picture, whatever the size of the screen: the picture was made with
/// the camera of the board. With [place] null the page looks as always.
class PlaceScene extends StatefulWidget {
  final Place? place;

  /// Goes up with every move. Then the leaves, the lamp or the steam move for
  /// a few seconds and come to rest, so nothing moves while you think.
  final int beat;
  final Widget child;
  const PlaceScene({
    super.key,
    required this.place,
    this.beat = 0,
    required this.child,
  });

  /// Is there a table around this board, with the board's frame on it?
  static bool around(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Around>()?.place != null;

  @override
  State<PlaceScene> createState() => _PlaceSceneState();
}

class _PlaceSceneState extends State<PlaceScene>
    with SingleTickerProviderStateMixin {
  late final _air = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );
  final _table = GlobalKey();

  /// Where the board is on the table.
  final _board = ValueNotifier<Rect?>(null);

  @override
  void didUpdateWidget(PlaceScene old) {
    super.didUpdateWidget(old);
    if (widget.beat != old.beat &&
        widget.place != null &&
        !MediaQuery.disableAnimationsOf(context)) {
      _air.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _air.dispose();
    _board.dispose();
    super.dispose();
  }

  void _ready() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.place;
    final scene = place == null ? null : Art.get(place.scene, _ready);
    final shade = place?.shade == null ? null : Art.get(place!.shade!, _ready);
    Widget layer(bool over) => Positioned.fill(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: place == null
              ? null
              : CustomPaint(
                  painter: _TablePainter(
                    place,
                    scene,
                    shade,
                    _board,
                    _air,
                    over: over,
                  ),
                ),
        ),
      ),
    );
    return _Around(
      place: scene == null ? null : place,
      table: _table,
      board: _board,
      // The same shape with and without a place, so the page keeps its state.
      child: Stack(
        key: _table,
        fit: StackFit.passthrough,
        children: [layer(false), widget.child, layer(true)],
      ),
    );
  }
}

/// A board on its own small piece of table, for pages with more than a board.
class OnTable extends StatelessWidget {
  final Place? place;
  final int beat;
  final Widget child;
  const OnTable({
    super.key,
    required this.place,
    this.beat = 0,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(place == null ? 0 : kRadius),
    child: PlaceScene(
      place: place,
      beat: beat,
      child: Padding(
        padding: place == null
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 36),
        child: child,
      ),
    ),
  );
}

class _Around extends InheritedWidget {
  final Place? place;
  final GlobalKey table;
  final ValueNotifier<Rect?> board;
  const _Around({
    required this.place,
    required this.table,
    required this.board,
    required super.child,
  });

  @override
  bool updateShouldNotify(_Around old) => old.place != place;
}

/// Tells the table where the board is (used by BoardView).
class BoardSpot extends SingleChildRenderObjectWidget {
  const BoardSpot({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBoardSpot(_of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderBoardSpot).around = _of(context);

  static _Around? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Around>();
}

class _RenderBoardSpot extends RenderProxyBox {
  _Around? around;
  _RenderBoardSpot(this.around);

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final a = around;
    final table = a?.table.currentContext?.findRenderObject();
    if (a == null || table == null) return;
    final at = MatrixUtils.transformRect(
      getTransformTo(table),
      Offset.zero & size,
    );
    if (at == a.board.value) return;
    // The table is painted already in this frame: move it in the next one.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached) a.board.value = at;
    });
  }
}

/// The table under the page, or (with [over]) the light that falls on the
/// board and its pieces.
class _TablePainter extends CustomPainter {
  final Place place;
  final ui.Image? scene, shade;
  final ValueNotifier<Rect?> board;
  final Animation<double> air;
  final bool over;
  _TablePainter(
    this.place,
    this.scene,
    this.shade,
    this.board,
    this.air, {
    required this.over,
  }) : super(repaint: Listenable.merge([board, air]));

  // The size of the picture, and where the board begins in it, in sides of
  // the board: WIDE, LEFT and TOP in tools/places/scene.py.
  static const _wide = 3.0, _left = 1.0, _top = .95;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Offset.zero & size, at = board.value, table = scene;
    canvas.clipRect(full);
    if (at == null || table == null) {
      if (!over) canvas.drawRect(full, Paint()..color = place.ground);
      return;
    }
    final side = at.width;
    if (over) canvas.clipPath(_outline(at));
    // Beyond its edges the picture goes on with its last pixels.
    void draw(ui.Image image, Offset moved) {
      final k = side * _wide / image.width;
      canvas.drawRect(
        full,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..shader = ImageShader(
            image,
            TileMode.clamp,
            TileMode.clamp,
            (Matrix4.diagonal3Values(k, k, 1)..setTranslationRaw(
                  at.left - _left * side + moved.dx,
                  at.top - _top * side + moved.dy,
                  0,
                ))
                .storage,
          ),
      );
    }

    if (!over) draw(table, Offset.zero);
    // A breath of wind: it starts and ends at rest.
    final t = air.value, breath = sin(pi * t) * sin(pi * t);
    final leaves = shade;
    if (leaves != null) {
      draw(
        leaves,
        Offset(sin(t * 4 * pi), .4 * sin(t * 6 * pi)) * (breath * side * .018),
      );
    }
    if (place.life == PlaceLife.lamp && breath > 0) {
      final low = breath * (.07 + .06 * sin(t * 37) * sin(t * 16));
      canvas.drawRect(
        full,
        Paint()..color = const Color(0xFF080300).withValues(alpha: low),
      );
    }
    if (place.life == PlaceLife.steam && !over && breath > 0) {
      _steam(
        canvas,
        at.topLeft + Offset(side * .74, -side * .02),
        side,
        t,
        breath,
      );
    }
  }

  /// The edge of the board with its frame, as it stands on the screen.
  static Path _outline(Rect at) {
    const e = BoardCamera.frame;
    final c = BoardCamera(at.width), s = at.width;
    Offset p(double x, double y) =>
        at.topLeft + c.project(Offset(x * s, y * s));
    final down = Offset(0, BoardCamera.thickness * s);
    return Path()..addPolygon([
      p(-e, -e), p(1 + e, -e), p(1 + e, 1 + e), //
      p(1 + e, 1 + e) + down, p(-e, 1 + e) + down, p(-e, 1 + e),
    ], true);
  }

  void _steam(Canvas canvas, Offset cup, double side, double t, double breath) {
    for (var i = 0; i < 5; i++) {
      final f = (t * 1.6 + i / 5) % 1;
      final at =
          cup + Offset(sin(f * 7 + i * 2) * .02 * (1 + f), -f * .16) * side;
      final r = (.02 + f * .05) * side;
      canvas.drawCircle(
        at,
        r,
        Paint()
          ..shader = ui.Gradient.radial(at, r, [
            const Color(0xFFFFF0E1)
                .withValues(alpha: .16 * sin(pi * f) * breath),
            const Color(0x00FFF0E1),
          ]),
      );
    }
  }

  @override
  bool shouldRepaint(_TablePainter old) =>
      old.place != place || old.scene != scene || old.shade != shade;
}
