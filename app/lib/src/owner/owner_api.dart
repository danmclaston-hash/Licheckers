import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../engine_runner.dart';
import '../online/account.dart';
import '../online/sponsor.dart';
import '../online/config.dart';

/// Is the signed-in player the owner of Licheckers? This only decides what
/// the app shows: the database checks it again for every owner request.
final isOwnerProvider = FutureProvider<bool>((ref) async {
  if (!OnlineConfig.accounts || ref.watch(accountProvider.select((a) => a?.id)) == null) {
    return false;
  }
  return await Supabase.instance.client.rpc('is_owner') as bool;
});

class OwnerApi {
  SupabaseClient get _sb => Supabase.instance.client;

  Future<List<SponsorToCheck>> sponsors() async => [
        for (final r in (await _sb.rpc('owner_sponsors') as List).cast<Map<String, dynamic>>())
          SponsorToCheck.fromRow(r)
      ];

  /// A "no" needs a reason; the host reads it and gets the fee back.
  Future<void> answerSponsor(String tournament, bool yes, [String? note]) =>
      _sb.rpc('owner_sponsor_answer',
          params: {'p_tournament': tournament, 'p_yes': yes, 'p_note': note});

  Future<Map<String, dynamic>> overview() async =>
      await _sb.rpc('owner_overview') as Map<String, dynamic>;

  Future<List<Map<String, dynamic>>> payments() async =>
      ((await _sb.rpc('owner_payments')) as List).cast<Map<String, dynamic>>();

  Future<List<Suspect>> fairPlay() async => [
        for (final j in ((await _sb.rpc('owner_fair_play')) as List).cast<Map<String, dynamic>>())
          Suspect.fromJson(j)
      ];

  Future<void> pause(String user, String reason) =>
      _sb.rpc('owner_pause', params: {'p_user': user, 'p_reason': reason});

  Future<List<PictureToCheck>> pictures() async => [
        for (final r in (await _sb.rpc('owner_pictures') as List).cast<Map<String, dynamic>>())
          PictureToCheck.fromRow(r)
      ];

  Future<void> answerPicture(String user, {required bool remove}) =>
      _sb.rpc('owner_picture_answer', params: {'p_user': user, 'p_remove': remove});

  Future<void> clear(String user) => _sb.rpc('owner_clear', params: {'p_user': user});
}

/// A sponsor to look at: the tournament, its host, and the brand.
class SponsorToCheck {
  final String id, name, host, variant;
  final int fee;
  final DateTime startsAt;
  final Sponsor sponsor;
  SponsorToCheck.fromRow(Map<String, dynamic> r)
      : id = r['id'] as String,
        name = r['name'] as String,
        host = r['host'] as String? ?? 'deleted',
        variant = r['variant'] as String? ?? 'russian',
        fee = (r['fee'] as num? ?? 0).toInt(),
        startsAt = DateTime.parse(r['starts_at'] as String).toLocal(),
        sponsor = Sponsor.fromRow(r)!;
}

/// A player whose name or picture was reported, or who has a new picture.
class PictureToCheck {
  final String id, name;
  final String? avatar;
  final int pictureReports, nameReports;
  PictureToCheck.fromRow(Map<String, dynamic> r)
      : id = r['id'] as String,
        name = r['username'] as String,
        avatar = r['avatar'] as String?,
        pictureReports = (r['pictures'] as num).toInt(),
        nameReports = (r['names'] as num).toInt();
}

final ownerPicturesProvider =
    FutureProvider.autoDispose((ref) => ref.read(ownerApiProvider).pictures());
final ownerSponsorsProvider =
    FutureProvider.autoDispose((ref) => ref.read(ownerApiProvider).sponsors());
final ownerApiProvider = Provider<OwnerApi>((_) => OwnerApi());
final ownerOverviewProvider =
    FutureProvider.autoDispose((ref) => ref.read(ownerApiProvider).overview());
final ownerPaymentsProvider =
    FutureProvider.autoDispose((ref) => ref.read(ownerApiProvider).payments());
final fairPlayProvider =
    FutureProvider.autoDispose((ref) => ref.read(ownerApiProvider).fairPlay());

/// A game of the player being looked at.
class SuspectGame {
  final String id, variant, pdn;
  final bool white;
  const SuspectGame(this.id, this.variant, this.pdn, this.white);
}

/// A player the database thinks deserves a closer look.
class Suspect {
  final String id, name;
  final List<String> flags;
  final int games, rated, reports;
  final int? winPercent;

  /// How much the thinking time changes from move to move. People are
  /// uneven (above 0.5); a computer's helper is often steady.
  final double? spread;
  final bool paused;
  final List<SuspectGame> last;
  const Suspect({
    required this.id,
    required this.name,
    required this.flags,
    required this.games,
    required this.rated,
    required this.reports,
    required this.winPercent,
    required this.spread,
    required this.paused,
    required this.last,
  });

  factory Suspect.fromJson(Map<String, dynamic> j) => Suspect(
        id: j['id'] as String,
        name: j['username'] as String,
        flags: (j['flags'] as List).cast<String>(),
        games: j['games'] as int,
        rated: j['rated'] as int,
        reports: j['reports'] as int,
        winPercent: (j['win_percent'] as num?)?.round(),
        spread: (j['spread'] as num?)?.toDouble(),
        paused: j['paused'] as bool,
        last: [
          for (final g in (j['games_list'] as List).cast<Map<String, dynamic>>())
            SuspectGame(g['id'] as String, g['variant'] as String, g['pdn'] as String,
                g['white'] as bool)
        ],
      );
}

/// How closely a player followed the engine, over several games.
class EngineMatch {
  /// Moves where there was a real choice.
  final int moves, best;

  /// Average loss per move, in hundredths of a man.
  final double loss;
  const EngineMatch(this.moves, this.best, this.loss);

  double get bestShare => moves == 0 ? 0 : best / moves;

  /// Enough moves to say anything at all.
  bool get enough => moves >= 40;

  /// Almost every free move is the engine's own choice. Strong people reach
  /// this in one game, hardly ever over many.
  bool get veryClose => enough && bestShare >= .9 && loss <= 6;
}

/// Compare every free move of the player with the engine, on this device.
/// The first 4 moves of each side are skipped: openings are learned by heart.
Future<EngineMatch> compareWithEngine(List<SuspectGame> games,
    {void Function(double part)? progress,
    bool Function()? stop,
    Future<MoveReview> Function(Game game, int ply)? review}) async {
  final jobs = <(Game, int)>[];
  for (final g in games) {
    final Game game;
    try {
      game = parsePdn(g.pdn, variantId: g.variant).game;
    } catch (_) {
      continue; // a broken record must not hide the other games
    }
    final replay = Game(game.rules);
    for (final (ply, m) in game.moves.indexed) {
      final mine = replay.position.turn == (g.white ? white : black);
      if (mine && ply >= 8 && replay.legal.length > 1) jobs.add((game, ply));
      replay.play(m);
    }
  }
  var best = 0, loss = 0, done = 0;
  for (final (game, ply) in jobs) {
    if (stop?.call() ?? false) break;
    final r = await (review ?? reviewPly)(game, ply);
    if (r.quality == MoveQuality.best) best++;
    loss += r.loss;
    done++;
    progress?.call(done / jobs.length);
  }
  return EngineMatch(done, best, done == 0 ? 0 : loss / done);
}
