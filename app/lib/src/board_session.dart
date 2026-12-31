import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/foundation.dart';
import 'package:licheckers_shared/licheckers_shared.dart' show PlayerInfo;

import 'i18n.dart';

/// What the game screen needs from a game, wherever it is played: on this
/// device (against the bot or a friend) or online. The screen only talks
/// to this, so both kinds of game look and feel exactly the same.
abstract interface class BoardSession implements Listenable {
  Game? get game;

  /// The board shown: the live position, or an earlier one while browsing.
  Position? get shownPosition;

  /// For the slide animation of the last move.
  Position? get prevPosition;
  Move? get lastMove;
  int get moveSerial;

  // How the player moves pieces (see BoardInput): tap, drag and drop,
  // choosing the way of a capture, premoves.
  int? get selected;
  List<int> get route;
  Set<int> get targets;
  Set<int> get mustMove;
  Set<int> get premoveSquares;
  bool get choosingWay;
  void tap(int square);
  bool grab(int square);
  void drop(int square);
  void cancelDrag();

  /// A move waiting for a yes ("confirm each move"), or null.
  Move? get waiting;
  void confirmMove();
  void cancelMove();

  /// Settings the screen copies in.
  set premoveEnabled(bool on);
  set autoCapture(bool on);
  set confirmMoves(bool on);

  /// null = live. 0 = start, n = after the n-th move.
  int? get viewIndex;
  void viewMove(int index);
  void stepBack();
  void stepForward();
  void backToLive();

  bool get hasClock;
  int timeLeft(int side);
  bool get clockRunning;

  GameResult get result;
  String? get resultReason;

  /// The other side is busy (the bot is thinking).
  bool get thinking;

  /// The side shown at the bottom of the board (yours).
  int get bottomSide;

  /// Name shown in the player bar for [side].
  String playerName(L l, int side);

  /// A line under the name (a rating, or the computer's level), or null.
  String? playerNote(L l, int side);

  /// The account that plays [side] in an online game, or null.
  PlayerInfo? playerAccount(int side);
}
