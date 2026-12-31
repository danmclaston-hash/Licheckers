/// The Licheckers game server.
library;

import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_web_socket/shelf_web_socket.dart';

import 'src/conn.dart';
import 'src/hub.dart';

export 'src/arena.dart';
export 'src/auth.dart';
export 'src/conn.dart';
export 'src/hub.dart';
export 'src/invite.dart';
export 'src/room.dart';
export 'src/store.dart';

/// Serve the hub: WebSocket at /ws, a health check at /health.
Future<HttpServer> serve(Hub hub, {int port = 8080, InternetAddress? address}) {
  final ws = webSocketHandler((channel, _) {
    final c = Conn.ws(channel);
    hub.connected(c);
    channel.stream.listen(
      (data) {
        if (data is String) hub.receive(c, data);
      },
      onDone: () => hub.disconnected(c),
      onError: (_) => hub.disconnected(c),
      cancelOnError: true,
    );
  }, pingInterval: const Duration(seconds: 20));

  Response health(Request _) => Response.ok('ok',
      headers: {'content-type': 'text/plain', 'access-control-allow-origin': '*'});

  final handler = (Request r) {
    switch (r.url.path) {
      case 'ws':
        return ws(r);
      case 'health' || '':
        return health(r);
    }
    return Response.notFound('not found');
  };
  return io.serve(handler, address ?? InternetAddress.anyIPv4, port);
}
