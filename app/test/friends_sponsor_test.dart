import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/l10n/app_localizations.dart' show lookupL;
import 'package:licheckers/src/friends/plan_game_sheet.dart';
import 'package:licheckers/src/friends/friends_api.dart';
import 'package:licheckers/src/friends/friends_screen.dart';
import 'package:licheckers/src/friends/leaderboard_screen.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/online/online_providers.dart';
import 'package:licheckers/src/online/sponsor.dart';
import 'package:licheckers/src/owner/owner_api.dart';
import 'package:licheckers/src/owner/owner_screen.dart';
import 'package:licheckers/src/push/push.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers/src/theme.dart';
import 'package:licheckers/src/tournament/sponsor_logo.dart';
import 'package:licheckers/src/tournament/advert.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

PlannedGame _game(String id, String name,
        {bool mine = false, bool accepted = false, bool now = false, Duration at = Duration.zero}) =>
    PlannedGame(
        id: id, otherId: 'x$id', name: name, variant: 'russian', mine: mine,
        pool: const Pool(5, 3), rated: true, atOnce: now, accepted: accepted,
        startsAt: DateTime.now().add(at));

class _Friends extends FriendsApi {
  final did = <String>[];
  Social social = Social.none;
  Object? fail;
  @override
  Future<Social> load() async => social;
  @override
  Future<List<(String, String, String?)>> find(String start) async =>
      start == 'kat' ? const [('u9', 'kato_9', null)] : const [];
  @override
  Future<void> ask(String user) async => did.add('ask $user');
  @override
  Future<void> answer(String user, bool yes) async => did.add('answer $user $yes');
  @override
  Future<void> block(String user, bool on) async => did.add('block $user $on');
  @override
  Future<void> askGame(String user, String variant, Pool pool, bool rated, DateTime? at) async {
    if (fail != null) throw fail!;
    did.add('game $user $variant ${pool.id} $rated ${at == null ? 'now' : 'later'}');
  }
  @override
  Future<void> answerGame(String id, bool yes) async => did.add('answerGame $id $yes');
  @override
  Future<List<Leader>> leaders(String perf) async => perf == 'english/blitz'
      ? const [Leader(1, 'a', 'amina', 1900, 40), Leader(2, 'b', 'kato', 1900, 30)]
      : const [];
}

class _Push extends PushNotifier {
  @override
  Future<PushState> build() async => PushState.off;
  @override
  Future<void> enable() async => state = const AsyncData(PushState.on);
}

class _Sponsors extends SponsorApi {
  final told = <String>[];
  Sponsor? sponsor;
  @override
  Future<Sponsor?> of(String tournament) async => sponsor;
  @override
  Future<void> seen(String tournament, {bool tapped = false}) async => told.add('$tournament $tapped');
}

class _Owner extends OwnerApi {
  final did = <String>[];
  @override
  Future<void> answerSponsor(String tournament, bool yes, [String? note]) async =>
      did.add('$tournament $yes $note');
}

final l10nEn = lookupL(const Locale('en'));

void main() {
  late _Friends api;

  Future<void> show(WidgetTester tester, Widget page, {List<Override> more = const []}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        friendsApiProvider.overrideWithValue(api),
        socialProvider.overrideWith((ref) => ref.read(friendsApiProvider).load()),
        pushProvider.overrideWith(_Push.new),
        onlineClientProvider.overrideWith((_) => throw UnimplementedError()),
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

  setUp(() => api = _Friends());

  test('what waits for me is counted; a planned game opens 10 minutes before', () {
    final now = DateTime.now();
    final s = Social(const [
      Friend('1', 'a', FriendState.askedMe),
      Friend('2', 'b', FriendState.askedThem),
      Friend('3', 'c', FriendState.friend),
    ], [
      _game('1', 'a'),
      _game('2', 'b', mine: true),
      _game('3', 'c', accepted: true, at: const Duration(minutes: 9)),
      _game('4', 'd', accepted: true, at: const Duration(minutes: 11)),
    ]);
    expect(s.waiting(now), 3);
    expect(s.games.map((g) => g.canStart(now)), [false, false, true, false]);
  });

  testWidgets('find a player, ask, and answer a request', (tester) async {
    api.social = const Social([
      Friend('u1', 'amina', FriendState.askedMe),
      Friend('u2', 'okello', FriendState.askedThem),
    ], []);
    await show(tester, const FriendsScreen());
    expect(find.text('Wants to be your friend'), findsOneWidget);
    expect(find.text('Waiting for an answer'), findsOneWidget);
    await tester.tap(find.byTooltip('Accept'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ka'); // too short: no search
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('kato_9'), findsNothing);
    await tester.enterText(find.byType(TextField), 'kat');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ask to be friends'));
    await tester.pumpAndSettle();
    expect(api.did, ['answer u1 true', 'ask u9']);
    await tester.tap(find.text('Tell me about requests and games'));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  test('the proposed time of a planned game is never too soon', () {
    for (var minute = 0; minute < 24 * 60; minute++) {
      final now = DateTime(2026, 12, 31, 0, minute, 59);
      final wait = proposedTime(now).difference(now);
      expect(wait, greaterThanOrEqualTo(const Duration(minutes: 10)));
      expect(wait, lessThanOrEqualTo(const Duration(minutes: 70)));
    }
  });

  testWidgets('play a friend now, or plan it; a refusal is explained', (tester) async {
    api.social = const Social([Friend('u1', 'amina', FriendState.friend)], []);
    await show(tester, const FriendsScreen());
    await tester.tap(find.byTooltip('Play now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3+2'));
    await tester.pump();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(api.did, ['game u1 russian 3+2 true now']);

    api.fail = const PostgrestException(message: 'too many planned games');
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.byTooltip('Plan a game'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your local time'), findsOneWidget);
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(find.text('You have too many open requests'), findsOneWidget);
  });

  testWidgets('block asks first and says what it does', (tester) async {
    api.social = const Social([Friend('u1', 'amina', FriendState.friend)], []);
    await show(tester, const FriendsScreen());
    await tester.tap(find.byType(PopupMenuButton<void Function()>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(find.textContaining('They are not told'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Block'));
    await tester.pumpAndSettle();
    expect(api.did, ['block u1 true']);
  });

  testWidgets('leaderboard: places, and an honest empty page', (tester) async {
    await show(tester, const LeaderboardScreen(variant: 'english'));
    expect(find.text('amina'), findsOneWidget);
    expect(find.text('1900'), findsNWidgets(2));
    await tester.tap(find.text('Rapid'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nobody has a settled rating'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  // ---- sponsors ----

  Map<String, dynamic> row(String state) => {
        'sponsor': {
          'mode': 'half', 'nameA': 'Kiosk', 'colourA': '#aa2200', 'piecesA': true,
          'linkA': 'https://kiosk.ug', 'nameB': 'Boda', 'colourB': '#0044aa',
        },
        'sponsor_state': state,
      };

  test('the sponsor as the database keeps it', () {
    final s = Sponsor.fromRow(row('approved'))!;
    expect((s.a.name, s.a.colour, s.b!.name), ('Kiosk', const Color(0xFFAA2200), 'Boda'));
    expect((s.light!.words, s.dark), ('Kiosk', null), reason: 'only the first brand paid for its pieces');
    expect(Sponsor.fromRow(row('waiting'))!.approved, isFalse);
    expect(Sponsor.fromRow(row('something new'))!.approved, isFalse, reason: 'unknown is never shown');
    expect(Sponsor.fromRow({'sponsor': null}), isNull);
  });

  test('links and pictures are checked', () {
    for (final good in ['', 'https://mtn.co.ug', 'https://a.ug/x?y=1']) {
      expect(linkOk(good), isTrue, reason: good);
    }
    for (final bad in ['mtn.co.ug', 'http://mtn.co.ug', 'javascript:alert(1)', 'https://a b.ug', 'https://x@evil.ug']) {
      expect(linkOk(bad), isFalse, reason: bad);
    }
    expect(pictureType(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1])), 'png');
    expect(pictureType(Uint8List.fromList([0x3C, 0x73, 0x76, 0x67])), isNull, reason: 'svg can hold code');
  });

  testWidgets('players see an approved sponsor, and nothing before that', (tester) async {
    for (final state in ['waiting', 'refused', 'approved']) {
      final sponsors = _Sponsors()..sponsor = Sponsor.fromRow(row(state));
      Color? primary;
      String? onWhite;
      await show(
        tester,
        SponsorLook(
          tournament: 'T-$state',
          child: Builder(builder: (c) {
            primary = Theme.of(c).colorScheme.primary;
            onWhite = SponsorPieces.of(c)?.brand?.light?.words;
            return const Text('game');
          }),
        ),
        more: [
          sponsorApiProvider.overrideWithValue(sponsors),
          sponsorProvider.overrideWith((ref, id) => ref.read(sponsorApiProvider).of(id)),
        ],
      );
      final shown = state == 'approved';
      expect(find.text('Kiosk'), shown ? findsOneWidget : findsNothing);
      expect(primary == appTheme(Brightness.light).colorScheme.primary, !shown);
      expect(onWhite, shown ? 'Kiosk' : null);
      expect(sponsors.told, shown ? ['T-approved false'] : isEmpty);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the owner approves, or refuses with a reason', (tester) async {
    final owner = _Owner();
    await show(tester, const OwnerScreen(), more: [
      ownerApiProvider.overrideWithValue(owner),
      ownerOverviewProvider.overrideWith((_) => throw StateError('not needed')),
      ownerSponsorsProvider.overrideWith((_) async => [
            SponsorToCheck.fromRow({
              ...row('waiting'), 'id': 'T1', 'name': 'Kampala Cup', 'host': 'amina',
              'starts_at': '2027-01-09T10:00:00Z',
            })
          ]),
    ]);
    await tester.ensureVisible(find.text('Sponsors'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sponsors'));
    await tester.pumpAndSettle();
    expect(find.text('Kampala Cup'), findsOneWidget);
    expect(find.text('https://kiosk.ug'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Refuse'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Refuse')); // no reason: nothing
    await tester.pumpAndSettle();
    expect(owner.did, isEmpty);
    await tester.tap(find.widgetWithText(TextButton, 'Refuse'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Betting is not allowed');
    await tester.tap(find.widgetWithText(FilledButton, 'Refuse'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(owner.did, ['T1 false Betting is not allowed', 'T1 true null']);
  });
}
