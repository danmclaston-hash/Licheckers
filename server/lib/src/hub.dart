import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:licheckers_shared/licheckers_shared.dart';

import 'arena.dart';
import 'auth.dart';
import 'conn.dart';
import 'invite.dart';
import 'room.dart';
import 'store.dart';

class _Seek {
  final Identity who;
  final Rating rating;
  final DateTime since;

  /// People may watch the game (as far as this player is concerned).
  final bool watch;
  _Seek(this.who, this.rating, this.since, this.watch);
}

/// Keeps live games, invite links and tournaments outside the server's memory, so a restart
/// does not lose them. On Cloudflare this is the Durable Object's own storage.
class Keeper {
  /// What was saved before this start: "tour:id" -> [LiveTournament.save],
  /// "room:id" -> [Room.save] with the ratings before the game,
  /// "invite:code" -> [Invite.save].
  final Map<String, dynamic> saved;

  /// Save (or with null, forget) one of them.
  final void Function(String key, String? json) keep;
  const Keeper(this.saved, this.keep);
}

/// The heart of the server: who is connected, the lobby, every game and
/// every live tournament. One instance per server process.
class Hub {
  final Authenticator auth;
  final Store store;
  final RoomTimes times;
  final bool allowGuests;
  final Keeper? keeper;
  final _rng = Random.secure();

  final _conns = <Conn>{};
  final _byUser = <String, Set<Conn>>{};
  final rooms = <String, Room>{};
  final _roomRatings = <String, (Rating, Rating, String)>{};
  final _seeks = <String, List<_Seek>>{};
  final _invites = <String, Invite>{};

  /// The colour each player had last, so the next opponent gives them the
  /// other one.
  final _lastColour = <String, int>{};

  /// Planned game -> the players who are here for it.
  final _ready = <String, Set<String>>{};
  final tours = <String, LiveTournament>{};
  Timer? _tick;
  int _ticks = 0;

  Hub({
    required this.auth,
    required this.store,
    this.times = const RoomTimes(),
    this.allowGuests = true,
    this.keeper,
  });

  /// Start the once-a-second housekeeping (pairing, tournaments).
  void start() {
    _restoreRooms();
    _restoreInvites();
    _tick ??= Timer.periodic(const Duration(seconds: 1), (_) => tick());
    unawaited(refreshTournaments());
  }

  void stop() {
    _tick?.cancel();
    for (final r in rooms.values) {
      r.dispose();
    }
  }

  bool isOnline(String userId) => (_byUser[userId]?.isNotEmpty ?? false);

  void toUser(String userId, Map<String, Object?> msg) {
    for (final c in _byUser[userId] ?? const <Conn>{}) {
      c.send(msg);
    }
  }

  String _newId(int len) {
    const abc = 'abcdefghjkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return String.fromCharCodes(
        [for (var i = 0; i < len; i++) abc.codeUnitAt(_rng.nextInt(abc.length))]);
  }

  // ---------------------------------------------------------------------
  // Connections
  // ---------------------------------------------------------------------

  void connected(Conn c) => _conns.add(c);

  void disconnected(Conn c) {
    _conns.remove(c);
    for (final g in c.watching) {
      rooms[g]?.spectators.remove(c);
    }
    final who = c.who;
    if (who == null) return;
    final set = _byUser[who.id];
    set?.remove(c);
    if (set != null && set.isNotEmpty) return;
    _byUser.remove(who.id);
    // Gone completely: stop seeking, tell opponents, step out of events.
    for (final list in _seeks.values) {
      list.removeWhere((s) => s.who.id == who.id);
    }
    for (final here in _ready.values) {
      here.remove(who.id);
    }
    for (final r in rooms.values) {
      if (r.sideOf(who.id) != null) r.playerLeft(who.id);
    }
    for (final i in _invites.values) {
      if (i.here.remove(who.id)) _sendInvite(i);
    }
    for (final t in tours.values) {
      if (t.present.remove(who.id)) _sendTour(t);
    }
  }

  /// Handle one text message from [c].
  Future<void> receive(Conn c, String text) async {
    if (text.length > maxMessageLength &&
        (text.length > maxVoiceMessageLength || !text.startsWith('{"t":"${Msg.voiceClip}"'))) {
      return;
    }
    if (!c.allow()) return c.send({'t': Msg.error, 'code': ErrorCode.tooFast});
    Map<String, dynamic> m;
    try {
      m = jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return c.send({'t': Msg.error, 'code': ErrorCode.badMessage});
    }
    final type = m['t'];
    if (type == Msg.ping) return c.send({'t': Msg.pong});
    if (type == Msg.lagPong) {
      final at = m['at'];
      if (at is num) c.measured(at.toInt());
      return;
    }
    if (type == Msg.hello) return _hello(c, m);
    final who = c.who;
    if (who == null) {
      return c.send({'t': Msg.error, 'code': ErrorCode.notSignedIn});
    }
    String? err;
    try {
      err = await _dispatch(c, who, type as String?, m);
    } catch (e) {
      err = ErrorCode.badMessage;
    }
    if (err != null) c.send({'t': Msg.error, 'code': err, 'for': type});
  }

  Future<String?> _dispatch(
      Conn c, Identity who, String? type, Map<String, dynamic> m) async {
    Room? room() => rooms[m['game'] as String?];
    switch (type) {
      case Msg.seek:
        return _seek(who, m);
      case Msg.cancelSeek:
        for (final list in _seeks.values) {
          list.removeWhere((s) => s.who.id == who.id);
        }
        return null;
      case Msg.challengeCreate:
        return _challenge(c, who, m);
      case Msg.challengeAccept:
        return _enter(c, who, m['code'] as String? ?? '');
      case Msg.inviteAway:
        final i = _invites[m['code']];
        if (i != null && i.here.remove(who.id)) _sendInvite(i);
        return null;
      case Msg.challengeCancel:
        return _cancelInvite(who, m['code'] as String? ?? '');
      case Msg.matchReady:
        return _matchReady(c, who, m['id'] as String? ?? '');
      case Msg.matchLeave:
        _ready[m['id']]?.remove(who.id);
        return null;
      case Msg.move:
        final r = room();
        if (r == null) return ErrorCode.noSuchGame;
        final mv = (m['move'] as List).cast<num>().map((e) => e.toInt()).toList();
        final no = r.move(who.id, (m['ply'] as num).toInt(), mv.first, mv.sublist(1),
            lagMs: c.lagMs);
        if (no == null) _keepRoom(r);
        return no;
      case Msg.resign:
        return room()?.resign(who.id) ?? ErrorCode.noSuchGame;
      case Msg.abort:
        return room()?.abort(who.id) ?? ErrorCode.noSuchGame;
      case Msg.drawOffer:
        return room()?.offerDraw(who.id) ?? ErrorCode.noSuchGame;
      case Msg.drawAnswer:
        return room()?.answerDraw(who.id, m['yes'] == true) ?? ErrorCode.noSuchGame;
      case Msg.takebackOffer:
        return room()?.offerTakeback(who.id) ?? ErrorCode.noSuchGame;
      case Msg.takebackAnswer:
        final r = room();
        if (r == null) return ErrorCode.noSuchGame;
        final no = r.answerTakeback(who.id, m['yes'] == true);
        if (no == null) _keepRoom(r);
        return no;
      case Msg.rematchOffer:
        return _rematch(who, room(), yes: true);
      case Msg.rematchAnswer:
        return _rematch(who, room(), yes: m['yes'] == true);
      case Msg.claimWin:
        return room()?.claimWin(who.id) ?? ErrorCode.noSuchGame;
      case Msg.chat:
        return room()?.say(c,
                text: m['text'] as String?, preset: m['preset'] as String?) ??
            ErrorCode.noSuchGame;
      case Msg.voiceAllow:
        final r = room();
        final no = r == null ? ErrorCode.noSuchGame : r.allowVoice(who.id, m['on'] == true);
        if (no == null) _keepRoom(r!);
        return no;
      case Msg.voiceClip:
        return room()?.talk(who.id, m['data'] as String, (m['ms'] as num).toInt()) ??
            (room() == null ? ErrorCode.noSuchGame : null);
      case Msg.gameLeave:
        return room()?.close(who.id) ?? (room() == null ? ErrorCode.noSuchGame : null);
      case Msg.watch:
        final r = room();
        if (r == null) return ErrorCode.noSuchGame;
        return r.sideOf(who.id) == null ? r.watch(c) : r.sync(c);
      case Msg.sync:
        return room()?.sync(c) ?? (room() == null ? ErrorCode.noSuchGame : null);
      case Msg.unwatch:
        room()?.unwatch(c);
        return null;
      case Msg.watchAllow:
        final r = room();
        final no = r == null ? ErrorCode.noSuchGame : r.allowWatch(who.id, m['on'] == true);
        if (no == null) _keepRoom(r!);
        return no;
      case Msg.live:
        c.send(_live(who, m['variant'] as String?, m['tour'] as String?));
        return null;
      case Msg.tv:
        return _tv(c, m['variant'] as String?);
      case Msg.tourJoin:
        return _tourJoin(c, who, m['id'] as String? ?? '');
      case Msg.tourLeave:
        final t = tours[m['id']];
        if (t == null) return ErrorCode.noSuchTournament;
        t.leave(who.id);
        _sendTour(t);
        return null;
      case Msg.tourWatch:
        final t = tours[m['id']];
        if (t == null) return ErrorCode.noSuchTournament;
        c.watchingTours.add(t.spec.id);
        c.send({'t': Msg.tourState, 'tour': t.toJson()});
        return null;
    }
    return ErrorCode.badMessage;
  }

  Future<void> _hello(Conn c, Map<String, dynamic> m) async {
    Identity? who;
    final token = m['token'] as String?;
    if (token != null && token.isNotEmpty) {
      who = await auth.verify(token);
      if (who == null) {
        return c.send({'t': Msg.error, 'code': ErrorCode.notSignedIn});
      }
    } else if (allowGuests) {
      // Guests keep a random number on their device so a reconnect finds
      // their game again. It is a secret: others only see what is made of it.
      var secret = m['guestId'] as String? ?? '';
      if (!RegExp(r'^g_[A-Za-z0-9]{16,40}$').hasMatch(secret)) {
        secret = 'g_${_newId(20)}';
      }
      final gid = guestPublicId(secret);
      final name = 'Guest ${gid.substring(2, 6)}';
      who = Identity(gid, name, guest: true);
    } else {
      return c.send({'t': Msg.error, 'code': ErrorCode.needsAccount});
    }
    c.who = who;
    _byUser.putIfAbsent(who.id, () => {}).add(c);
    c.send({
      't': Msg.welcome,
      'user': {'id': who.id, 'name': who.name, 'guest': who.guest},
      'lobby': _lobbyCounts(),
      'invites': [
        for (final i in _invites.values)
          if (i.isFor(who.id)) i.stateFor(who.id)
      ],
    });
    // Back after a disconnect: show the games still going on.
    for (final r in rooms.values) {
      if (r.sideOf(who.id) == null) continue;
      r.playerBack(who.id);
      if (r.over) continue;
      c.send({'t': Msg.gameState, 'game': r.snapshot().toJson(), 'chat': r.chat});
    }
  }

  Map<String, int> _lobbyCounts() => {
        'players': _byUser.length,
        'games': rooms.values.where((r) => !r.over).length,
      };

  // ---------------------------------------------------------------------
  // Lobby: quick pairing
  // ---------------------------------------------------------------------

  static bool _goodClock(int base, int inc) =>
      base >= 0 && base <= 180 && inc >= 0 && inc <= 180 && base + inc > 0;

  Future<String?> _seek(Identity who, Map<String, dynamic> m) async {
    final variant = m['variant'] as String? ?? Variants.standardId;
    if (!Variants.all.any((v) => v.id == variant)) return ErrorCode.badMessage;
    final base = (m['base'] as num?)?.toInt() ?? 3;
    final inc = (m['inc'] as num?)?.toInt() ?? 2;
    if (!_goodClock(base, inc)) return ErrorCode.badMessage;
    final rated = m['rated'] == true && !who.guest;
    final key = '$variant|$base+$inc|${rated ? 'r' : 'c'}';
    final perf = ratingKey(variant, speedOf(base, inc));
    final rating = who.guest ? const Rating() : await store.rating(who.id, perf);
    // Only one seek at a time.
    for (final list in _seeks.values) {
      list.removeWhere((s) => s.who.id == who.id);
    }
    _seeks.putIfAbsent(key, () => []).add(_Seek(who, rating, DateTime.now(), m['watch'] != false));
    toUser(who.id, {'t': Msg.seeking, 'pool': '$base+$inc', 'variant': variant});
    await _matchSeeks(key);
    return null;
  }

  /// Pair seekers in a pool. The allowed rating gap grows the longer a
  /// player waits, so nobody waits forever in a quiet pool.
  Future<void> _matchSeeks(String key) async {
    final list = _seeks[key];
    if (list == null || list.length < 2) return;
    final now = DateTime.now();
    for (var i = 0; i < list.length; i++) {
      for (var j = i + 1; j < list.length; j++) {
        final a = list[i], b = list[j];
        if (a.who.id == b.who.id) continue;
        final wait = now.difference(a.since.isBefore(b.since) ? a.since : b.since);
        final gap = 300 + 25 * wait.inSeconds;
        if ((a.rating.rating - b.rating.rating).abs() > gap) continue;
        list
          ..remove(a)
          ..remove(b);
        final parts = key.split('|');
        final pool = Pool.parse(parts[1]);
        final aWhite = _getsWhite(a.who, b.who);
        final (w, bl) = aWhite ? (a, b) : (b, a);
        await _startGame(
          variant: parts[0],
          white: w.who,
          black: bl.who,
          base: pool.base,
          inc: pool.inc,
          rated: parts[2] == 'r',
          letWatch: [w.watch, bl.watch],
        );
        return _matchSeeks(key);
      }
    }
  }

  /// Colours take turns: whoever had White last gets Black now. When both
  /// had the same colour (or are new), it is a coin toss.
  bool _getsWhite(Identity a, Identity b) {
    final la = _lastColour[a.id], lb = _lastColour[b.id];
    if (la == lb) return _rng.nextBool();
    return la == Room.black_ || lb == Room.white_;
  }

  // ---------------------------------------------------------------------
  // Invite links
  // ---------------------------------------------------------------------

  /// All links together, so nobody can fill the memory with them.
  static const _maxInvites = 5000;

  String? _challenge(Conn c, Identity who, Map<String, dynamic> m) {
    final variant = m['variant'] as String? ?? Variants.standardId;
    if (!Variants.all.any((v) => v.id == variant)) return ErrorCode.badMessage;
    final base = (m['base'] as num?)?.toInt() ?? 5;
    final inc = (m['inc'] as num?)?.toInt() ?? 3;
    if (!_goodClock(base, inc)) return ErrorCode.badMessage;
    // The oldest ones make room (the map keeps the order they were made in).
    final mine = [for (final i in _invites.values) if (i.by.id == who.id) i];
    if (mine.length >= Invite.perPlayer) _endInvite(mine.first);
    if (_invites.length >= _maxInvites) _endInvite(_invites.values.first);
    final i = Invite(
      _newId(8),
      who,
      variant,
      base,
      inc,
      m['rated'] == true && !who.guest,
      const {'white', 'black'}.contains(m['colour']) ? m['colour'] as String : 'random',
      DateTime.now(),
    )..here.add(who.id);
    _invites[i.code] = i;
    _keepInvite(i);
    c.send({'t': Msg.challengeMade, 'code': i.code});
    _sendInvite(i);
    return null;
  }

  /// "I am in the waiting room of this link." The first one who is not its
  /// maker takes the other place. The game starts when both are here.
  Future<String?> _enter(Conn c, Identity who, String code) async {
    final i = _invites[code];
    if (i == null) {
      // The link was used: show its game again to the two who play it.
      final r = rooms.values
          .where((r) => r.invite == code && !r.over && r.sideOf(who.id) != null)
          .firstOrNull;
      return r == null ? ErrorCode.noSuchChallenge : r.sync(c);
    }
    if (!i.isFor(who.id)) {
      final guest = i.guest;
      if (guest != null && i.here.contains(guest.id)) return ErrorCode.inviteTaken;
      i.guest = who;
      _keepInvite(i);
    }
    final back = i.here.add(who.id);
    if (i.ready) {
      _endInvite(i, played: true); // from here on nobody can start it a second time
      final by = i.by, guest = i.guest!;
      final byWhite = switch (i.colour) {
        'white' => true,
        'black' => false,
        _ => _getsWhite(by, guest),
      };
      await _startGame(
        variant: i.variant,
        white: byWhite ? by : guest,
        black: byWhite ? guest : by,
        base: i.base,
        inc: i.inc,
        rated: i.rated && !guest.guest,
        withFriend: true,
        invite: i.code,
      );
      return null;
    }
    _sendInvite(i);
    // Call the one who is not here. At most once a minute.
    final other = i.otherThan(who.id), now = DateTime.now();
    final last = other == null ? null : i.told[other.id];
    if (back && other != null && !other.guest &&
        (last == null || now.difference(last) > const Duration(minutes: 1))) {
      i.told[other.id] = now;
      unawaited(_safe(() => store.tellInvite(other.id, who.name, code)));
    }
    return null;
  }

  /// The maker ends the link; the other player only gives up the place.
  String? _cancelInvite(Identity who, String code) {
    final i = _invites[code];
    if (i == null || !i.isFor(who.id)) return null;
    if (i.by.id == who.id) {
      _endInvite(i);
    } else {
      i.here.remove(who.id);
      i.guest = null;
      _keepInvite(i);
      toUser(who.id, {'t': Msg.inviteGone, 'code': code});
      _sendInvite(i);
    }
    return null;
  }

  void _sendInvite(Invite i) {
    for (final p in [i.by, ?i.guest]) {
      toUser(p.id, i.stateFor(p.id));
    }
  }

  void _endInvite(Invite i, {bool played = false}) {
    _invites.remove(i.code);
    keeper?.keep('invite:${i.code}', null);
    for (final p in [i.by, ?i.guest]) {
      toUser(p.id, {'t': Msg.inviteGone, 'code': i.code, if (played) 'played': true});
    }
  }

  void _keepInvite(Invite i) => keeper?.keep('invite:${i.code}', jsonEncode(i.save()));

  void _restoreInvites() {
    final k = keeper;
    if (k == null) return;
    final found = <Invite>[];
    for (final key in k.saved.keys.where((x) => x.startsWith('invite:')).toList()) {
      try {
        final i = Invite.restore(k.saved.remove(key) as Map<String, dynamic>);
        if (i.over(DateTime.now())) throw const FormatException('too old');
        found.add(i);
      } catch (e) {
        print('saved link $key not restored: $e');
        k.keep(key, null);
      }
    }
    found.sort((a, b) => a.created.compareTo(b.created));
    for (final i in found) {
      _invites[i.code] = i;
    }
  }

  /// A planned game may start from 10 minutes before its time until 30
  /// minutes after it (the app shows the same window).
  static const _early = Duration(minutes: 10), _late = Duration(minutes: 30);

  /// "I am here for our game." It starts when both friends have said so.
  Future<String?> _matchReady(Conn c, Identity who, String id) async {
    final m = await store.match(id);
    if (m == null || (who.id != m.from && who.id != m.to)) return ErrorCode.noSuchMatch;
    if (!Variants.all.any((v) => v.id == m.variant)) return ErrorCode.noSuchMatch;
    final now = DateTime.now();
    if (now.isAfter(m.startsAt.add(_late))) return ErrorCode.noSuchMatch;
    if (now.isBefore(m.startsAt.subtract(_early))) return ErrorCode.matchTooEarly;
    final here = _ready.putIfAbsent(id, () => {})..add(who.id);
    final other = who.id == m.from ? m.to : m.from;
    final them = _byUser[other]?.firstOrNull?.who;
    if (!here.contains(other) || them == null) {
      c.send({'t': Msg.matchWaiting, 'id': id});
      return null;
    }
    _ready.remove(id); // from here on nobody can start it a second time
    final whiteFirst = _getsWhite(who, them);
    final room = await _startGame(
      variant: m.variant,
      white: whiteFirst ? who : them,
      black: whiteFirst ? them : who,
      base: m.baseMin,
      inc: m.incSec,
      rated: m.rated,
      withFriend: true,
    );
    unawaited(_safe(() => store.matchPlayed(id, room.id)));
    return null;
  }

  // ---------------------------------------------------------------------
  // Games
  // ---------------------------------------------------------------------

  Future<Room> _startGame({
    required String variant,
    required Identity white,
    required Identity black,
    required int base,
    required int inc,
    required bool rated,
    String? tournament,
    bool withFriend = false,
    List<bool> letWatch = const [false, false],
    int number = 1,
    Map<String, double> points = const {},
    String? invite,
  }) async {
    final perf = ratingKey(variant, speedOf(base, inc));
    final wr = white.guest ? const Rating() : await store.rating(white.id, perf);
    final br = black.guest ? const Rating() : await store.rating(black.id, perf);
    PlayerInfo info(Identity i, Rating r) => PlayerInfo(i.id, i.name,
        avatar: i.avatar,
        rating: i.guest ? null : r.shown,
        provisional: r.provisional,
        guest: i.guest);
    final id = _newId(10);
    final room = Room(
      id: id,
      rules: Variants.byId(variant),
      whiteId: white,
      blackId: black,
      white: info(white, wr),
      black: info(black, br),
      baseMin: base,
      incSec: inc,
      rated: rated && !white.guest && !black.guest,
      tournament: tournament,
      canTalk: withFriend || (tours[tournament]?.spec.voice ?? false),
      letWatch: letWatch,
      watchDelay: _watchDelay(tournament),
      number: number,
      points: points,
      invite: invite,
      times: times,
      onEnd: _ended,
      toUser: toUser,
      isOnline: isOnline,
    );
    rooms[id] = room;
    if (_lastColour.length > 20000) _lastColour.clear();
    _lastColour[white.id] = Room.white_;
    _lastColour[black.id] = Room.black_;
    _roomRatings[id] = (wr, br, perf);
    _keepRoom(room);
    room.sendState();
    return room;
  }

  Duration _watchDelay(String? tournament) =>
      (tours[tournament]?.spec.feeUgx ?? 0) > 0 ? times.paidWatch : Duration.zero;

  void _keepRoom(Room r) {
    final k = keeper, rr = _roomRatings[r.id];
    if (k == null || r.over || rr == null) return;
    k.keep('room:${r.id}', jsonEncode({
      ...r.save(),
      'ratings': [for (final x in [rr.$1, rr.$2]) [x.rating, x.deviation, x.volatility, x.games]],
    }));
  }

  /// A game saved longer ago than this is not picked up again: the players
  /// are long gone.
  static const _tooOld = Duration(minutes: 30);

  /// The games that were being played when the server stopped.
  void _restoreRooms() {
    final k = keeper;
    if (k == null) return;
    for (final key in k.saved.keys.where((x) => x.startsWith('room:')).toList()) {
      final m = k.saved.remove(key) as Map<String, dynamic>;
      try {
        final age = DateTime.now().millisecondsSinceEpoch - (m['at'] as num).toInt();
        if (age > _tooOld.inMilliseconds) throw const FormatException('too old');
        final white = PlayerInfo.fromJson(m['white'] as Map<String, dynamic>);
        final black = PlayerInfo.fromJson(m['black'] as Map<String, dynamic>);
        Rating rating(int side) {
          final r = ((m['ratings'] as List)[side] as List).cast<num>();
          return Rating(rating: r[0].toDouble(), deviation: r[1].toDouble(),
              volatility: r[2].toDouble(), games: r[3].toInt());
        }
        final base = m['base'] as int, inc = m['inc'] as int;
        final room = Room(
          id: m['id'] as String,
          rules: Variants.byId(m['variant'] as String),
          whiteId: Identity(white.id, white.name, guest: white.guest),
          blackId: Identity(black.id, black.name, guest: black.guest),
          white: white,
          black: black,
          baseMin: base,
          incSec: inc,
          rated: m['rated'] == true,
          tournament: m['tour'] as String?,
          canTalk: m['talk'] == true,
          letWatch: (m['watch'] as List?)?.cast<bool>() ?? const [false, false],
          // The tournaments are not loaded yet: every event waits, to be safe.
          watchDelay: m['tour'] == null ? Duration.zero : times.paidWatch,
          number: (m['no'] as num?)?.toInt() ?? 1,
          points: {
            for (final e in ((m['points'] as Map?) ?? const {}).entries)
              e.key as String: (e.value as num).toDouble()
          },
          times: times,
          onEnd: _ended,
          toUser: toUser,
          isOnline: isOnline,
        )..restore(m);
        rooms[room.id] = room;
        _roomRatings[room.id] =
            (rating(0), rating(1), ratingKey(room.rules.id, speedOf(base, inc)));
      } catch (e) {
        print('saved game $key not restored: $e');
        k.keep(key, null);
      }
    }
  }

  void _ended(Room r) {
    keeper?.keep('room:${r.id}', null);
    final score = switch (r.result) {
      GameResult.whiteWins => 1.0,
      GameResult.blackWins => 0.0,
      _ => 0.5,
    };
    final aborted = r.reason == EndReason.aborted;
    final rr = _roomRatings[r.id];
    if (r.rated && r.started && !aborted && rr != null) {
      final (w, b) = rateGame(rr.$1, rr.$2, score);
      r.ratingChange = {
        'white': [rr.$1.shown, w.shown],
        'black': [rr.$2.shown, b.shown],
      };
      unawaited(_safe(() => store.saveRating(r.whiteId.id, rr.$3, w)));
      unawaited(_safe(() => store.saveRating(r.blackId.id, rr.$3, b)));
    }
    if (!aborted && r.started && !(r.whiteId.guest && r.blackId.guest)) {
      unawaited(_safe(() => store.saveGame(GameRecord(
            id: r.id,
            variant: r.rules.id,
            white: r.whiteId.id,
            black: r.blackId.id,
            whiteName: r.whiteId.name,
            blackName: r.blackId.name,
            baseMin: r.baseMin,
            incSec: r.incSec,
            rated: r.rated,
            result: r.result.name,
            reason: r.reason ?? '',
            pdn: toPdn(r.game, result: r.result, tags: {
              'White': r.whiteId.name,
              'Black': r.blackId.name,
              'Site': 'Licheckers',
              'TimeControl': '${r.baseMin}+${r.incSec}',
            }),
            endedAt: r.endedAt,
            tournament: r.tournament,
            whiteRatingBefore: r.white.rating,
            blackRatingBefore: r.black.rating,
            whiteRatingAfter: (r.ratingChange?['white'] as List?)?[1] as int?,
            blackRatingAfter: (r.ratingChange?['black'] as List?)?[1] as int?,
            whiteTimes: r.thinking[0],
            blackTimes: r.thinking[1],
          ))));
    }
    final t = tours[r.tournament];
    if (t != null && !aborted) {
      t.gameEnded(r.whiteId.id, r.blackId.id, score, r.endedAt);
      // Did not show up: no more games until they come back themselves.
      if (!r.started && r.reason == EndReason.abandoned) {
        t.leave(score == 0 ? r.whiteId.id : r.blackId.id);
      }
      _sendTour(t);
    } else if (t != null) {
      t.playing.remove(r.whiteId.id);
      t.playing.remove(r.blackId.id);
    }
    // Keep the finished game around for rematch offers and late watchers.
    Timer(const Duration(minutes: 10), () {
      final gone = rooms.remove(r.id);
      gone?.dispose();
      _roomRatings.remove(r.id);
    });
  }

  Future<void> _safe(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      // Saving must never crash a game; the error is logged for the admin.
      print('store error: $e');
    }
  }

  Future<String?> _rematch(Identity who, Room? r, {required bool yes}) async {
    if (r == null || !r.over || r.tournament != null) return ErrorCode.noSuchGame;
    final side = r.sideOf(who.id);
    if (side == null) return ErrorCode.noSuchGame;
    if (!yes) {
      r.rematchBy = null;
      r.toPlayers({'t': Msg.offerDeclined, 'game': r.id, 'kind': 'rematch'});
      return null;
    }
    if (!r.canPlayAgain(1 - side)) {
      toUser(who.id, {'t': Msg.rivalHere, 'game': r.id, 'on': false});
      return null;
    }
    if (r.rematchBy == 1 - side) {
      r.rematchBy = null;
      // The colours swap every time, except after a game nobody played.
      final again = r.reason == EndReason.aborted;
      await _startGame(
        variant: r.rules.id,
        white: again ? r.whiteId : r.blackId,
        black: again ? r.blackId : r.whiteId,
        base: r.baseMin,
        inc: r.incSec,
        rated: r.rated,
        withFriend: r.canTalk,
        letWatch: again ? r.letWatch : r.letWatch.reversed.toList(),
        number: again ? r.number : r.number + 1,
        points: r.points,
      );
      return null;
    }
    r.rematchBy = side;
    r.toPlayers({'t': Msg.offer, 'game': r.id, 'kind': 'rematch', 'by': side});
    return null;
  }

  static int _strength(Room r) => (r.white.rating ?? 1200) + (r.black.rating ?? 1200);

  /// The open games being played now, for [who] to choose from: tournaments
  /// first, then the strongest players.
  Map<String, Object?> _live(Identity who, String? variant, String? tour) {
    final games = [
      for (final r in rooms.values)
        if (!r.over && r.open && r.sideOf(who.id) == null &&
            (variant == null || r.rules.id == variant) &&
            (tour == null || r.tournament == tour))
          r
    ]..sort((a, b) {
        final t = (b.tournament == null ? 0 : 1) - (a.tournament == null ? 0 : 1);
        return t != 0 ? t : _strength(b) - _strength(a);
      });
    return {
      't': Msg.live,
      'variant': ?variant,
      'tour': ?tour,
      'games': [
        for (final r in games.take(50))
          {
            'id': r.id,
            'variant': r.rules.id,
            'white': r.white.toJson(),
            'black': r.black.toJson(),
            'base': r.baseMin,
            'inc': r.incSec,
            'event': ?tours[r.tournament]?.spec.name,
            'watchers': r.spectators.length,
          }
      ],
    };
  }

  /// Watch the best game being played now (highest ratings).
  String? _tv(Conn c, String? variant) {
    final live = [
      for (final r in rooms.values)
        if (!r.over && r.open && r.sideOf(c.who!.id) == null &&
            (variant == null || r.rules.id == variant))
          r
    ];
    if (live.isEmpty) return ErrorCode.noSuchGame;
    live.sort((a, b) => _strength(b) - _strength(a));
    return live.first.watch(c, type: Msg.tvGame);
  }

  // ---------------------------------------------------------------------
  // Tournaments
  // ---------------------------------------------------------------------

  Future<void> refreshTournaments() async {
    try {
      for (final s in await store.upcomingTournaments()) {
        tours.putIfAbsent(s.id, () {
          final t = LiveTournament(s);
          final before = keeper?.saved.remove('tour:${s.id}');
          if (before is Map<String, dynamic>) t.restore(before);
          // The restored games of this tournament go on.
          for (final r in rooms.values) {
            if (r.tournament != s.id || r.over) continue;
            t.playing[r.whiteId.id] = r.id;
            t.playing[r.blackId.id] = r.id;
          }
          return t;
        });
      }
    } catch (e) {
      print('tournament refresh failed: $e');
    }
  }

  Future<String?> _tourJoin(Conn c, Identity who, String id) async {
    final t = tours[id];
    if (t == null) return ErrorCode.noSuchTournament;
    if (t.status == TourStatus.finished) return ErrorCode.tournamentClosed;
    if (t.spec.rated && who.guest) return ErrorCode.needsAccount;
    if (t.spec.feeUgx > 0 && !await store.isEntered(id, who.id)) {
      return ErrorCode.needsEntryFee;
    }
    final perf = ratingKey(t.spec.variant, speedOf(t.spec.baseMin, t.spec.incSec));
    final r = who.guest ? const Rating() : await store.rating(who.id, perf);
    if (!t.join(who.id, who.name, r.shown, DateTime.now())) {
      return ErrorCode.tournamentFull;
    }
    c.watchingTours.add(id);
    _sendTour(t);
    return null;
  }

  void _sendTour(LiveTournament t) {
    if (!t.recorded) keeper?.keep('tour:${t.spec.id}', jsonEncode(t.save()));
    final msg = {'t': Msg.tourState, 'tour': t.toJson()};
    for (final c in _conns) {
      if (c.watchingTours.contains(t.spec.id)) c.send(msg);
    }
  }

  /// Give the final table to the database, which pays the prizes. Safe to
  /// repeat: it pays once.
  Future<void> _record(LiveTournament t) => _safe(() async {
        await store.finishTournament(t.spec.id, [
          for (final s in t.finalPlaces()) TournamentPlace(s.entrant.id, s.rank, s.points)
        ]);
        t.recorded = true;
        keeper?.keep('tour:${t.spec.id}', null);
      });

  /// Once a second: pair seekers whose allowed gap has grown, start
  /// tournament games, finish tournaments, and refresh the event list.
  Future<void> tick() async {
    _ticks++;
    final now = DateTime.now();
    for (final key in _seeks.keys.toList()) {
      await _matchSeeks(key);
    }
    if (_ticks % 60 == 0) {
      for (final i in _invites.values.where((i) => i.over(now)).toList()) {
        _endInvite(i);
      }
    }
    if (_ticks % 3 == 0) {
      for (final r in rooms.values) {
        r.sendCount();
      }
    }
    for (final t in tours.values.toList()) {
      final before = t.status;
      final pairs = t.due(now);
      for (final p in pairs) {
        if (p.isBye) {
          t.bye(p.white, now);
          continue;
        }
        final w = t.entrants[p.white]!, b = t.entrants[p.black]!;
        final room = await _startGame(
          variant: t.spec.variant,
          white: Identity(w.id, w.name, guest: w.id.startsWith('g_')),
          black: Identity(b.id, b.name, guest: b.id.startsWith('g_')),
          base: t.spec.baseMin,
          inc: t.spec.incSec,
          rated: t.spec.rated,
          tournament: t.spec.id,
        );
        t.playing[w.id] = room.id;
        t.playing[b.id] = room.id;
      }
      if (t.shouldFinish(now)) {
        t.status = TourStatus.finished;
        unawaited(_record(t));
      } else if (t.status == TourStatus.finished && !t.recorded && _ticks % 30 == 0) {
        unawaited(_record(t)); // the database did not answer before
      } else if (t.recorded && now.difference(t.spec.endsAt) > const Duration(hours: 1)) {
        tours.remove(t.spec.id);
      }
      if (before != t.status || pairs.isNotEmpty) _sendTour(t);
    }
    if (_ticks % 5 == 0) {
      // Measure each device's network delay (see Room.move).
      final ping = {'t': Msg.lagPing, 'at': now.millisecondsSinceEpoch};
      for (final c in _conns) {
        if (c.who != null) c.send(ping);
      }
    }
    if (_ticks % 10 == 0) {
      final lobby = {'t': Msg.lobby, ..._lobbyCounts()};
      for (final c in _conns) {
        c.send(lobby);
      }
    }
    if (_ticks % 60 == 0) unawaited(refreshTournaments());
  }
}
