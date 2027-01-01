import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/online/account.dart';
import 'package:licheckers/src/online/account_screen.dart';
import 'package:licheckers/src/online/leave_screens.dart';
import 'package:licheckers/src/online/profile_screen.dart';
import 'package:licheckers/src/online/wallet.dart';
import 'package:licheckers/src/theme.dart';
import 'package:licheckers/src/top_bar.dart';

/// A signed-in player (or nobody), without a server.
class _Player extends AccountNotifier {
  final Account? who;
  _Player(this.who);
  @override
  Account? build() => who;
  @override
  Future<MySecurity> security() async => const MySecurity(password: false);
}

Future<void> _show(WidgetTester tester, Widget page,
    {Account? who, bool google = false, bool offline = false, bool emails = true, String code = 'en'}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      accountProvider.overrideWith(() => _Player(who)),
      emailsReadyProvider.overrideWithValue(emails),
      googleReadyProvider.overrideWith(
          (_) async => offline ? throw Exception('no internet') : google),
      balanceProvider.overrideWith(
          (_) async => offline ? throw Exception('no internet') : 12000),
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

const _amina = Account('id', 'amina@example.com', 'amina');

void main() {
  for (final code in supportedCodes) {
    testWidgets('account pages open cleanly in "$code"', (tester) async {
      await _show(tester, const SignInScreen(), code: code);
      expect(tester.takeException(), isNull, reason: 'sign in');
      expect(find.byType(TextField), findsNWidgets(2));
      await _show(tester, const SignInScreen(), google: true, code: code);
      expect(tester.takeException(), isNull, reason: 'sign in with Google');
      await _show(tester, const ProfileScreen(), who: _amina, code: code);
      expect(tester.takeException(), isNull, reason: 'profile');
      await _show(tester, const DeleteAccountScreen(), who: _amina, code: code);
      expect(tester.takeException(), isNull, reason: 'delete account');
    });
  }

  testWidgets('without internet the account pages still open', (tester) async {
    await _show(tester, const SignInScreen(), offline: true);
    expect(tester.takeException(), isNull);
    expect(find.byType(TextField), findsNWidgets(2));
    await _show(tester, const Scaffold(body: TopBar(title: 'x')), who: _amina, offline: true);
    expect(tester.takeException(), isNull);
    await _show(tester, const ProfileScreen(), who: _amina, offline: true);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Google shows only when it is switched on in Supabase', (tester) async {
    await _show(tester, const SignInScreen());
    expect(find.text('Continue with Google'), findsNothing);
    await _show(tester, const SignInScreen(), google: true);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(
        find.descendant(of: find.byType(GoogleButton), matching: find.image(const AssetImage('assets/google/g.png'))),
        findsOneWidget);
    expect(tester.takeException(), isNull); // the picture is in the app
  });

  testWidgets('until emails work: Google in one tap, a password only for those who have one', (tester) async {
    await _show(tester, const SignInScreen(), google: true, emails: false);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('I have a password'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Forgot password?'), findsNothing, reason: 'that email would never come');
    expect(find.textContaining('New here'), findsOneWidget);
    // Google does not answer: the fields are there, nobody is locked out.
    await _show(tester, const SignInScreen(), offline: true, emails: false);
    expect(find.byType(TextField), findsNWidgets(2));
    await _show(tester, const ProfileScreen(), who: _amina, emails: false);
    expect(find.text('Change email'), findsNothing);
  });

  testWidgets('delete stays locked until you type your own name', (tester) async {
    await _show(tester, const DeleteAccountScreen(), who: _amina);
    final button = find.ancestor(
        of: find.byIcon(Icons.delete_outline), matching: find.bySubtype<FilledButton>());
    bool ready() => tester.widget<FilledButton>(button).onPressed != null;
    expect(ready(), isFalse);
    await tester.enterText(find.byType(TextField), 'someone');
    await tester.pump();
    expect(ready(), isFalse);
    await tester.enterText(find.byType(TextField), 'Amina ');
    await tester.pump();
    expect(ready(), isTrue);
  });

  testWidgets('a waiting deletion offers to keep the account', (tester) async {
    await _show(tester, const ProfileScreen(),
        who: Account('id', 'a@b.c', 'amina', deleteAfter: DateTime(2027, 1, 29)));
    expect(find.text('Keep my account'), findsOneWidget);
  });

  testWidgets('sign out asks first', (tester) async {
    await _show(tester, const ProfileScreen(), who: _amina);
    await tester.scrollUntilVisible(find.text('Sign out'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out of amina?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out of amina?'), findsNothing);
    expect(find.byType(ProfileScreen), findsOneWidget, reason: 'still signed in');
  });
}
