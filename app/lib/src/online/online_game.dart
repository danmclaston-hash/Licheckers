import 'dart:convert';
import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/foundation.dart';
import 'package:licheckers_shared/licheckers_shared.dart';

import '../board_input.dart';
import '../board_session.dart';
import '../game_controller.dart' show GameSound;
import '../i18n.dart';
import 'client.dart';

/// One online game as the app sees it. The server is the judge: the app
/// shows your move at once (so it feels instant), and if the server
/// disagrees it simply loads the true state again.
class OnlineGame extends ChangeNotifier with BoardInput implements BoardSession {
  final OnlineClient client;
  final bool spectating;
  late GameSnapshot snap;

  @override
  late Game game;
  @override
  Position? prevPosition;
  @override
  Move? lastMove;
  @override
  int moveSerial = 0;
  @override
  int? viewIndex;

  /// Clocks as last reported, and when that report arrived here. Using our
  /// own receive time (not the server's clock) keeps phones with a wrong
  /// time correct.
  final List<int> _left = [0, 0];
  DateTime _at = DateTime.now();
  bool _running = false;

  @override
  GameResult result = GameResult.ongoing;
  @override
  String? resultReason;

  /// Rating before and after, for you, once a rated game ends.
  (int, int)? myRating;

  /// Offers waiting: who made them (0 white, 1 black).
  int? drawBy, takebackBy, rematchBy;

  /// The opponent left; you may claim the win after this moment.
  DateTime? claimAt;

  /// A short message to show once ("draw declined"...): a text key.
  String? notice;

  final chat = <Map<String, dynamic>>[];

  void Function(GameSound)? onSound;

  /// Who allowed voice (white, black); null where voice is not possible.
  List<bool>? voice;

  /// Can the app of white, of black, play live sound?
  List<bool> live = const [false, false];

  /// The server had no place for more live sound at this time.
  DateTime? liveFullAt;
  bool get liveFull =>
      liveFullAt != null && DateTime.now().difference(liveFullAt!) < const Duration(minutes: 1);

  /// Who lets people watch (white, black); null in a tournament, where
  /// everybody may.
  List<bool>? watch;
  int watchers = 0;

  /// May people watch this game now?
  bool get open => watch == null || !watch!.contains(false);

  /// Points of white and of black in this row of games.
  List<double> score = const [0, 0];

  /// After the end: the opponent is still here, so "play again" makes sense.
  bool rivalHere = true;

  /// A voice clip from the opponent arrived.
  void Function(Uint8List clip)? onVoice;

  /// A piece of live sound from the opponent arrived (see speech.dart).
  void Function(Uint8List piece)? onLive;

  OnlineGame(this.client, GameSnapshot s,
      {List<Map<String, dynamic>> chat = const [], this.spectating = false}) {
    load(s, chat: chat);
  }

  String get id => snap.id;

  /// Your side, or null when watching.
  int? get mySide {
    final me = client.me?.id;
    if (spectating || me == null) return null;
    return snap.white.id == me ? white : (snap.black.id == me ? black : null);
  }

  void load(GameSnapshot s, {List<Map<String, dynamic>>? chat}) {
    snap = s;
    game = s.toGame();
    _left
      ..[0] = s.clock[0]
      ..[1] = s.clock[1];
    _at = DateTime.now();
    _running = s.clockRunning;
    result = s.result;
    resultReason = s.reason;
    voice = s.voice;
    live = s.live;
    watch = s.watch;
    watchers = s.watchers;
    score = s.score;
    resetInput();
    prevPosition = null;
    lastMove = game.moves.lastOrNull;
    moveSerial++;
    if (chat != null) {
      this.chat
        ..clear()
        ..addAll(chat);
    }
    notifyListeners();
  }

  /// Messages for this game from the server.
  void handle(Map<String, dynamic> m) {
    switch (m['t']) {
      case Msg.gameMove:
        final ply = (m['ply'] as num).toInt();
        final mv = [for (final s in m['move'] as List) (s as num).toInt()];
        if (ply == game.moves.length) {
          final move = findMove(game.legal, mv.first, mv.sublist(1));
          if (move == null) {
            client.send({'t': Msg.sync, 'game': id});
            return;
          }
          _apply(move);
          if (mySide == game.position.turn) {
            // Clocks first, then a premove may answer at once.
            _pendingYourTurn = true;
          }
        } else if (ply != game.moves.length - 1 ||
            encodeMove(game.moves[ply]).join(',') != mv.join(',')) {
          client.send({'t': Msg.sync, 'game': id}); // out of step: reload
          return;
        }
        final clock = m['clock'] as List;
        _left[0] = (clock[0] as num).toInt();
        _left[1] = (clock[1] as num).toInt();
        _at = DateTime.now();
        _running = m['running'] == true;
        drawBy = drawBy == game.position.turn ? null : drawBy;
        takebackBy = null;
        if (_pendingYourTurn) {
          _pendingYourTurn = false;
          yourTurnNow();
        }
          case Msg.gameEnd:
        result = GameResult.values.byName(m['result'] as String);
        resultReason = m['reason'] as String?;
        if (m['score'] != null) score = GameSnapshot.readScore(m['score']);
        final r = m['ratings'] as Map<String, dynamic>?;
        final side = mySide;
        if (r != null && side != null) {
          final mine = r[side == white ? 'white' : 'black'] as List;
          myRating = ((mine[0] as num).toInt(), (mine[1] as num).toInt());
        }
        _left[game.position.turn] = timeLeft(game.position.turn);
        _running = false;
        drawBy = takebackBy = null;
        claimAt = null;
        resetInput();
        onSound?.call(GameSound.end);
      case Msg.offer:
        final by = (m['by'] as num).toInt();
        switch (m['kind']) {
          case 'draw':
            drawBy = by;
          case 'takeback':
            takebackBy = by;
          case 'rematch':
            rematchBy = by;
        }
      case Msg.offerDeclined:
        final kind = m['kind'] as String;
        if (kind == 'draw') drawBy = null;
        if (kind == 'takeback') takebackBy = null;
        if (kind == 'rematch') rematchBy = null;
        notice = 'declined_$kind';
      case Msg.opponentGone:
        claimAt = DateTime.now()
            .add(Duration(milliseconds: (m['claimInMs'] as num).toInt()));
      case Msg.opponentBack:
        claimAt = null;
      case Msg.rivalHere:
        rivalHere = m['on'] == true;
        if (!rivalHere) rematchBy = null;
      case Msg.watchState:
        watch = (m['on'] as List).cast<bool>();
        if (!open) watchers = 0;
      case Msg.watchCount:
        watchers = (m['n'] as num).toInt();
      case Msg.watchClosed:
        notice = 'watch_closed';
      case Msg.voiceState:
        voice = (m['on'] as List).cast<bool>();
        live = (m['live'] as List?)?.cast<bool>() ?? const [false, false];
      case Msg.voiceClip:
        onVoice?.call(base64Decode(m['data'] as String));
      case Msg.voiceLive:
        onLive?.call(base64Decode(m['data'] as String));
        return; // five times a second: the page does not change
      case Msg.error when m['for'] == Msg.voiceLive:
        if (m['code'] == ErrorCode.voiceFull) liveFullAt = DateTime.now();
      case Msg.chatLine:
        chat.add(m);
        if (chat.length > 100) chat.removeAt(0);
    }
    notifyListeners();
  }

  bool _pendingYourTurn = false;

  void _apply(Move m) {
    final before = game.position;
    if (!game.play(m)) return;
    prevPosition = before;
    lastMove = game.moves.last;
    moveSerial++;
    input.clear();
    if (viewIndex != null && viewIndex! >= game.moves.length - 1) viewIndex = null;
    onSound?.call(m.isCapture
        ? GameSound.capture
        : m.promote
            ? GameSound.king
            : GameSound.move);
  }

  // ---- BoardSession ----

  bool get myTurn =>
      result == GameResult.ongoing && mySide == game.position.turn && viewIndex == null;

  @override
  Position? get shownPosition {
    final v = viewIndex;
    if (v == null || v >= game.moves.length) return game.position;
    return game.history[v];
  }

  // ---- Board input ----

  @override
  Game? get inputGame => game;

  @override
  bool get canMove => myTurn;

  @override
  int? get premoveSide => mySide;

  /// Show the move at once, and send it. If the server refuses it, the
  /// game is loaded again from the server.
  @override
  void commit(Move m) {
    final ply = game.moves.length;
    _apply(m);
    client.send({'t': Msg.move, 'game': id, 'ply': ply, 'move': encodeMove(m)});
    notifyListeners();
  }

  @override
  void viewMove(int index) {
    viewIndex = index >= game.moves.length ? null : max(0, index);
    input.clear();
    notifyListeners();
  }

  @override
  void stepBack() {
    if (game.moves.isEmpty) return;
    viewMove((viewIndex ?? game.moves.length) - 1);
  }

  @override
  void stepForward() {
    final v = viewIndex;
    if (v != null) viewMove(v + 1);
  }

  @override
  void backToLive() => viewMove(1 << 30);

  @override
  bool get hasClock => true;

  @override
  bool get clockRunning => _running && result == GameResult.ongoing;

  @override
  int timeLeft(int side) {
    var ms = _left[side];
    if (clockRunning && game.position.turn == side) {
      ms -= DateTime.now().difference(_at).inMilliseconds;
    }
    return max(0, ms);
  }

  @override
  bool get thinking => false;

  @override
  int get bottomSide => mySide ?? white;

  @override
  String playerName(L l, int side) {
    final p = side == white ? snap.white : snap.black;
    if (p.id == client.me?.id && !spectating) return '${p.name} (${l.you})';
    return p.name;
  }

  @override
  String? playerNote(L l, int side) {
    final p = side == white ? snap.white : snap.black;
    final parts = [
      if (p.rating != null) l.puzzleRating(p.provisional ? '${p.rating}?' : '${p.rating}'),
      if (snap.number > 1) l.scoreIs(points(score[side])),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  @override
  PlayerInfo? playerAccount(int side) {
    final p = side == white ? snap.white : snap.black;
    return p.guest ? null : p;
  }

  /// 2 -> "2", 1.5 -> "1½".
  static String points(double p) =>
      '${p >= 1 || p == 0 ? p.floor() : ''}${p == p.floorToDouble() ? '' : '½'}';

  // ---- actions ----

  /// The server allows it only outside tournaments, before both have moved.
  bool get canAbort =>
      mySide != null &&
      snap.tournament == null &&
      result == GameResult.ongoing &&
      game.moves.length < 2;
  bool get canClaim =>
      claimAt != null && result == GameResult.ongoing && DateTime.now().isAfter(claimAt!);

  void resign() => client.send({'t': Msg.resign, 'game': id});
  void abort() => client.send({'t': Msg.abort, 'game': id});
  void offerDraw() {
    drawBy = mySide;
    client.send({'t': Msg.drawOffer, 'game': id});
    notifyListeners();
  }

  void answerDraw(bool yes) {
    drawBy = null;
    client.send({'t': Msg.drawAnswer, 'game': id, 'yes': yes});
    notifyListeners();
  }

  void offerTakeback() {
    takebackBy = mySide;
    client.send({'t': Msg.takebackOffer, 'game': id});
    notifyListeners();
  }

  void answerTakeback(bool yes) {
    takebackBy = null;
    client.send({'t': Msg.takebackAnswer, 'game': id, 'yes': yes});
    notifyListeners();
  }

  void offerRematch() {
    rematchBy = mySide;
    client.send({'t': Msg.rematchOffer, 'game': id});
    notifyListeners();
  }

  void answerRematch(bool yes) {
    rematchBy = null;
    client.send({'t': Msg.rematchAnswer, 'game': id, 'yes': yes});
    notifyListeners();
  }

  void claimWin() => client.send({'t': Msg.claimWin, 'game': id});

  void say({String? text, String? preset}) =>
      client.send({'t': Msg.chat, 'game': id, 'text': ?text, 'preset': ?preset});

  void allowWatch(bool on) => client.send({'t': Msg.watchAllow, 'game': id, 'on': on});

  /// "No" to letting people watch: the question goes away.
  void refuseWatch() {
    watch = [false, false];
    client.send({'t': Msg.watchAllow, 'game': id, 'on': false});
    notifyListeners();
  }

  void allowVoice(bool on) =>
      client.send({'t': Msg.voiceAllow, 'game': id, 'on': on, 'live': on});

  /// "No" to a request to talk: the line goes away until they ask again.
  void refuseVoice() {
    voice = [false, false];
    client.send({'t': Msg.voiceAllow, 'game': id, 'on': false});
    notifyListeners();
  }

  void talk(Uint8List clip, int ms) =>
      client.send({'t': Msg.voiceClip, 'game': id, 'ms': ms, 'data': base64Encode(clip)});

  void talkLive(Uint8List piece) =>
      client.send({'t': Msg.voiceLive, 'game': id, 'data': base64Encode(piece)});

  /// The time control as a pool (for "new opponent" with the same clock).
  Pool get pool => Pool(snap.baseMin, snap.incSec);

  @override
  void dispose() {
    super.dispose();
  }
}
