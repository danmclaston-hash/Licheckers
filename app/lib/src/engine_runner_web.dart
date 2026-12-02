import 'dart:async';
import 'dart:js_interop';

import 'engine_runner.dart' show EngineGroup;

extension type _Worker._(JSObject _) implements JSObject {
  external factory _Worker(String url);
  external void postMessage(JSString m);
  external void terminate();
  external set onmessage(JSFunction f);
  external set onerror(JSFunction f);
}

extension type _Msg._(JSObject _) implements JSObject {
  external JSAny? get data;
}

final Map<_Worker, (EngineGroup, Completer<String>)> _live = {};

/// Runs the job in a Web Worker (web/bot_worker.js). If the worker cannot
/// start, [pageFallback] runs a lighter version on the page.
Future<String> runEngine(String job, EngineGroup group,
    {String Function()? pageFallback}) {
  final done = Completer<String>();

  void fallback(Object why) {
    if (done.isCompleted) return;
    if (pageFallback == null) {
      done.completeError(StateError('engine unavailable: $why'));
    } else {
      done.complete(pageFallback());
    }
  }

  try {
    final w = _Worker('bot_worker.js');
    _live[w] = (group, done);
    void close() {
      _live.remove(w);
      w.terminate();
    }

    w.onmessage = ((_Msg e) {
      final text = (e.data as JSString).toDart;
      close();
      if (done.isCompleted) return;
      if (text.startsWith('ERROR')) {
        fallback(text);
      } else {
        done.complete(text);
      }
    }).toJS;
    w.onerror = ((JSAny? err) {
      close();
      fallback('worker error');
    }).toJS;
    w.postMessage(job.toJS);
  } catch (e) {
    fallback(e);
  }
  return done.future;
}

/// Stop the workers of [group] that are still thinking.
void cancelEngine(EngineGroup group) {
  for (final e in Map.of(_live).entries) {
    if (e.value.$1 != group) continue;
    e.key.terminate();
    if (!e.value.$2.isCompleted) e.value.$2.completeError('cancelled');
    _live.remove(e.key);
  }
}
