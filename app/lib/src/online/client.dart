import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:checkers_core/checkers_core.dart' show GameResult;
import 'package:flutter/foundation.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'online_game.dart';

enum Link { off, connecting, online }

class Me {
  final String id, name;
  final bool guest;
  const Me(this.id, this.name, this.guest);
}

/// The app's one connection to the game server. It reconnects by itself
/// (waiting a little longer after each failure), and after a reconnect the
/// server sends back any game still going on.
class OnlineClient extends ChangeNotifier {
  final Uri server;

  /// The sign-in token, or null to play as a guest.
  final String? Function() token;

  /// A random id kept on this device, so a guest finds their game again.
  final String guestId;
  final WebSocketChannel Function(Uri) _open;

  OnlineClient({
    required this.server,
    required this.token,
    required this.guestId,
    WebSocketChannel Function(Uri)? open,
  }) : _open = open ?? WebSocketChannel.connect;

  Link link = Link.off;
  Me? me;
  int players = 0, liveGames = 0;

  /// What the lobby is doing: seeking a game in this pool, or null.
  String? seeking;

  /// The code of the friend challenge we created and are waiting on.
  String? challengeCode;

  /// The last error code from the server (shown once, then cleared).
  String? error;

  /// Games we play or watch, by id.
  final games = <String, OnlineGame>{};

  /// A game we play has just started (the app opens it).
  final _started = StreamController<OnlineGame>.broadcast();
  Stream<OnlineGame> get started => _started.stream;

  /// Every message, for screens that need special ones (tournaments).
  final _messages = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get messages => _messages.stream;

  WebSocketChannel? _ch;
  StreamSubscription<dynamic>? _sub;
  Timer? _retry, _ping;
  int _failures = 0;
  bool _wanted = false;

  /// The connection opens on the first online action, not with the app. So
  /// "not connected" is only a problem once somebody asked to connect.
  bool get offline => link == Link.off && _wanted;

  /// Things to send again after a reconnect (seeks, watched tournaments).
  final _resend = <String, Map<String, Object?>>{};

  void connect() {
    _wanted = true;
    if (link != Link.off) return;
    link = Link.connecting;
    notifyListeners();
    try {
      final ch = _open(server);
      _ch = ch;
      ch.ready.ignore(); // a failed start also ends the stream, handled below
      _sub = ch.stream.listen(_onData,
          onDone: _onClosed, onError: (_) => _onClosed(), cancelOnError: true);
      final t = token();
      _raw({'t': Msg.hello, 'token': ?t, if (t == null) 'guestId': guestId});
    } catch (_) {
      _onClosed();
    }
  }

  void disconnect() {
    _wanted = false;
    _retry?.cancel();
    _ping?.cancel();
    _sub?.cancel();
    _ch?.sink.close();
    _ch = null;
    link = Link.off;
    notifyListeners();
  }

  void _raw(Map<String, Object?> m) => _ch?.sink.add(jsonEncode(m));

  /// Send a message (dropped quietly while offline; the server re-sends
  /// game states after reconnecting).
  void send(Map<String, Object?> m) {
    if (link == Link.online) _raw(m);
  }

  void _onClosed() {
    _ping?.cancel();
    _sub?.cancel();
    _ch = null;
    final was = link;
    link = Link.off;
    if (was != Link.off) notifyListeners();
    if (!_wanted) return;
    // 1 s, 2 s, 4 s... up to 30 s between tries.
    _failures++;
    final wait = Duration(milliseconds: min(30000, 500 * (1 << min(_failures, 6))));
    _retry?.cancel();
    _retry = Timer(wait, connect);
  }

  void _onData(dynamic data) {
    if (data is! String) return;
    Map<String, dynamic> m;
    try {
      m = jsonDecode(data) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    if (m['t'] == Msg.lagPing) {
      // Answer at once: the server measures the network delay with it and
      // gives that time back on our clock.
      _raw({'t': Msg.lagPong, 'at': m['at']});
      return;
    }
    _messages.add(m);
    switch (m['t']) {
      case Msg.welcome:
        final u = m['user'] as Map<String, dynamic>;
        me = Me(u['id'] as String, u['name'] as String, u['guest'] == true);
        link = Link.online;
        _failures = 0;
        _lobby(m['lobby'] as Map<String, dynamic>?);
        _ping?.cancel();
        _ping = Timer.periodic(const Duration(seconds: 25), (_) => _raw({'t': Msg.ping}));
        for (final msg in _resend.values) {
          _raw(msg);
        }
      case Msg.lobby:
        _lobby(m);
      case Msg.seeking:
        seeking = m['pool'] as String?;
      case Msg.challengeMade:
        challengeCode = m['code'] as String?;
      case Msg.gameState || Msg.tvGame:
        _gameState(m);
      case Msg.error:
        error = m['code'] as String?;
        final id = m['game'] as String?;
        // A refused move: get the true state of the game again.
        if (m['for'] == Msg.move) {
          for (final g in games.values) {
            if (id == null || g.id == id) send({'t': Msg.sync, 'game': g.id});
          }
        }
      default:
        final g = games[m['game']];
        if (g != null) g.handle(m);
    }
    notifyListeners();
  }

  void _lobby(Map<String, dynamic>? m) {
    if (m == null) return;
    players = (m['players'] as num?)?.toInt() ?? players;
    liveGames = (m['games'] as num?)?.toInt() ?? liveGames;
  }

  void _gameState(Map<String, dynamic> m) {
    final snap = GameSnapshot.fromJson(m['game'] as Map<String, dynamic>);
    final chat = [for (final c in (m['chat'] as List?) ?? const []) c as Map<String, dynamic>];
    final known = games[snap.id];
    if (known != null) {
      known.load(snap, chat: chat);
      return;
    }
    final mine = me != null && (snap.white.id == me!.id || snap.black.id == me!.id);
    final g = OnlineGame(this, snap, chat: chat, spectating: !mine);
    games[snap.id] = g;
    if (mine) {
      seeking = null;
      challengeCode = null;
      _resend.remove('seek');
      _resend.remove('match');
      if (snap.result == GameResult.ongoing) _started.add(g);
    } else if (m['t'] == Msg.tvGame) {
      _started.add(g);
    }
  }

  // ---- lobby actions ----

  void seek(String variant, Pool pool, {bool rated = true}) {
    final msg = {'t': Msg.seek, 'variant': variant, 'base': pool.base, 'inc': pool.inc, 'rated': rated};
    _resend['seek'] = msg;
    seeking = pool.id;
    send(msg);
    notifyListeners();
  }

  void cancelSeek() {
    _resend.remove('seek');
    seeking = null;
    send({'t': Msg.cancelSeek});
    notifyListeners();
  }

  void createChallenge(String variant, Pool pool, {bool rated = false, String colour = 'random'}) =>
      send({'t': Msg.challengeCreate, 'variant': variant, 'base': pool.base, 'inc': pool.inc,
            'rated': rated, 'colour': colour});

  void acceptChallenge(String code) => send({'t': Msg.challengeAccept, 'code': code.trim()});

  void cancelChallenge() {
    final c = challengeCode;
    if (c != null) send({'t': Msg.challengeCancel, 'code': c});
    challengeCode = null;
    notifyListeners();
  }

  /// The planned game we are waiting for in its waiting room.
  void readyForMatch(String id) {
    connect();
    final msg = {'t': Msg.matchReady, 'id': id};
    _resend['match'] = msg;
    error = null;
    send(msg);
  }

  void leaveMatch(String id) {
    _resend.remove('match');
    send({'t': Msg.matchLeave, 'id': id});
  }

  void watchTv([String? variant]) => send({'t': Msg.tv, 'variant': ?variant});

  void watchTournament(String id) {
    final msg = {'t': Msg.tourWatch, 'id': id};
    _resend['tour:$id'] = msg;
    send(msg);
  }

  void joinTournament(String id) {
    final msg = {'t': Msg.tourJoin, 'id': id};
    _resend['tour:$id'] = msg;
    send(msg);
  }

  void leaveTournament(String id) {
    _resend.remove('tour:$id');
    send({'t': Msg.tourLeave, 'id': id});
  }

  /// Forget a finished or watched game.
  void close(OnlineGame g) {
    if (g.spectating) send({'t': Msg.unwatch, 'game': g.id});
    games.remove(g.id);
    g.dispose();
  }

  @override
  void dispose() {
    disconnect();
    _started.close();
    _messages.close();
    super.dispose();
  }
}
