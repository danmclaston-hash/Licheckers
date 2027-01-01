import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show Color;

/// The colour rules of an advertised tournament: whatever brand and picture a
/// host brings, the texts can be read, the two sides cannot be mixed up, and
/// nothing around the board is brighter or busier than the board.
///
/// The app of every player uses these rules when it draws, so a host cannot
/// go around them.

const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

double _ratio(double a, double b) => (max(a, b) + .05) / (min(a, b) + .05);

double contrastRatio(Color a, Color b) => _ratio(a.computeLuminance(), b.computeLuminance());

Color mixed(Color a, Color b, double t) => Color.lerp(a, b, t)!;

/// Limits. Tune them on real phone screens.
const minTextContrast = 4.5;
const minPieceOnSquare = 3.0;
const minSideApart = 4.5;
const maxRestless = 5.0;
const maxDarkLight = .09;

/// Black or white, whichever reads better on [c].
Color inkOn(Color c) =>
    contrastRatio(c, const Color(0xFF111111)) >= contrastRatio(c, _white)
        ? const Color(0xFF111111)
        : _white;

/// The shade of [c] nearest to it that people can read on every one of [on].
Color readableOn(Color c, List<Color> on, {required bool dark}) {
  final end = dark ? _white : _black;
  for (var step = 0; step < 20; step++) {
    final shade = mixed(c, end, step / 20);
    if (on.every((b) => contrastRatio(shade, b) >= minTextContrast)) return shade;
  }
  return end;
}

/// Two piece colours that nobody can mix up, as near as possible to the wish.
/// The lighter one is always the light side.
({Color light, Color dark, bool moved}) pieceColours(Color one, Color two, Color square) {
  final turned = one.computeLuminance() < two.computeLuminance();
  final wish = turned ? (two, one) : (one, two);
  var (a, b) = wish;
  for (var n = 0;
      n < 60 && (a.computeLuminance() < .5 || contrastRatio(a, square) < minPieceOnSquare * 1.1);
      n++) {
    a = mixed(a, _white, .06);
  }
  for (var n = 0; n < 60 && (b.computeLuminance() > .1 || contrastRatio(a, b) < 6); n++) {
    b = mixed(b, _black, .06);
  }
  bool far(Color x, Color y) =>
      (x.r - y.r).abs() + (x.g - y.g).abs() + (x.b - y.b).abs() > .12;
  return (light: a, dark: b, moved: turned || far(a, wish.$1) || far(b, wish.$2));
}

/// The colours of a picture (RGBA bytes), the most used lively one first. A
/// black, white or grey logo stays grey.
List<Color> pictureColours(Uint8List px) {
  final boxes = <int, ({bool lively, List<int> sum})>{};
  final score = <int, double>{};
  var all = 0;
  final mean = [0, 0, 0];
  for (var i = 0; i + 3 < px.length; i += 4) {
    if (px[i + 3] < 128) continue;
    final r = px[i], g = px[i + 1], b = px[i + 2];
    all++;
    mean[0] += r;
    mean[1] += g;
    mean[2] += b;
    final top = max(r, max(g, b)), low = min(r, min(g, b));
    final sat = top == 0 ? 0.0 : (top - low) / top;
    final lively = sat >= .2 && top >= 30 && low <= 225;
    final key = (r >> 5) << 6 | (g >> 5) << 3 | (b >> 5);
    score[key] = (score[key] ?? 0) + (lively ? .4 + sat : .15);
    final s = boxes.putIfAbsent(key, () => (lively: lively, sum: [0, 0, 0, 0])).sum;
    s[0] += r;
    s[1] += g;
    s[2] += b;
    s[3]++;
  }
  if (all == 0) return const [];
  final keys = score.keys.toList()..sort((a, b) => score[b]!.compareTo(score[a]!));
  Color of(List<int> s, int n) => Color.fromARGB(255, s[0] ~/ n, s[1] ~/ n, s[2] ~/ n);
  final big = [for (final k in keys) if (boxes[k]!.sum[3] > all * .01) boxes[k]!];
  final main = big.where((b) => b.lively).firstOrNull;
  final out = [main == null ? of(mean, all) : of(main.sum, main.sum[3])];
  for (final b in big) {
    final c = of(b.sum, b.sum[3]);
    double d(double x, double y) => (x - y) * (x - y);
    if (out.every((o) => d(o.r, c.r) + d(o.g, c.g) + d(o.b, c.b) > .055)) out.add(c);
    if (out.length == 6) break;
  }
  return out;
}

/// Why a picture cannot be printed on a piece.
enum StampIssue { photo, detailed, empty, block, long }

/// The shape of a logo without its background: how strong it is at each
/// point (0 to 255), and the box around it.
({Uint8List alpha, int x, int y, int width, int height, StampIssue? issue}) logoShape(
    Uint8List px, int w, int h) {
  List<int> at(int x, int y) {
    final i = (y * w + x) * 4;
    return [px[i], px[i + 1], px[i + 2], px[i + 3]];
  }

  final edge = [
    for (var x = 0; x < w; x++) ...[at(x, 0), at(x, h - 1)],
    for (var y = 0; y < h; y++) ...[at(0, y), at(w - 1, y)],
  ];
  final clear = edge.where((c) => c[3] < 40).length > edge.length / 2;
  final back = [
    for (var k = 0; k < 3; k++) ([for (final c in edge) c[k]]..sort())[edge.length >> 1]
  ];
  double away(List<int> c) => sqrt(pow(c[0] - back[0], 2) + pow(c[1] - back[1], 2) + pow(c[2] - back[2], 2));
  final even = clear || edge.where((c) => away(c) < 50).length > edge.length * .85;
  final alpha = Uint8List(w * h);
  var x0 = w, x1 = 0, y0 = h, y1 = 0, n = 0, turns = 0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final c = at(x, y);
      final v = clear ? c[3] / 255 : ((away(c) - 40) / 50).clamp(0.0, 1.0);
      final i = y * w + x;
      alpha[i] = (v * 255).round();
      if (v > .5) {
        n++;
        x0 = min(x0, x);
        x1 = max(x1, x);
        y0 = min(y0, y);
        y1 = max(y1, y);
      }
      if (x > 0 && (v > .5) != (alpha[i - 1] > 127)) turns++;
    }
  }
  final bw = max(1, x1 - x0 + 1), bh = max(1, y1 - y0 + 1);
  final issue = !even
      ? StampIssue.photo
      : n < w * h * .004
          ? StampIssue.empty
          : turns / bh > 9
              ? StampIssue.detailed
              : n / (bw * bh) > .93
                  ? StampIssue.block
                  : max(bw / bh, bh / bw) > 5
                      ? StampIssue.long
                      : null;
  return (alpha: alpha, x: min(x0, w - 1), y: min(y0, h - 1), width: bw, height: bh, issue: issue);
}

/// What a background does to the eye.
class Backdrop {
  /// Its light (0 to 1), how restless it is, and its darkest and lightest part.
  final double light, restless;
  final Color darkest, lightest;
  const Backdrop(this.light, this.restless, this.darkest, this.lightest);
}

double _seen(double y) => y > .008856 ? 116 * pow(y, 1 / 3) - 16 : 903.3 * y; // 0 to 100

Backdrop measure(List<Color> px) {
  final all = [for (final c in px) (c.computeLuminance(), c)]..sort((a, b) => a.$1.compareTo(b.$1));
  final seen = [for (final (y, _) in all) _seen(y)];
  final m = seen.reduce((a, b) => a + b) / seen.length;
  (double, Color) at(double q) => all[(q * (all.length - 1)).floor()];
  return Backdrop(
    all.fold(0.0, (s, x) => s + x.$1) / all.length,
    sqrt(seen.fold(0.0, (s, v) => s + (v - m) * (v - m)) / seen.length),
    at(.02).$2,
    at(.98).$2,
  );
}

/// The thinnest cover that makes a picture ([px], RGBA) calm behind a page.
({Color cover, Backdrop result}) calm(Uint8List px,
    {required Color brand, required Color ink, required bool dark, required double boardLight}) {
  final most = dark ? maxDarkLight : boardLight;
  var cover = dark
      ? mixed(const Color(0xFF101210), brand, .08)
      : mixed(const Color(0xFFD4D4CE), brand, .1);
  while (cover.computeLuminance() > most * .93) {
    cover = mixed(cover, _black, .02); // never brighter than the board
  }
  final points = [
    for (var i = 0; i + 3 < px.length; i += 4) Color.fromARGB(255, px[i], px[i + 1], px[i + 2])
  ];
  for (var a = .3; a < 1; a += .04) {
    final m = measure([for (final p in points) mixed(p, cover, a)]);
    if (contrastRatio(ink, m.darkest) >= minTextContrast * 1.08 &&
        contrastRatio(ink, m.lightest) >= minTextContrast * 1.08 &&
        m.restless <= maxRestless * .9 &&
        m.light <= most * .97) {
      return (cover: cover.withValues(alpha: a), result: m);
    }
  }
  return (cover: cover, result: measure([cover]));
}
