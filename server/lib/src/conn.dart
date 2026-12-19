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

  /// Round-trip time to this device (smoothed), in milliseconds.
  double? rttMs;
  Conn(this.channel);

  /// A lag.pong arrived for a ping sent at [sentAt].
  void measured(int sentAt, [DateTime? now]) {
    final rtt = ((now ?? DateTime.now()).millisecondsSinceEpoch - sentAt).toDouble();
    if (rtt < 0 || rtt > 10000) return; // nonsense: ignore
    rttMs = rttMs == null ? rtt : rttMs! * .7 + rtt * .3;
  }

  /// One-way delay, for giving clock time back on moves.
  int get lagMs => ((rttMs ?? 0) / 2).round();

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
