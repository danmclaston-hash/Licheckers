// Pretends to be many players at once, against a game server on THIS
// computer (never the live one). Everybody looks for a game, plays random
// legal moves with a short think, and measures how long the server needs to
// pass a move on.
//
//   dart run tool/load_test.dart ws://127.0.0.1:8790/ws 200 30
//                                address                players seconds
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:web_socket_channel/io.dart';

final _rng = Random();
final delays = <int>[]; // ms from sending a move to hearing it back
int games = 0, moves = 0, errors = 0, closed = 0, online = 0;
bool stop = false;

class Player {
  final int n;
  final IOWebSocketChannel ch;
  String? id, gameId;
  Game? game;
  int? side;
  Stopwatch? _sent;
  Player(this.n, Uri server) : ch = IOWebSocketChannel.connect(server) {
    ch.stream.listen(_on, onDone: () => stop ? null : closed++, onError: (_) => errors++);
    send({'t': Msg.hello, 'guestId': 'g_loadtest${'$n'.padLeft(12, '0')}'});
  }
  void send(Map<String, Object?> m) => ch.sink.add(jsonEncode(m));
  void seek() => send({'t': Msg.seek, 'variant': 'english', 'base': 3, 'inc': 2, 'rated': false});

  void _on(dynamic data) {
    final m = jsonDecode(data as String) as Map<String, dynamic>;
    switch (m['t']) {
      case Msg.lagPing:
        send({'t': Msg.lagPong, 'at': m['at']});
      case Msg.welcome:
        online++;
        id = (m['user'] as Map)['id'] as String;
        seek();
      case Msg.gameState:
        final s = GameSnapshot.fromJson(m['game'] as Map<String, dynamic>);
        if (s.id != gameId) games++;
        gameId = s.id;
        game = s.toGame();
        side = s.white.id == id ? white : black;
        _think();
      case Msg.gameMove:
        final mv = [for (final x in m['move'] as List) (x as num).toInt()];
        final g = game!;
        final move = findMove(g.legal, mv.first, mv.sublist(1));
        if (g.position.turn == side && _sent != null) {
          delays.add(_sent!.elapsedMilliseconds);
          _sent = null;
        }
        if (move != null) g.play(move);
        moves++;
        _think();
      case Msg.gameEnd:
        if (!stop) seek();
      case Msg.error:
        errors++;
    }
  }

  void _think() {
    final g = game!;
    if (stop || g.position.turn != side || g.legal.isEmpty || g.result != GameResult.ongoing) return;
    final ply = g.moves.length, of = gameId;
    Timer(Duration(milliseconds: 500 + _rng.nextInt(1500)), () {
      if (stop || gameId != of || g.moves.length != ply) return;
      final move = g.legal[_rng.nextInt(g.legal.length)];
      _sent = Stopwatch()..start();
      send({'t': Msg.move, 'game': of, 'ply': ply, 'move': encodeMove(move)});
    });
  }
}

Future<void> main(List<String> args) async {
  final server = Uri.parse(args[0]);
  if (!const {'127.0.0.1', 'localhost'}.contains(server.host)) {
    throw ArgumentError('Only a server on this computer.');
  }
  final count = int.parse(args[1]), seconds = int.parse(args[2]);
  final players = <Player>[];
  for (var i = 0; i < count; i++) {
    players.add(Player(i, server));
    if (i % 25 == 24) await Future<void>.delayed(const Duration(milliseconds: 60));
  }
  await Future<void>.delayed(const Duration(seconds: 5));
  delays.clear();
  moves = 0;
  await Future<void>.delayed(Duration(seconds: seconds));
  final d = [...delays]..sort();
  int at(double p) => d.isEmpty ? -1 : d[min(d.length - 1, (d.length * p).floor())];
  print('$online of $count players online, ${games ~/ 2} games started, '
      '${(moves / 2 / seconds).round()} moves a second; '
      'delay: half under ${at(.5)} ms, 95% under ${at(.95)} ms, worst ${at(1)} ms; '
      'errors $errors, lost connections $closed');
  stop = true;
  for (final p in players) {
    unawaited(p.ch.sink.close());
  }
  await Future<void>.delayed(const Duration(milliseconds: 500));
  await Future<void>.value();
}
