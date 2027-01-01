import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/l10n/app_localizations.dart' show lookupL;
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/online/account.dart';
import 'package:licheckers/src/online/client.dart';
import 'package:licheckers/src/online/online_providers.dart';
import 'package:licheckers/src/online/online_screens.dart';
import 'package:licheckers/src/online/online_tournaments.dart';
import 'package:licheckers/src/online/opener.dart';
import 'package:licheckers/src/online/sponsor.dart';
import 'package:licheckers/src/online/tournament_page.dart';
import 'package:licheckers/src/online/wallet.dart';
import 'package:licheckers/src/owner/owner_api.dart';
import 'package:licheckers/src/screens/play_home.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers/src/sounds.dart';
import 'package:licheckers/src/theme.dart';
import 'package:licheckers/src/tournament/create_tournament_screen.dart';
import 'package:licheckers/src/tournament/tournament_rules.dart';
import 'package:licheckers/src/tournament/tournaments_screen.dart';
import 'package:licheckers_server/core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:web_socket_channel/web_socket_channel.dart';

/// A connection to the real server code, without a network.
class _Wire extends StreamChannelMixin<dynamic> implements WebSocketChannel, WebSocketSink {
  final Hub hub;
  final _in = StreamController<dynamic>();
  late final Conn conn = Conn((t) => _in.isClosed ? null : _in.add(t), () {});
  _Wire(this.hub) {
    hub.connected(conn);
  }
  @override
  Stream<dynamic> get stream => _in.stream;
  @override
  WebSocketSink get sink => this;
  @override
  void add(dynamic data) => unawaited(hub.receive(conn, data as String));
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

class _Who extends AccountNotifier {
  final String? name;
  _Who(this.name);
  @override
  Account? build() => name == null ? null : Account(name!, '$name@x.ug', name!);
}

class _NoSponsor extends SponsorApi {
  @override
  Future<Sponsor?> of(String tournament) async => null;
}

/// The database: one tournament, seen by [me].
class _Db extends TournamentApi {
  final String? me;
  final did = <String>[];
  String status = 'scheduled', host = 'owner';
  DateTime start = DateTime.now().add(const Duration(hours: 1));
  int fee = 0, pool = 0;
  final entered = <String>{};
  List<TourPlace> results = [];
  Object? fail;
  TournamentDraft? created;
  _Db(this.me) : super(_NoSponsor());

  OnlineTournament get tour => OnlineTournament(
      id: 'AB12CD34', name: 'Friday Cup', variant: 'russian', format: 'arena', status: status,
      base: 3, inc: 2, durationMin: 60, fee: fee, pool: pool, startsAt: start, prizes: const [60, 40],
      joined: entered.length, minPlayers: 4, maxPlayers: 20, hostId: host, entered: entered.contains(me));
  Future<T> _do<T>(String what, T Function() f) async {
    did.add(what);
    if (fail != null) throw fail!;
    return f();
  }

  @override
  Future<List<OnlineTournament>> list() => _do('list', () => [tour]);
  @override
  Future<TournamentInfo?> info(String id) => _do('info', () => id == tour.id
      ? TournamentInfo(tour, host: host, entryOpen: status == 'scheduled' || status == 'running',
          players: [for (final p in entered) (id: p, name: p, avatar: null)], results: results)
      : null);
  @override
  Future<void> join(String id) => _do('join', () => entered.add(me!));
  @override
  Future<void> leave(String id) => _do('leave', () => entered.remove(me));
  @override
  Future<void> cancel(String id) => _do('cancel', () => status = 'cancelled');
  @override
  Future<void> create(String id, TournamentDraft d) => _do('create', () => created = d);
}

void main() {
  final l = lookupL(const Locale('en'));
  late MemoryStore store;
  late Hub hub;
  late OnlineClient client;
  final nav = GlobalKey<NavigatorState>();

  setUp(() {
    Sounds.instance.sound = false;
    store = MemoryStore();
    hub = Hub(auth: DevAuthenticator(), store: store,
        times: const RoomTimes(tourPause: Duration.zero, tourPatience: Duration.zero));
  });

  Future<void> show(WidgetTester tester, _Db db, Widget page,
      {String code = 'en', bool owner = false, Size size = const Size(360, 1800), Map<String, Object> saved = const {}}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(saved);
    final prefs = await SharedPreferences.getInstance();
    client = OnlineClient(
        server: Uri.parse('ws://test/ws'), guestId: 'g_aaaaaaaaaaaaaaaaaaaa',
        token: ({renew = false}) => db.me == null ? null : '${db.me}:${db.me}', open: (_) => _Wire(hub));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        accountProvider.overrideWith(() => _Who(db.me)),
        tournamentApiProvider.overrideWithValue(db),
        onlineTournamentsProvider.overrideWith((ref) => db.list()),
        sponsorApiProvider.overrideWithValue(_NoSponsor()),
        isOwnerProvider.overrideWith((ref) async => owner),
        balanceProvider.overrideWith((ref) async => 0),
        onlineClientProvider.overrideWith((_) => client),
      ],
      child: MaterialApp(
        navigatorKey: nav,
        locale: Locale(code),
        supportedLocales: supportedCodes.map(Locale.new),
        localizationsDelegates: appLocalizationsDelegates,
        theme: appTheme(Brightness.light),
        builder: (_, child) => OnlineGameOpener(navigator: nav, child: child!),
        home: page,
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  /// The pages have a clock that never stops, so they never settle.
  Future<void> wait(WidgetTester tester, [int ms = 600]) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(Duration(milliseconds: ms ~/ 4));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    hub.stop();
    await tester.pump(const Duration(minutes: 11));
  }

  const page = TournamentPage(id: 'AB12CD34');

  testWidgets('the list: no invented tournaments, a real one opens its page', (tester) async {
    final db = _Db('amina')..entered.add('amina');
    await show(tester, db, const Scaffold(body: TournamentsScreen()));
    expect(find.text('Friday Cup'), findsOneWidget);
    expect(find.text(l.joinedTag), findsOneWidget);
    expect(find.text('1/20'), findsOneWidget);
    await tester.tap(find.text('Friday Cup'));
    await wait(tester);
    expect(find.text(l.tourInBefore), findsOneWidget);
    await close(tester);
  });

  testWidgets('no connection: the list says so and can try again', (tester) async {
    final db = _Db('amina')..fail = Exception('offline');
    await show(tester, db, const Scaffold(body: TournamentsScreen()));
    expect(find.text(l.tourLoadError), findsOneWidget);
    db.fail = null;
    await tester.tap(find.text(l.tryAgain));
    await wait(tester);
    expect(find.text('Friday Cup'), findsOneWidget);
    await close(tester);
  });

  testWidgets('the home card shows the real next tournament, or nothing', (tester) async {
    final db = _Db('amina');
    await show(tester, db, const Scaffold(body: NextTournamentCard()));
    expect(find.text('Friday Cup'), findsOneWidget);
    await close(tester);
    await show(tester, db..status = 'cancelled', const Scaffold(body: NextTournamentCard()));
    expect(find.text('Friday Cup'), findsNothing);
    await close(tester);
  });

  testWidgets('enter with one tap, copy the link, leave again', (tester) async {
    final db = _Db('amina');
    await show(tester, db, page);
    await tester.tap(find.text(l.joinForFree));
    await wait(tester);
    expect(db.entered, {'amina'});
    expect(find.text(l.tourInBefore), findsOneWidget);
    expect(find.textContaining('?t=AB12CD34'), findsOneWidget);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      if (c.method == 'Clipboard.setData') copied = (c.arguments as Map)['text'] as String;
      return null;
    });
    await tester.tap(find.text(l.copyLink));
    await wait(tester);
    expect(copied, endsWith('?t=AB12CD34'));
    await tester.tap(find.text(l.tourLeave));
    await wait(tester);
    expect(db.entered, isEmpty);
    expect(find.text(l.joinForFree), findsOneWidget);
    await close(tester);
  });

  testWidgets('a fee is asked before it is paid, and a refusal is explained', (tester) async {
    final db = _Db('amina')
      ..fee = 5000
      ..pool = 50000;
    await show(tester, db, page);
    await tester.tap(find.text(l.joinFor('UGX 5,000')));
    await wait(tester);
    expect(find.text(l.enterPays('UGX 5,000')), findsOneWidget);
    await tester.tap(find.text(l.back));
    await wait(tester);
    expect(db.did, isNot(contains('join')));
    db.fail = const PostgrestException(message: 'not enough money in the wallet');
    await tester.tap(find.text(l.joinFor('UGX 5,000')));
    await wait(tester);
    await tester.tap(find.text(l.join));
    await wait(tester);
    expect(find.text(l.notEnoughMoney), findsOneWidget);
    expect(find.text('UGX 30,000'), findsOneWidget, reason: 'the page stays, with the prizes');
    await close(tester);
  });

  testWidgets('the whole event: ready by itself, play, break, back, final table', (tester) async {
    final db = _Db('amina')
      ..entered.addAll(['amina', 'kato'])
      ..start = DateTime.now().subtract(const Duration(seconds: 1));
    store.tournaments.add(TournamentSpec(
        id: 'AB12CD34', name: 'Friday Cup', variant: 'russian', format: 'arena', baseMin: 3, incSec: 2,
        startsAt: db.start, durationMin: 60));
    await show(tester, db, page);
    await wait(tester);
    expect(find.text(l.tourReady), findsOneWidget, reason: 'nobody has to press anything');

    // Kato comes: the game opens over the page.
    final kato = _Wire(hub);
    kato.add('{"t":"hello","token":"kato:kato"}');
    await tester.pump();
    kato.add('{"t":"tour.join","id":"AB12CD34"}');
    await tester.pump();
    unawaited(hub.tick());
    await wait(tester, 1200);
    expect(find.byType(OnlineGameScreen), findsOneWidget);
    final room = hub.rooms.values.single..resign('kato');
    await wait(tester, 1200);
    expect(find.text(l.newOpponent), findsNothing);
    await tester.tap(find.text(l.tourReturn).last);
    await wait(tester, 1200);
    expect(room.over, isTrue);
    expect(find.text(l.points(3)), findsOneWidget);

    await tester.tap(find.text(l.tourBreak));
    await wait(tester);
    expect(find.text(l.tourOnBreak), findsOneWidget);
    expect(hub.tours['AB12CD34']!.present, {'kato'});
    await tester.tap(find.text(l.tourBack));
    await wait(tester);
    expect(find.text(l.tourReady), findsOneWidget);

    // The end: the table with places comes from the database.
    hub.tours['AB12CD34']!.status = TourStatus.finished;
    db
      ..status = 'finished'
      ..results = [
        (id: 'amina', name: 'amina', rank: 1, points: 3, prize: 30000),
        (id: 'kato', name: 'kato', rank: 2, points: 0, prize: 0),
      ];
    unawaited(hub.tick());
    await wait(tester, 1200);
    expect(find.text(l.tourPlace(1)), findsOneWidget);
    expect(find.text(l.tourFinalTable), findsOneWidget);
    expect(find.text('UGX 30,000'), findsWidgets);
    expect(store.finished['AB12CD34'], isNotNull);
    await close(tester);
  });

  testWidgets('called off, unknown, and a closed entry each say what happened', (tester) async {
    await show(tester, _Db('amina')..status = 'cancelled', page);
    expect(find.text(l.tourCalledOff), findsOneWidget);
    await close(tester);
    await show(tester, _Db('amina'), const TournamentPage(id: 'NOTHING1'));
    expect(find.text(l.tourGone), findsOneWidget);
    await close(tester);
  });

  testWidgets('only the host may cancel, after a question', (tester) async {
    final db = _Db('owner');
    await show(tester, db, page);
    await tester.tap(find.text(l.tourCancel));
    await wait(tester);
    expect(find.text(l.tourCancelAsk), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, l.tourCancel));
    await wait(tester);
    expect(db.status, 'cancelled');
    await close(tester);
    await show(tester, _Db('amina'), page);
    expect(find.text(l.tourCancel), findsNothing);
    await close(tester);
  });

  testWidgets('a visitor signs in first; the app then goes back to the tournament', (tester) async {
    await show(tester, _Db(null), page);
    expect(find.text(l.signInToEnter), findsOneWidget);
    await close(tester);
    await show(tester, _Db('amina'), const Scaffold(),
        saved: {pendingTournamentKey: 'AB12CD34'});
    await wait(tester);
    expect(find.text('Friday Cup'), findsOneWidget);
    await close(tester);
  });

  testWidgets('the owner: free, four players, no money on the page, then the page with the link',
      (tester) async {
    final db = _Db('owner');
    await show(tester, db, const CreateTournamentScreen(), owner: true, size: const Size(500, 2600));
    await wait(tester);
    expect(find.textContaining('Give the tournament a name'), findsOneWidget);
    expect(find.text(l.winnerSplit), findsNothing);
    await tester.enterText(find.widgetWithText(TextField, 'Tournament name'), 'Friday Cup');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, l.create));
    await wait(tester);
    await tester.tap(find.widgetWithText(FilledButton, l.create).last);
    await wait(tester, 1200);
    final d = db.created!;
    expect([d.feeUgx, d.poolUgx, d.minPlayers], [0, 0, 4]);
    expect(find.byType(TournamentPage), findsOneWidget);
    await close(tester);
  });

  testWidgets('a host pays the pool, the creation fee and the sponsor', (tester) async {
    await show(tester, _Db('amina'), const CreateTournamentScreen(), size: const Size(500, 2600));
    final button = find.widgetWithText(FilledButton, l.lockAndCreate);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    // Creation fee 3,700 + prize pool 100,000.
    expect(find.text('UGX 103,700'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Tournament name'), 'Test Cup');
    await tester.pump();
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
    // Leaving the design page without "Use this look" changes nothing.
    await tester.tap(find.text(l.adWith));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back').last); // the preview has one too
    await tester.pumpAndSettle();
    expect(find.text('UGX 103,700'), findsOneWidget);

    await tester.tap(find.text(l.adWith));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, l.adName), 'Kiosk');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.adUse));
    await tester.pumpAndSettle();
    // 3,700 + 100,000 + 120,000
    expect(find.text('UGX 223,700'), findsOneWidget);
    expect(find.text(l.presentedBy('Kiosk')), findsOneWidget);
    expect(find.textContaining('6 hours'), findsWidgets);
    expect(find.text(l.adRules), findsOneWidget, reason: 'when the money comes back is said before paying');
    await tester.tap(find.text(l.adPlain));
    await tester.pumpAndSettle();
    expect(find.text('UGX 103,700'), findsOneWidget);
    await close(tester);
  });

  for (final code in supportedCodes) {
    testWidgets('every state fits a very small phone in "$code"', (tester) async {
      const names = ['amina', 'kato', 'a_very_long_name_20x', 'nakato'];
      for (final (status, minutes) in [
        ('scheduled', 90), ('scheduled', -1), ('running', -5), ('finished', -70), ('cancelled', 5),
      ]) {
        final db = _Db('amina')
          ..host = 'amina'
          ..fee = 5000
          ..pool = 50000
          ..status = status
          ..start = DateTime.now().add(Duration(minutes: minutes));
        if (minutes != -5) db.entered.addAll(names);
        if (status == 'finished') {
          db.results = [
            for (final (i, n) in names.indexed) (id: n, name: n, rank: i + 1, points: 9 - i, prize: 1000)
          ];
        }
        for (final page in [page, const Scaffold(body: TournamentsScreen())]) {
          await show(tester, db, page, code: code, size: const Size(320, 2400));
          expect(tester.takeException(), isNull, reason: '$status $minutes');
          await close(tester);
        }
      }
    });
  }
}
