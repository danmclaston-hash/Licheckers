import 'package:checkers_core/checkers_core.dart';

import 'glicko2.dart';

/// The messages the app and the game server send each other over one
/// WebSocket, as JSON objects with a type field `t`.
///
/// Why one shared file: the app and the server import the same names, so
/// a typo becomes a compile error instead of a silent bug.
abstract final class Msg {
  // ---- app -> server ----
  static const hello = 'hello'; // {token?, name?, guestId?}
  static const ping = 'ping';
  static const seek = 'seek'; // {variant, base, inc, rated, watch}: may people watch?
  static const cancelSeek = 'seek.cancel';
  static const challengeCreate = 'challenge.create'; // {variant, base, inc, rated, colour}
  static const challengeAccept = 'challenge.accept'; // {code}: I am in its waiting room
  static const inviteAway = 'challenge.away'; // {code}: I left the waiting room, the link stays
  static const challengeCancel = 'challenge.cancel'; // {code}: end it, or give up my place
  static const matchReady = 'match.ready'; // {id}: I am here for our planned game
  static const matchLeave = 'match.leave'; // {id}
  static const move = 'move'; // {game, ply, from, path}
  static const resign = 'resign'; // {game}
  static const abort = 'abort'; // {game}
  static const drawOffer = 'draw.offer'; // {game}
  static const drawAnswer = 'draw.answer'; // {game, yes}
  static const takebackOffer = 'takeback.offer'; // {game}
  static const takebackAnswer = 'takeback.answer'; // {game, yes}
  static const rematchOffer = 'rematch.offer'; // {game}
  static const rematchAnswer = 'rematch.answer'; // {game, yes}
  static const claimWin = 'claim.win'; // {game} after the opponent left
  static const chat = 'chat'; // {game, text?, preset?}
  static const voiceAllow = 'voice.allow'; // {game, on, live}: let us talk, or stop; live: this app can play live sound
  static const voiceClip = 'voice.clip'; // {game, ms, data}; also sent to the opponent
  static const voiceLive = 'voice.live'; // {game, data}: 0.2 s of live sound; also sent to the opponent
  static const gameLeave = 'game.leave'; // {game}: I closed this finished game
  static const watch = 'watch'; // {game}
  static const watchAllow = 'watch.allow'; // {game, on}: people may watch, or not any more
  static const live = 'live'; // {variant?, tour?} -> the same type with {games}
  static const unwatch = 'unwatch'; // {game}
  static const tv = 'tv'; // {variant?} -> the best game being played now
  static const sync = 'sync'; // {game} -> the game's full state again
  static const lagPong = 'lag.pong'; // {at} answer to lag.ping, at once
  static const tourJoin = 'tour.join'; // {id}
  static const tourLeave = 'tour.leave'; // {id}
  static const tourWatch = 'tour.watch'; // {id}

  // ---- server -> app ----
  static const welcome = 'welcome'; // {user, lobby, invites}
  static const pong = 'pong';
  static const lagPing = 'lag.ping'; // {at}: answer at once with lag.pong
  static const seeking = 'seeking'; // {pool}
  static const challengeMade = 'challenge.made'; // {code}
  static const inviteState = 'challenge.state'; // {code, variant, base, inc, mine, other?, otherHere}
  static const inviteGone = 'challenge.gone'; // {code, played?}: its game starts, or it was cancelled or too old
  static const matchWaiting = 'match.waiting'; // {id}: the other is not here yet
  static const gameState = 'game'; // {game: GameSnapshot}
  static const gameMove = 'game.move'; // {game, ply, from, path, clock}
  static const gameEnd = 'game.end'; // {game, result, reason, ratings?, score}
  static const offer = 'offer'; // {game, kind, by}
  static const offerDeclined = 'offer.declined'; // {game, kind}
  static const opponentGone = 'opponent.gone'; // {game, claimInMs}
  static const opponentBack = 'opponent.back'; // {game}
  static const rivalHere = 'rival.here'; // {game, on}: after the end, is the other still here?
  static const chatLine = 'chat.line'; // {game, from, text?, preset?}; watchers: name, not from
  static const watchState = 'watch.state'; // {game, on: [white, black]}
  static const watchCount = 'watch.count'; // {game, n}
  static const watchClosed = 'watch.closed'; // {game}: the players closed it
  static const voiceState = 'voice.state'; // {game, on: [white, black], live: [white, black]}
  static const tvGame = 'tv.game'; // {game: GameSnapshot}
  static const tourState = 'tour.state'; // {tour}
  static const lobby = 'lobby'; // {players, games}
  static const error = 'error'; // {code, detail?}
}

/// The most network delay given back on one move (milliseconds). Slow
/// mobile networks should not cost a player their clock, but a player
/// must not gain time by pretending to be slow.
const maxLagCredit = 500;

/// The longest message the server reads (characters), and the longest with a
/// voice clip in it. Longer ones are dropped.
const maxMessageLength = 8192, maxVoiceMessageLength = 160000;

/// Radio call: one clip is at most this long. Sound is passed on to the
/// opponent and never kept.
const maxVoiceClip = Duration(seconds: 15);

/// Live sound: the longest piece (characters), and how many games can have it
/// at the same time. More games than that use the radio call, so that sound
/// never slows the moves of the others.
const maxLivePiece = 2400, maxLiveGames = 40;

/// In a tournament with an entry fee people watch this much later, so nobody
/// can pass a move on to a player in time.
const paidWatchDelay = Duration(seconds: 20);

/// The most people that can watch one game.
const maxWatchers = 300;

/// Error codes the server can send. The app translates them.
abstract final class ErrorCode {
  static const badMessage = 'bad_message';
  static const notSignedIn = 'not_signed_in';
  static const illegalMove = 'illegal_move';
  static const notYourTurn = 'not_your_turn';
  static const noSuchGame = 'no_such_game';
  static const noSuchChallenge = 'no_such_challenge';
  static const inviteTaken = 'invite_taken';
  static const noSuchMatch = 'no_such_match';
  static const matchTooEarly = 'match_too_early';
  static const chatMuted = 'chat_muted';
  static const voiceOff = 'voice_off';
  static const voiceFull = 'voice_full'; // too many games with live sound
  static const watchClosed = 'watch_closed';
  static const watchFull = 'watch_full';
  static const tooFast = 'too_fast';
  static const noSuchTournament = 'no_such_tournament';
  static const tournamentFull = 'tournament_full';
  static const tournamentClosed = 'tournament_closed';
  static const needsAccount = 'needs_account';
  static const needsEntryFee = 'needs_entry_fee';
  static const notEntered = 'not_entered';
  static const busy = 'busy'; // the database did not answer: ask again in a moment
}

/// Why a game ended. The app shows these in the player's language.
abstract final class EndReason {
  static const noMoves = 'no legal moves';
  static const repetition = 'same position three times';
  static const resign = 'resignation';
  static const time = 'time ran out';
  static const abandoned = 'left the game';
  static const agreed = 'draw agreed';
  static const aborted = 'aborted';
  static const noProgress = 'no progress';
}

/// The time controls you can pick with one tap (like lichess's grid).
/// [base] in minutes, [inc] in seconds.
class Pool {
  final int base, inc;
  const Pool(this.base, this.inc);
  String get id => '$base+$inc';
  String get speed => speedOf(base, inc);
  static Pool parse(String id) {
    final p = id.split('+');
    return Pool(int.parse(p[0]), int.parse(p[1]));
  }

  @override
  bool operator ==(Object o) => o is Pool && o.base == base && o.inc == inc;
  @override
  int get hashCode => Object.hash(base, inc);
}

const quickPools = [
  Pool(1, 0), Pool(2, 1), Pool(3, 0), Pool(3, 2), Pool(5, 0), Pool(5, 3),
  Pool(10, 0), Pool(10, 5), Pool(15, 10), Pool(30, 0),
];

/// Speed category, by the expected game length (base + 40 increments),
/// matching the tournament clock types.
String speedOf(int baseMin, int incSec) {
  final sec = baseMin * 60 + 40 * incSec;
  if (sec < 180) return 'bullet';
  if (sec < 480) return 'blitz';
  if (sec < 1500) return 'rapid';
  return 'classic';
}

/// A rating is kept per variant and speed: "international/blitz".
String ratingKey(String variant, String speed) => '$variant/$speed';

class PlayerInfo {
  final String id, name;

  /// The profile picture: a path in the "avatars" store.
  final String? avatar;
  final int? rating;
  final bool provisional, guest;
  const PlayerInfo(this.id, this.name,
      {this.avatar, this.rating, this.provisional = false, this.guest = false});

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        if (avatar != null) 'pic': avatar,
        if (rating != null) 'rating': rating,
        if (provisional) 'prov': true,
        if (guest) 'guest': true,
      };

  factory PlayerInfo.fromJson(Map<String, dynamic> j) => PlayerInfo(
        j['id'] as String,
        j['name'] as String,
        avatar: j['pic'] as String?,
        rating: (j['rating'] as num?)?.toInt(),
        provisional: j['prov'] == true,
        guest: j['guest'] == true,
      );

  static PlayerInfo fromRating(String id, String name, Rating r) =>
      PlayerInfo(id, name, rating: r.shown, provisional: r.provisional);
}

/// Everything needed to show a game: who plays, the moves so far, the
/// clocks. Sent when you join or watch a game, or reconnect.
class GameSnapshot {
  final String id, variant;
  final PlayerInfo white, black;
  final int baseMin, incSec;
  final bool rated;
  final String? tournament;

  /// Each move as [from, landing squares...].
  final List<List<int>> moves;

  /// Milliseconds left for white and black when [sentAt] was taken.
  final List<int> clock;

  /// Server time (ms since 1970) when this snapshot was made.
  final int sentAt;

  /// Is the clock of the side to move running? (Not before the 2nd move.)
  final bool clockRunning;
  final GameResult result;
  final String? reason;

  /// Has white, has black, allowed voice? Null where voice is not possible
  /// (it is for games with a friend and tournaments, not with strangers).
  final List<bool>? voice;

  /// Can the app of white, of black, play live sound?
  final List<bool> live;

  /// Does white, does black, let people watch? Both must. Null in a
  /// tournament: those games are open to everybody.
  final List<bool>? watch;

  /// How many people are watching.
  final int watchers;

  /// Which game in a row these two play (1 = the first), and the points of
  /// white and of black in the finished ones.
  final int number;
  final List<double> score;
  const GameSnapshot({
    required this.id,
    required this.variant,
    required this.white,
    required this.black,
    required this.baseMin,
    required this.incSec,
    required this.rated,
    required this.moves,
    required this.clock,
    required this.sentAt,
    required this.clockRunning,
    this.tournament,
    this.result = GameResult.ongoing,
    this.reason,
    this.voice,
    this.live = const [false, false],
    this.watch,
    this.watchers = 0,
    this.number = 1,
    this.score = const [0, 0],
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'variant': variant,
        'white': white.toJson(),
        'black': black.toJson(),
        'base': baseMin,
        'inc': incSec,
        'rated': rated,
        if (tournament != null) 'tour': tournament,
        'moves': moves,
        'clock': clock,
        'at': sentAt,
        'running': clockRunning,
        'result': result.name,
        if (reason != null) 'reason': reason,
        if (voice != null) ...{'voice': voice, 'live': live},
        if (watch != null) 'watch': watch,
        if (watchers > 0) 'watchers': watchers,
        if (number > 1) 'no': number,
        'score': score,
      };

  factory GameSnapshot.fromJson(Map<String, dynamic> j) => GameSnapshot(
        id: j['id'] as String,
        variant: j['variant'] as String,
        white: PlayerInfo.fromJson(j['white'] as Map<String, dynamic>),
        black: PlayerInfo.fromJson(j['black'] as Map<String, dynamic>),
        baseMin: (j['base'] as num).toInt(),
        incSec: (j['inc'] as num).toInt(),
        rated: j['rated'] == true,
        tournament: j['tour'] as String?,
        moves: [
          for (final m in j['moves'] as List)
            [for (final s in m as List) (s as num).toInt()]
        ],
        clock: [for (final c in j['clock'] as List) (c as num).toInt()],
        sentAt: (j['at'] as num).toInt(),
        clockRunning: j['running'] == true,
        result: GameResult.values.byName(j['result'] as String? ?? 'ongoing'),
        reason: j['reason'] as String?,
        voice: (j['voice'] as List?)?.cast<bool>(),
        live: (j['live'] as List?)?.cast<bool>() ?? const [false, false],
        watch: (j['watch'] as List?)?.cast<bool>(),
        watchers: (j['watchers'] as num?)?.toInt() ?? 0,
        number: (j['no'] as num?)?.toInt() ?? 1,
        score: readScore(j['score']),
      );

  static List<double> readScore(Object? j) =>
      j is List ? [for (final x in j) (x as num).toDouble()] : const [0, 0];

  /// Rebuild the full game (every move checked by the rules again).
  Game toGame() {
    final g = Game(Variants.byId(variant));
    for (final m in moves) {
      final mv = findMove(g.legal, m.first, m.sublist(1));
      if (mv == null || !g.play(mv)) break;
    }
    return g;
  }
}

/// A move on the wire: start square + every landing square.
List<int> encodeMove(Move m) => [m.from, ...m.path];

/// Find the legal move that starts on [from] and lands on [path]. The path
/// tells apart two chains that end on the same square.
Move? findMove(List<Move> legal, int from, List<int> path) {
  if (path.isEmpty) return null;
  Move? sameEnd;
  for (final m in legal) {
    if (m.from != from || m.to != path.last) continue;
    if (m.path.length == path.length) {
      var same = true;
      for (var i = 0; i < path.length; i++) {
        if (m.path[i] != path[i]) {
          same = false;
          break;
        }
      }
      if (same) return m;
    }
    // A plain move's path is just its end square.
    if (!m.isCapture && path.length == 1) return m;
    sameEnd ??= m;
  }
  return path.length == 1 ? sameEnd : null;
}
