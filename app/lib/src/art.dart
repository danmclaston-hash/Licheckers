import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// The rendered pictures of pieces and boards (assets/art, made by
/// tools/pieces3d and tools/places). Each is read once and kept: a board needs
/// them on every frame. Until one is ready the board draws its plain colours.
abstract final class Art {
  static final _ready = <String, ui.Image>{};
  static final _loading = <String, Future<void>>{};

  /// The picture, or null while it loads; then [onReady] is called once.
  static ui.Image? get(String name, void Function() onReady) {
    final image = _ready[name];
    if (image == null) {
      (_loading[name] ??= _load(name)).then((_) {
        if (_ready.containsKey(name)) onReady();
      });
    }
    return image;
  }

  /// The rendered set [name] in two other colours. The gold of the crowns
  /// stays gold.
  static ui.Image? tinted(String name, Color light, Color dark, void Function() onReady) {
    final key = '$name ${light.toARGB32()} ${dark.toARGB32()}';
    final done = _ready[key];
    if (done != null) return done;
    final plain = get(name, () => tinted(name, light, dark, onReady));
    if (plain == null) return null;
    (_loading[key] ??= _tint(key, plain, light, dark)).then((_) {
      if (_ready.containsKey(key)) onReady();
    });
    return null;
  }

  static Future<void> _tint(String key, ui.Image plain, Color light, Color dark) async {
    final data = await plain.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
    if (data == null) return;
    final px = data.buffer.asUint8List(), out = Uint8List(px.length);
    final w = plain.width, half = w ~/ 2;
    for (var i = 0; i < px.length; i += 4) {
      final x = i ~/ 4 % w, a = px[i + 3];
      if (a == 0) continue;
      // Both sides take their light and shadow from the white pieces.
      final from = x < half ? i : i - half * 4;
      final r = px[from], g = px[from + 1], b = px[from + 2];
      final top = max(r, max(g, b)), low = min(r, min(g, b));
      final gold = top == 0 ? 0.0 : (((top - low) / top - .3) / .15).clamp(0.0, 1.0);
      final c = x < half ? light : dark, shade = top / 250;
      int mix(double to, int was) =>
          ((to * 255 * shade * (1 - gold) + was * gold).clamp(0, 255) * px[from + 3] / 255).round();
      out
        ..[i] = mix(c.r, r)
        ..[i + 1] = mix(c.g, g)
        ..[i + 2] = mix(c.b, b)
        ..[i + 3] = px[from + 3];
    }
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(out, w, plain.height, ui.PixelFormat.rgba8888, done.complete);
    final image = await done.future;
    // A host who tries many colours must not fill the memory.
    final old = [for (final k in _ready.keys) if (k.contains(' ')) k];
    for (final k in old.take(max(0, old.length - 2))) {
      _ready.remove(k);
      _loading.remove(k);
    }
    _ready[key] = image;
  }

  static Future<void> _load(String name) async {
    try {
      final data = await rootBundle.load('assets/art/$name.webp');
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final image = (await codec.getNextFrame()).image;
      // The table of a place is big. Only the last one is kept; one that is
      // still on a page lives as long as that page.
      if (name.startsWith('place_')) {
        final of = name.split('_')[1];
        _ready.removeWhere((n, _) => n.startsWith('place_') && n.split('_')[1] != of);
        _loading.removeWhere((n, _) => n.startsWith('place_') && n.split('_')[1] != of);
      }
      _ready[name] = image;
    } catch (_) {
      _loading.remove(name); // try again the next time it is asked for
    }
  }
}

/// The 3D board: where a point of the flat board (0..[side] both ways) is on
/// the screen when you look at the board from your seat. The angle is the one
/// the pieces were rendered with.
class BoardCamera {
  final double side;
  const BoardCamera(this.side);

  static const _angle = 52 * pi / 180, _distance = 3.2;
  static final _sin = sin(_angle), _cos = cos(_angle);

  /// The frame around the squares, and the thickness of the board, both in
  /// parts of the side.
  static const frame = .03, thickness = .035;

  /// Chosen so that the near edge fills the width.
  static final _zoom = .985 * (_distance - (.5 + frame) * _cos) / (1 + 2 * frame);
  static const _middle = .335;

  /// Height of the picture in parts of its width.
  static const height = .765;

  /// For Canvas.transform: draws anything flat lying on the board.
  Float64List get matrix {
    final w0 = _distance + _cos / 2, wy = -_cos / side;
    return Float64List(16)
      ..[0] = _zoom
      ..[4] = side / 2 * wy
      ..[12] = -_zoom * side / 2 + side / 2 * w0
      ..[5] = _zoom * _sin + _middle * side * wy
      ..[13] = -_zoom * _sin * side / 2 + _middle * side * w0
      ..[7] = wy
      ..[10] = 1
      ..[15] = w0;
  }

  /// How big things are at this place: near ones bigger.
  double scale(Offset flat) => _zoom / (_distance - (flat.dy / side - .5) * _cos);

  Offset project(Offset flat) {
    final k = scale(flat);
    return Offset((flat.dx - side / 2) * k + side / 2,
        (flat.dy - side / 2) * _sin * k + _middle * side);
  }

  /// The point of the board under a finger. People touch the top of a piece,
  /// which stands [lift] (in parts of the side) above the board.
  Offset unproject(Offset screen, {double lift = 0}) {
    final y = screen.dy / side - _middle;
    // Solve y = zoom * (v * sin - lift * cos) / (distance - v * cos).
    final v = (y * _distance + _zoom * lift * _cos) / (_zoom * _sin + y * _cos);
    final flat = Offset(0, (v + .5) * side);
    return Offset((screen.dx - side / 2) / scale(flat) + side / 2, flat.dy);
  }
}
