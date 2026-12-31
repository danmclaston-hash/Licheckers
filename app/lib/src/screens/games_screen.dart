import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game_archive.dart';
import '../i18n.dart';
import '../online/online_history.dart';
import '../settings_pages/parts.dart';
import 'home.dart';
import 'review_screen.dart';

/// Your finished games: open one to review it, copy it as PDN, or paste a
/// PDN game from elsewhere to study it.
class GamesScreen extends ConsumerStatefulWidget {
  const GamesScreen({super.key});

  @override
  ConsumerState<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends ConsumerState<GamesScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(onlineHistoryProvider.notifier).refresh());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final games = ref.watch(allGamesProvider);
    final online = ref.watch(onlineHistoryProvider);
    final history = ref.read(onlineHistoryProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l.myGames), actions: [
        IconButton(
          tooltip: l.importPdn,
          icon: const Icon(Icons.content_paste_go),
          onPressed: () => _import(context),
        ),
      ]),
      body: games.isEmpty && !online.failed
          ? Center(
              child: Padding(
              padding: const EdgeInsets.all(24),
              child: online.loading
                  ? const CircularProgressIndicator()
                  : Text(l.noGamesYet, textAlign: TextAlign.center),
            ))
          : PageBody(title: online.more ? l.recentGames : l.gamesCount(games.length), children: [
              if (online.failed)
                SettingsNote(
                  icon: Icons.cloud_off_outlined,
                  text: l.onlineGamesFailed,
                  action: TextButton(onPressed: history.refresh, child: Text(l.tryAgain)),
                ),
              for (final g in games) GameTile(game: g),
              if (online.more)
                OutlinedButton(
                    onPressed: online.loading ? null : history.older, child: Text(l.olderGames)),
            ]),
    );
  }

  Future<void> _import(BuildContext context) async {
    final l = context.l;
    final ctl = TextEditingController();
    final clip = await Clipboard.getData('text/plain');
    if (clip?.text?.contains('[') ?? false) ctl.text = clip!.text!;
    if (!context.mounted) return;
    final text = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.importPdn),
        content: SizedBox(
          width: 480,
          child: TextField(
            controller: ctl,
            maxLines: 10,
            decoration: InputDecoration(
                hintText: l.pastePdnHint, border: const OutlineInputBorder()),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(l.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(d, ctl.text),
              child: Text(l.importPdn)),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty || !context.mounted) return;
    try {
      final g = ref.read(archiveProvider.notifier).import(text);
      openReview(context, g.game,
          white: displayName(l, g.whiteName), black: displayName(l, g.blackName));
    } on PdnError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.ply == null ? l.pdnInvalid : l.pdnBadMove(e.ply! + 1))));
    }
  }
}

/// One saved game: who played, the result from your side, when.
class GameTile extends ConsumerWidget {
  final SavedGame game;
  const GameTile({super.key, required this.game});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final t = Theme.of(context);
    final g = game;
    final score = g.myScore;
    final (IconData icon, Color color) = switch (score) {
      1 => (Icons.emoji_events, const Color(0xFF2E9E52)),
      -1 => (Icons.close, t.colorScheme.error),
      0 => (Icons.drag_handle, t.colorScheme.onSurfaceVariant),
      _ => (Icons.sports_esports_outlined, t.colorScheme.onSurfaceVariant),
    };
    final w = displayName(l, g.whiteName), b = displayName(l, g.blackName);
    final date = MaterialLocalizations.of(context).formatShortDate(g.playedAt);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text('$w  –  $b', overflow: TextOverflow.ellipsis),
        subtitle: Text(
            '${variantName(l, g.variant)} · ${resultText(l, g.result)} · $date',
            overflow: TextOverflow.ellipsis),
        trailing: PopupMenuButton<String>(
          tooltip: l.more,
          onSelected: (v) async {
            if (v == 'pdn') {
              await Clipboard.setData(ClipboardData(text: g.pdn));
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(l.pdnCopied)));
              }
            } else if (v == 'del') {
              ref.read(archiveProvider.notifier).remove(g.id);
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'pdn', child: Text(l.copyPdn)),
            // An online game also belongs to the opponent.
            if (g.kind != GameKind.online)
              PopupMenuItem(value: 'del', child: Text(l.deleteGame)),
          ],
        ),
        onTap: () => openReview(context, g.game, white: w, black: b, result: g.result),
      ),
    );
  }
}

String resultText(L l, GameResult r) => switch (r) {
      GameResult.whiteWins => '1-0',
      GameResult.blackWins => '0-1',
      GameResult.draw => '½-½',
      GameResult.ongoing => '*',
    };
