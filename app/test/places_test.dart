import 'dart:io';
import 'dart:ui' as ui;

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/src/art.dart';
import 'package:licheckers/src/game_controller.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/online/sponsor.dart';
import 'package:licheckers/src/places.dart';
import 'package:licheckers/src/screens/game_screen.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers/src/settings_pages/look_pages.dart';
import 'package:licheckers/src/sounds.dart';
import 'package:licheckers/src/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ui.Image> _picture(String name) async {
  for (var i = 0; i < 200; i++) {
    final image = Art.get(name, () {});
    if (image != null) return image;
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  throw StateError('no picture $name');
}

/// The mean brightness of a part of a picture, as the eye sees it (0..1).
Future<double> _light(ui.Image image, Rect part) async {
  final data = (await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!;
  var sum = 0.0, n = 0;
  for (var y = part.top.toInt(); y < part.bottom; y++) {
    for (var x = part.left.toInt(); x < part.right; x++) {
      final i = (y * image.width + x) * 4;
      sum += Color.fromARGB(255, data.getUint8(i), data.getUint8(i + 1), data.getUint8(i + 2))
          .computeLuminance();
      n++;
    }
  }
  return sum / n;
}

Future<ProviderContainer> _container(AppSettings Function(AppSettings) change) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [prefsProvider.overrideWithValue(prefs)]);
  addTearDown(c.dispose);
  c.read(settingsProvider.notifier).change(change);
  return c;
}

Widget _app(ProviderContainer c, Widget page, {String code = 'en'}) =>
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        key: UniqueKey(),
        locale: Locale(code),
        supportedLocales: supportedCodes.map(Locale.new),
        localizationsDelegates: appLocalizationsDelegates,
        theme: appTheme(Brightness.light),
        home: page,
      ),
    );

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() => Sounds.instance.sound = false);

  test('the pictures are made with the camera of the board', () {
    final py = File('../tools/places/scene.py').readAsStringSync();
    expect(py, contains('ANGLE, DISTANCE, FRAME = math.radians(52), 3.2, .03'));
    expect(py, contains('MIDDLE = .335'));
    expect(py, contains('WIDE, HIGH, LEFT, TOP, PIXELS = 3.0, 2.7, 1.0, .95, 680'));
    expect(BoardCamera.frame, .03);
    // The middle of the board, seen from the seat.
    expect(const BoardCamera(1).project(const Offset(.5, .5)).dy, closeTo(.335, 1e-9));
  });

  testWidgets('every place has its pictures and sounds', (tester) async {
    await tester.runAsync(() async {
      for (final p in places) {
        final scene = await _picture(p.scene);
        expect(scene.width / scene.height, closeTo(3.0 / 2.7, .01), reason: p.id);
        final pieces = await _picture(p.pieces.art), board = await _picture(p.board.art!);
        expect(pieces.width, pieces.height * 4);
        expect(board.width, board.height * 2);
        if (p.shade != null) await _picture(p.shade!);
        expect(File('assets/art/small_${p.id}.webp').existsSync(), isTrue);
        for (final s in ['move', 'capture']) {
          expect(File('assets/sounds/${s}_${p.material}.wav').existsSync(), isTrue);
        }
      }
    });
  });

  testWidgets('pieces are easy to see at every place', (tester) async {
    await tester.runAsync(() async {
      for (final p in places) {
        final pieces = await _picture(p.pieces.art), board = await _picture(p.board.art!);
        final cell = pieces.height.toDouble(), half = board.height.toDouble();
        final square = await _light(board, Rect.fromLTWH(half, 0, half, half));
        Future<double> top(int column) => _light(
            pieces,
            Rect.fromCenter(
                center: Offset((column + .5) * cell, cell * .61),
                width: cell * .3,
                height: cell * .16));
        final white = await top(0), black = await top(2);
        double contrast(double a, double b) =>
            a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
        printOnFailure('${p.id} $white $black $square');
        expect(contrast(white, black), greaterThan(2), reason: '${p.id}: the two sides');
        expect(contrast(white, square), greaterThan(1.5), reason: '${p.id}: light pieces');
        // By brightness and not by colour alone: some people see red and
        // brown, or blue and green, as the same.
        expect(contrast(black, square), greaterThan(1.3), reason: '${p.id}: dark pieces');
      }
    });
  });

  test('settings: the old 3D switch is kept, clear colours win', () {
    expect(AppSettings.fromJson(const {'view3d': true}).look, BoardLook.seat);
    expect(AppSettings.fromJson(const {'view3d': false}).look, BoardLook.flat);
    final s = AppSettings.fromJson(
        const AppSettings(look: BoardLook.place, place: 'desk').toJson());
    expect((s.shownPlace!.id, s.shownBoard.id, s.shownPieces.id, s.shown3d),
        ('desk', 'desk', 'desk', true));
    final clear = s.copyWith(highContrast: true);
    expect((clear.shownPlace, clear.shownBoard.id, clear.shown3d), (null, 'contrast', false));
    expect(AppSettings.fromJson(const {'look': 'place', 'place': 'gone'}).shownPlace, places.first);
  });

  for (final size in const [Size(360, 640), Size(412, 915), Size(1024, 700), Size(1920, 1000)]) {
    testWidgets('a game fits at every place, $size', (tester) async {
      _size(tester, size);
      for (final (i, p) in places.indexed) {
        final c = await _container(
            (s) => s.copyWith(look: BoardLook.place, place: p.id, sound: false));
        await tester.runAsync(() => _picture(p.scene));
        final g = c.read(gameProvider)
          ..start(GameSetup(Variants.byId(const ['russian', 'canadian', 'turkish', 'international'][i]), null, white));
        await tester.pumpWidget(_app(c, const GameScreen(), code: supportedCodes[i + 2]));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: p.id);
        // A tap goes through the light to the board, and after the move the
        // place comes to rest.
        final m = g.game!.legal.first, n = g.game!.rules.size;
        final box = tester.getRect(find.descendant(
            of: find.byType(BoardSpot), matching: find.byType(CustomPaint)));
        Offset at(int sq) =>
            box.topLeft +
            BoardCamera(box.width)
                .project(Offset((sq % n + .5) / n, (sq ~/ n + .5) / n) * box.width);
        await tester.tapAt(at(m.from));
        await tester.pump();
        await tester.tapAt(at(m.to));
        await tester.pumpAndSettle();
        expect(g.game!.moves, hasLength(1), reason: p.id);
        expect(tester.takeException(), isNull, reason: p.id);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  testWidgets('the sponsor of a tournament keeps the look he paid for', (tester) async {
    _size(tester, const Size(412, 915));
    final c = await _container((s) => s.copyWith(look: BoardLook.place, sound: false));
    c.read(gameProvider).start(const GameSetup(Variants.russian, null, white));
    for (final on in [true, false]) {
      await tester.pumpWidget(_app(c, SponsorPieces(on: on, child: const GameScreen())));
      await tester.pumpAndSettle();
      expect(tester.widget<PlaceScene>(find.byType(PlaceScene)).place == null, on);
    }
  });

  testWidgets('choose a place in the settings', (tester) async {
    for (final code in supportedCodes) {
      _size(tester, const Size(360, 1500));
      final c = await _container((s) => s);
      final l = await L.delegate.load(Locale(code));
      await tester.pumpWidget(_app(
          c, const Scaffold(body: SingleChildScrollView(child: BoardPage())), code: code));
      await tester.tap(find.text(l.viewPlaces));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.place_desk));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: code);
      expect(c.read(settingsProvider).shownPlace?.id, 'desk');
      expect(find.text(l.pieces), findsNothing, reason: 'they come with the place');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
