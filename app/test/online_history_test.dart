import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/online/account.dart';
import 'package:licheckers/src/online/client.dart';
import 'package:licheckers/src/online/online_game.dart';
import 'package:licheckers/src/online/online_history.dart';
import 'package:licheckers/src/online/online_providers.dart';
import 'package:licheckers/src/screens/games_screen.dart';
import 'package:licheckers/src/screens/review_screen.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers/src/theme.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _secret = 'g_aaaaaaaaaaaaaaaaaaaa';
final _day = DateTime.utc(2026, 12, 1);

String _pdn(VariantRules rules) {
  final g = Game(rules);
  for (var i = 0; i < 6; i++) {
    g.play(g.legal.first);
  }
  return toPdn(g, result: GameResult.whiteWins, tags: {'White': 'amina', 'Black': 'kato'});
}

Map<String, dynamic> _row(int n, {String me = 'a', bool iAmWhite = true}) => {
      'id': 'game$n', 'variant': 'russian',
      'white_id': iAmWhite ? me : 'k', 'white_name': iAmWhite ? 'amina' : 'kato',
      'black_name': iAmWhite ? 'kato' : 'amina',
      'result': 'whiteWins', 'reason': 'no legal moves', 'pdn': _pdn(Variants.russian),
      'ended_at': _day.add(Duration(hours: n)).toIso8601String(),
    };

/// The database: [rows] of whoever asks, by pages.
class _Api extends OnlineGamesApi {
  final Map<String, List<Map<String, dynamic>>> rows;
  final asked = <String>[];
  bool down = false;
  _Api(this.rows);
  @override
  Future<List<Map<String, dynamic>>> page(String me, {DateTime? before}) async {
    asked.add(me);
    if (down) throw Exception('no internet');
    final mine = [
      for (final r in rows[me] ?? const <Map<String, dynamic>>[])
        if (before == null || DateTime.parse(r['ended_at'] as String).isBefore(before)) r
    ]..sort((x, y) => (y['ended_at'] as String).compareTo(x['ended_at'] as String));
    return mine.take(OnlineGamesApi.pageSize).toList();
  }
}

class _Player extends AccountNotifier {
  final Account? who;
  _Player(this.who);
  @override
  Account? build() => who;
  void become(Account? a) => state = a;
}

class _Client extends OnlineClient {
  _Client() : super(server: Uri.parse('ws://x'), token: ({renew = false}) => null, guestId: _secret);
  void tell() => notifyListeners();
}

const _amina = Account('a', 'a@x.ug', 'amina');

Future<ProviderContainer> _container(_Api api,
    {Account? who = _amina, OnlineClient? client, Map<String, Object> kept = const {}}) async {
  SharedPreferences.setMockInitialValues({'guest.id': _secret, ...kept});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [
    prefsProvider.overrideWithValue(prefs),
    accountProvider.overrideWith(() => _Player(who)),
    onlineGamesApiProvider.overrideWithValue(api),
    onlineClientProvider.overrideWith((_) => client),
  ]);
  addTearDown(c.dispose);
  c.listen(allGamesProvider, (_, _) {});
  await pumpEventQueue();
  return c;
}

void main() {
  test('online games stand in my list, from my side, and open for review', () async {
    final c = await _container(_Api({'a': [_row(1), _row(2, iAmWhite: false)]}));
    final games = c.read(allGamesProvider);
    expect([for (final g in games) g.id], ['game2', 'game1'], reason: 'the newest first');
    expect([for (final g in games) g.myScore], [-1, 1]);
    expect((games.last.whiteName, games.last.blackName), ('@you', 'kato'));
    expect(games.first.game.moves, hasLength(6));
  });

  test('a guest finds the games by the number others see', () async {
    final id = guestPublicId(_secret);
    final api = _Api({id: [_row(1, me: id)]});
    final c = await _container(api, who: null);
    expect(api.asked, everyElement(id));
    expect(c.read(allGamesProvider), hasLength(1));
  });

  test('pages: older games follow, nothing twice', () async {
    final c = await _container(_Api({'a': [for (var n = 0; n < 45; n++) _row(n)]}));
    final h = c.read(onlineHistoryProvider.notifier);
    expect(c.read(onlineHistoryProvider).more, isTrue);
    await h.older();
    await h.refresh();
    expect(c.read(allGamesProvider), hasLength(40));
    expect(c.read(onlineHistoryProvider).more, isTrue);
    await h.older();
    expect({for (final g in c.read(allGamesProvider)) g.id}, hasLength(45));
    expect(c.read(onlineHistoryProvider).more, isFalse);
  });

  test('offline: the games of last time, never those of somebody else', () async {
    final api = _Api({'a': [_row(1)]});
    final c = await _container(api);
    api.down = true;
    final kept = {'online_games.v1': c.read(prefsProvider).getString('online_games.v1')!};
    final again = await _container(api, kept: kept);
    expect(again.read(allGamesProvider), hasLength(1));
    expect(again.read(onlineHistoryProvider).failed, isTrue);
    final other = await _container(api, kept: kept, who: const Account('b', 'b@x.ug', 'b'));
    expect(other.read(allGamesProvider), isEmpty);
  });

  test('sign out on a shared phone: the list changes too', () async {
    final c = await _container(_Api({'a': [_row(1)]}));
    (c.read(accountProvider.notifier) as _Player).become(null);
    await pumpEventQueue();
    expect(c.read(allGamesProvider), isEmpty);
  });

  test('a game that just ended comes in by itself', () async {
    final api = _Api({'a': []});
    final client = _Client();
    await _container(api, client: client);
    final before = api.asked.length;
    final g = client.games['g1'] = OnlineGame(client, const GameSnapshot(
      id: 'g1', variant: 'russian', white: PlayerInfo('a', 'amina'), black: PlayerInfo('k', 'kato'),
      baseMin: 5, incSec: 3, rated: false, moves: [], clock: [300000, 300000], sentAt: 0,
      clockRunning: false,
    ));
    addTearDown(g.dispose);
    client.tell();
    await Future<void>.delayed(const Duration(milliseconds: 2300));
    expect(api.asked.length, before, reason: 'still playing');
    g.result = GameResult.whiteWins;
    client.tell();
    client.tell();
    await Future<void>.delayed(const Duration(milliseconds: 2300));
    expect(api.asked.length, before + 1);
  });

  testWidgets('My games: see, open, cannot delete what is also the opponent\'s', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'guest.id': _secret});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        accountProvider.overrideWith(() => _Player(_amina)),
        onlineGamesApiProvider.overrideWithValue(_Api({'a': [_row(1)]})),
        onlineClientProvider.overrideWith((_) => null),
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        theme: appTheme(Brightness.light),
        home: const GamesScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('kato'), findsOneWidget);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(find.text('Copy game (PDN)'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
    await tester.tapAt(const Offset(5, 700));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('kato'));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
