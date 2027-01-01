import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:http/http.dart' as http;

import 'balance.dart';

/// Sponsor logos: checks, loading from a link, and what can be made
/// of them.
///
/// The real safety check (adult content, fake brands) is done by a person: the
/// owner approves every sponsor before players see it (online/sponsor.dart).

const maxLogoBytes = 2 * 1024 * 1024; // 2 MB
const _okExt = {'png', 'jpg', 'jpeg', 'webp'};

/// Why a logo was refused. A code, so the screen can say it in any language.
enum LogoIssue { svg, type, big, empty, https, link, http, webpage, notPicture }

class LogoError implements Exception {
  final LogoIssue issue;
  final int httpCode;
  const LogoError(this.issue, [this.httpCode = 0]);
  @override
  String toString() => 'LogoError($issue)';
}

/// null = fine, otherwise why the file is refused.
LogoIssue? logoFileProblem(String name, int size) {
  final dot = name.lastIndexOf('.');
  final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  if (ext == 'svg') return LogoIssue.svg;
  if (ext.isNotEmpty && !_okExt.contains(ext)) return LogoIssue.type;
  if (size > maxLogoBytes) return LogoIssue.big;
  if (size == 0) return LogoIssue.empty;
  return null;
}

/// What kind of picture this really is, from its first bytes (a name can
/// lie): png, jpg, webp, or null.
String? pictureType(Uint8List b) {
  bool at(int i, List<int> x) {
    for (var k = 0; k < x.length; k++) {
      if (b.length <= i + k || b[i + k] != x[k]) return false;
    }
    return true;
  }

  if (at(0, [0x89, 0x50, 0x4E, 0x47])) return 'png';
  if (at(0, [0xFF, 0xD8, 0xFF])) return 'jpg';
  if (at(0, [0x52, 0x49, 0x46, 0x46]) && at(8, [0x57, 0x45, 0x42, 0x50])) return 'webp';
  return null;
}

/// Downloads a picture from a link.
Future<Uint8List> fetchLogo(String link) async {
  final uri = Uri.tryParse(link.trim());
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    throw const LogoError(LogoIssue.https);
  }
  http.Response r;
  try {
    r = await http.get(uri).timeout(const Duration(seconds: 15));
  } catch (_) {
    throw const LogoError(LogoIssue.link);
  }
  if (r.statusCode != 200) {
    throw LogoError(LogoIssue.http, r.statusCode);
  }
  final type = r.headers['content-type'] ?? '';
  if (type.contains('svg')) throw const LogoError(LogoIssue.svg);
  if (type.isNotEmpty && !type.startsWith('image/')) {
    throw const LogoError(LogoIssue.webpage);
  }
  final err = logoFileProblem(uri.path, r.bodyBytes.length);
  if (err != null) throw LogoError(err);
  return r.bodyBytes;
}

/// A picture that a host brought, and what we can do with it.
class BrandPicture {
  /// The file, as it goes to the store.
  final Uint8List file;

  /// Its colours, the most important one first.
  final List<Color> colours;

  /// The logo in one colour for the pieces (a PNG), or why that is not possible.
  final Uint8List? stamp;
  final StampIssue? issue;

  /// A very small, soft copy for behind the page (a PNG of some kilobytes).
  final Uint8List wall;
  const BrandPicture(this.file, this.colours, this.stamp, this.issue, this.wall);

  /// Throws [LogoError] if [file] is not a picture.
  static Future<BrandPicture> read(Uint8List file) async {
    if (pictureType(file) == null) throw const LogoError(LogoIssue.type);
    ui.Image image;
    try {
      image = await _open(file, 220);
      // A tall picture is still too big when only its width is small.
      if (image.height > 220) {
        final width = max(1, image.width * 220 ~/ image.height);
        image.dispose();
        image = await _open(file, width);
      }
    } catch (_) {
      throw const LogoError(LogoIssue.notPicture);
    }
    final data = await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
    if (data == null) throw const LogoError(LogoIssue.notPicture);
    final px = data.buffer.asUint8List();
    final shape = logoShape(px, image.width, image.height);
    final wall = await _wall(image);
    final stamp = shape.issue != null ? null : await _stamp(shape.alpha, image.width, shape);
    image.dispose();
    return BrandPicture(file, pictureColours(px), stamp, shape.issue, wall);
  }

  static Future<ui.Image> _open(Uint8List file, int width) async =>
      (await (await ui.instantiateImageCodec(file, targetWidth: width, allowUpscaling: false)).getNextFrame()).image;

  static Future<Uint8List> _png(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  /// White where the logo is; the board gives it the right ink.
  static Future<Uint8List> _stamp(Uint8List alpha, int w,
      ({Uint8List alpha, int x, int y, int width, int height, StampIssue? issue}) s) {
    final out = Uint8List(s.width * s.height * 4);
    for (var y = 0; y < s.height; y++) {
      for (var x = 0; x < s.width; x++) {
        final a = alpha[(y + s.y) * w + x + s.x], i = (y * s.width + x) * 4;
        out
          ..[i] = a // the picture format wants colours already thinned
          ..[i + 1] = a
          ..[i + 2] = a
          ..[i + 3] = a;
      }
    }
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(out, s.width, s.height, ui.PixelFormat.rgba8888, done.complete);
    return done.future.then(_png);
  }

  static Future<Uint8List> _wall(ui.Image image) async {
    const w = 24.0, h = 48.0;
    final k = max(w / image.width, h / image.height);
    final from = Size(w / k, h / k);
    final rec = ui.PictureRecorder();
    Canvas(rec)
      ..drawColor(const Color(0xFFFFFFFF), BlendMode.src)
      ..drawImageRect(
          image,
          Rect.fromLTWH((image.width - from.width) / 2, (image.height - from.height) / 2, from.width, from.height),
          const Rect.fromLTWH(0, 0, w, h),
          Paint()..filterQuality = FilterQuality.medium);
    return _png(rec.endRecording().toImageSync(w.toInt(), h.toInt()));
  }
}
