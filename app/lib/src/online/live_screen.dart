import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart';

import '../i18n.dart';
import 'config.dart';
import 'online_game.dart';
import 'online_providers.dart';

/// The games being played now that people may watch.
class LiveScreen extends StatefulWidget {
  /// The game chosen on the Play page, as the second choice of the filter.
  final String variant;
  const LiveScreen({super.key, required this.variant});

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  String? _variant;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.liveTitle)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            SegmentedButton<String?>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: null, label: Text(l.all)),
                ButtonSegment(
                    value: widget.variant, label: Text(variantName(l, widget.variant))),
              ],
              selected: {_variant},
              onSelectionChanged: (v) => setState(() => _variant = v.first),
            ),
            const SizedBox(height: 16),
            LiveGames(key: ValueKey(_variant), variant: _variant),
          ]),
        ),
      ),
    );
  }
}

/// A list of open games, asked again every few seconds while it is on the
/// screen. Tap one to watch.
class LiveGames extends ConsumerStatefulWidget {
  final String? variant, tour;
  const LiveGames({super.key, this.variant, this.tour});

  @override
  ConsumerState<LiveGames> createState() => _LiveGamesState();
}

class _LiveGamesState extends ConsumerState<LiveGames> {
  StreamSubscription<Map<String, dynamic>>? _sub;
  Timer? _timer;
  List<Map<String, dynamic>>? _games;

  void _ask() {
    // Not while another page or a game is on top.
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    ref.read(onlineClientProvider)?.askLive(variant: widget.variant, tour: widget.tour);
  }

  @override
  void initState() {
    super.initState();
    final c = ref.read(onlineClientProvider);
    if (c == null) return;
    _sub = c.messages.listen((m) {
      if (m['t'] == Msg.welcome) scheduleMicrotask(_ask); // connected just now
      if (m['t'] != Msg.live || m['variant'] != widget.variant || m['tour'] != widget.tour) return;
      setState(() => _games = (m['games'] as List).cast<Map<String, dynamic>>());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      c.connect();
      _ask();
    });
    _timer = Timer.periodic(const Duration(seconds: 6), (_) => _ask());
  }

  @override
  void dispose() {
    _sub?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    final games = _games;
    if (games == null) {
      return const Padding(
          padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
    }
    if (games.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.liveNone, style: t.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(l.liveNoneSub, style: t.textTheme.bodySmall),
        ]),
      );
    }
    String player(Map<String, dynamic> p) =>
        p['rating'] == null ? '${p['name']}' : '${p['name']} (${p['rating']})';
    return Column(children: [
      for (final g in games)
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            title: Text('${player(g['white'] as Map<String, dynamic>)} – '
                '${player(g['black'] as Map<String, dynamic>)}',
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text([
              variantName(l, g['variant'] as String),
              '${g['base']}+${g['inc']}',
              if (widget.tour == null) ?g['event'],
            ].join(' · ')),
            trailing: _Eyes((g['watchers'] as num).toInt()),
            onTap: () => ref.read(onlineClientProvider)?.watch(g['id'] as String),
          ),
        ),
    ]);
  }
}

class _Eyes extends StatelessWidget {
  final int n;
  const _Eyes(this.n);

  @override
  Widget build(BuildContext context) => Semantics(
        label: context.l.watchersN(n),
        excludeSemantics: true,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.visibility_outlined, size: 18),
          const SizedBox(width: 4),
          Text('$n'),
        ]),
      );
}

Future<void> _copyWatchLink(BuildContext context, OnlineGame g) async {
  final say = ScaffoldMessenger.of(context);
  final text = context.l.linkCopied;
  await Clipboard.setData(ClipboardData(text: '${OnlineConfig.siteUrl}?w=${g.id}'));
  say.showSnackBar(SnackBar(content: Text(text)));
}

/// Under the board of somebody who watches.
class WatcherBar extends StatelessWidget {
  final OnlineGame game;
  const WatcherBar({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
      child: Row(children: [
        _Eyes(game.watchers),
        const SizedBox(width: 12),
        Expanded(child: Text(l.watching, style: Theme.of(context).textTheme.bodySmall)),
        IconButton(
            tooltip: l.watchLink,
            onPressed: () => _copyWatchLink(context, game),
            icon: const Icon(Icons.share_outlined)),
      ]),
    );
  }
}

/// The eye beside a player's buttons: how many watch, and a tap to open the
/// game for watching or to close it.
class WatchButton extends StatelessWidget {
  final OnlineGame game;
  const WatchButton({super.key, required this.game});

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
        tooltip: context.l.letWatch,
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          constraints: const BoxConstraints(maxWidth: 480),
          builder: (_) => _WatchSheet(game: game),
        ),
        icon: Badge(
          isLabelVisible: game.watchers > 0,
          label: Text('${game.watchers}'),
          child: Icon(game.open ? Icons.visibility_outlined : Icons.visibility_off_outlined),
        ),
      );
}

class _WatchSheet extends StatelessWidget {
  final OnlineGame game;
  const _WatchSheet({required this.game});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        final g = game, on = g.watch, me = g.mySide ?? 0;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (on == null)
                Text(l.letWatchTour, style: t.textTheme.bodyLarge)
              else ...[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.letWatch),
                  subtitle: Text(l.letWatchSub),
                  value: on[me],
                  onChanged: g.allowWatch,
                ),
                if (on[me] && !on[1 - me])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(l.letWatchWaiting(g.playerName(l, 1 - me))),
                  ),
              ],
              if (g.open) ...[
                const SizedBox(height: 8),
                Text(l.watchersN(g.watchers)),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.pop(context);
                    _copyWatchLink(context, g);
                  },
                  icon: const Icon(Icons.share_outlined),
                  label: Text(l.watchLink),
                ),
              ],
            ]),
          ),
        );
      },
    );
  }
}
