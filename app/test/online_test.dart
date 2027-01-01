import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/l10n/app_localizations.dart';
import 'package:licheckers/src/board_view.dart';
import 'package:licheckers/src/fonts.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/online/client.dart';
import 'package:licheckers/src/online/online_game.dart';
import 'package:licheckers/src/online/online_screens.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers_server/licheckers_server.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Waits until [ok] is true (real network, so real time).
Future<void> until(bool Function() ok, {int ms = 5000}) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (!ok()) {
    if (DateTime.now().isAfter(end)) throw TimeoutException('condition not met');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

class _Look extends SettingsNotifier {
  final AppSettings look;
  _Look(this.look);
  @override
  AppSettings build() => look;
}

void main() {
  group('the app against the real game server', () {
    late HttpServer server;
    late Hub hub;
    late OnlineClient a, b;

    setUp(() async {
      hub = Hub(auth: DevAuthenticator(), store: MemoryStore());
      server = await serve(hub, port: 0, address: InternetAddress.loopbackIPv4);
      final url = Uri.parse('ws://127.0.0.1:${server.port}/ws');
      a = OnlineClient(server: url, token: ({renew = false}) => 'u1:Amina', guestId: 'g_x');
      b = OnlineClient(server: url, token: ({renew = false}) => 'u2:Kato', guestId: 'g_y');
      a.connect();
      b.connect();
      await until(() => a.link == Link.online && b.link == Link.online);
    });

    tearDown(() async {
      a.dispose();
      b.dispose();
      hub.stop();
      await server.close(force: true);
    });

    test('a planned game opens for both when both are in the waiting room', () async {
      (hub.store as MemoryStore).matches['m1'] =
          PlannedMatch('m1', 'u1', 'u2', 'english', 5, 3, true, DateTime.now());
      final ga = a.started.first, gb = b.started.first;
      a.readyForMatch('m1');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(a.games, isEmpty);
      b.readyForMatch('m1');
      expect((await ga).id, (await gb).id);
      expect((await ga).voice, [false, false]);
    });

    Future<(OnlineGame, OnlineGame)> startGame() async {
      final ga = a.started.first, gb = b.started.first;
      a.seek('english', const Pool(3, 2));
      b.seek('english', const Pool(3, 2));
      return (await ga, await gb);
    }

    test('online you play the game you chose, and only against the same choice', () async {
      a.seek('english', const Pool(3, 2));
      b.seek('russian', const Pool(3, 2));
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect((a.games.length, b.games.length), (0, 0)); // two games: no pair
      for (final v in Variants.all) {
        final ga = a.started.first, gb = b.started.first;
        a.seek(v.id, const Pool(3, 2));
        b.seek(v.id, const Pool(3, 2));
        final (x, y) = (await ga, await gb);
        expect((x.game.rules, y.game.rules), (v, v));
        x.abort();
        await until(() => x.result != GameResult.ongoing && y.result != GameResult.ongoing);
      }
    });

    test('quick pairing opens the game for both; moves arrive', () async {
      final (ga, gb) = await startGame();
      expect(ga.id, gb.id);
      expect({ga.mySide, gb.mySide}, {white, black});
      final first = ga.game.position.turn == ga.mySide ? ga : gb;
      final second = first == ga ? gb : ga;
      final m = first.game.legal.first;
      first.tap(m.from);
      first.tap(m.to);
      expect(first.game.moves, hasLength(1)); // shown at once
      await until(() => second.game.moves.length == 1);
      expect(second.lastMove!.sameAs(m), isTrue);
    });

    test('premove: chosen while the opponent thinks, sent the moment they move',
        () async {
      final (ga, gb) = await startGame();
      final first = ga.game.position.turn == ga.mySide ? ga : gb;
      final second = first == ga ? gb : ga;
      // The second player picks a move of their own before it is their turn.
      final mine = legalMoves(second.game.position.withTurn(second.mySide!)).last;
      second.tap(mine.from);
      second.tap(mine.to);
      expect(second.premoveSquares, {mine.from, mine.to});
      // The first player moves somewhere that keeps the premove legal.
      final theirs = first.game.legal.firstWhere((m) =>
          legalMoves(first.game.position.apply(m))
              .any((r) => r.from == mine.from && r.to == mine.to));
      first.tap(theirs.from);
      first.tap(theirs.to);
      await until(() => first.game.moves.length == 2);
      expect(first.game.moves.last.from, mine.from);
    });

    test('chat, draw offer and the end of the game', () async {
      final (ga, gb) = await startGame();
      ga.say(preset: 'goodLuck');
      await until(() => gb.chat.isNotEmpty);
      expect(gb.chat.last['preset'], 'goodLuck');
      ga.offerDraw();
      await until(() => gb.drawBy == ga.mySide);
      gb.answerDraw(true);
      await until(() => ga.result == GameResult.draw);
      expect(ga.resultReason, EndReason.agreed);
    });

    test('resigning a rated game shows the rating change', () async {
      final (ga, gb) = await startGame();
      // A game counts once both players have moved.
      for (var ply = 0; ply < 2; ply++) {
        final g = ga.game.position.turn == ga.mySide ? ga : gb;
        final m = g.game.legal.first;
        g
          ..tap(m.from)
          ..tap(m.to);
        await until(() => ga.game.moves.length > ply && gb.game.moves.length > ply);
      }
      ga.resign();
      await until(() => ga.result != GameResult.ongoing && gb.myRating != null);
      expect(gb.myRating!.$2, greaterThan(gb.myRating!.$1));
    });

    test('a friend challenge link starts a game', () async {
      a.createChallenge('russian', const Pool(5, 3), colour: 'white');
      await until(() => a.challengeCode != null);
      final gb = b.started.first;
      b.enterInvite(a.challengeCode!);
      final g = await gb;
      expect(g.snap.variant, 'russian');
      expect(g.mySide, black);
    });

    test('"offline" means a lost connection, not one nobody asked for', () async {
      final c = OnlineClient(
          server: Uri.parse('ws://127.0.0.1:1/ws'), token: ({renew = false}) => null, guestId: 'g_z');
      expect(c.offline, isFalse); // the app just opened
      expect(a.offline, isFalse); // connected
      c.connect();
      await until(() => c.offline); // tried, and there is no server
      c.dispose();
    });

    test('after a drop the client reconnects and gets its game back', () async {
      final (ga, _) = await startGame();
      // Drop the connection: the app must find its game again.
      a.disconnect();
      a.connect();
      await until(() => a.link == Link.online);
      await until(() => a.games[ga.id] != null);
      expect(a.games[ga.id]!.result, GameResult.ongoing);
    });
  });

  testWidgets('two players share one game; each keeps their own board and pieces', (tester) async {
    tester.view.physicalSize = const Size(824, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    OnlineGame player(String id, String name) => OnlineGame(
        OnlineClient(server: Uri.parse('ws://127.0.0.1:1/ws'), token: ({renew = false}) => null, guestId: id)
          ..me = Me(id, name, false),
        const GameSnapshot(
          id: 'g1', variant: 'russian',
          white: PlayerInfo('u1', 'Amina'), black: PlayerInfo('u2', 'Kato'),
          baseMin: 5, incSec: 3, rated: false, moves: [],
          clock: [300000, 300000], sentAt: 0, clockRunning: false,
        ));
    final amina = player('u1', 'Amina'), kato = player('u2', 'Kato');
    Widget phone(String key, OnlineGame g, AppSettings look) => Expanded(
          child: ProviderScope(
            key: ValueKey(key),
            overrides: [
              prefsProvider.overrideWithValue(prefs),
              settingsProvider.overrideWith(() => _Look(look)),
            ],
            child: MaterialApp(
              localizationsDelegates: appLocalizationsDelegates,
              home: OnlineGameScreen(game: g),
            ),
          ),
        );
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Row(children: [
        phone('a', amina, const AppSettings(boardTheme: 'marble', pieceStyle: 'flat')),
        phone('k', kato, const AppSettings(boardTheme: 'ocean', pieceStyle: 'classic')),
      ]),
    ));
    await tester.pump();
    BoardView board(String key) => tester.widget<BoardView>(find.descendant(
        of: find.byKey(ValueKey(key)), matching: find.byType(BoardView)));

    // One move by Amina reaches Kato as squares, never as a look.
    final m = amina.game.legal.first;
    amina.commit(m);
    kato.handle({
      't': Msg.gameMove, 'ply': 0, 'move': encodeMove(m),
      'clock': [300000, 300000], 'running': true,
    });
    await tester.pump(const Duration(seconds: 1));
    expect(board('a').position.key, board('k').position.key);
    expect(board('a').position.key, isNot(Position.initial(Variants.russian).key));
    expect((board('a').theme.id, board('a').style.id), ('marble', 'flat'));
    expect((board('k').theme.id, board('k').style.id), ('ocean', 'classic'));
    // Each player sees their own men at the bottom.
    expect((board('a').flipped, board('k').flipped), (false, true));

    // Amina changes her board during the game. Nothing changes for Kato.
    final l = lookupL(const Locale('en'));
    Finder onA(Finder f) => find.descendant(of: find.byKey(const ValueKey('a')), matching: f);
    await tester.tap(onA(find.byTooltip(l.more)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(onA(find.text(l.boardAndPieces)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final chip = onA(find.text(boardName(l, 'walnut')));
    await tester.ensureVisible(chip);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(chip);
    await tester.pump();
    await tester.tap(onA(find.byType(BackButton)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(board('a').theme.id, 'walnut');
    expect(board('k').theme.id, 'ocean');
    expect(board('a').position.key, board('k').position.key);
    expect(amina.result, GameResult.ongoing);

    await tester.pumpWidget(const SizedBox());
    amina.dispose();
    kato.dispose();
  });

  for (final code in supportedCodes) {
    testWidgets('online game screen fits in "$code"', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => ensureFontsFor(code));
      SharedPreferences.setMockInitialValues({
        'settings.v1': jsonEncode({'locale': code}),
      });
      final prefs = await SharedPreferences.getInstance();
      final client = OnlineClient(
          server: Uri.parse('ws://127.0.0.1:1/ws'), token: ({renew = false}) => null, guestId: 'g_z');
      client.me = const Me('u1', 'Amina', false);
      final g = OnlineGame(
        client,
        GameSnapshot(
          id: 'g1', variant: 'international',
          white: const PlayerInfo('u1', 'Amina', rating: 1620),
          black: const PlayerInfo('u2', 'Kato Ssebunya', rating: 1480, provisional: true),
          baseMin: 5, incSec: 3, rated: true, moves: const [],
          clock: const [300000, 300000], sentAt: 0, clockRunning: false,
        ),
        chat: [
          {'from': 1, 'preset': 'goodLuck'},
          {'from': 0, 'text': 'Thanks, you too!'},
        ],
      );
      g.drawBy = black; // an offer banner on screen as well
      await tester.pumpWidget(ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          locale: Locale(code),
          supportedLocales: [for (final c in supportedCodes) Locale(c)],
          localizationsDelegates: appLocalizationsDelegates,
          home: OnlineGameScreen(game: g),
        ),
      ));
      await tester.pump();
      final l = lookupL(Locale(code));
      expect(find.text(l.drawOffered), findsOneWidget);
      expect(find.text(l.abort), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      g.dispose();
    });
  }
}
