import 'dart:convert';
import 'dart:js_interop';

import 'package:http/http.dart' as http;

@JS('fetch')
external JSPromise<_Response> _fetch(JSString url, _Init init);

extension type _Init._(JSObject _) implements JSObject {
  external factory _Init({JSString method, JSAny headers, JSString? body});
}

extension type _Response._(JSObject _) implements JSObject {
  external int get status;
  external JSPromise<JSString> text();
}

/// package:http over the Workers fetch() (Cloudflare has no XMLHttpRequest).
/// Only what the game server needs: text bodies, status codes.
class FetchClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final bytes = await request.finalize().toBytes();
    final res = await _fetch(
      request.url.toString().toJS,
      _Init(
        method: request.method.toJS,
        headers: request.headers.jsify()!,
        body: bytes.isEmpty ? null : utf8.decode(bytes).toJS,
      ),
    ).toDart;
    final text = (await res.text().toDart).toDart;
    return http.StreamedResponse(
      Stream.value(utf8.encode(text)),
      res.status,
      request: request,
    );
  }
}
