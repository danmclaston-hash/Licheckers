import 'package:checkers_core/checkers_core.dart';
import 'package:checkers_engine/checkers_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/online/account.dart';
import 'package:licheckers/src/online/choose_name_screen.dart';
import 'package:licheckers/src/online/wallet.dart';
import 'package:licheckers/src/owner/owner_api.dart';
import 'package:licheckers/src/owner/owner_screen.dart';
import 'package:licheckers/src/screens/home.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers/src/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _uganda = WalletCountry(
    code: 'UG', dial: '256', currency: 'UGX', digits: 9, open: true, networks: [
  Network('mtn', prefixes: ['76', '77', '78']),
  Network('airtel', prefixes: ['70', '75']),
]);
const _kenya = WalletCountry(
    code: 'KE', dial: '254', currency: 'KES', digits: 9, open: false,
    networks: [Network('mpesa', connected: false)]);

class _Wallet extends WalletApi {
  final sent = <Map<String, Object?>>[];
  String answer = 'success';
  Map<String, dynamic>? details;
  int asked = 0;
  @override
  Future<WalletOptions> options() async =>
      const WalletOptions(test: true, countries: [_uganda, _kenya]);
  @override
  Future<int> balance() async => 12000;
  @override
  Future<int> withdrawable() async => 7000;
  @override
  Future<List<LedgerLine>> history() async => const [];
  @override
  Future<Map<String, dynamic>?> payoutDetails() async => details;
  @override
  Future<String> deposit({required String country, required String network,
      required String number, required int amount, required String key}) async {
    sent.add({'country': country, 'network': network, 'number': number, 'amount': amount});
    return 'p1';
  }
  @override
  Future<String> withdraw(int amount, String key) async {
    sent.add({'out': amount});
    return 'p2';
  }
  @override
  Future<String> status(String paymentId) async => ++asked < 2 ? 'pending' : answer;
}

class _Player extends AccountNotifier {
  final Account? who;
  final names = <String>[];
  _Player(this.who);
  @override
  Account? build() => who;
  @override
  Future<String?> nameProblem(String username) async =>
      username.toLowerCase() == 'amina' ? 'name taken' : null;
  @override
  Future<void> rename(String username) async {
    names.add(username);
    state = Account(who!.id, who!.email, username);
  }
}

Future<void> _show(WidgetTester tester, Widget page,
    {List<Override> more = const [], Account? who, _Player? player}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(390, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      accountProvider.overrideWith(() => player ?? _Player(who)),
      ...more,
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: supportedCodes.map(Locale.new),
      localizationsDelegates: appLocalizationsDelegates,
      theme: appTheme(Brightness.light),
      home: page,
    ),
  ));
  await tester.pumpAndSettle();
}

const _amina = Account('id', 'amina@example.com', 'amina');

void main() {
  test('numbers are understood the way people write them', () {
    for (final raw in ['0772 123 456', '772123456', '+256772123456', '256 772 123456']) {
      expect(_uganda.number(raw), '256772123456', reason: raw);
    }
    expect(_uganda.number('0772 123'), isNull);
    expect(_uganda.number('07721234567'), isNull);
    expect(_uganda.networkOf('0772')!.id, 'mtn');
    expect(_uganda.networkOf('075')!.id, 'airtel');
    expect(_uganda.networkOf('0'), isNull);
  });

  testWidgets('adding money: country, number, and the network finds itself', (tester) async {
    final api = _Wallet();
    await _show(tester, const WalletScreen(),
        who: _amina, more: [walletApiProvider.overrideWithValue(api)]);
    expect(find.textContaining('Test mode'), findsOneWidget);
    await tester.tap(find.text('Add money'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Uganda'), findsOneWidget);
    FilledButton go() => tester.widget(find.widgetWithText(FilledButton, 'Continue'));
    expect(go().onPressed, isNull, reason: 'nothing typed yet');

    final phone = find.widgetWithText(TextField, 'Mobile money number');
    await tester.enterText(phone, '0750 123 456');
    await tester.pump();
    expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Airtel Money')).selected, isTrue);
    // The wrong network is caught before anything is sent.
    await tester.tap(find.widgetWithText(ChoiceChip, 'MTN MoMo'));
    await tester.pump();
    expect(find.textContaining('belongs to Airtel Money'), findsOneWidget);
    expect(go().onPressed, isNull);
    await tester.enterText(phone, '0772 123 456');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Approve the payment on your phone'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Approve the payment on your phone'), findsNothing);
    expect(api.sent, [
      {'country': 'UG', 'network': 'mtn', 'number': '256772123456', 'amount': 5000}
    ]);
  });

  testWidgets('taking money out: only to the saved number, never too much', (tester) async {
    final api = _Wallet()
      ..details = {'provider': 'mtn', 'msisdn': '256772123456', 'country': 'UG', 'legal_name': 'A'}
      ..answer = 'failed';
    await _show(tester, const WalletScreen(),
        who: _amina, more: [walletApiProvider.overrideWithValue(api)]);
    await tester.tap(find.text('Take out'));
    await tester.pumpAndSettle();
    expect(find.text('Sends to MTN MoMo +256772123456'), findsOneWidget);
    final send = find.widgetWithText(FilledButton, 'Take out').last;
    await tester.enterText(find.widgetWithText(TextField, 'Amount (UGX)'), '9000');
    await tester.pump();
    expect(tester.widget<FilledButton>(send).onPressed, isNull, reason: 'more than 7000');
    await tester.enterText(find.widgetWithText(TextField, 'Amount (UGX)'), '6000');
    await tester.pump();
    await tester.tap(send);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('The payment did not go through.'), findsOneWidget);
    expect(api.sent, [{'out': 6000}]);
  });

  testWidgets('a new player chooses a free name before anything else', (tester) async {
    final p = _Player(const Account('id', 'x@example.com', 'player_1a2b', nameChosen: false));
    await _show(tester, const HomeScreen(), player: p);
    expect(find.byType(ChooseNameScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    final go = find.widgetWithText(FilledButton, 'Continue');
    await tester.enterText(find.byType(TextField), 'Amina');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('That username is taken.'), findsOneWidget);
    expect(tester.widget<FilledButton>(go).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Amina_2');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('This name is free'), findsOneWidget);
    await tester.tap(go);
    await tester.pumpAndSettle();
    expect(p.names, ['Amina_2']);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('owner pages show what the database sends', (tester) async {
    await _show(tester, const OwnerScreen(), who: _amina, more: [
      ownerOverviewProvider.overrideWith((_) async => {
            'money': 'test', 'players': 3, 'new_week': 1, 'games_day': 2, 'games_all': 9,
            'tournaments_open': 1, 'owed': 15000, 'earned': 3700, 'deposits': 20000,
            'withdrawals': 1300, 'pending': 0, 'reports': 2, 'paused': 0, 'leaving': 0,
            'emails_waiting': 0,
          }),
      ownerPaymentsProvider.overrideWith((_) async => []),
      fairPlayProvider.overrideWith((_) async => [
            Suspect.fromJson({
              'id': 'u1', 'username': 'speedy', 'flags': ['steady', 'reported'], 'games': 20,
              'rated': 20, 'reports': 2, 'win_percent': 95, 'spread': 0.12, 'paused': false,
              'games_list': [{'id': 'g', 'variant': 'english', 'pdn': '', 'white': true}],
            })
          ]),
    ]);
    expect(find.text('UGX 15,000'), findsOneWidget);
    await tester.tap(find.text('Fair play'));
    await tester.pumpAndSettle();
    expect(find.text('speedy'), findsOneWidget);
    expect(find.text('2 reports from players'), findsOneWidget);
    expect(find.textContaining('hints, not proof'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('the engine check tells a computer from a careless player', () async {
    // One side always plays the engine's move, the other plays anything.
    final games = <SuspectGame>[];
    for (var g = 0; g < 8; g++) {
      final game = Game(Variants.byId('english'));
      final s = Searcher();
      for (var ply = 0; ply < 60 && game.legal.isNotEmpty; ply++) {
        final legal = game.legal;
        final engineSide = game.position.turn == white;
        game.play(engineSide
            ? s.search(game.position, maxDepth: 6, timeMs: 2000).best
            : legal[(ply * 7 + g * 3) % legal.length]);
        if (game.result != GameResult.ongoing) break;
      }
      final pdn = toPdn(game, result: game.result);
      games
        ..add(SuspectGame('w$g', 'english', pdn, true))
        ..add(SuspectGame('b$g', 'english', pdn, false));
    }
    Future<MoveReview> review(Game game, int ply) async {
      final before = Game(game.rules);
      for (final m in game.moves.take(ply)) {
        before.play(m);
      }
      return reviewMove(before, game.moves[ply], timeMs: 2000, maxDepth: 6);
    }
    final engine = await compareWithEngine([for (final g in games) if (g.white) g], review: review);
    final person = await compareWithEngine([for (final g in games) if (!g.white) g], review: review);
    expect(engine.enough, isTrue, reason: '${engine.moves} moves');
    expect(engine.veryClose, isTrue, reason: '${engine.bestShare} ${engine.loss}');
    expect(person.veryClose, isFalse, reason: '${person.bestShare} ${person.loss}');
    expect(await compareWithEngine([const SuspectGame('x', 'english', 'broken 1. zz', true)]),
        isA<EngineMatch>().having((m) => m.enough, 'enough', isFalse));
  }, timeout: const Timeout(Duration(minutes: 2)));
}
