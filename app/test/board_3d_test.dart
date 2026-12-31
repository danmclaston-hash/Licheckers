import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/src/art.dart';
import 'package:licheckers/src/board_view.dart';
import 'package:licheckers/src/theme.dart';
import 'package:vector_math/vector_math_64.dart' show Matrix4, Vector3;

void main() {
  const c = BoardCamera(800);

  test('the camera: what is drawn flat, where pieces stand and where you tap agree', () {
    final m = Matrix4.fromFloat64List(c.matrix);
    for (final x in [0.0, 130.0, 400.0, 800.0]) {
      for (final y in [0.0, 250.0, 400.0, 800.0]) {
        final p = c.project(Offset(x, y));
        final q = m.perspectiveTransform(Vector3(x, y, 0));
        expect((p - Offset(q.x, q.y)).distance, lessThan(.01));
        expect((c.unproject(p) - Offset(x, y)).distance, lessThan(.01));
        expect(p.dx, inInclusiveRange(0, 800));
        expect(p.dy, inInclusiveRange(0, 800 * BoardCamera.height));
      }
    }
    expect(c.scale(const Offset(0, 800)), greaterThan(c.scale(Offset.zero)));
  });

  for (final flipped in [false, true]) {
    for (final view3d in [false, true]) {
      testWidgets('every square can be tapped (3D: $view3d, turned: $flipped)', (tester) async {
        final got = <int>[];
        await tester.pumpWidget(MaterialApp(
          home: Center(
            child: SizedBox(
              width: 400,
              child: BoardView(
                position: Position.initial(Variants.byId('international')),
                theme: boardThemeById('timber'),
                style: pieceStyleById('marble'),
                view3d: view3d,
                flipped: flipped,
                onTap: got.add,
              ),
            ),
          ),
        ));
        final box = tester.getRect(find.byType(CustomPaint).last);
        const camera = BoardCamera(400);
        for (var sq = 0; sq < 100; sq++) {
          final row = flipped ? 9 - sq ~/ 10 : sq ~/ 10, col = flipped ? 9 - sq % 10 : sq % 10;
          final flat = Offset((col + .5) * 40, (row + .5) * 40);
          await tester.tapAt(box.topLeft + (view3d ? camera.project(flat) : flat));
        }
        expect(got, [for (var i = 0; i < 100; i++) i]);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('every set and material has its picture', (tester) async {
    await tester.runAsync(() async {
      for (final name in {
        for (final p in pieceStyles) p.art,
        for (final t in boardThemes) ?t.art,
      }) {
        var ready = false;
        for (var i = 0; i < 100 && !ready; i++) {
          final image = Art.get(name, () {});
          ready = image != null;
          if (!ready) await Future<void>.delayed(const Duration(milliseconds: 20));
          if (ready) expect(image.width, image.height * 2);
        }
        expect(ready, isTrue, reason: name);
      }
    });
  });
}
