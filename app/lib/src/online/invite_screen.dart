import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart';

import '../i18n.dart';
import '../sounds.dart';
import '../game_controller.dart' show GameSound;
import '../theme.dart';
import 'client.dart';
import 'config.dart';
import 'online_providers.dart';
import 'online_screens.dart';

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

  void _room(String code, {bool opened = false}) => Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => InviteScreen(code: code, opened: opened)));

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = ref.watch(onlineClientProvider);
    final t = Theme.of(context);
    if (c == null) return const SizedBox.shrink();
    // The link is made: go into its waiting room.
    ref.listen(onlineClientProvider.select((c) => c?.challengeCode), (_, code) {
      if (code != null) _room(code);
    });
    final online = c.link == Link.online;
    return Scaffold(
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
                  onSelected: (_) => setState(() => _pool = p),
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
              onSelectionChanged: (s) => setState(() => _colour = s.first),
            ),
            const SizedBox(height: 6),
            Text(l.coloursSwap, style: t.textTheme.bodySmall),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: online
                  ? () => c.createChallenge(widget.variant, _pool, colour: _colour)
                  : null,
              icon: const Icon(Icons.link),
              label: Text(online ? l.makeLink : l.connecting),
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
                  if (v.isNotEmpty) _room(m?.group(1) ?? v, opened: true);
                },
                child: Text(l.join),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// The waiting room of one link, for the player who made it and for the
/// friend who opened it. The game opens by itself when both are in here. It
/// is safe to leave: the link stays, and whoever comes back is let in.
class InviteScreen extends ConsumerStatefulWidget {
  final String code;

  /// We came here with the link or the code, as a friend does.
  final bool opened;
  const InviteScreen({super.key, required this.code, this.opened = false});

  @override
  ConsumerState<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends ConsumerState<InviteScreen> with WaitingRoom<InviteScreen> {
  late final AppLifecycleListener _life;

  /// This link was open while we were in here (so its end is no error).
  bool _known = false;

  @override
  void initState() {
    super.initState();
    // In the background nobody can make a first move: step out of the room,
    // so a game never starts without us.
    _life = AppLifecycleListener(
      onHide: () => client?.leaveInvite(widget.code),
      onShow: () => client?.enterInvite(widget.code),
    );
  }

  @override
  void enter(OnlineClient c) => c.enterInvite(widget.code);
  @override
  void leave(OnlineClient c) => c.leaveInvite(widget.code);

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  Future<void> _copy(String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l.linkCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    final c = watchClient();
    ref.listen(onlineClientProvider.select((c) => c?.invites[widget.code]?.otherHere ?? false),
        (_, here) {
      if (here) Sounds.instance.play(GameSound.king);
    });
    final i = c?.invites[widget.code];
    _known |= i != null;
    // Over: the link was refused, or it ended without a game.
    final online = c?.link == Link.online && c?.starting != widget.code;
    final error = i != null || !online
        ? null
        : c?.error ?? (_known ? ErrorCode.noSuchChallenge : null);
    final link = '${OnlineConfig.siteUrl}?c=${widget.code}';
    final String status;
    if (error != null) {
      status = onlineError(l, error);
    } else if (i == null || !online) {
      status = l.connecting;
    } else if (i.other == null) {
      status = l.waitingForFriend;
    } else {
      status = i.mine && !i.otherHere ? l.inviteLeft(i.other!) : l.inviteWait(i.other!);
    }
    return Scaffold(
      appBar: AppBar(title: Text(i == null || i.mine ? l.playFriend : l.gameWith(i.other ?? ''))),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            if (i != null) ...[
              Text('${variantName(l, i.variant)} · ${i.pool.id}',
                  textAlign: TextAlign.center, style: t.textTheme.titleMedium),
              const SizedBox(height: 16),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  if (error != null)
                    Icon(Icons.link_off, size: 36, color: t.colorScheme.error)
                  else if (i == null || !online)
                    const SizedBox(width: 36, height: 36, child: CircularProgressIndicator())
                  else
                    Row(children: [
                      Expanded(child: _Seat(name: l.you, here: true)),
                      Expanded(child: _Seat(name: i.other ?? l.yourFriend, here: i.otherHere)),
                    ]),
                  const SizedBox(height: 16),
                  Text(status, textAlign: TextAlign.center, style: t.textTheme.titleMedium),
                  if (i != null) ...[
                    const SizedBox(height: 8),
                    Text(l.inviteStays,
                        textAlign: TextAlign.center, style: t.textTheme.bodySmall),
                  ],
                ]),
              ),
            ),
            if (i != null && i.mine) ...[
              const SizedBox(height: 16),
              if (widget.opened) ...[
                Text(l.ownLink, style: t.textTheme.bodyMedium),
                const SizedBox(height: 16),
              ],
              Text(l.sendThisLink, style: t.textTheme.titleSmall),
              const SizedBox(height: 8),
              SelectableText(link, style: t.textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(l.orCode(widget.code), style: t.textTheme.bodySmall),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () => _copy(link),
                icon: const Icon(Icons.copy),
                label: Text(l.copyLink),
              ),
            ],
            const SizedBox(height: 12),
            if (i != null)
              TextButton(
                onPressed: () {
                  c!.cancelInvite(widget.code);
                  Navigator.of(context).pop();
                },
                child: Text(i.mine ? l.inviteCancel : l.cancel),
              )
            else if (error != null)
              FilledButton(
                  onPressed: () => Navigator.of(context).pop(), child: Text(l.back)),
          ]),
        ),
      ),
    );
  }
}

/// One of the two places in the waiting room: filled, or still empty.
class _Seat extends StatelessWidget {
  final String name;
  final bool here;
  const _Seat({required this.name, required this.here});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), s = t.colorScheme;
    return MergeSemantics(
      child: Column(children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: here ? s.primary : s.surfaceContainerHighest,
          foregroundColor: here ? s.onPrimary : s.onSurfaceVariant,
          child: Icon(here ? Icons.check : Icons.person_outline, size: 28),
        ),
        const SizedBox(height: 8),
        Text(name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: t.textTheme.titleSmall),
        Text(here ? context.l.seatHere : context.l.seatNotYet,
            textAlign: TextAlign.center, style: t.textTheme.bodySmall),
      ]),
    );
  }
}

/// An open link on the Play page. When the friend is there it stands out:
/// one tap and the game starts.
class InviteCard extends StatelessWidget {
  final Invite invite;
  const InviteCard({super.key, required this.invite});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = Theme.of(context).colorScheme;
    final i = invite, here = i.otherHere;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: here ? s.primary : s.surfaceContainer,
        borderRadius: BorderRadius.circular(kRadius),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          iconColor: here ? s.onPrimary : s.primary,
          textColor: here ? s.onPrimary : null,
          leading: Icon(here ? Icons.play_circle_fill : Icons.link, size: 32),
          title: Text(here ? l.inviteHere(i.other ?? '') : i.mine ? l.inviteYours : l.gameWith(i.other ?? ''),
              style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text('${variantName(l, i.variant)} · ${i.pool.id}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => InviteScreen(code: i.code))),
        ),
      ),
    );
  }
}
