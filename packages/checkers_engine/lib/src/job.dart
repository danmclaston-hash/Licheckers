import 'dart:convert';

import 'package:checkers_core/checkers_core.dart';

import 'bots.dart';
import 'review.dart';

/// A bot job as plain text, so it can travel to a background worker.
/// The worker replays the game from the start, so it knows every detail
/// (draw counters, repeated positions) exactly like the app does.
/// [capMs] limits thinking time (used when the bot plays on a clock).
String encodeBotJob(Game game, String variantId, int level, int seed,
        {int? capMs}) =>
    jsonEncode({
      'v': variantId,
      'l': level,
      's': seed,
      if (capMs != null) 't': capMs,
      'm': [for (final m in game.moves) [m.from, m.to, m.captured]],
    });

/// Runs a job made by [encodeBotJob]; returns the chosen move as text.
String runBotJob(String job) {
  final j = jsonDecode(job) as Map<String, dynamic>;
  final game = Game(Variants.byId(j['v'] as String));
  for (final raw in j['m'] as List) {
    final m = raw as List;
    final want = Move(m[0] as int, m[1] as int,
        captured: [for (final c in m[2] as List) c as int]);
    final ok = game.play(want);
    if (!ok) throw StateError('replay failed at $want');
  }
  var bot = bots[(j['l'] as int) - 1];
  final cap = j['t'] as int?;
  if (cap != null && cap < bot.timeMs) {
    bot = BotProfile(bot.level, bot.name, bot.description, bot.depth, cap,
        bot.mistakeRate, bot.mistakeSize);
  }
  final best = pickBotMove(game.position, bot,
      history: game.seenKeys.toList(), seed: j['s'] as int);
  return jsonEncode([best.from, best.to, best.captured]);
}

/// Turns the text from [runBotJob] back into a move of [game].
Move decodeBotMove(Game game, String text) {
  final m = jsonDecode(text) as List;
  final from = m[0] as int, to = m[1] as int;
  final cap = [for (final c in m[2] as List) c as int];
  final probe = Move(from, to, captured: cap);
  return game.legal.firstWhere((l) => l.sameAs(probe));
}

/// A review job: judge the move at index [ply] of [game].
String encodeReviewJob(Game game, int ply, {int timeMs = 300}) => jsonEncode({
      'k': 'review',
      'v': game.rules.id,
      'p': ply,
      't': timeMs,
      'm': [for (final m in game.moves) [m.from, m.to, m.captured]],
    });

/// Runs any job made here (bot move or review). This is the single entry
/// point of the background worker.
String runEngineJob(String job) {
  final j = jsonDecode(job) as Map<String, dynamic>;
  if (j['k'] != 'review') return runBotJob(job);
  final game = Game(Variants.byId(j['v'] as String));
  final ply = j['p'] as int;
  final raw = j['m'] as List;
  Move? played;
  for (var i = 0; i <= ply && i < raw.length; i++) {
    final m = raw[i] as List;
    final want = Move(m[0] as int, m[1] as int,
        captured: [for (final c in m[2] as List) c as int]);
    if (i == ply) {
      played = game.legal.firstWhere((l) => l.sameAs(want));
    } else if (!game.play(want)) {
      throw StateError('replay failed at $want');
    }
  }
  if (played == null) throw StateError('no move at $ply');
  return jsonEncode(
      reviewMove(game, played, timeMs: j['t'] as int).toJson());
}

/// Reads the answer of a review job.
MoveReview decodeReview(Game game, int ply, String text) {
  final replay = Game(game.rules);
  for (var i = 0; i < ply; i++) {
    replay.play(game.moves[i]);
  }
  return MoveReview.fromJson(
      jsonDecode(text) as Map<String, dynamic>, replay.legal);
}
