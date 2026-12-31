// The game server inside a Cloudflare Durable Object.
//
// Compiled to JavaScript (dart compile js) and loaded by
// cloudflare/worker.js, which owns the WebSockets and calls the functions
// below. All game rules are the same Dart code as the normal server.
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:licheckers_server/core.dart';
import 'package:licheckers_server/src/js/fetch_client.dart';

Hub? _hub;
final _conns = <String, Conn>{};

/// The settings the Worker passes in (its environment).
extension type _Env._(JSObject _) implements JSObject {
  external JSString? get SUPABASE_URL;
  external JSString? get SUPABASE_ANON_KEY;
  external JSString? get SUPABASE_SERVICE_KEY;
}

/// [saved]: the tournaments kept before a restart, as JSON. [keep] saves one
/// (or forgets it, with null).
void _start(_Env env, JSFunction send, JSFunction close, JSString saved, JSFunction keep) {
  if (_hub != null) return;
  final url = env.SUPABASE_URL?.toDart ?? '';
  final anon = env.SUPABASE_ANON_KEY?.toDart ?? '';
  final service = env.SUPABASE_SERVICE_KEY?.toDart ?? '';
  final client = FetchClient();
  _hub = Hub(
    // Sign-in is checked with Supabase. Without the service key, games
    // still work; ratings and results are then kept only in memory.
    auth: url.isEmpty ? DevAuthenticator() : SupabaseAuthenticator(url, anon, client: client),
    store: service.isEmpty ? MemoryStore() : SupabaseStore(url, service, client: client),
    keeper: TourKeeper(jsonDecode(saved.toDart) as Map<String, dynamic>,
        (id, json) => keep.callAsFunction(null, id.toJS, json?.toJS)),
  )..start();
  _send = (id, text) => send.callAsFunction(null, id.toJS, text.toJS);
  _close = (id) => close.callAsFunction(null, id.toJS);
}

late void Function(String id, String text) _send;
late void Function(String id) _close;

void _open(JSString id) {
  final key = id.toDart;
  final c = Conn((t) => _send(key, t), () => _close(key));
  _conns[key] = c;
  _hub!.connected(c);
}

void _message(JSString id, JSString text) {
  final c = _conns[id.toDart];
  final t = text.toDart;
  if (c != null && t.length <= 8192) _hub!.receive(c, t);
}

void _closed(JSString id) {
  final c = _conns.remove(id.toDart);
  if (c != null) {
    c.closed = true;
    _hub!.disconnected(c);
  }
}

void main() {
  final api = JSObject()
    ..['start'] = _start.toJS
    ..['open'] = _open.toJS
    ..['message'] = _message.toJS
    ..['close'] = _closed.toJS;
  globalContext['licheckers'] = api;
}
