import 'dart:convert';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'game_controller.dart';
import 'settings.dart';

/// Where a saved game was played.
enum GameKind { bot, local, online, imported }

/// A finished game kept on this device, so it can be reviewed or shared.
/// The moves are stored as PDN text: the standard format, readable by
/// other draughts programs too.
class SavedGame {
  final String id;
  final GameKind kind;
  final String variant;
  final String whiteName, blackName;
  final GameResult result;
  final String? reason;
  final DateTime playedAt;

  /// Your side, if you played (null = two players on one device / imported).
  final int? mySide;
  final String pdn;
  const SavedGame({
    required this.id,
    required this.kind,
    required this.variant,
    required this.whiteName,
    required this.blackName,
    required this.result,
    required this.reason,
    required this.playedAt,
    required this.mySide,
    required this.pdn,
  });

  /// The game again, every move re-checked by the rules.
  Game get game => parsePdn(pdn, variantId: variant).game;

  /// 1 you won, 0 draw, -1 you lost, null not your game.
  int? get myScore {
    final me = mySide;
    if (me == null) return null;
    return switch (result) {
      GameResult.draw || GameResult.ongoing => 0,
      GameResult.whiteWins => me == white ? 1 : -1,
      GameResult.blackWins => me == black ? 1 : -1,
    };
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'k': kind.name,
        'v': variant,
        'w': whiteName,
        'b': blackName,
        'r': result.name,
        'why': reason,
        'at': playedAt.millisecondsSinceEpoch,
        'me': mySide,
        'pdn': pdn,
      };

  factory SavedGame.fromJson(Map<String, dynamic> j) => SavedGame(
        id: j['id'] as String,
        kind: GameKind.values.byName(j['k'] as String),
        variant: j['v'] as String,
        whiteName: j['w'] as String,
        blackName: j['b'] as String,
        result: GameResult.values.byName(j['r'] as String),
        reason: j['why'] as String?,
        playedAt: DateTime.fromMillisecondsSinceEpoch(j['at'] as int),
        mySide: j['me'] as int?,
        pdn: j['pdn'] as String,
      );
}

/// The newest games first; at most [keep] are kept so storage stays small.
class GameArchive extends Notifier<List<SavedGame>> {
  static const _key = 'games.v1';
  static const keep = 100;

  @override
  List<SavedGame> build() {
    final raw = ref.read(prefsProvider).getString(_key);
    if (raw == null) return const [];
    try {
      return [
        for (final g in jsonDecode(raw) as List)
          SavedGame.fromJson(g as Map<String, dynamic>)
      ];
    } catch (_) {
      return const []; // damaged data: start fresh rather than crash
    }
  }

  void _store() => ref
      .read(prefsProvider)
      .setString(_key, jsonEncode([for (final g in state) g.toJson()]));

  void add(SavedGame g) {
    state = [g, ...state.where((x) => x.id != g.id)].take(keep).toList();
    _store();
  }

  void remove(String id) {
    state = [for (final g in state) if (g.id != id) g];
    _store();
  }

  SavedGame? byId(String id) => state.where((g) => g.id == id).firstOrNull;

  /// Saves a game played on this device (called when it ends).
  void saveLocal(GameController c) {
    final g = c.game, s = c.setup;
    if (g == null || s == null || g.moves.isEmpty) return;
    final now = DateTime.now();
    final bot = s.bot;
    // Names are stored in English-free form: "@you", "@white"... are turned
    // into words in the player's language when shown.
    final wName = bot == null ? '@white' : (s.humanSide == 0 ? '@you' : bot.name);
    final bName = bot == null ? '@black' : (s.humanSide == 1 ? '@you' : bot.name);
    add(SavedGame(
      id: 'L${now.millisecondsSinceEpoch}',
      kind: bot == null ? GameKind.local : GameKind.bot,
      variant: s.rules.id,
      whiteName: wName,
      blackName: bName,
      result: c.result,
      reason: c.resultReason,
      playedAt: now,
      mySide: bot == null ? null : s.humanSide,
      pdn: toPdn(g, result: c.result, tags: {
        'White': wName,
        'Black': bName,
        'Date': _pdnDate(now),
        if (s.clock != null) 'TimeControl': s.clock!.label,
      }),
    ));
  }

  /// Adds a game pasted as PDN text. Throws [PdnError] if it is not valid.
  SavedGame import(String text, {String variantId = 'english'}) {
    final p = parsePdn(text, variantId: variantId);
    final now = DateTime.now();
    final g = SavedGame(
      id: 'I${now.millisecondsSinceEpoch}',
      kind: GameKind.imported,
      variant: p.game.rules.id,
      whiteName: p.tags['White'] ?? '@white',
      blackName: p.tags['Black'] ?? '@black',
      result: p.result,
      reason: null,
      playedAt: now,
      mySide: null,
      pdn: toPdn(p.game, result: p.result, tags: {
        for (final e in p.tags.entries)
          if (!const {'Result', 'GameType', 'Variant'}.contains(e.key))
            e.key: e.value
      }),
    );
    add(g);
    return g;
  }
}

String _pdnDate(DateTime t) =>
    '${t.year}.${t.month.toString().padLeft(2, '0')}.${t.day.toString().padLeft(2, '0')}';

final archiveProvider =
    NotifierProvider<GameArchive, List<SavedGame>>(GameArchive.new);
