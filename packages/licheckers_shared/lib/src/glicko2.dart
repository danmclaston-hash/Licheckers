import 'dart:math';

/// A player's rating, Glicko-2 style (the system lichess uses).
///
///  - [rating]: the strength number everyone sees (new players start at 1500)
///  - [deviation]: how unsure we are. High = few games played, so the
///    rating moves a lot after each game. It shrinks as you play.
///  - [volatility]: how up-and-down the player's results are.
class Rating {
  final double rating, deviation, volatility;
  final int games;
  const Rating({
    this.rating = 1500,
    this.deviation = 350,
    this.volatility = 0.06,
    this.games = 0,
  });

  /// "Provisional" (shown as 1500?) until the rating has settled.
  bool get provisional => deviation > 110;

  int get shown => rating.round();

  Map<String, Object> toJson() =>
      {'r': rating, 'd': deviation, 'v': volatility, 'g': games};

  factory Rating.fromJson(Map<String, dynamic> j) => Rating(
        rating: (j['r'] as num?)?.toDouble() ?? 1500,
        deviation: (j['d'] as num?)?.toDouble() ?? 350,
        volatility: (j['v'] as num?)?.toDouble() ?? 0.06,
        games: (j['g'] as num?)?.toInt() ?? 0,
      );

  @override
  String toString() => provisional ? '$shown?' : '$shown';
}

/// Score of one game for the player: 1 win, 0.5 draw, 0 loss.
class RatedResult {
  final Rating opponent;
  final double score;
  const RatedResult(this.opponent, this.score);
}

const _scale = 173.7178; // converts between the shown scale and Glicko-2's
const _tau = 0.5; // how fast volatility may change (0.3 to 1.2 is normal)
const _maxDeviation = 350.0;
const _minDeviation = 45.0; // keeps active players' ratings responsive

/// The new rating after [results] (usually one game, updated right away
/// like lichess does). With no results, only the uncertainty grows.
Rating updateRating(Rating me, List<RatedResult> results) {
  final mu = (me.rating - 1500) / _scale;
  final phi = me.deviation / _scale;
  final sigma = me.volatility;

  if (results.isEmpty) {
    final p = sqrt(phi * phi + sigma * sigma) * _scale;
    return Rating(
        rating: me.rating,
        deviation: min(p, _maxDeviation),
        volatility: sigma,
        games: me.games);
  }

  double g(double phiJ) => 1 / sqrt(1 + 3 * phiJ * phiJ / (pi * pi));
  double e(double muJ, double phiJ) => 1 / (1 + exp(-g(phiJ) * (mu - muJ)));

  var vInv = 0.0, deltaSum = 0.0;
  for (final r in results) {
    final muJ = (r.opponent.rating - 1500) / _scale;
    final phiJ = r.opponent.deviation / _scale;
    final gj = g(phiJ), ej = e(muJ, phiJ);
    vInv += gj * gj * ej * (1 - ej);
    deltaSum += gj * (r.score - ej);
  }
  final v = 1 / vInv;
  final delta = v * deltaSum;

  // New volatility (Illinois method, step 5 of Glickman's paper).
  final a = log(sigma * sigma);
  double f(double x) {
    final ex = exp(x);
    final num1 = ex * (delta * delta - phi * phi - v - ex);
    final den1 = 2 * pow(phi * phi + v + ex, 2);
    return num1 / den1 - (x - a) / (_tau * _tau);
  }

  var aa = a;
  double bb;
  if (delta * delta > phi * phi + v) {
    bb = log(delta * delta - phi * phi - v);
  } else {
    var k = 1;
    while (f(a - k * _tau) < 0) {
      k++;
    }
    bb = a - k * _tau;
  }
  var fa = f(aa), fb = f(bb);
  for (var i = 0; i < 100 && (bb - aa).abs() > 1e-6; i++) {
    final c = aa + (aa - bb) * fa / (fb - fa);
    final fc = f(c);
    if (fc * fb <= 0) {
      aa = bb;
      fa = fb;
    } else {
      fa /= 2;
    }
    bb = c;
    fb = fc;
  }
  final newSigma = exp(aa / 2);

  final phiStar = sqrt(phi * phi + newSigma * newSigma);
  final newPhi = 1 / sqrt(1 / (phiStar * phiStar) + 1 / v);
  final newMu = mu + newPhi * newPhi * deltaSum;

  return Rating(
    rating: newMu * _scale + 1500,
    deviation: (newPhi * _scale).clamp(_minDeviation, _maxDeviation),
    volatility: newSigma,
    games: me.games + results.length,
  );
}

/// Both players' new ratings after one game. [whiteScore]: 1, 0.5 or 0.
(Rating, Rating) rateGame(Rating white, Rating black, double whiteScore) => (
      updateRating(white, [RatedResult(black, whiteScore)]),
      updateRating(black, [RatedResult(white, 1 - whiteScore)]),
    );
