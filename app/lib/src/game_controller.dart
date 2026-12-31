import 'dart:async';
import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart' show PlayerInfo;

import 'board_input.dart';
import 'board_session.dart';
import 'engine_runner.dart';
import 'game_archive.dart';
import 'i18n.dart';

/// A chess-style clock: minutes for each player, plus seconds added after
/// every move. "3+2" = 3 minutes each, +2 seconds per move.
class TimeControl {
  final int baseMin, incSec;
  const TimeControl(this.baseMin, this.incSec);
  String get label => '$baseMin+$incSec';
  int get baseMs => baseMin * 60000;
  @override
  bool operator ==(Object other) =>
      other is TimeControl && other.baseMin == baseMin && other.incSec == incSec;
  @override
  int get hashCode => Object.hash(baseMin, incSec);
}

/// What the player chose before the game.
class GameSetup {
  final VariantRules rules;

  /// null = two people share this device.
  final BotProfile? bot;

  /// Which side the human plays against the bot (white or black).
  final int humanSide;

  /// null = no clock (casual game).
  final TimeControl? clock;
  const GameSetup(this.rules, this.bot, this.humanSide, {this.clock});
}

/// How the controller asks for the bot's move.
typedef BotAsk = Future<Move> Function(Game game, String variantId, int level,
    int seed, {int? capMs});

/// Things worth a sound (or a buzz).
enum GameSound { move, capture, king, lowTime, end }

/// Holds one game on this device: taps, moves, the bot, clocks, undo, resign.
class GameController extends ChangeNotifier with BoardInput implements BoardSession {
  /// Called once when a game ends, so it can be saved for review.
  final void Function(GameController)? onFinished;

  /// Finds the bot's move (the real engine; tests pass a stand-in).
  final BotAsk _ask;

  GameController({this.onFinished, BotAsk? ask}) : _ask = ask ?? askBot;

  GameSetup? setup;
  @override
  Game? game;
  @override
  bool thinking = false;

  /// The bot could not find a move twice in a row (shown with a retry).
  bool botFailed = false;

  /// Used by the board to animate the last move.
  @override
  Position? prevPosition;
  @override
  Move? lastMove;
  @override
  int moveSerial = 0;

  /// How long one sliding step takes; the bot waits for the animation.
  int animMs = 220;

  /// Set by the game screen; called when something deserves a sound.
  void Function(GameSound)? onSound;

  /// Looking back at an earlier position (null = the live game).
  /// 0 = the start, n = after the n-th move.
  @override
  int? viewIndex;

  int? _resignedSide;
  int? _flaggedSide; // whose clock ran out
  int _token = 0; // changes when a game restarts, so old bot answers are dropped
  final _rng = Random();

  // ---- Clocks ----
  final _left = [0, 0]; // ms left for white (0) and black (1), at turn start
  DateTime? _turnStart; // when the side to move started thinking
  Timer? _flagTimer;
  bool _lowWarned = false;

  bool get active => game != null;
  @override
  bool get hasClock => setup?.clock != null;

  @override
  GameResult get result {
    if (_resignedSide != null) {
      return _resignedSide == white ? GameResult.blackWins : GameResult.whiteWins;
    }
    if (_flaggedSide != null) {
      return _flaggedSide == white ? GameResult.blackWins : GameResult.whiteWins;
    }
    return game?.result ?? GameResult.ongoing;
  }

  bool get over => result != GameResult.ongoing;
  bool _reported = false;

  /// Tell [onFinished] once, the first time the game is seen to be over.
  void _reportIfOver() {
    if (!over || _reported) return;
    _reported = true;
    onFinished?.call(this);
  }

  @override
  int get bottomSide {
    final s = setup;
    // Your side is at the bottom. Two players on one device share the
    // board: it stays still during a game and turns for the next one.
    return s?.humanSide ?? white;
  }

  @override
  String playerName(L l, int side) {
    final s = setup;
    if (s?.bot != null) return side == s!.humanSide ? l.you : s.bot!.name;
    return side == white ? l.white : l.black;
  }

  @override
  PlayerInfo? playerAccount(int side) => null;

  @override
  String? playerNote(L l, int side) {
    final s = setup;
    if (s?.bot == null || side == s!.humanSide) return null;
    return l.levelN(s.bot!.level);
  }

  @override
  String? get resultReason => _resignedSide != null
      ? 'resignation'
      : _flaggedSide != null
          ? 'time ran out'
          : game?.reason;

  /// The clocks start once both players have made their first move (like
  /// lichess and our game server), and stop when the game ends.
  @override
  bool get clockRunning =>
      hasClock && !over && (game?.moves.length ?? 0) >= 2 && _turnStart != null;

  /// Milliseconds left for [side], counting down live for the side to move.
  @override
  int timeLeft(int side) {
    if (!hasClock) return 0;
    var ms = _left[side];
    if (clockRunning && game!.position.turn == side) {
      ms -= DateTime.now().difference(_turnStart!).inMilliseconds;
    }
    return max(0, ms);
  }

  bool get humanToMove {
    final g = game, s = setup;
    if (g == null || s == null || over || viewIndex != null) return false;
    return s.bot == null || g.position.turn == s.humanSide;
  }

  /// The position the board shows: live, or an earlier one while browsing.
  @override
  Position? get shownPosition {
    final g = game, v = viewIndex;
    if (g == null) return null;
    if (v == null || v >= g.moves.length) return g.position;
    return g.history[v];
  }

  // ---- Board input (tap, drag, premove) ----

  @override
  Game? get inputGame => game;

  @override
  bool get canMove => humanToMove && !thinking;

  @override
  int? get premoveSide => setup?.bot != null ? setup!.humanSide : null;

  @override
  void commit(Move m) => _play(m);

  @override
  int get autoDelayMs => max(300, (lastMove?.path.length ?? 1) * animMs + 80);

  void start(GameSetup s) {
    _token++;
    cancelBot();
    _flagTimer?.cancel();
    setup = s;
    game = Game(s.rules);
    resetInput();
    thinking = false;
    botFailed = false;
    prevPosition = null;
    lastMove = null;
    viewIndex = null;
    _resignedSide = null;
    _flaggedSide = null;
    _reported = false;
    _lowWarned = false;
    _turnStart = null;
    final base = s.clock?.baseMs ?? 0;
    _left[0] = base;
    _left[1] = base;
    notifyListeners();
    _maybeBot();
  }

  void close() {
    _token++;
    cancelBot();
    _flagTimer?.cancel();
    game = null;
    setup = null;
    thinking = false;
    notifyListeners();
  }

  void _play(Move m) {
    final g = game!;
    final before = g.position;
    final mover = before.turn;
    if (!g.play(m)) return;

    // Clock: charge the mover for this move, add the increment, start the
    // other side's turn.
    // Both first moves are free; from then on each move costs its time.
    final clock = setup?.clock;
    if (clock != null) {
      final now = DateTime.now();
      if (_turnStart != null && g.moves.length > 2) {
        _left[mover] -= now.difference(_turnStart!).inMilliseconds;
        _left[mover] += clock.incSec * 1000;
        // Back above 10 seconds: the low-time warning may sound again.
        if (_left[mover] > 10000) _lowWarned = false;
      }
      if (g.moves.length >= 2) _turnStart = now;
      _armFlag();
    }

    prevPosition = before;
    lastMove = g.moves.last;
    moveSerial++;
    input.clear();
    viewIndex = null;
    if (over) {
      _flagTimer?.cancel();
      onSound?.call(GameSound.end);
      _reportIfOver();
    } else {
      onSound?.call(m.isCapture
          ? GameSound.capture
          : m.promote
              ? GameSound.king
              : GameSound.move);
    }
    notifyListeners();
    _maybeBot();
  }

  /// Wake up when the side to move would run out of time, and every second
  /// near the end (for the low-time warning).
  void _armFlag() {
    _flagTimer?.cancel();
    if (!clockRunning) return;
    final side = game!.position.turn;
    final left = timeLeft(side);
    final wait = left > 10000 ? left - 10000 : min(left, 1000);
    _flagTimer = Timer(Duration(milliseconds: max(1, wait)), _onFlagTimer);
  }

  void _onFlagTimer() {
    final g = game;
    if (g == null || !clockRunning) return;
    final side = g.position.turn;
    final left = timeLeft(side);
    if (left <= 0) {
      _left[side] = 0;
      _flaggedSide = side;
      _token++; // drop any bot answer still on its way
      cancelBot();
      thinking = false;
      onSound?.call(GameSound.end);
      _reportIfOver();
      notifyListeners();
      return;
    }
    // Warn the human once, at 10 seconds.
    final humanSide = setup?.bot == null ? side : setup!.humanSide;
    if (!_lowWarned && side == humanSide && left <= 10000) {
      _lowWarned = true;
      onSound?.call(GameSound.lowTime);
    }
    _armFlag();
  }

  Future<void> _maybeBot() async {
    final g = game, s = setup;
    if (g == null || s == null || s.bot == null) return;
    if (over || g.position.turn == s.humanSide) return;
    final token = _token;
    thinking = true;
    notifyListeners();
    final steps = lastMove?.path.length ?? 0;
    final wait = max(350, steps * animMs + 120);
    final started = DateTime.now();
    // On a clock the bot spends about 1/25 of its time, like a sensible
    // human, so it never loses on time in a bullet game.
    int? cap;
    if (s.clock != null) {
      final left = g.moves.isEmpty ? s.clock!.baseMs : timeLeft(g.position.turn);
      cap = (left ~/ 25 + s.clock!.incSec * 800).clamp(100, s.bot!.timeMs);
    }
    Move? move;
    for (var attempt = 0; attempt < 2 && move == null; attempt++) {
      try {
        move = await _ask(g, s.rules.id, s.bot!.level, _rng.nextInt(1 << 30),
            capMs: cap);
      } catch (_) {
        if (token != _token) return; // cancelled: the game moved on
      }
    }
    if (token != _token) return;
    if (move == null) {
      // The engine failed twice: never leave the player waiting for ever.
      thinking = false;
      botFailed = true;
      notifyListeners();
      return;
    }
    final spent = DateTime.now().difference(started).inMilliseconds;
    if (spent < wait) {
      await Future<void>.delayed(Duration(milliseconds: wait - spent));
    }
    if (token != _token || over) return; // restarted or ended meanwhile
    thinking = false;
    _play(move);
    if (!over) yourTurnNow();
  }

  /// Ask the bot again after it failed.
  void retryBot() {
    botFailed = false;
    _maybeBot();
  }

  /// Has the human made at least one move in this game?
  bool get _humanMoved {
    final g = game, s = setup;
    if (g == null || s == null) return false;
    if (s.bot == null) return g.moves.isNotEmpty;
    final first = s.rules.firstMover;
    for (var i = 0; i < g.moves.length; i++) {
      if ((i.isEven ? first : 1 - first) == s.humanSide) return true;
    }
    return false;
  }

  /// Undo only in casual games (with a clock it would be unfair), and only
  /// once you have moved. Works while the bot thinks: it stops it.
  bool get canUndo => game != null && _humanMoved && !over && !hasClock;

  /// Take back the last move (against a bot: your move and its answer).
  void undo() {
    final g = game, s = setup;
    if (g == null || s == null || !canUndo) return;
    var keep = g.moves.length - 1;
    if (s.bot != null) {
      // Go back to the human's turn.
      while (keep > 0 &&
          (keep.isEven ? s.rules.firstMover : 1 - s.rules.firstMover) !=
              s.humanSide) {
        keep--;
      }
    }
    final replay = g.moves.take(keep).toList();
    _token++;
    cancelBot();
    final fresh = Game(s.rules);
    for (final m in replay) {
      fresh.play(m);
    }
    game = fresh;
    resetInput();
    thinking = false;
    botFailed = false;
    prevPosition = null;
    viewIndex = null;
    lastMove = replay.isEmpty ? null : replay.last;
    notifyListeners();
    _maybeBot();
  }

  void resign() {
    final g = game, s = setup;
    if (g == null || s == null || over) return;
    _token++;
    cancelBot();
    _flagTimer?.cancel();
    if (clockRunning) {
      final side = g.position.turn;
      _left[side] = timeLeft(side); // freeze the clock where it was
    }
    thinking = false;
    _resignedSide = s.bot != null ? s.humanSide : g.position.turn;
    onSound?.call(GameSound.end);
    _reportIfOver();
    notifyListeners();
  }

  void rematch() {
    final s = setup;
    if (s == null) return;
    start(GameSetup(s.rules, s.bot, nextSide, clock: s.clock));
  }

  /// Colours take turns: the side at the bottom in the next game.
  int get nextSide {
    final last = setup?.humanSide;
    return last == null ? _rng.nextInt(2) : 1 - last;
  }

  // ---- Browsing earlier positions ----

  @override
  void viewMove(int index) {
    final g = game;
    if (g == null) return;
    viewIndex = index >= g.moves.length ? null : max(0, index);
    input.clear();
    notifyListeners();
  }

  @override
  void stepBack() {
    final g = game;
    if (g == null || g.moves.isEmpty) return;
    viewMove((viewIndex ?? g.moves.length) - 1);
  }

  @override
  void stepForward() {
    final v = viewIndex;
    if (v != null) viewMove(v + 1);
  }

  @override
  void backToLive() => viewMove(1 << 30);

  @override
  void dispose() {
    _flagTimer?.cancel();
    super.dispose();
  }
}

final gameProvider = ChangeNotifierProvider<GameController>((ref) =>
    GameController(
        onFinished: (c) => ref.read(archiveProvider.notifier).saveLocal(c)));
