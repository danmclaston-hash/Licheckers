import 'dart:async';
import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:licheckers_shared/licheckers_shared.dart';

import 'auth.dart';
import 'conn.dart';

/// Timings that tests can shorten.
class RoomTimes {
  /// How long a player may be disconnected before the opponent may claim
  /// the win (like chess.com / lichess).
  final Duration reconnectGrace;

  /// Each player must make their first move within this time, or the game
  /// is cancelled with no rating change.
  final Duration firstMove;

  /// How much later people watch a tournament with an entry fee.
  final Duration paidWatch;

  /// Time to see the result before the next tournament game opens.
  final Duration tourPause;

  /// How long a Swiss round waits for a player who lost the connection.
  final Duration tourPatience;
  const RoomTimes({
    this.paidWatch = paidWatchDelay,
    this.tourPause = const Duration(seconds: 10),
    this.tourPatience = const Duration(seconds: 30),
    this.reconnectGrace = const Duration(seconds: 60),
    this.firstMove = const Duration(seconds: 30),
  });
}

/// One online game, played and judged on the server. The app only sends
/// wishes ("I play this move"); the room checks every move with the same
/// rules code the app uses, runs the clocks, and decides the result.
class Room {
  final String id;
  final VariantRules rules;
  Game game;
  final Identity whiteId, blackId;
  PlayerInfo white, black;
  final int baseMin, incSec;
  final bool rated;
  final String? tournament;
  final RoomTimes times;

  /// Voice may be used here, when both players allow it: games with a
  /// friend and tournaments.
  final bool canTalk;
  final voiceOn = [false, false];

  /// Can the app of white, of black, play live sound?
  final canLive = [false, false];

  /// When live sound last went through this game.
  DateTime? liveAt;

  /// Does white, does black, let people watch? (Not asked in a tournament.)
  final List<bool> letWatch;

  /// What watchers see comes this much later.
  final Duration watchDelay;

  /// Games in a row of these two: which one this is, and the points of each
  /// player (by id) so far.
  final int number;
  final Map<String, double> points;

  /// The invite link that started this game.
  final String? invite;

  /// Called once when the game ends.
  final void Function(Room room) onEnd;

  /// Sends a message to everyone connected as [userId].
  final void Function(String userId, Map<String, Object?> msg) toUser;

  /// Is [userId] connected right now?
  final bool Function(String userId) isOnline;

  final spectators = <Conn>{};
  final chat = <Map<String, Object?>>[];

  /// The people who watch have a chat of their own. The players never see
  /// it, so nobody can tell them a move.
  final watchChat = <Map<String, Object?>>[];
  final _limit = [ChatLimiter(), ChatLimiter()];
  final _watchLimit = <String, ChatLimiter>{};

  /// Players who closed the finished game.
  final _closed = <int>{};

  /// With a [watchDelay]: the game as the watchers see it now.
  GameSnapshot? _seen;
  int _countSent = 0;
  final _voiceLimit = [
    for (var i = 0; i < 2; i++) ChatLimiter(perWindow: 8, window: const Duration(seconds: 60)),
  ];

  // Live sound comes in 5 pieces a second; a slow network sends them in groups.
  final _liveLimit = [
    for (var i = 0; i < 2; i++) ChatLimiter(perWindow: 70, window: const Duration(seconds: 10)),
  ];

  /// Thinking time of each side's moves, in tenths of a second, by the
  /// server's own clock (for the fair play checks).
  final thinking = [<int>[], <int>[]];

  final List<int> left; // ms on each clock at the start of the current turn
  DateTime? _turnStart;
  Timer? _flag, _firstMove;
  final _goneSince = <int, DateTime>{};

  GameResult result = GameResult.ongoing;
  String? reason;
  int? drawOfferBy, takebackBy, rematchBy;
  DateTime endedAt = DateTime.now();

  /// Rating changes, filled by the hub when a rated game ends.
  Map<String, Object?>? ratingChange;

  Room({
    required this.id,
    required this.rules,
    required this.whiteId,
    required this.blackId,
    required this.white,
    required this.black,
    required this.baseMin,
    required this.incSec,
    required this.rated,
    required this.onEnd,
    required this.toUser,
    required this.isOnline,
    this.tournament,
    this.canTalk = false,
    List<bool> letWatch = const [false, false],
    this.watchDelay = Duration.zero,
    this.number = 1,
    Map<String, double> points = const {},
    this.invite,
    this.times = const RoomTimes(),
  })  : game = Game(rules),
        letWatch = [...letWatch],
        points = {...points},
        left = [baseMin * 60000, baseMin * 60000] {
    if (watchDelay > Duration.zero) _seen = snapshot();
    _armFirstMove();
  }

  /// Everything needed to go on after the server restarts (every new release
  /// restarts it).
  Map<String, Object?> save() => {
        'id': id,
        'variant': rules.id,
        'white': white.toJson(),
        'black': black.toJson(),
        'base': baseMin,
        'inc': incSec,
        'rated': rated,
        'tour': ?tournament,
        'talk': canTalk,
        'voice': voiceOn,
        'live': canLive,
        'watch': letWatch,
        'no': number,
        'points': points,
        'moves': [for (final m in game.moves) encodeMove(m)],
        'left': left,
        'thinking': thinking,
        'at': DateTime.now().millisecondsSinceEpoch,
      };

  /// Go on with a saved game. The time of the move that was being thought
  /// about starts again: nobody pays for our restart. Both players count as
  /// away until they are back.
  void restore(Map<String, dynamic> m) {
    for (final e in (m['moves'] as List).cast<List<dynamic>>()) {
      final mv = [for (final s in e) (s as num).toInt()];
      final move = findMove(game.legal, mv.first, mv.sublist(1));
      if (move == null || !game.play(move)) throw const FormatException('saved game');
    }
    for (final side in const [white_, black_]) {
      left[side] = ((m['left'] as List)[side] as num).toInt();
      thinking[side].addAll([for (final t in (m['thinking'] as List)[side] as List) (t as num).toInt()]);
      voiceOn[side] = (m['voice'] as List)[side] == true;
      canLive[side] = (m['live'] as List?)?[side] == true;
      _goneSince[side] = DateTime.now();
    }
    if (clockRunning) _turnStart = DateTime.now();
    if (_seen != null) _seen = snapshot();
    _armFirstMove();
    _armFlag();
  }

  bool get over => result != GameResult.ongoing;

  /// Both players made at least one move.
  bool get started => game.moves.length >= 2;
  String idOf(int side) => side == white_ ? whiteId.id : blackId.id;
  int? sideOf(String userId) => userId == whiteId.id
      ? white_
      : userId == blackId.id
          ? black_
          : null;

  static const white_ = 0, black_ = 1;

  /// Clocks run once both players have made their first move.
  bool get clockRunning => !over && game.moves.length >= 2;

  int timeLeft(int side, [DateTime? now]) {
    var ms = left[side];
    if (clockRunning && game.position.turn == side && _turnStart != null) {
      ms -= (now ?? DateTime.now()).difference(_turnStart!).inMilliseconds;
    }
    return max(0, ms);
  }

  GameSnapshot snapshot() => GameSnapshot(
        id: id,
        variant: rules.id,
        white: white,
        black: black,
        baseMin: baseMin,
        incSec: incSec,
        rated: rated,
        tournament: tournament,
        moves: [for (final m in game.moves) encodeMove(m)],
        clock: [timeLeft(white_), timeLeft(black_)],
        sentAt: DateTime.now().millisecondsSinceEpoch,
        clockRunning: clockRunning,
        result: result,
        reason: reason,
        voice: canTalk ? [...voiceOn] : null,
        live: [...canLive],
        watch: tournament == null ? [...letWatch] : null,
        watchers: spectators.length,
        number: number,
        score: score,
      );

  /// The points of white and of black in the finished games of this series.
  List<double> get score => [points[whiteId.id] ?? 0, points[blackId.id] ?? 0];

  void toPlayers(Map<String, Object?> msg) {
    toUser(whiteId.id, msg);
    toUser(blackId.id, msg);
  }

  void _toWatchers(Map<String, Object?> msg) {
    for (final c in spectators) {
      c.send(msg);
    }
  }

  /// Send to both players and everyone watching (them perhaps later).
  void broadcast(Map<String, Object?> msg) {
    toPlayers(msg);
    if (watchDelay == Duration.zero) return _toWatchers(msg);
    final then = snapshot();
    Timer(watchDelay, () {
      _seen = then;
      _toWatchers(msg);
    });
  }

  // ---- watching ----

  /// May people watch? Tournament games always; others when both players
  /// let them.
  bool get open => tournament != null || (letWatch[white_] && letWatch[black_]);

  Map<String, Object?> _watchState([String type = Msg.gameState]) =>
      {'t': type, 'game': (_seen ?? snapshot()).toJson(), 'chat': watchChat};

  /// Returns an error code, or null when [c] is watching now.
  String? watch(Conn c, {String type = Msg.gameState}) {
    if (!open) return ErrorCode.watchClosed;
    if (!spectators.contains(c) && spectators.length >= maxWatchers) return ErrorCode.watchFull;
    spectators.add(c);
    c.watching.add(id);
    c.send(_watchState(type));
    return null;
  }

  void unwatch(Conn c) {
    spectators.remove(c);
    c.watching.remove(id);
  }

  /// The whole game again, for a player or somebody who watches it.
  String? sync(Conn c) {
    if (spectators.contains(c)) {
      c.send(_watchState());
    } else if (sideOf(c.who!.id) != null) {
      c.send({'t': Msg.gameState, 'game': snapshot().toJson(), 'chat': chat});
    } else {
      return ErrorCode.noSuchGame;
    }
    return null;
  }

  /// One player opens the game for watching, or closes it (one is enough).
  String? allowWatch(String userId, bool on) {
    final side = sideOf(userId);
    if (side == null || tournament != null) return ErrorCode.badMessage;
    letWatch[side] = on;
    toPlayers({'t': Msg.watchState, 'game': id, 'on': [...letWatch]});
    if (!open) {
      _toWatchers({'t': Msg.watchClosed, 'game': id});
      for (final c in spectators.toList()) {
        unwatch(c);
      }
    }
    return null;
  }

  /// Tell everybody how many watch, when it changed (the hub asks often).
  void sendCount() {
    if (_countSent == spectators.length) return;
    _countSent = spectators.length;
    final msg = {'t': Msg.watchCount, 'game': id, 'n': _countSent};
    toPlayers(msg);
    _toWatchers(msg);
  }

  void sendState() => broadcast({'t': Msg.gameState, 'game': snapshot().toJson()});

  // ---- moves ----

  /// Returns an error code, or null if the move was played.
  /// [lagMs]: the network delay of the player's connection; up to
  /// [maxLagCredit] of it is not charged to their clock.
  String? move(String userId, int ply, int from, List<int> path, {int lagMs = 0}) {
    if (over) return ErrorCode.noSuchGame;
    final side = sideOf(userId);
    if (side == null || side != game.position.turn) return ErrorCode.notYourTurn;
    if (ply != game.moves.length) return ErrorCode.notYourTurn; // stale
    final now = DateTime.now();
    if (clockRunning && timeLeft(side, now) <= 0) {
      _flagFall(side);
      return null;
    }
    final m = findMove(game.legal, from, path);
    if (m == null || !game.play(m)) return ErrorCode.illegalMove;

    final since = _turnStart;
    thinking[side].add(since == null ? 0 : now.difference(since).inMilliseconds ~/ 100);
    if (game.moves.length > 2 && _turnStart != null) {
      final spent = now.difference(_turnStart!).inMilliseconds;
      final credit = min(min(lagMs, maxLagCredit), spent ~/ 2);
      left[side] -= spent - max(0, credit);
      left[side] += incSec * 1000;
    }
    if (game.moves.length >= 2) _turnStart = now;
    // A move answers the offers that were waiting for it.
    if (drawOfferBy != null && drawOfferBy != side) drawOfferBy = null;
    takebackBy = null;

    broadcast({
      't': Msg.gameMove,
      'game': id,
      'ply': game.moves.length - 1,
      'move': encodeMove(m),
      'clock': [timeLeft(white_, now), timeLeft(black_, now)],
      'running': clockRunning,
    });

    if (game.result != GameResult.ongoing) {
      // The rules code says why (the same words the app translates, e.g.
      // "40 moves each without progress"), so nothing is lost on the way.
      _end(game.result, game.reason ?? EndReason.noProgress);
      return null;
    }
    _armFirstMove();
    _armFlag();
    return null;
  }

  void _armFirstMove() {
    _firstMove?.cancel();
    if (game.moves.length >= 2 || over) return;
    _firstMove = Timer(times.firstMove, () {
      if (over || game.moves.length >= 2) return;
      if (tournament == null) return _end(GameResult.draw, EndReason.aborted);
      // In a tournament the one who is not there loses.
      _end(game.position.turn == white_ ? GameResult.blackWins : GameResult.whiteWins,
          EndReason.abandoned);
    });
  }

  void _armFlag() {
    _flag?.cancel();
    if (!clockRunning) return;
    final side = game.position.turn;
    _flag = Timer(Duration(milliseconds: timeLeft(side) + 50), () {
      if (!over && game.position.turn == side && timeLeft(side) <= 0) {
        _flagFall(side);
      }
    });
  }

  void _flagFall(int side) {
    left[side] = 0;
    // With no pieces able to win at all the result would be a draw; in
    // checkers any piece can still win, so running out of time loses.
    _end(side == white_ ? GameResult.blackWins : GameResult.whiteWins,
        EndReason.time);
  }

  // ---- resign, abort, offers ----

  String? resign(String userId) {
    final side = sideOf(userId);
    if (side == null || over) return ErrorCode.noSuchGame;
    _end(side == white_ ? GameResult.blackWins : GameResult.whiteWins,
        EndReason.resign);
    return null;
  }

  /// Cancel before both players have moved: nobody wins or loses rating.
  String? abort(String userId) {
    if (sideOf(userId) == null || over) return ErrorCode.noSuchGame;
    // Not in a tournament: it would let players dodge a strong opponent.
    if (game.moves.length >= 2 || tournament != null) return ErrorCode.badMessage;
    _end(GameResult.draw, EndReason.aborted);
    return null;
  }

  String? offerDraw(String userId) {
    final side = sideOf(userId);
    if (side == null || over) return ErrorCode.noSuchGame;
    if (drawOfferBy == 1 - side) {
      _end(GameResult.draw, EndReason.agreed); // both want it
      return null;
    }
    drawOfferBy = side;
    broadcast({'t': Msg.offer, 'game': id, 'kind': 'draw', 'by': side});
    return null;
  }

  String? answerDraw(String userId, bool yes) {
    final side = sideOf(userId);
    if (side == null || over || drawOfferBy != 1 - side) return ErrorCode.badMessage;
    if (yes) {
      _end(GameResult.draw, EndReason.agreed);
    } else {
      drawOfferBy = null;
      broadcast({'t': Msg.offerDeclined, 'game': id, 'kind': 'draw'});
    }
    return null;
  }

  String? offerTakeback(String userId) {
    final side = sideOf(userId);
    if (side == null || over || game.moves.isEmpty) return ErrorCode.badMessage;
    if (tournament != null) return ErrorCode.badMessage; // never in events
    takebackBy = side;
    broadcast({'t': Msg.offer, 'game': id, 'kind': 'takeback', 'by': side});
    return null;
  }

  String? answerTakeback(String userId, bool yes) {
    final side = sideOf(userId);
    final by = takebackBy;
    if (side == null || over || by == null || by != 1 - side) {
      return ErrorCode.badMessage;
    }
    takebackBy = null;
    if (!yes) {
      broadcast({'t': Msg.offerDeclined, 'game': id, 'kind': 'takeback'});
      return null;
    }
    // Go back to the asker's turn: one move if the opponent is to move,
    // two if the asker already has to move again.
    final undo = game.position.turn == by ? 2 : 1;
    final keep = game.moves.take(max(0, game.moves.length - undo)).toList();
    for (var i = 0, side = 1 - game.position.turn; i < undo; i++, side = 1 - side) {
      if (thinking[side].isNotEmpty) thinking[side].removeLast();
    }
    // Replaying from the start rebuilds everything exactly (repetition
    // counts, draw counters), so the game is simply replaced.
    final fresh = Game(rules);
    for (final m in keep) {
      fresh.play(m);
    }
    game = fresh;
    _turnStart = clockRunning ? DateTime.now() : null;
    _armFlag();
    sendState();
    return null;
  }

  // ---- presence ----

  /// After the end: is this player still here for another game?
  bool canPlayAgain(int side) => !_closed.contains(side) && isOnline(idOf(side));

  void _tellHere(int side) => toUser(
      idOf(1 - side), {'t': Msg.rivalHere, 'game': id, 'on': canPlayAgain(side)});

  /// The player closed the finished game: no more games in a row.
  String? close(String userId) {
    final side = sideOf(userId);
    if (side == null || !over) return ErrorCode.noSuchGame;
    if (_closed.add(side)) _tellHere(side);
    return null;
  }

  void playerLeft(String userId) {
    final side = sideOf(userId);
    if (side == null) return;
    if (over) return _tellHere(side);
    if (_goneSince.containsKey(side)) return;
    _goneSince[side] = DateTime.now();
    toUser(idOf(1 - side), {
      't': Msg.opponentGone,
      'game': id,
      'claimInMs': times.reconnectGrace.inMilliseconds,
    });
  }

  void playerBack(String userId) {
    final side = sideOf(userId);
    if (side == null) return;
    if (over) return _tellHere(side);
    if (_goneSince.remove(side) == null) return;
    toUser(idOf(1 - side), {'t': Msg.opponentBack, 'game': id});
  }

  /// The opponent has been gone longer than the grace time: win.
  String? claimWin(String userId) {
    final side = sideOf(userId);
    if (side == null || over) return ErrorCode.noSuchGame;
    final since = _goneSince[1 - side];
    if (since == null ||
        DateTime.now().difference(since) < times.reconnectGrace ||
        isOnline(idOf(1 - side))) {
      return ErrorCode.badMessage;
    }
    _end(side == white_ ? GameResult.whiteWins : GameResult.blackWins,
        EndReason.abandoned);
    return null;
  }

  // ---- chat ----

  /// A player writes to the opponent; a watcher to the other watchers.
  String? say(Conn c, {String? text, String? preset}) {
    final who = c.who!;
    final side = sideOf(who.id);
    if (side == null && !spectators.contains(c)) return ErrorCode.badMessage;
    final limit =
        side == null ? _watchLimit.putIfAbsent(who.id, ChatLimiter.new) : _limit[side];
    if (!limit.allow()) return ErrorCode.tooFast;
    final Map<String, Object?> said;
    if (preset != null) {
      if (!presets.contains(preset)) return ErrorCode.badMessage;
      said = {'preset': preset};
    } else {
      // Free text to strangers needs an account that can be stopped.
      if (side == null && who.guest) return ErrorCode.needsAccount;
      final clean = cleanChat(text ?? '');
      if (clean == null) return null;
      said = {'text': clean};
    }
    final line = {
      't': Msg.chatLine,
      'game': id,
      if (side == null) 'name': who.name else 'from': side,
      ...said,
    };
    final list = side == null ? watchChat : chat;
    list.add(line);
    if (list.length > 100) list.removeAt(0);
    side == null ? _toWatchers(line) : toPlayers(line);
    return null;
  }

  // ---- voice ----

  /// Say yes to voice, or stop it. It works only while both say yes.
  /// [live]: the app of this player can play live sound.
  String? allowVoice(String userId, bool on, {bool live = false}) {
    final side = sideOf(userId);
    if (side == null || !canTalk) return ErrorCode.voiceOff;
    voiceOn[side] = on;
    canLive[side] = on && live;
    toPlayers({'t': Msg.voiceState, 'game': id, 'on': voiceOn, 'live': canLive});
    return null;
  }

  /// Pass one clip on to the opponent. Watchers never hear it, and it is not
  /// kept anywhere.
  String? talk(String userId, String data, int ms) {
    final side = sideOf(userId);
    if (side == null || !canTalk || !voiceOn[white_] || !voiceOn[black_]) return ErrorCode.voiceOff;
    if (data.isEmpty || ms <= 0 || ms > maxVoiceClip.inMilliseconds + 1000) return ErrorCode.badMessage;
    if (!_voiceLimit[side].allow()) return ErrorCode.tooFast;
    toUser(idOf(1 - side), {'t': Msg.voiceClip, 'game': id, 'ms': ms, 'data': data});
    return null;
  }

  /// Pass a piece of live sound on, like [talk]. [full]: too many other games
  /// have live sound now.
  String? talkLive(String userId, String data, {required bool full}) {
    final side = sideOf(userId);
    if (side == null || !canTalk || !voiceOn[white_] || !voiceOn[black_] || !canLive[1 - side]) {
      return ErrorCode.voiceOff;
    }
    if (data.isEmpty || data.length > maxLivePiece) return ErrorCode.badMessage;
    if (full) return ErrorCode.voiceFull;
    if (!_liveLimit[side].allow()) return null; // a piece less, not an error 5 times a second
    liveAt = DateTime.now();
    toUser(idOf(1 - side), {'t': Msg.voiceLive, 'game': id, 'data': data});
    return null;
  }

  // ---- the end ----

  void _end(GameResult r, String why) {
    if (over) return;
    final now = DateTime.now();
    if (clockRunning && _turnStart != null) {
      final side = game.position.turn;
      left[side] = timeLeft(side, now);
    }
    result = r;
    reason = why;
    endedAt = now;
    drawOfferBy = takebackBy = null;
    _flag?.cancel();
    _firstMove?.cancel();
    if (why != EndReason.aborted) {
      final w = switch (r) { GameResult.whiteWins => 1.0, GameResult.blackWins => 0.0, _ => .5 };
      points[whiteId.id] = score[white_] + w;
      points[blackId.id] = score[black_] + 1 - w;
    }
    onEnd(this);
    broadcast({
      't': Msg.gameEnd,
      'game': id,
      'result': r.name,
      'reason': why,
      'ratings': ?ratingChange,
      'score': score,
    });
  }

  void dispose() {
    _flag?.cancel();
    _firstMove?.cancel();
  }
}
