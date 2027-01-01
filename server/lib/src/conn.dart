import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import 'auth.dart';

/// One open WebSocket. A player may have several (two tabs, a phone and a
/// laptop); every message for the player goes to all of them.
///
/// The hub only needs "send text" and "close", so the same game code runs
/// in the Dart server (dart:io) and in a Cloudflare Durable Object.
class Conn {
  final void Function(String text) _out;
  final void Function() _close;
  Identity? who;
  bool closed = false;

  /// Games and tournaments this connection is watching.
  final watching = <String>{};
  final watchingTours = <String>{};

  /// Round-trip time to this device (smoothed), in milliseconds.
  double? rttMs;
  Conn(this._out, this._close);

  /// A connection over a Dart WebSocket channel.
  factory Conn.ws(WebSocketChannel ch) =>
      Conn(ch.sink.add, () => ch.sink.close());

  /// A lag.pong arrived for a ping sent at [sentAt].
  void measured(int sentAt, [DateTime? now]) {
    final rtt = ((now ?? DateTime.now()).millisecondsSinceEpoch - sentAt).toDouble();
    if (rtt < 0 || rtt > 10000) return; // nonsense: ignore
    rttMs = rttMs == null ? rtt : rttMs! * .7 + rtt * .3;
  }

  /// One-way delay, for giving clock time back on moves.
  int get lagMs => ((rttMs ?? 0) / 2).round();

  int _count = 0;
  DateTime _from = DateTime.fromMillisecondsSinceEpoch(0);

  /// At most 150 messages in 10 seconds (live sound is 50 of them): far more
  /// than any player needs,
  /// and one broken or hostile app cannot slow the games of the others.
  bool allow([DateTime? at]) {
    final now = at ?? DateTime.now();
    if (now.difference(_from) > const Duration(seconds: 10)) {
      _from = now;
      _count = 0;
    }
    return ++_count <= 150;
  }

  void send(Map<String, Object?> msg) {
    if (closed) return;
    try {
      _out(jsonEncode(msg));
    } catch (_) {
      closed = true;
    }
  }

  void close() {
    closed = true;
    _close();
  }
}
