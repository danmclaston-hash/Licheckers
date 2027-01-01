import 'dart:async';

import 'package:checkers_core/checkers_core.dart' show GameResult;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart';

import '../i18n.dart';
import '../push/push.dart';
import '../settings.dart';
import 'account.dart';
import 'client.dart';
import 'invite_screen.dart';
import 'online_providers.dart';
import 'online_screens.dart';
import 'online_tournaments.dart';
import 'prove.dart' show proofPendingKey;
import 'tournament_page.dart' show pendingTournamentKey;

/// Opens what comes from outside, over any page: a game that starts, a
/// friend's link (?c=CODE), a game to watch (?w=GAME), a tournament (?t=ID), and the call "your
/// friend is here" from the server or from a notification.
class OnlineGameOpener extends ConsumerStatefulWidget {
  final Widget child;
  final GlobalKey<NavigatorState> navigator;
  const OnlineGameOpener({super.key, required this.child, required this.navigator});

  @override
  ConsumerState<OnlineGameOpener> createState() => _OnlineGameOpenerState();
}

class _OnlineGameOpenerState extends ConsumerState<OnlineGameOpener> {
  final _subs = <StreamSubscription<Object?>>[];
  late final StreamSubscription<String> _push;
  late final AppLifecycleListener _life;
  OnlineClient? _client;

  /// From the address of the page; used once.
  String? _invite, _watch, _tour;

  /// "Something is waiting for me online": a game or a link that was open
  /// when the app closed. Then the app connects by itself at the start.
  static const _backKey = 'online.back';

  @override
  void initState() {
    super.initState();
    final q = Uri.base.queryParameters;
    String? id(String? s) => s != null && RegExp(r'^[A-Za-z0-9]{4,12}$').hasMatch(s) ? s : null;
    _invite = id(q['c']) ?? id(_inviteOf(q['open'] ?? ''));
    _watch = id(q['w']);
    _tour = id(q['t']) ?? id(_tourOf(q['open'] ?? ''));
    _push = pushArrived.listen((open) {
      _client?.wake();
      final code = _inviteOf(open);
      if (code != null) _openInvite(code);
      final tour = _tourOf(open);
      if (tour != null) _openTour(tour);
    });
    _life = AppLifecycleListener(onResume: () => _client?.wake());
  }

  /// A notification about a link says "invite-CODE".
  static String? _inviteOf(String open) =>
      open.startsWith('invite-') ? open.substring('invite-'.length) : null;

  /// A notification about a tournament says "tour-ID".
  static String? _tourOf(String open) =>
      open.startsWith('tour-') ? open.substring('tour-'.length) : null;

  void _openTour(String id) {
    final nav = widget.navigator.currentState;
    if (nav == null) return;
    // Not in the middle of a game: it opens by itself when the game is over.
    if (_client?.games.values.any((g) => !g.spectating && g.result == GameResult.ongoing) ?? false) return;
    nav.popUntil((r) => r.isFirst);
    openTournament(nav, id);
  }

  /// [opened]: with the link itself, as a friend does.
  void _openInvite(String code, {bool opened = false}) {
    if (_client?.isIn(code) ?? false) return;
    widget.navigator.currentState
        ?.push(MaterialPageRoute<void>(builder: (_) => InviteScreen(code: code, opened: opened)));
  }

  void _attach(OnlineClient? c) {
    if (identical(c, _client)) return;
    _detach();
    _client = c;
    if (c == null) return;
    c.addListener(_onClient);
    _subs
      ..add(c.started.listen((g) {
        final nav = widget.navigator.currentState;
        if (nav == null) return;
        if (mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
        // The new game replaces whatever led to it (waiting, the friend
        // page, the finished game before): back goes straight home. A game
        // to watch opens over the list it was chosen from.
        if (!g.spectating) nav.popUntil((r) => r.isFirst);
        openOnlineGame(nav, g);
      }))
      ..add(c.called.listen(_onCalled))
      ..add(c.messages.where((m) => m['t'] == Msg.error && m['for'] == Msg.watch).listen((m) {
        if (mounted) _say(SnackBar(content: Text(onlineError(context.l, m['code'] as String))));
      }));
    // Signing in with Google left the page of a tournament: go back to it.
    final prefs = ref.read(prefsProvider);
    if (ref.read(accountProvider) != null && prefs.containsKey(proofPendingKey)) {
      prefs.remove(proofPendingKey);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _say(SnackBar(content: Text(context.l.proveBack)));
      });
    }
    if (ref.read(accountProvider) != null) _tour ??= prefs.getString(pendingTournamentKey);
    if (_invite == null && _watch == null && _tour == null &&
        !(prefs.getBool(_backKey) ?? false)) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !identical(c, _client)) return;
      c.connect();
      final (invite, watch, tour) = (_invite, _watch, _tour);
      _invite = _watch = _tour = null;
      if (tour != null) _openTour(tour);
      if (invite != null) _openInvite(invite, opened: Uri.base.queryParameters.containsKey('c'));
      if (watch != null) c.watch(watch);
    });
  }

  void _detach() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _client?.removeListener(_onClient);
  }

  void _say(SnackBar bar) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(bar);

  /// A friend waits in the room of our link while we are on another page.
  void _onCalled(Invite i) {
    final playing = _client!.games.values
        .any((g) => !g.spectating && g.result == GameResult.ongoing);
    if (!mounted || playing) return; // the card on the Play page stays
    final l = context.l;
    _say(SnackBar(
      duration: const Duration(seconds: 12),
      persist: false,
      content: Text(l.inviteHere(i.other ?? '')),
      action: SnackBarAction(label: l.playNow, onPressed: () => _openInvite(i.code)),
    ));
  }

  void _onClient() {
    final c = _client;
    if (c == null || c.link != Link.online) return;
    final waiting = c.invites.isNotEmpty ||
        c.games.values.any((g) => !g.spectating && g.result == GameResult.ongoing);
    final prefs = ref.read(prefsProvider);
    if ((prefs.getBool(_backKey) ?? false) != waiting) prefs.setBool(_backKey, waiting);
  }

  @override
  void dispose() {
    _detach();
    _push.cancel();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _attach(ref.watch(onlineClientProvider));
    return widget.child;
  }
}
