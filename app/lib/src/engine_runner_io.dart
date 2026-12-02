import 'package:checkers_engine/checkers_engine.dart';
import 'package:flutter/foundation.dart';

import 'engine_runner.dart' show EngineGroup;

String _run(String job) => runEngineJob(job);

/// Runs the job in a background isolate.
Future<String> runEngine(String job, EngineGroup group,
        {String Function()? pageFallback}) =>
    compute(_run, job);

/// Nothing to cancel: callers simply ignore answers they no longer need.
void cancelEngine(EngineGroup group) {}
