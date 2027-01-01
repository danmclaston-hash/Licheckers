import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/painting.dart';

import '../theme.dart';
import 'advert.dart';
import 'balance.dart';

export 'balance.dart' show contrastRatio;

// ---------------------------------------------------------------------------
// Prices and limits. Kept in one place so they can become server settings.
// ---------------------------------------------------------------------------

const platformCutPercent = 15; // of the HOST'S PROFIT (entries minus prize pool)
const themeFeeUgx = 120000; // strip and colours, for each brand
const piecesAddOnUgx = 40000; // words, logo or colours on a brand's pieces
const wallAddOnUgx = 20000; // a soft picture behind the pages
const creationFeeUgx = 3700; // about USD 1; the owner pays nothing
const minDurationMin = 30;
const minPoolUgx = 10000;
const maxDurationMin = 240; // tournaments never run longer than 4 hours
const minStartLeadMin = 30; // a normal tournament must start 30 min from now
const sponsoredLeadMin = 360; // sponsor art needs 6 hours for the safety check

enum TFormat { arena, swiss }

enum ClockType { bullet, blitz, rapid, classic }

class ClockRange {
  final String name;
  final int minBase, maxBase; // minutes per player
  final int minInc, maxInc; // seconds added after each move
  const ClockRange(this.name, this.minBase, this.maxBase, this.minInc, this.maxInc);
}

const clockRanges = <ClockType, ClockRange>{
  ClockType.bullet: ClockRange('Bullet', 1, 2, 0, 2),
  ClockType.blitz: ClockRange('Blitz', 3, 5, 0, 5),
  ClockType.rapid: ClockRange('Rapid', 10, 15, 0, 15),
  ClockType.classic: ClockRange('Classic', 20, 30, 5, 30),
};

/// The type of a clock with this many minutes for each player.
ClockType clockOf(int baseMin) =>
    clockRanges.entries.lastWhere((e) => baseMin >= e.value.minBase,
        orElse: () => clockRanges.entries.first).key;

/// "3+2" style label.
String clockLabel(int baseMin, int incSec) => '$baseMin+$incSec';

/// A long game: about 40 moves each, so the increment is paid 80 times.
double gameMinutes(int baseMin, int incSec) =>
    2 * baseMin + incSec * 80 / 60;

/// How many Swiss rounds fit in the time window (3 minutes between rounds).
int swissRoundsFit(int durationMin, int baseMin, int incSec) =>
    max(0, (durationMin / (gameMinutes(baseMin, incSec) + 3)).floor());

/// An Arena needs room for about three long games.
bool arenaFits(int durationMin, int baseMin, int incSec) =>
    durationMin >= 3 * gameMinutes(baseMin, incSec);

// ---------------------------------------------------------------------------
// Money
// ---------------------------------------------------------------------------

class MoneySummary {
  final int collected; // entry fees from all players
  final int hostProfit; // entries minus prize pool, never below 0
  final int platformCut; // 15% of the profit only
  final int hostResult; // what the host ends with (can be negative)
  final int? breakEvenPlayers; // players needed to cover the prize pool
  const MoneySummary(this.collected, this.hostProfit, this.platformCut,
      this.hostResult, this.breakEvenPlayers);
}

MoneySummary moneySummary(
    {required int players, required int fee, required int pool}) {
  final collected = players * fee;
  final profit = max(0, collected - pool);
  final cut = (profit * platformCutPercent / 100).round();
  return MoneySummary(collected, profit, cut, collected - pool - cut,
      fee > 0 ? (pool / fee).ceil() : null);
}

const splitPresets = <String, List<int>>{
  'Winner takes all': [100],
  'Top 3': [50, 30, 20],
  'Top 5': [40, 25, 15, 10, 10],
};

/// Prize for each place. Rounded down; the rest goes to first place.
List<int> prizeAmounts(int pool, List<int> percents) {
  final a = [for (final p in percents) pool * p ~/ 100];
  a[0] += pool - a.fold<int>(0, (s, x) => s + x);
  return a;
}

/// 15000 -> "UGX 15,000"
String ugx(int v) {
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '${v < 0 ? '-' : ''}UGX $b';
}

// ---------------------------------------------------------------------------
// Board readability guard
// ---------------------------------------------------------------------------

Color _mean(Color a, Color b) => Color.lerp(a, b, .5)!;

const minSquaresApart = 2.0;

enum CheckKind { whiteOnDark, blackOnDark, sidesApart, squaresApart }

class Check {
  final CheckKind kind;
  final double value, need;
  const Check(this.kind, this.value, this.need);
  bool get ok => value >= need;
}

/// The tests a board + piece pair must pass before a tournament may use it.
List<Check> boardChecks(BoardTheme b, PieceStyle p) {
  final white = _mean(p.whiteA, p.whiteB), black = _mean(p.blackA, p.blackB);
  double onDark(Color piece) => min(
      contrastRatio(piece, b.darkA), contrastRatio(piece, b.darkB));
  return [
    Check(CheckKind.whiteOnDark, onDark(white), minPieceOnSquare),
    Check(CheckKind.blackOnDark, max(onDark(black), p.edged ? onDark(pieceEdge) : 0), minPieceOnSquare),
    Check(CheckKind.sidesApart, contrastRatio(white, black), minSideApart),
    Check(
        CheckKind.squaresApart,
        contrastRatio(_mean(b.lightA, b.lightB), _mean(b.darkA, b.darkB)),
        minSquaresApart),
  ];
}

bool boardApproved(BoardTheme b, PieceStyle p) =>
    boardChecks(b, p).every((c) => c.ok);

/// Why a draft cannot be created yet. A code (not English text), so every
/// screen can show it in the user's language.
enum ProblemCode {
  nameShort, clockRange, lengthRange, startSoon, sponsoredStartSoon,
  swissFew, swissTooMany, arenaTooSlow, minPlayers, maxBelowMin,
  poolTooSmall, prizesNeedPlayers, advert,
}

class Problem {
  final ProblemCode code;
  final int n; // a number the message needs (rounds, prizes, amount)
  const Problem(this.code, {this.n = 0});
}

// ---------------------------------------------------------------------------
// The draft the host fills in
// ---------------------------------------------------------------------------

class TournamentDraft {
  String name = '';
  String variantId = Variants.standardId;
  TFormat format = TFormat.arena;
  ClockType clock = ClockType.blitz;
  int baseMin = 3;
  int incSec = 2;
  late DateTime start;
  int durationMin = 120;
  int rounds = 5;
  int minPlayers = 8;
  int maxPlayers = 200;
  int feeUgx = 5000;
  int poolUgx = 100000;
  String split = 'Top 3';
  Advert advert = Advert();
  bool voiceAllowed = true;

  TournamentDraft({DateTime? now}) {
    start = (now ?? DateTime.now()).add(const Duration(hours: 2));
  }

  DateTime get end => start.add(Duration(minutes: durationMin));
  int get maxRounds => swissRoundsFit(durationMin, baseMin, incSec);
  List<int> get percents => splitPresets[split]!;
  int get sponsorFee => advert.fee;

  /// What the host pays now: creation fee + the whole prize pool (locked)
  /// + the sponsor fee. The owner of Licheckers pays nothing: the platform
  /// itself pays the prizes of those tournaments.
  int totalToPay({bool isOwner = false}) =>
      isOwner ? 0 : creationFeeUgx + poolUgx + sponsorFee;

  /// Why this draft cannot be created yet. Empty = good to go.
  List<Problem> problems({DateTime? now, bool isOwner = false}) {
    final t = now ?? DateTime.now();
    final p = <Problem>[];
    void add(ProblemCode c, {int n = 0}) => p.add(Problem(c, n: n));
    if (name.trim().length < 3) add(ProblemCode.nameShort);
    final r = clockRanges[clock]!;
    if (baseMin < r.minBase || baseMin > r.maxBase ||
        incSec < r.minInc || incSec > r.maxInc) {
      add(ProblemCode.clockRange);
    }
    if (durationMin < minDurationMin || durationMin > maxDurationMin) {
      add(ProblemCode.lengthRange);
    }
    final lead = advert.mode == SponsorMode.none ? minStartLeadMin : sponsoredLeadMin;
    if (start.isBefore(t.add(Duration(minutes: lead)))) {
      add(advert.mode == SponsorMode.none
          ? ProblemCode.startSoon
          : ProblemCode.sponsoredStartSoon);
    }
    if (format == TFormat.swiss) {
      if (maxRounds < 3) {
        add(ProblemCode.swissFew, n: maxRounds);
      } else if (rounds > maxRounds) {
        add(ProblemCode.swissTooMany, n: maxRounds);
      }
    } else if (!arenaFits(durationMin, baseMin, incSec)) {
      add(ProblemCode.arenaTooSlow);
    }
    if (minPlayers < 2) add(ProblemCode.minPlayers);
    if (maxPlayers < minPlayers) add(ProblemCode.maxBelowMin);
    if (poolUgx < minPoolUgx && !isOwner) add(ProblemCode.poolTooSmall, n: minPoolUgx);
    if (percents.length > minPlayers) {
      add(ProblemCode.prizesNeedPlayers, n: percents.length);
    }
    if (advert.issues.isNotEmpty) add(ProblemCode.advert);
    return p;
  }
}
