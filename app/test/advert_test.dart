import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/l10n/app_localizations.dart' show lookupL;
import 'package:licheckers/src/board_view.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/online/online_providers.dart';
import 'package:licheckers/src/online/online_tournaments.dart';
import 'package:licheckers/src/online/sponsor.dart';
import 'package:licheckers/src/piece_brand.dart';
import 'package:licheckers/src/screens/play_home.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers/src/theme.dart';
import 'package:licheckers/src/tournament/advert.dart';
import 'package:licheckers/src/tournament/advert_screen.dart';
import 'package:licheckers/src/tournament/sponsor_logo.dart';
import 'package:licheckers/src/tournament/tournament_rules.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sponsor_logo_test.dart' show yellowPng;

void main() {
  final l = lookupL(const Locale('en'));
  final picture = BrandPicture(yellowPng, const [Color(0xFFFFCC00), Color(0xFF111111)], yellowPng, null, yellowPng);

  Future<void> show(WidgetTester tester, Widget page,
      {String code = 'en', Size size = const Size(360, 780), Map<String, Object> saved = const {}, List<Override> more = const []}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(saved);
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        onlineClientProvider.overrideWith((_) => throw UnimplementedError()),
        ...more,
      ],
      child: MaterialApp(
        locale: Locale(code),
        supportedLocales: supportedCodes.map(Locale.new),
        localizationsDelegates: appLocalizationsDelegates,
        theme: appTheme(Brightness.light),
        home: page,
      ),
    ));
    await tester.pumpAndSettle();
  }

  /// Opens the design page from a button and gives what came back.
  Future<Advert? Function()> open(WidgetTester tester, Advert start, {bool free = false}) async {
    Advert? back;
    await show(
      tester,
      Builder(
        builder: (c) => TextButton(
          onPressed: () async => back = await Navigator.of(c).push<Advert>(MaterialPageRoute(
              builder: (_) => AdvertScreen(start, TournamentDraft(), free: free))),
          child: const Text('open'),
        ),
      ),
      size: const Size(1100, 2600), // wide: the form and the phone side by side
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return () => back;
  }

  BoardView board(WidgetTester tester) => tester.widget(find.byType(BoardView));

  testWidgets('design: every change is seen on the real game page, with its price', (tester) async {
    final back = await open(tester, Advert());
    final use = find.widgetWithText(FilledButton, l.adUse);
    expect(tester.widget<FilledButton>(use).onPressed, isNull, reason: 'no name yet');
    expect(find.text('UGX 120,000'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, l.adName), 'Kiosk');
    await tester.pumpAndSettle();
    expect(find.text(l.presentedBy('Kiosk')), findsOneWidget);
    expect(board(tester).brand, const PieceBrand());

    await tester.tap(find.widgetWithText(ChoiceChip, l.adWords));
    await tester.pumpAndSettle();
    expect(find.text('UGX 160,000'), findsOneWidget);
    expect(board(tester).brand!.light!.words, 'Kiosk');

    await tester.enterText(find.widgetWithText(TextField, l.adWordsOn), 'WWWWWWWWWWWWWWWW');
    await tester.pumpAndSettle();
    expect(find.text(l.adTooSmall), findsWidgets);
    expect(tester.widget<FilledButton>(use).onPressed, isNull);
    await tester.tap(find.byTooltip(l.undo));
    await tester.pumpAndSettle();
    expect(board(tester).brand!.light!.words, 'Kiosk');

    await tester.tap(find.widgetWithText(ChoiceChip, l.adBrandColours));
    await tester.pumpAndSettle();
    expect(board(tester).style.tinted, isTrue);
    await tester.tap(find.widgetWithText(ChoiceChip, boardName(l, 'marble')));
    await tester.pumpAndSettle();
    expect(board(tester).theme.id, 'marble');

    await tester.tap(use);
    await tester.pumpAndSettle();
    final d = back()!;
    expect((d.a.name, d.pieces, d.boardId, d.fee), ('Kiosk', PieceSet.brand, 'marble', 160000));
  });

  testWidgets('two brands have their own fields, and a side each', (tester) async {
    final back = await open(tester, Advert()
      ..mode = SponsorMode.single
      ..a.name = 'Kiosk'
      ..a.print = PieceText.words);
    await tester.tap(find.widgetWithText(ChoiceChip, l.adTwo));
    await tester.pumpAndSettle();
    expect(find.text('UGX 280,000'), findsOneWidget);
    await tester.tap(find.text(l.adBrand2));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Kiosk'), findsNothing);
    await tester.enterText(find.widgetWithText(TextField, l.adName), 'Boda');
    await tester.tap(find.widgetWithText(ChoiceChip, l.adWords));
    await tester.pumpAndSettle();
    final b = board(tester).brand!;
    expect((b.light!.words, b.dark!.words), ('Kiosk', 'Boda'));
    await tester.tap(find.text(l.adUse));
    await tester.pumpAndSettle();
    expect(back()!.fee, 2 * (themeFeeUgx + piecesAddOnUgx));
  });

  testWidgets('the owner sees no prices', (tester) async {
    await open(tester, Advert(), free: true);
    expect(find.textContaining('UGX'), findsNothing);
    expect(find.text(l.free), findsOneWidget);
  });

  for (final code in supportedCodes) {
    testWidgets('the design page fits a very small phone in "$code"', (tester) async {
      final d = Advert()
        ..mode = SponsorMode.single
        ..a.name = 'A very long brand name!'
        ..a.picture = picture
        ..a.print = PieceText.words
        ..twoWords = true
        ..pieces = PieceSet.own
        ..wallOn = true;
      for (final ad in [d, d.copy()..mode = SponsorMode.half, d.copy()..a.print = PieceText.logo]) {
        await show(tester, AdvertScreen(ad, TournamentDraft()), code: code, size: const Size(320, 560));
        expect(tester.takeException(), isNull);
        for (final tab in [lookupL(Locale(code)).adGame, lookupL(Locale(code)).adPage]) {
          await tester.tap(find.text(tab).first);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  testWidgets('high contrast stays, also in an advertised tournament', (tester) async {
    final sponsor = Sponsor.preview(
        Advert()
          ..mode = SponsorMode.single
          ..a.name = 'Kiosk'
          ..a.print = PieceText.words
          ..pieces = PieceSet.brand,
        placeholder: '')!;
    final page = AdvertPreview(sponsor, tournament: TournamentDraft(), view: AdvertView.game, brightness: Brightness.light);
    await show(tester, page, saved: {'settings.v1': jsonEncode({'highContrast': true})});
    expect((board(tester).theme.id, board(tester).style.id), ('contrast', 'flat'));
    await tester.pumpWidget(const SizedBox());
    await show(tester, page, saved: {'settings.v1': jsonEncode({'boardTheme': 'ocean'})});
    expect((board(tester).theme.id, board(tester).style.tinted), ('timber', true));
  });

  testWidgets('the brand in the list and on the home page', (tester) async {
    OnlineTournament tour(Object? brands) => OnlineTournament.fromRow({
          'id': 'T1', 'name': 'Cup', 'variant': 'russian', 'format': 'arena', 'status': 'scheduled',
          'base_min': 3, 'inc_sec': 2, 'duration_min': 60, 'rounds': 5, 'fee_ugx': 0, 'pool_ugx': 0,
          'joined': 1, 'min_players': 2, 'max_players': 20, 'prize_percents': [100],
          'starts_at': DateTime.now().add(const Duration(hours: 1)).toIso8601String(), 'brands': brands,
        });
    for (final (brands, seen) in [
      (null, 0),
      ({'a': {'name': 'Kiosk', 'colour': '#aa2200'}, 'b': {'name': 'Boda', 'colour': 'red'}}, 1),
    ]) {
      await show(
        tester,
        const Scaffold(body: SingleChildScrollView(child: Column(children: [NextTournamentCard(), OnlineTournamentList()]))),
        more: [onlineTournamentsProvider.overrideWith((_) async => [tour(brands)])],
      );
      expect(find.text('Kiosk'), findsNWidgets(2 * seen));
      expect(find.text('Boda'), findsNWidgets(2 * seen));
      await tester.pumpWidget(const SizedBox());
    }
  });

  test('a new row from the database: words, logo, colours, board and picture', () {
    final s = Sponsor.fromRow({
      'sponsor': {
        'mode': 'single', 'nameA': 'Kiosk', 'colourA': '#aa2200', 'piecesA': true, 'wordsA': '',
        'wordsB': 'Open', 'pieceA': '#ffeecc', 'pieceB': 'nonsense', 'wall': 'x/w.png', 'board': 'marble',
      },
      'sponsor_state': 'approved',
    })!;
    expect((s.light!.words, s.dark!.words, s.board), ('', 'Open', 'marble'));
    expect((s.light!.colour, s.dark!.colour), (const Color(0xFFFFEECC), null));
    expect(s.wall, isNotNull);
  });
}
