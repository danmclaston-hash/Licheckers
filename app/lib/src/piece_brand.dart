import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'theme.dart';

/// What a sponsor puts on the pieces of one side: words, or a logo in one
/// colour. Only the men wear it; a king shows its crown.
class PieceMark {
  final String words;

  /// A white shape (see BrandPicture.stamp). The board gives it the right ink.
  final ui.Image? stamp;
  const PieceMark({this.words = '', this.stamp});

  @override
  bool operator ==(Object other) =>
      other is PieceMark && other.words == words && identical(other.stamp, stamp);
  @override
  int get hashCode => Object.hash(words, stamp);
}

class PieceBrand {
  final PieceMark? light, dark;
  const PieceBrand({this.light, this.dark});

  @override
  bool operator ==(Object other) =>
      other is PieceBrand && other.light == light && other.dark == dark;
  @override
  int get hashCode => Object.hash(light, dark);
}

/// The radius of a piece on a small phone, in points.
const _smallRadius = 18.0;

/// Letters lower than this cannot be read on a small phone.
const minLetterSize = 5.5, goodLetterSize = 7.2;

TextStyle _letters(double size, Color ink) => TextStyle(
    fontSize: size, fontFamily: appFont, fontWeight: FontWeight.w800, color: ink, height: 1.04);

final _known = <String, ({List<String> lines, double size})>{};

/// The words of a piece on one or two lines: the cut with the biggest letters.
/// [size] is the height of the letters in parts of the radius.
({List<String> lines, double size}) pieceWords(String text) {
  final words = text.trim().toUpperCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return (lines: const [], size: 0);
  final key = words.join(' ');
  final known = _known[key];
  if (known != null) return known;
  if (_known.length > 50) _known.clear();
  double width(String line) {
    final tp = TextPainter(
        text: TextSpan(text: line, style: _letters(100, const Color(0xFF000000))),
        textDirection: TextDirection.ltr)
      ..layout();
    final w = tp.width;
    tp.dispose();
    return max(1, w);
  }

  ({List<String> lines, double size}) best = (lines: const [], size: 0);
  for (var i = 0; i < words.length; i++) {
    final lines = [if (i > 0) words.take(i).join(' '), words.skip(i).join(' ')];
    final two = lines.length > 1;
    final size = min(two ? .5 : .62, (two ? 1.36 : 1.54) * 100 / lines.map(width).reduce(max));
    if (size > best.size) best = (lines: lines, size: size);
  }
  return _known[key] = best;
}

/// How high the letters are on a small phone, in points.
double letterSize(String words) => pieceWords(words).size * _smallRadius;

/// Draws [mark] around the middle of a piece with the radius [r].
void paintMark(Canvas canvas, double r, PieceMark mark, Color ink) {
  final stamp = mark.stamp;
  if (stamp != null) {
    final k = r * 1.3 / sqrt(stamp.width * stamp.width + stamp.height * stamp.height);
    canvas.drawImageRect(
      stamp,
      Rect.fromLTWH(0, 0, stamp.width.toDouble(), stamp.height.toDouble()),
      Rect.fromCenter(center: Offset.zero, width: stamp.width * k, height: stamp.height * k),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = ColorFilter.mode(ink, BlendMode.srcIn),
    );
    return;
  }
  final w = pieceWords(mark.words);
  if (w.lines.isEmpty) return;
  final tp = TextPainter(
    text: TextSpan(text: w.lines.join('\n'), style: _letters(w.size * r, ink)),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  tp.dispose();
}
