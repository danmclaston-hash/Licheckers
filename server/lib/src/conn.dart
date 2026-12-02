import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import 'auth.dart';

/// One open WebSocket. A player may have several (two tabs, a phone and a
/// laptop); every message for the player goes to all of them.
class Conn {
  final WebSocketChannel channel;
  Identity? who;
  bool closed = false;

  /// Games and tournaments this connection is watching.
  final watching = <String>{};
  final watchingTours = <String>{};
  Conn(this.channel);

  void send(Map<String, Object?> msg) {
    if (closed) return;
    try {
      channel.sink.add(jsonEncode(msg));
    } catch (_) {
      closed = true;
    }
  }

  void close() {
    closed = true;
    channel.sink.close();
  }
}
