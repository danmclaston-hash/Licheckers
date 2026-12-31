import 'dart:async';
import 'dart:convert';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart' show guestPublicId;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../game_archive.dart';
import '../settings.dart';
import 'account.dart';
import 'config.dart';
import 'online_providers.dart';

/// Reads finished online games from the database. The game server writes them.
class OnlineGamesApi {
  static const pageSize = 20;

  /// The newest games of the player [me], or those that ended before [before].
  Future<List<Map<String, dynamic>>> page(String me, {DateTime? before}) async {
    if (!OnlineConfig.accounts) return const [];
    final mine = Supabase.instance.client
        .from('games')
        .select('id, variant, white_id, white_name, black_name, result, reason, pdn, ended_at')
        .or('white_id.eq.$me,black_id.eq.$me');
    return (before == null ? mine : mine.lt('ended_at', before.toUtc().toIso8601String()))
        .order('ended_at', ascending: false)
        .limit(pageSize);
  }
}

final onlineGamesApiProvider = Provider((_) => OnlineGamesApi());

/// My online games that were read so far, the newest first.
class OnlineHistory {
  final List<SavedGame> games;

  /// There may be older ones in the database.
  final bool more;
  final bool loading, failed;
  const OnlineHistory(this.games, {this.more = false, this.loading = false, this.failed = false});
}

/// The database is the one true list, so the same games show on every device.
/// The first page is also kept on the device, to show it at once and offline.
class OnlineHistoryNotifier extends Notifier<OnlineHistory> {
  static const _key = 'online_games.v1';

  /// My account, or the guest of this device.
  late String _me;

  /// Finished games that were already asked for.
  final _asked = <String>{};
  Timer? _soon;

  @override
  OnlineHistory build() {
    final account = ref.watch(accountProvider.select((a) => a?.id));
    _me = account ?? guestPublicId(guestIdFrom(ref));
    ref.onDispose(() => _soon?.cancel());
    ref.listen(onlineClientProvider, (_, c) {
      final ended = {
        for (final g in c?.games.values ?? const <Never>[])
          if (!g.spectating && g.result != GameResult.ongoing) g.id
      };
      if (ended.difference(_asked).isEmpty) return;
      _asked.addAll(ended);
      // The server saves the game just after it tells us the result.
      _soon?.cancel();
      _soon = Timer(const Duration(seconds: 2), refresh);
    });
    Future.microtask(refresh);
    return OnlineHistory(_kept(), loading: true);
  }

  List<SavedGame> _kept() {
    try {
      final j = jsonDecode(ref.read(prefsProvider).getString(_key) ?? '{}') as Map<String, dynamic>;
      if (j['me'] != _me) return const []; // somebody else on this device
      return [for (final r in (j['games'] as List).cast<Map<String, dynamic>>()) _game(r)];
    } catch (_) {
      return const []; // damaged data: it is read again anyway
    }
  }

  SavedGame _game(Map<String, dynamic> r) {
    final white_ = r['white_id'] == _me;
    return SavedGame(
      id: r['id'] as String,
      kind: GameKind.online,
      variant: r['variant'] as String,
      whiteName: white_ ? '@you' : r['white_name'] as String,
      blackName: white_ ? r['black_name'] as String : '@you',
      result: GameResult.values.byName(r['result'] as String),
      reason: r['reason'] as String?,
      playedAt: DateTime.parse(r['ended_at'] as String).toLocal(),
      mySide: white_ ? white : black,
      pdn: r['pdn'] as String,
    );
  }

  /// The newest games. Older ones that were already read stay.
  Future<void> refresh() => _load(null);

  Future<void> older() => _load(state.games.lastOrNull?.playedAt);

  Future<void> _load(DateTime? before) async {
    final me = _me;
    state = OnlineHistory(state.games, more: state.more, loading: true);
    try {
      final rows = await ref.read(onlineGamesApiProvider).page(me, before: before);
      if (me != _me) return; // signed in or out while we waited
      final read = [for (final r in rows) _game(r)];
      final ids = {for (final g in read) g.id};
      final full = rows.length == OnlineGamesApi.pageSize;
      // A whole page of new games: some may be missing between these and the
      // ones we knew, so the list starts again.
      final gap = before == null && full && !state.games.any((g) => ids.contains(g.id));
      final others = [
        if (!gap)
          for (final g in state.games)
            if (!ids.contains(g.id)) g
      ];
      state = OnlineHistory(_newestFirst([...read, ...others]),
          // A new first page says nothing about the end of a longer list.
          more: before == null && others.isNotEmpty ? state.more || full : full);
      if (before == null) {
        await ref.read(prefsProvider).setString(_key, jsonEncode({'me': me, 'games': rows}));
      }
    } catch (_) {
      if (me == _me) state = OnlineHistory(state.games, more: state.more, failed: true);
    }
  }
}

final onlineHistoryProvider =
    NotifierProvider<OnlineHistoryNotifier, OnlineHistory>(OnlineHistoryNotifier.new);

/// Every game I can look at again: played on this device and online.
final allGamesProvider = Provider<List<SavedGame>>((ref) =>
    _newestFirst([...ref.watch(archiveProvider), ...ref.watch(onlineHistoryProvider).games]));

List<SavedGame> _newestFirst(List<SavedGame> games) =>
    games..sort((a, b) => b.playedAt.compareTo(a.playedAt));
