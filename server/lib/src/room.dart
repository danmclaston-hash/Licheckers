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
  const RoomTimes({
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

  /// Called once when the game ends.
  final void Function(Room room) onEnd;

  /// Sends a message to everyone connected as [userId].
  final void Function(String userId, Map<String, Object?> msg) toUser;

  /// Is [userId] connected right now?
  final bool Function(String userId) isOnline;

  final spectators = <Conn>{};
  final chat = <Map<String, Object?>>[];
  final _limit = [ChatLimiter(), ChatLimiter()];
  final _voiceLimit = [
    for (var i = 0; i < 2; i++) ChatLimiter(perWindow: 8, window: const Duration(seconds: 60)),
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
    this.times = const RoomTimes(),
  })  : game = Game(rules),
        left = [baseMin * 60000, baseMin * 60000] {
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
      _goneSince[side] = DateTime.now();
    }
    if (clockRunning) _turnStart = DateTime.now();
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
        voice: canTalk ? voiceOn : null,
      );

  /// Send to both players and everyone watching.
  void broadcast(Map<String, Object?> msg) {
    toUser(whiteId.id, msg);
    toUser(blackId.id, msg);
    for (final c in spectators) {
      c.send(msg);
    }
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

  void playerLeft(String userId) {
    final side = sideOf(userId);
    if (side == null || over || _goneSince.containsKey(side)) return;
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
    if (_goneSince.remove(side) == null) return;
    if (!over) toUser(idOf(1 - side), {'t': Msg.opponentBack, 'game': id});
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

  String? say(String userId, {String? text, String? preset}) {
    final side = sideOf(userId);
    if (side == null) return ErrorCode.badMessage; // watchers only read
    if (!_limit[side].allow()) return ErrorCode.tooFast;
    final Map<String, Object?> line;
    if (preset != null) {
      if (!presets.contains(preset)) return ErrorCode.badMessage;
      line = {'t': Msg.chatLine, 'game': id, 'from': side, 'preset': preset};
    } else {
      final clean = cleanChat(text ?? '');
      if (clean == null) return null;
      line = {'t': Msg.chatLine, 'game': id, 'from': side, 'text': clean};
    }
    chat.add(line);
    if (chat.length > 100) chat.removeAt(0);
    broadcast(line);
    return null;
  }

  // ---- voice (hold to talk) ----

  /// Say yes to voice, or stop it. It works only while both say yes.
  String? allowVoice(String userId, bool on) {
    final side = sideOf(userId);
    if (side == null || !canTalk) return ErrorCode.voiceOff;
    voiceOn[side] = on;
    broadcast({'t': Msg.voiceState, 'game': id, 'on': voiceOn});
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
    onEnd(this);
    broadcast({
      't': Msg.gameEnd,
      'game': id,
      'result': r.name,
      'reason': why,
      'ratings': ?ratingChange,
    });
  }

  void dispose() {
    _flag?.cancel();
    _firstMove?.cancel();
  }
}
