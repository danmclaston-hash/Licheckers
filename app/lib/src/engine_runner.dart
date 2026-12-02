// Runs engine work (bot moves, game review) away from the screen thread.
// Phones/desktop: a Dart isolate. Browser: a Web Worker, so the page never
// freezes while the engine thinks.
import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';

import 'engine_runner_io.dart'
    if (dart.library.js_interop) 'engine_runner_web.dart' as impl;

/// Which kind of work a job belongs to, so cancelling the bot never stops
/// a review that runs at the same time (and the other way round).
enum EngineGroup { bot, review }

/// Run a job made by `encodeBotJob` or `encodeReviewJob`. [pageFallback]
/// is used only on the web if workers cannot start: a short version of
/// the job that is safe to run on the page itself.
Future<String> runEngine(String job, EngineGroup group,
        {String Function()? pageFallback}) =>
    impl.runEngine(job, group, pageFallback: pageFallback);

/// Stop the jobs of [group] that are still running.
void cancelEngine(EngineGroup group) => impl.cancelEngine(group);

/// The bot's move, found in the background.
Future<Move> askBot(Game game, String variantId, int level, int seed,
    {int? capMs}) async {
  final text = await runEngine(
    encodeBotJob(game, variantId, level, seed, capMs: capMs),
    EngineGroup.bot,
    // On the page itself only a weaker, quicker bot is acceptable.
    pageFallback: () =>
        runBotJob(encodeBotJob(game, variantId, level.clamp(1, 6), seed)),
  );
  return decodeBotMove(game, text);
}

void cancelBot() => cancelEngine(EngineGroup.bot);

/// The engine's judgement of move [ply] of [game].
Future<MoveReview> reviewPly(Game game, int ply, {int timeMs = 300}) async {
  final text = await runEngine(
    encodeReviewJob(game, ply, timeMs: timeMs),
    EngineGroup.review,
    pageFallback: () => runEngineJob(encodeReviewJob(game, ply, timeMs: 60)),
  );
  return decodeReview(game, ply, text);
}
