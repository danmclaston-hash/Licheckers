import 'dart:async';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/l10n/app_localizations.dart';
import 'package:licheckers/main.dart';
import 'package:licheckers/src/fonts.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers/src/tournament/create_tournament_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opens every main screen in every language on a phone-sized screen.
/// Any text that does not fit (overflow) or any crash makes the test fail,
/// so long French or Swahili words are caught before users see them.
Future<Widget> appIn(String code) async {
  SharedPreferences.setMockInitialValues({
    'settings.v1': jsonEncode({'locale': code}),
  });
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const LicheckersApp(),
  );
}

void main() {
  for (final code in supportedCodes) {
    testWidgets('every screen opens cleanly in "$code"', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      // Load any extra font (Arabic) first, so it cannot finish late.
      await tester.runAsync(() => ensureFontsFor(code));
      await tester.pumpWidget(await appIn(code));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Play screen');
      final l = lookupL(Locale(code));
      expect(find.text(l.navPlay), findsWidgets);
      expect(find.text(l.quickEasy), findsOneWidget);

      // Arabic must read right-to-left.
      final dir = Directionality.of(tester.element(find.text(l.quickEasy)));
      expect(dir, code == 'ar' ? TextDirection.rtl : TextDirection.ltr);

      // A two-player game with a 5+3 clock: board, clocks and move strip.
      await tester.tap(find.text('5+3'));
      await tester.pumpAndSettle();
      expect(find.text('5:00'), findsNWidgets(2));
      expect(find.text(l.noMovesYet), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'game screen');
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      // Custom game page: every choice by hand, including the clock.
      await tester.tap(find.text(l.customTile));
      await tester.pumpAndSettle();
      expect(find.text(l.customTitle), findsOneWidget);
      expect(find.text(l.opponent), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -400));
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull, reason: 'custom page');
      }
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      for (var tab = 1; tab < 4; tab++) {
        await tester.tap(find.byType(NavigationDestination).at(tab));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'tab $tab');
        if (tab == 3) expect(find.text(l.language), findsOneWidget);
        for (var i = 0; i < 8; i++) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
          await tester.pump(const Duration(milliseconds: 50));
          expect(tester.takeException(), isNull, reason: 'tab $tab, scrolling');
        }
        // Back to the top, so the next step finds its buttons.
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 6000));
        await tester.pumpAndSettle();
        if (tab != 3) continue;
        // Every page behind the settings menu.
        for (final title in [
          l.appearance, l.boardAndPieces, l.language, l.playing, l.sounds,
          l.rulesOfVariants, l.accessibility, l.privacy, l.about,
        ]) {
          await tester.scrollUntilVisible(find.text(title), 200,
              scrollable: find.byType(Scrollable).first);
          await tester.pumpAndSettle();
          await tester.tap(find.text(title));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'settings: $title');
          await tester.drag(find.byType(Scrollable).last, const Offset(0, -900));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'settings: $title, scrolled');
          tester.state<NavigatorState>(find.byType(Navigator).first).pop();
          await tester.pumpAndSettle();
        }
      }

      // The create form, scrolled all the way down.
      unawaited(tester.state<NavigatorState>(find.byType(Navigator).first).push(
          MaterialPageRoute<void>(builder: (_) => const CreateTournamentScreen())));
      await tester.pumpAndSettle();
      expect(find.text(l.createTitle), findsOneWidget);
      for (var i = 0; i < 12; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull, reason: 'create form, scrolling');
      }
      await tester.pumpAndSettle();
    });
  }
}
