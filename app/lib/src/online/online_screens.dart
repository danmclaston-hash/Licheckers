import 'dart:async';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart';

import '../friends/friends_button.dart';
import '../friends/leaderboard_screen.dart';
import '../i18n.dart';
import '../screens/game_screen.dart';
import '../settings.dart';
import '../sounds.dart';
import '../theme.dart';
import '../widgets.dart';
import 'account.dart';
import 'client.dart';
import 'config.dart';
import 'online_game.dart';
import 'online_providers.dart';
import 'sponsor.dart';
import 'voice.dart';

/// Translated text for a server error code.
String onlineError(L l, String code) => switch (code) {
      ErrorCode.noSuchChallenge => l.errNoChallenge,
      ErrorCode.ownChallenge => l.errOwnChallenge,
      ErrorCode.needsAccount => l.errNeedsAccount,
      ErrorCode.needsEntryFee => l.errNeedsEntry,
      ErrorCode.tournamentFull => l.errTournamentFull,
      ErrorCode.tournamentClosed => l.errTournamentClosed,
      ErrorCode.tooFast => l.errTooFast,
      ErrorCode.matchTooEarly => l.tooEarly,
      ErrorCode.noSuchMatch => l.errNoChallenge,
      _ => l.errGeneric,
    };

String presetText(L l, String id) => switch (id) {
      'hello' => l.chatHello,
      'goodLuck' => l.chatGoodLuck,
      'haveFun' => l.chatHaveFun,
      'thanks' => l.chatThanks,
      'wellPlayed' => l.chatWellPlayed,
      'oops' => l.chatOops,
      'goodGame' => l.chatGoodGame,
      'rematch' => l.chatRematch,
      _ => id,
    };

/// Open an online game (yours or one you watch).
void openOnlineGame(NavigatorState nav, OnlineGame g, {bool replace = false}) {
  final route = MaterialPageRoute<void>(builder: (_) => OnlineGameScreen(game: g));
  replace ? nav.pushReplacement(route) : nav.push(route);
}

/// The "Play online" part of the Play tab: quick pairing in one tap, a
/// friend link, and watching the best game.
class OnlineSection extends ConsumerWidget {
  final String variant;
  const OnlineSection({super.key, required this.variant});

  static const pools = [
    Pool(1, 0), Pool(3, 0), Pool(3, 2), Pool(5, 3), Pool(10, 5), Pool(15, 10),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(onlineClientProvider);
    if (c == null) return const SizedBox.shrink();
    final l = context.l;
    final t = Theme.of(context);
    final signedIn = ref.watch(accountProvider) != null;
    final dot = switch (c.link) {
      Link.online => const Color(0xFF2E9E52),
      Link.connecting => const Color(0xFFD9A400),
      Link.off => t.colorScheme.outline,
    };
    void seek(Pool p) {
      c.connect();
      c.seek(variant, p, rated: signedIn);
      Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => SeekingScreen(variant: variant, pool: p)));
    }

    final live = [
      for (final g in c.games.values)
        if (!g.spectating && g.result == GameResult.ongoing) g
    ];
    final s = t.colorScheme;
    String speedName(String speed) => switch (speed) {
          'bullet' => l.clock_bullet,
          'blitz' => l.clock_blitz,
          'rapid' => l.clock_rapid,
          _ => l.clock_classic,
        };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final g in live)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: s.primary,
              borderRadius: BorderRadius.circular(kRadius),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                iconColor: s.onPrimary,
                textColor: s.onPrimary,
                leading: const Icon(Icons.play_circle_fill, size: 32),
                title: Text(l.continueGame, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('${g.playerName(l, white)} – ${g.playerName(l, black)}',
                    overflow: TextOverflow.ellipsis),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openOnlineGame(Navigator.of(context), g),
              ),
            ),
          ),
        // The main way to play: a tinted card that stands out from the rest.
        Container(
          decoration: BoxDecoration(
            color: s.primaryContainer,
            borderRadius: BorderRadius.circular(kRadius),
            border: Border.all(color: s.primary.withValues(alpha: .35)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    color: s.primary, borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.public, color: s.onPrimary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(l.playOnline, style: t.textTheme.titleLarge)),
              if (c.link != Link.off || c.offline) ...[
                Icon(Icons.circle, size: 10, color: dot),
                const SizedBox(width: 6),
                Text(switch (c.link) {
                  Link.online => l.playersOnline(c.players),
                  Link.connecting => l.connecting,
                  Link.off => l.offline,
                }, style: t.textTheme.labelMedium),
              ],
            ]),
            if (!signedIn)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(l.guestCasual,
                    style: t.textTheme.bodySmall?.copyWith(color: s.onSurfaceVariant)),
              ),
            const SizedBox(height: 14),
            ChoiceGrid(children: [
              for (final (i, p) in pools.indexed)
                ChoiceTile(
                  label: p.id,
                  sub: speedName(p.speed),
                  // The most played pool is the one to tap without thinking.
                  strong: i == 2,
                  onTint: true,
                  onTap: () => seek(p),
                ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    c.connect();
                    Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => FriendScreen(variant: variant)));
                  },
                  icon: const Icon(Icons.person_add_alt),
                  label: Text(l.playFriend, overflow: TextOverflow.ellipsis),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    c.connect();
                    c.watchTv();
                  },
                  icon: const Icon(Icons.live_tv),
                  label: Text(l.watchTv, overflow: TextOverflow.ellipsis),
                ),
              ),
            ]),
            if (OnlineConfig.accounts) ...[
              const SizedBox(height: 8),
              Row(children: [
                const Expanded(child: FriendsButton()),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => LeaderboardScreen(variant: variant))),
                    icon: const Icon(Icons.leaderboard_outlined),
                    label: Text(l.leaderboard, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ]),
            ],
          ]),
        ),
      ]),
    );
  }
}

/// Waiting for an opponent. Closes by itself when the game starts.
class SeekingScreen extends ConsumerWidget {
  final String variant;
  final Pool pool;
  const SeekingScreen({super.key, required this.variant, required this.pool});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final c = ref.watch(onlineClientProvider);
    return PopScope(
      onPopInvokedWithResult: (_, _) => c?.cancelSeek(),
      child: Scaffold(
        appBar: AppBar(title: Text(l.playOnline)),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(width: 56, height: 56, child: CircularProgressIndicator()),
            const SizedBox(height: 24),
            Text(l.lookingForOpponent, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('${variantName(l, variant)} · ${pool.id}'),
            if (c?.link != Link.online) ...[
              const SizedBox(height: 8),
              Text(l.connecting, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(l.cancel),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Play a friend: make a link to send them, or type the code they sent.
class FriendScreen extends ConsumerStatefulWidget {
  final String variant;
  const FriendScreen({super.key, required this.variant});

  @override
  ConsumerState<FriendScreen> createState() => _FriendScreenState();
}

class _FriendScreenState extends ConsumerState<FriendScreen> {
  Pool _pool = const Pool(5, 3);
  String _colour = 'random';
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  String _link(String code) => '${OnlineConfig.siteUrl}?c=$code';

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = ref.watch(onlineClientProvider);
    final t = Theme.of(context);
    if (c == null) return const SizedBox.shrink();
    final code = c.challengeCode;
    return PopScope(
      onPopInvokedWithResult: (_, _) => c.cancelChallenge(),
      child: Scaffold(
        appBar: AppBar(title: Text(l.playFriend)),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Text(variantName(l, widget.variant), style: t.textTheme.titleMedium),
              const SizedBox(height: 12),
              Text(l.clockLabel, style: t.textTheme.labelLarge),
              const SizedBox(height: 6),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final p in OnlineSection.pools)
                  ChoiceChip(
                    label: Text(p.id),
                    selected: _pool == p,
                    onSelected: code == null ? (_) => setState(() => _pool = p) : null,
                  ),
              ]),
              const SizedBox(height: 12),
              Text(l.yourColour, style: t.textTheme.labelLarge),
              const SizedBox(height: 6),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: 'random', label: Text(l.randomColour)),
                  ButtonSegment(value: 'white', label: Text(l.white)),
                  ButtonSegment(value: 'black', label: Text(l.black)),
                ],
                selected: {_colour},
                onSelectionChanged: code == null ? (s) => setState(() => _colour = s.first) : null,
              ),
              const SizedBox(height: 16),
              if (code == null)
                FilledButton.icon(
                  onPressed: c.link == Link.online
                      ? () => c.createChallenge(widget.variant, _pool, colour: _colour)
                      : null,
                  icon: const Icon(Icons.link),
                  label: Text(c.link == Link.online ? l.makeLink : l.connecting),
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text(l.sendThisLink, style: t.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      SelectableText(_link(code), style: t.textTheme.bodyMedium),
                      const SizedBox(height: 4),
                      Text(l.orCode(code), style: t.textTheme.bodySmall),
                      const SizedBox(height: 12),
                      FilledButton.tonalIcon(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: _link(code)));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(SnackBar(content: Text(l.linkCopied)));
                          }
                        },
                        icon: const Icon(Icons.copy),
                        label: Text(l.copyLink),
                      ),
                      const SizedBox(height: 12),
                      Row(children: [
                        const SizedBox(
                            width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                        const SizedBox(width: 10),
                        Expanded(child: Text(l.waitingForFriend)),
                      ]),
                    ]),
                  ),
                ),
              const Divider(height: 40),
              Text(l.haveCode, style: t.textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _code,
                    decoration: InputDecoration(
                        hintText: l.enterCode, border: const OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () {
                    final v = _code.text.trim();
                    // Accept a pasted link too: keep only the code.
                    final m = RegExp(r'c=([A-Za-z0-9]+)').firstMatch(v);
                    c.acceptChallenge(m?.group(1) ?? v);
                  },
                  child: Text(l.join),
                ),
              ]),
              if (c.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(onlineError(l, c.error!),
                      style: TextStyle(color: t.colorScheme.error)),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// An online game: the same game screen, with online buttons and the chat.
class OnlineGameScreen extends ConsumerStatefulWidget {
  final OnlineGame game;
  const OnlineGameScreen({super.key, required this.game});

  @override
  ConsumerState<OnlineGameScreen> createState() => _OnlineGameScreenState();
}

class _OnlineGameScreenState extends ConsumerState<OnlineGameScreen> {
  @override
  void initState() {
    super.initState();
    widget.game.addListener(_notices);
  }

  void _notices() {
    final g = widget.game;
    final n = g.notice;
    if (n == null || !mounted) return;
    g.notice = null;
    final l = context.l;
    final text = switch (n) {
      'declined_draw' => l.drawDeclined,
      'declined_takeback' => l.takebackDeclined,
      'declined_rematch' => l.rematchDeclined,
      _ => n,
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  void dispose() {
    widget.game.removeListener(_notices);
    final g = widget.game;
    final c = g.client;
    // Finished or watched games are forgotten; a live game stays, so going
    // back does not lose it (it reopens from the Play tab).
    if (g.result != GameResult.ongoing || g.spectating) {
      WidgetsBinding.instance.addPostFrameCallback((_) => c.close(g));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(settingsProvider.select((s) => s.chat));
    widget.game.onSound = Sounds.instance.play;
    return SponsorLook(
      tournament: widget.game.snap.tournament,
      child: GameScreen(
        session: widget.game,
        actions: (context, session) => OnlineActions(game: widget.game),
        panel: chat ? ChatPanel(game: widget.game) : null,
      ),
    );
  }
}

/// Buttons under the board in an online game.
class OnlineActions extends ConsumerWidget {
  final OnlineGame game;
  const OnlineActions({super.key, required this.game});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final g = game;
    final t = Theme.of(context);
    final me = g.mySide;
    const size = Size(0, 48);
    if (me == null) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Text(l.watching, textAlign: TextAlign.center, style: t.textTheme.bodySmall),
      );
    }
    final over = g.result != GameResult.ongoing;
    final banners = <Widget>[
      if (!over && g.drawBy == 1 - me)
        ConsentBanner(text: l.drawOffered, yes: () => g.answerDraw(true), no: () => g.answerDraw(false)),
      if (!over && g.takebackBy == 1 - me)
        ConsentBanner(
            text: l.takebackOffered,
            yes: () => g.answerTakeback(true),
            no: () => g.answerTakeback(false)),
      if (over && g.rematchBy == 1 - me)
        ConsentBanner(text: l.rematchOffered, yes: () => g.answerRematch(true), no: () => g.answerRematch(false)),
      if (g.claimAt != null && !over)
        _ClaimBanner(game: g),
      if (over && g.myRating != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            l.ratingChange(g.myRating!.$2.toString(),
                _signed(g.myRating!.$2 - g.myRating!.$1)),
            textAlign: TextAlign.center,
            style: t.textTheme.titleSmall,
          ),
        ),
    ];

    final Widget row;
    if (over) {
      row = Row(children: [
        Expanded(
          child: FilledButton.tonalIcon(
            style: FilledButton.styleFrom(minimumSize: size),
            onPressed: () {
              g.client.seek(g.snap.variant, g.pool, rated: g.snap.rated);
              Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
                  builder: (_) => SeekingScreen(variant: g.snap.variant, pool: g.pool)));
            },
            icon: const Icon(Icons.search),
            label: Text(l.newOpponent, overflow: TextOverflow.ellipsis),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: size),
            onPressed: g.snap.tournament != null || g.rematchBy == me ? null : g.offerRematch,
            icon: const Icon(Icons.replay),
            label: Text(g.rematchBy == me ? l.rematchSent : l.rematch,
                overflow: TextOverflow.ellipsis),
          ),
        ),
      ]);
    } else {
      row = Row(children: [
        if (g.canAbort)
          Expanded(
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(minimumSize: size),
              onPressed: g.abort,
              icon: const Icon(Icons.close),
              label: Text(l.abort, overflow: TextOverflow.ellipsis),
            ),
          )
        else
          Expanded(
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(minimumSize: size),
              onPressed: g.drawBy == me ? null : g.offerDraw,
              icon: const Icon(Icons.handshake_outlined),
              label: Text(g.drawBy == me ? l.drawSent : l.offerDraw,
                  overflow: TextOverflow.ellipsis),
            ),
          ),
        const SizedBox(width: 6),
        if (g.snap.tournament == null)
          IconButton.filledTonal(
            tooltip: l.askTakeback,
            onPressed: g.game.moves.isEmpty || g.takebackBy == me ? null : g.offerTakeback,
            icon: const Icon(Icons.undo),
          ),
        const SizedBox(width: 6),
        Expanded(
          child: FilledButton.tonalIcon(
            style: FilledButton.styleFrom(minimumSize: size),
            onPressed: () async {
              final yes = await showDialog<bool>(
                context: context,
                builder: (d) => AlertDialog(
                  title: Text(l.resignQ),
                  content: Text(l.resignBody),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.keepPlaying)),
                    FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.resign)),
                  ],
                ),
              );
              if (yes == true) g.resign();
            },
            icon: const Icon(Icons.flag_outlined),
            label: Text(l.resign, overflow: TextOverflow.ellipsis),
          ),
        ),
      ]);
    }
    final opponent = me == white ? g.snap.black : g.snap.white;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ...banners,
        VoiceBar(game: g),
        row,
        if (over && g.game.moves.length >= 2 && !opponent.guest && ref.watch(accountProvider) != null)
          TextButton.icon(
            onPressed: () => _report(context, ref),
            icon: const Icon(Icons.outlined_flag, size: 18),
            label: Text(l.reportPlayer),
          ),
      ]),
    );
  }

  Future<void> _report(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    final say = ScaffoldMessenger.of(context);
    final why = await showModalBottomSheet<String>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l.reportAsk, style: Theme.of(c).textTheme.titleLarge),
          ),
          for (final (id, icon, text) in [
            ('cheating', Icons.memory, l.reportCheating),
            ('abuse', Icons.sentiment_very_dissatisfied_outlined, l.reportAbuse),
            ('other', Icons.more_horiz, l.reportOther),
          ])
            ListTile(leading: Icon(icon), title: Text(text), onTap: () => Navigator.pop(c, id)),
          const SizedBox(height: 8),
        ]),
      ),
    );
    if (why == null) return;
    try {
      await ref.read(accountProvider.notifier).report(game.id, why);
      say.showSnackBar(SnackBar(content: Text(l.reportThanks)));
    } catch (_) {
      say.showSnackBar(SnackBar(content: Text(l.errGeneric)));
    }
  }

  static String _signed(int d) => d > 0 ? '+$d' : '$d';
}

/// A question from the opponent with yes and no.
class ConsentBanner extends StatelessWidget {
  final String text;
  final VoidCallback yes, no;
  const ConsentBanner(
      {super.key, required this.text, required this.yes, required this.no});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      margin: const EdgeInsets.only(bottom: 6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(children: [
          Expanded(child: Text(text)),
          TextButton(onPressed: no, child: Text(l.decline)),
          FilledButton(onPressed: yes, child: Text(l.accept)),
        ]),
      ),
    );
  }
}

/// "Your opponent left": a countdown, then a button to claim the win.
class _ClaimBanner extends StatefulWidget {
  final OnlineGame game;
  const _ClaimBanner({required this.game});

  @override
  State<_ClaimBanner> createState() => _ClaimBannerState();
}

class _ClaimBannerState extends State<_ClaimBanner> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final g = widget.game;
    final at = g.claimAt;
    if (at == null) return const SizedBox.shrink();
    final secs = at.difference(DateTime.now()).inSeconds;
    return Card(
      color: Theme.of(context).colorScheme.tertiaryContainer,
      margin: const EdgeInsets.only(bottom: 6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(children: [
          Expanded(child: Text(secs > 0 ? l.opponentLeftWait(secs) : l.opponentLeft)),
          if (g.canClaim) FilledButton(onPressed: g.claimWin, child: Text(l.claimWin)),
        ]),
      ),
    );
  }
}

/// The chat: quick messages everyone reads in their own language, and
/// typed messages (cleaned of insults, links and phone numbers).
class ChatPanel extends ConsumerStatefulWidget {
  final OnlineGame game;
  const ChatPanel({super.key, required this.game});

  @override
  ConsumerState<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends ConsumerState<ChatPanel> {
  final _text = TextEditingController();
  bool _hidden = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final v = cleanChat(_text.text);
    if (v == null) return;
    widget.game.say(text: v);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final g = widget.game;
    final t = Theme.of(context);
    return ListenableBuilder(
      listenable: g,
      builder: (context, _) {
        final player = g.mySide != null;
        return Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            const SizedBox(width: 12),
            Expanded(child: Text(l.chat, style: t.textTheme.titleSmall)),
            TextButton(
              onPressed: () => setState(() => _hidden = !_hidden),
              child: Text(_hidden ? l.showChat : l.hideChat),
            ),
          ]),
          if (!_hidden) ...[
            SizedBox(
              height: 120,
              child: g.chat.isEmpty
                  ? Center(child: Text(l.noChat, style: t.textTheme.bodySmall))
                  : ListView(
                      reverse: true,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        for (final line in g.chat.reversed)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text.rich(TextSpan(children: [
                              TextSpan(
                                  text: '${g.playerName(l, (line['from'] as num).toInt())}: ',
                                  style: const TextStyle(fontWeight: FontWeight.w700)),
                              TextSpan(
                                  text: line['preset'] != null
                                      ? presetText(l, line['preset'] as String)
                                      : line['text'] as String? ?? ''),
                            ])),
                          ),
                      ],
                    ),
            ),
            if (player) ...[
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  children: [
                    for (final p in presets)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: ActionChip(
                          label: Text(presetText(l, p)),
                          onPressed: () => g.say(preset: p),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                child: Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      maxLength: maxChatLength,
                      decoration: InputDecoration(
                        hintText: l.typeMessage,
                        counterText: '',
                        isDense: true,
                        border: const OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(tooltip: l.send, onPressed: _send, icon: const Icon(Icons.send)),
                ]),
              ),
            ],
          ],
        ]);
      },
    );
  }
}

/// Open live online games from anywhere: a new game you play, a rematch,
/// or the TV game you asked for.
class OnlineGameOpener extends ConsumerStatefulWidget {
  final Widget child;
  final GlobalKey<NavigatorState> navigator;
  const OnlineGameOpener({super.key, required this.child, required this.navigator});

  @override
  ConsumerState<OnlineGameOpener> createState() => _OnlineGameOpenerState();
}

class _OnlineGameOpenerState extends ConsumerState<OnlineGameOpener> {
  StreamSubscription<OnlineGame>? _sub;
  OnlineClient? _client;
  String? _pendingCode;

  @override
  void initState() {
    super.initState();
    // A friend's invite link: ...?c=CODE
    final code = Uri.base.queryParameters['c'];
    if (code != null && RegExp(r'^[A-Za-z0-9]{4,12}$').hasMatch(code)) _pendingCode = code;
  }

  void _attach(OnlineClient? c) {
    if (identical(c, _client)) return;
    _sub?.cancel();
    _client?.removeListener(_onClient);
    _client = c;
    if (c == null) return;
    c.addListener(_onClient);
    _sub = c.started.listen((g) {
      final nav = widget.navigator.currentState;
      if (nav == null) return;
      // The new game replaces whatever led to it (waiting, the friend page,
      // the finished game before a rematch): back goes straight home.
      nav.popUntil((r) => r.isFirst);
      openOnlineGame(nav, g);
    });
    if (_pendingCode != null) c.connect();
  }

  void _onClient() {
    final c = _client;
    if (c != null && c.link == Link.online && _pendingCode != null) {
      c.acceptChallenge(_pendingCode!);
      _pendingCode = null;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _client?.removeListener(_onClient);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _attach(ref.watch(onlineClientProvider));
    return widget.child;
  }
}
