import 'dart:async';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/l10n/app_localizations.dart';
import 'package:licheckers/src/board_view.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/online/client.dart';
import 'package:licheckers/src/online/invite_screen.dart';
import 'package:licheckers/src/online/live_screen.dart';
import 'package:licheckers/src/online/online_game.dart';
import 'package:licheckers/src/online/online_providers.dart';
import 'package:licheckers/src/online/online_screens.dart';
import 'package:licheckers/src/online/opener.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers_server/core.dart';
import 'package:licheckers_shared/licheckers_shared.dart' show Pool;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// A connection to the real server code, without a network.
class _Wire extends StreamChannelMixin<dynamic> implements WebSocketChannel, WebSocketSink {
  final Hub hub;
  final _in = StreamController<dynamic>();

  /// The phone cut the connection without telling the app.
  bool dead = false;
  late final Conn conn = Conn((t) => _in.isClosed || dead ? null : _in.add(t), () {});
  _Wire(this.hub) {
    hub.connected(conn);
  }
  @override
  Stream<dynamic> get stream => _in.stream;
  @override
  WebSocketSink get sink => this;
  @override
  void add(dynamic data) => dead ? null : unawaited(hub.receive(conn, data as String));
  @override
  Future<void> close([int? code, String? reason]) async {
    if (_in.isClosed) return;
    unawaited(_in.close());
    hub.disconnected(conn);
  }

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}
  @override
  Future<void> addStream(Stream<dynamic> stream) async {}
  @override
  Future<void> get done => _in.done;
  @override
  Future<void> get ready async {}
  @override
  String? get protocol => null;
  @override
  int? get closeCode => null;
  @override
  String? get closeReason => null;
}

/// One phone with the online part of the app.
class _Phone {
  final String name;
  final Hub hub;
  final SharedPreferences prefs;
  final nav = GlobalKey<NavigatorState>();
  late final client = OnlineClient(
      server: Uri.parse('ws://test/ws'), token: () => '$name:$name', guestId: 'g',
      open: (_) => _Wire(hub));
  _Phone(this.name, this.hub, this.prefs);

  Widget build() => SizedBox(
        width: 420,
        height: 900,
        child: ProviderScope(
          key: ValueKey(name),
          overrides: [
            prefsProvider.overrideWithValue(prefs),
            onlineClientProvider.overrideWith((_) => client),
          ],
          child: MaterialApp(
            navigatorKey: nav,
            localizationsDelegates: appLocalizationsDelegates,
            builder: (_, child) => OnlineGameOpener(navigator: nav, child: child!),
            home: Scaffold(
              body: ListView(children: const [OnlineSection(variant: 'russian')]),
            ),
          ),
        ),
      );

  Finder call(Finder f) => find.descendant(of: find.byKey(ValueKey(name)), matching: f);
  Finder text(String s) => call(find.textContaining(s));
}

void main() {
  final l = lookupL(const Locale('en'));

  testWidgets('a link survives leaving the page; games in a row; watching with permission',
      (tester) async {
    tester.view.physicalSize = const Size(1300, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final hub = Hub(auth: DevAuthenticator(), store: MemoryStore())..start();
    final amina = _Phone('Amina', hub, prefs), kato = _Phone('Kato', hub, prefs),
        eve = _Phone('Eve', hub, prefs);
    Future<void> settle([int seconds = 1]) async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      await tester.pump(Duration(seconds: seconds));
      await tester.pump();
    }
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pump();
      await tester.tap(f);
      await settle();
    }

    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Row(children: [amina.build(), kato.build(), eve.build()]),
    ));
    await settle();

    // Amina makes a link and leaves its page.
    await tap(amina.text(l.playFriend));
    await tap(amina.text(l.white));
    await tap(amina.text(l.makeLink));
    expect(amina.text(l.waitingForFriend), findsOneWidget);
    expect(amina.text(l.inviteStays), findsOneWidget);
    final code = amina.client.invites.keys.single;
    await tap(amina.call(find.byType(BackButton)));
    expect(amina.text(l.inviteYours), findsOneWidget);

    // Kato opens it. No game without her, and she is called.
    await tap(kato.text(l.playFriend));
    await tester.enterText(kato.call(find.byType(TextField)), 'https://x.y/?c=$code');
    await tap(kato.text(l.join));
    expect(kato.text(l.inviteWait('Amina')), findsOneWidget);
    expect(hub.rooms, isEmpty);
    expect(amina.text(l.inviteHere('Kato')), findsNWidgets(2)); // the message and the card
    await settle(13);
    await settle();
    expect(amina.text(l.inviteHere('Kato')), findsOneWidget); // the card stays

    // Kato looks at another app for a moment, and comes back.
    kato.client.leaveInvite(code);
    await settle();
    expect(amina.text(l.inviteHere('Kato')), findsNothing);
    await tap(amina.text(l.inviteYours));
    expect(amina.text(l.inviteLeft('Kato')), findsOneWidget);
    expect(hub.rooms, isEmpty);
    kato.client.enterInvite(code);
    await settle();
    expect(amina.call(find.byType(BoardView)), findsOneWidget);
    expect(kato.call(find.byType(BoardView)), findsOneWidget);
    expect(kato.call(find.byType(InviteScreen)), findsNothing);
    expect(find.byType(SnackBar), findsNothing, reason: 'nothing covers the game');
    OnlineGame game(_Phone p) =>
        p.client.games.values.firstWhere((g) => g.result == GameResult.ongoing);
    expect(game(amina).mySide, white);

    // Both play one move each; Kato gives up; they play again.
    Future<void> playOut() async {
      for (var i = 0; i < 2; i++) {
        final g = game(amina);
        final p = g.game.position.turn == g.mySide ? amina : kato;
        game(p).commit(game(p).game.legal.first);
        await settle();
      }
      game(kato).resign();
      await settle();
    }

    await playOut();
    expect(amina.text('1 – 0 Kato'), findsOneWidget);
    expect(amina.text(l.nextBlack), findsOneWidget);
    expect(kato.text(l.nextWhite), findsOneWidget);
    await tap(amina.text(l.playAgain));
    await tap(kato.text(l.accept));
    expect(game(amina).mySide, black, reason: 'the colours swapped');
    expect(amina.text(l.scoreIs('1')), findsOneWidget);

    // Eve wants to watch: not without permission.
    await tap(eve.text(l.watchTv));
    await settle(7);
    expect(eve.text(l.liveNone), findsOneWidget);
    await tap(amina.call(find.byTooltip(l.letWatch)));
    await tap(amina.call(find.byType(Switch)));
    expect(amina.text(l.letWatchWaiting('Kato')), findsOneWidget);
    await tap(kato.text(l.accept));
    await settle(7);
    expect(amina.text(l.watchLink), findsOneWidget);
    await tap(eve.text(' – Amina ('));
    expect(eve.call(find.byType(BoardView)), findsOneWidget);
    expect(eve.call(find.byType(WatcherBar)), findsOneWidget);
    expect(eve.text(l.watchChat), findsOneWidget);
    game(kato).commit(game(kato).game.legal.first);
    await settle(4);
    final seen = tester.widget<BoardView>(eve.call(find.byType(BoardView)));
    expect(seen.position.key, game(amina).game.position.key);
    expect(amina.text(l.watchersN(1)), findsOneWidget);

    // What Eve writes stays with the watchers.
    eve.client.games.values.single.say(text: 'take on c5');
    await settle();
    expect(eve.text('take on c5'), findsOneWidget);
    expect([...amina.client.games.values, ...kato.client.games.values].expand((g) => g.chat), isEmpty);

    // Amina closes it: Eve goes back.
    await tap(amina.call(find.byType(Switch)));
    expect(eve.call(find.byType(BoardView)), findsNothing);
    expect(eve.text(l.watchClosed), findsOneWidget);

    // Kato leaves after the game: nobody waits for him.
    amina.nav.currentState!.pop(); // the sheet
    await settle(6);
    game(amina).commit(game(amina).game.legal.first);
    await settle();
    game(amina).resign();
    await settle();
    kato.nav.currentState!.pop();
    await settle();
    expect(amina.text(l.opponentLeft), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    hub.stop();
    await tester.pump(const Duration(minutes: 11));
  });

  testWidgets('back from the background: a dead connection is found and replaced at once',
      (tester) async {
    final hub = Hub(auth: DevAuthenticator(), store: MemoryStore());
    final wires = <_Wire>[];
    OnlineClient client(String name) => OnlineClient(
        server: Uri.parse('ws://test/ws'), token: () => '$name:$name', guestId: 'g',
        open: (_) => (wires..add(_Wire(hub))).last);
    final a = client('Amina'), b = client('Kato');
    a.connect();
    await tester.pump(const Duration(milliseconds: 10));
    a.createChallenge('russian', const Pool(5, 3));
    await tester.pump(const Duration(milliseconds: 10));
    final code = a.challengeCode!;
    a.enterInvite(code);
    a.leaveInvite(code); // she opens another app, and the phone cuts the line
    wires.first.dead = true;
    hub.disconnected(wires.first.conn);
    b.enterInvite(code);
    await tester.pump(const Duration(milliseconds: 10));
    expect(b.invites[code]!.otherHere, isFalse);
    expect(a.link, Link.online, reason: 'the app does not know it yet');

    a.enterInvite(code); // she comes back to the waiting room
    a.wake();
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));
    expect(wires, hasLength(3));
    expect(a.games, hasLength(1));
    expect(b.games.keys, a.games.keys);

    // A connection that works is left alone.
    a.wake();
    await tester.pump(const Duration(seconds: 5));
    expect(wires, hasLength(3));
    a.dispose();
    b.dispose();
    hub.stop();
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('a used or wrong link says so', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final hub = Hub(auth: DevAuthenticator(), store: MemoryStore());
    final p = _Phone('Musa', hub, await SharedPreferences.getInstance());
    await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr, child: Row(children: [p.build()])));
    unawaited(p.nav.currentState!
        .push(MaterialPageRoute<void>(builder: (_) => const InviteScreen(code: 'gone1234'))));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(p.text(l.errNoChallenge), findsOneWidget);
    expect(p.text(l.back), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('points are written as players write them', () {
    expect([0, .5, 1, 1.5, 12].map((p) => OnlineGame.points(p.toDouble())),
        ['0', '½', '1', '1½', '12']);
  });
}
