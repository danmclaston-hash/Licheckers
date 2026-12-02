import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/foundation.dart';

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

  int? get selected;
  Set<int> get targets;
  Set<int> get mustMove;
  void tap(int square);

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

  /// Extra text after the name (a rating), or null.
  String? playerNote(int side);
}
