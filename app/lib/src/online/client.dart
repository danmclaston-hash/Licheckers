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

/// An invite link of ours, or one we opened: its waiting room.
class Invite {
  final String code, variant;
  final Pool pool;

  /// We made it (and may end it).
  final bool mine;

  /// Who else has been in the room, and are they in it now?
  final String? other;
  final bool otherHere;
  const Invite(this.code, this.variant, this.pool,
      {required this.mine, this.other, this.otherHere = false});

  factory Invite.fromJson(Map<String, dynamic> j) => Invite(
      j['code'] as String, j['variant'] as String,
      Pool((j['base'] as num).toInt(), (j['inc'] as num).toInt()),
      mine: j['mine'] == true, other: j['other'] as String?, otherHere: j['otherHere'] == true);
}

/// The app's one connection to the game server. It reconnects by itself
/// (waiting a little longer after each failure), and after a reconnect the
/// server sends back any game still going on.
class OnlineClient extends ChangeNotifier {
  final Uri server;

  /// A sign-in token that is valid now, or null to play as a guest. With
  /// [renew] the server has just refused the last one: get a new one.
  final FutureOr<String?> Function({bool renew}) token;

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

  /// The link we just made (its waiting room opens with it).
  String? challengeCode;

  /// Every open link we made or opened, by code.
  final invites = <String, Invite>{};

  /// The link whose game is about to open.
  String? starting;

  /// The waiting room on the screen now.
  String? _room;
  bool isIn(String code) => _room == code;

  /// Somebody came into the waiting room of a link while we are elsewhere.
  final _called = StreamController<Invite>.broadcast();
  Stream<Invite> get called => _called.stream;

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
  Timer? _retry, _ping, _alive, _answer;
  int _failures = 0;
  bool _wanted = false;

  /// The server did not accept our sign-in the last time.
  bool _refused = false;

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
      // No welcome: whatever went wrong, start again. Never wait forever.
      _answer = Timer(const Duration(seconds: 15), _startAgain);
      unawaited(_hello(ch));
    } catch (_) {
      _onClosed();
    }
  }

  /// Say who we are. A sign-in lasts an hour, so the saved one may have to be
  /// renewed first.
  Future<void> _hello(WebSocketChannel ch) async {
    try {
      final t = await token(renew: _refused);
      if (!identical(ch, _ch)) return; // closed meanwhile
      _raw({'t': Msg.hello, 'token': ?t, if (t == null) 'guestId': guestId});
    } catch (_) {
      if (identical(ch, _ch)) _startAgain(); // no internet to renew it
    }
  }

  void _startAgain() {
    _ch?.sink.close();
    _onClosed();
  }

  /// The app is on the screen again. A phone cuts the connection of an app
  /// in the background, often without telling it: check, and come back at
  /// once instead of waiting for the next try.
  void wake() {
    if (!_wanted) return;
    if (link == Link.off) {
      _retry?.cancel();
      _failures = 0;
      return connect();
    }
    if (link != Link.online) return;
    _alive?.cancel();
    _alive = Timer(const Duration(seconds: 4), () {
      _failures = 0;
      _startAgain();
    });
    _raw({'t': Msg.ping});
  }

  void disconnect() {
    _wanted = false;
    _retry?.cancel();
    _answer?.cancel();
    _alive?.cancel();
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
    _answer?.cancel();
    _alive?.cancel();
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
    _alive?.cancel(); // anything at all: the connection works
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
        _refused = false;
        _answer?.cancel();
        _lobby(m['lobby'] as Map<String, dynamic>?);
        invites.clear();
        ((m['invites'] as List?) ?? const []).cast<Map<String, dynamic>>().forEach(_invite);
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
      case Msg.inviteState:
        _invite(m);
      case Msg.inviteGone:
        invites.remove(m['code']);
        if (m['played'] == true) starting = m['code'] as String?;
      case Msg.gameState || Msg.tvGame:
        _gameState(m);
      // The answer to our hello was no: renew the sign-in and come back.
      case Msg.error when link == Link.connecting:
        _refused = m['code'] == ErrorCode.notSignedIn;
        _startAgain();
        return;
      case Msg.error when m['for'] == Msg.voiceLive:
        games[m['game']]?.handle(m);
      case Msg.error when _waits(m):
        break;
      case Msg.tourState:
        final t = m['tour'] as Map;
        if (t['status'] == 'finished') _resend.remove('tour:${t['id']}');
      case Msg.error:
        error = m['code'] as String?;
        if (m['for'] == Msg.watch) {
          _resend.removeWhere((k, _) => k == 'watch:$_opening');
          _opening = null;
        }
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

  /// Answers about a tournament or a planned game. The server's database did
  /// not answer: ask again soon. Refused: the page shows why (it listens to
  /// [messages]), and we stop asking.
  bool _waits(Map<String, dynamic> m) {
    final key = switch (m['for']) {
      Msg.tourJoin || Msg.tourWatch => 'tour:${m['id']}',
      Msg.matchReady => 'match',
      _ => null,
    };
    if (key == null) return false;
    if (m['code'] == ErrorCode.busy || m['code'] == ErrorCode.tooFast) {
      Timer(const Duration(seconds: 3), () {
        final again = _resend[key];
        if (again != null) send(again);
      });
      return true;
    }
    if (key == 'match') return false;
    _resend.remove(key);
    return true;
  }

  void _invite(Map<String, dynamic> m) {
    final i = Invite.fromJson(m), before = invites[i.code];
    invites[i.code] = i;
    if (i.otherHere && !(before?.otherHere ?? false) && i.code != _room) _called.add(i);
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
      _resend.remove('invite');
      if (snap.result == GameResult.ongoing) _started.add(g);
    } else if (_opening == snap.id) {
      _opening = null;
      _started.add(g);
    }
  }

  // ---- lobby actions ----

  /// [watch]: people may watch the game, if the opponent agrees too.
  void seek(String variant, Pool pool, {bool rated = true, bool watch = true}) {
    final msg = {'t': Msg.seek, 'variant': variant, 'base': pool.base, 'inc': pool.inc,
        'rated': rated, 'watch': watch};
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

  /// We are in the waiting room of this link. When the other player is
  /// there too, the game starts.
  void enterInvite(String code) {
    connect();
    _room = code;
    challengeCode = starting = null;
    error = null;
    final msg = {'t': Msg.challengeAccept, 'code': code};
    _resend['invite'] = msg;
    send(msg);
  }

  /// We left the waiting room; the link stays open.
  void leaveInvite(String code) {
    if (_room == code) _room = null;
    _resend.remove('invite');
    send({'t': Msg.inviteAway, 'code': code});
  }

  /// End our link, or give up our place in a friend's.
  void cancelInvite(String code) {
    invites.remove(code);
    send({'t': Msg.challengeCancel, 'code': code});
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

  /// The game we asked to watch; it opens when the server sends it.
  String? _opening;

  void watch(String game) {
    connect();
    final known = games[game];
    if (known != null) return _started.add(known);
    _opening = game;
    error = null;
    final msg = {'t': Msg.watch, 'game': game};
    _resend['watch:$game'] = msg;
    send(msg);
  }

  /// Ask for the open games being played now (the answer is in [messages]).
  void askLive({String? variant, String? tour}) =>
      send({'t': Msg.live, 'variant': ?variant, 'tour': ?tour});

  /// Follow the table. Somebody who is ready to play stays ready.
  void watchTournament(String id) {
    connect();
    final msg = {'t': Msg.tourWatch, 'id': id};
    if (_resend['tour:$id']?['t'] != Msg.tourJoin) _resend['tour:$id'] = msg;
    send(msg);
  }

  /// Ready for the next game, also after the connection was lost.
  void joinTournament(String id) {
    connect();
    final msg = {'t': Msg.tourJoin, 'id': id};
    _resend['tour:$id'] = msg;
    send(msg);
  }

  /// No new games for now; the table stays visible.
  void leaveTournament(String id) {
    _resend['tour:$id'] = {'t': Msg.tourWatch, 'id': id};
    send({'t': Msg.tourLeave, 'id': id});
  }

  /// Forget a finished or watched game.
  void close(OnlineGame g) {
    if (g.spectating) {
      _resend.remove('watch:${g.id}');
      send({'t': Msg.unwatch, 'game': g.id});
    } else {
      send({'t': Msg.gameLeave, 'game': g.id});
    }
    games.remove(g.id);
    g.dispose();
  }

  @override
  void dispose() {
    disconnect();
    _started.close();
    _called.close();
    _messages.close();
    super.dispose();
  }
}
