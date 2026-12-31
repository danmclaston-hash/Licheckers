import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:licheckers/src/friends/friends_api.dart';
import 'package:licheckers/src/friends/player_screen.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/online/account.dart';
import 'package:licheckers/src/online/leave_screens.dart';
import 'package:licheckers/src/online/picture_screen.dart';
import 'package:licheckers/src/online/profile_screen.dart';
import 'package:licheckers/src/online/security_screens.dart';
import 'package:licheckers/src/online/wallet.dart';
import 'package:licheckers/src/owner/owner_api.dart';
import 'package:licheckers/src/owner/owner_screen.dart';
import 'package:licheckers/src/screens/home.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers/src/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

/// A signed-in player whose server is this class.
class _Player extends AccountNotifier {
  final Account? who;
  final did = <String>[];
  Object? fail;
  _Player(this.who);
  void _do(String what) {
    if (fail != null) throw fail!;
    did.add(what);
  }

  @override
  Account? build() => who;
  @override
  Future<void> switchOff() async {
    _do('off');
    state = null;
  }

  @override
  Future<void> switchOn() async {
    _do('on');
    state = Account(who!.id, who!.email, who!.username);
  }

  @override
  Future<void> changePassword(String? current, String next) async {
    if (current != null && current != 'old password') throw const WrongPassword();
    _do('password $current>$next');
  }

  @override
  Future<bool> changeEmail(String current, String email) async {
    if (current != 'old password') throw const WrongPassword();
    _do('email $email');
    return false;
  }

  @override
  Future<void> reportProfile(String user, String reason) async => _do('report $user $reason');
}

class _Friends extends FriendsApi {
  final did = <String>[];
  @override
  Future<Social> load() async => Social.none;
  @override
  Future<void> ask(String user) async => did.add('ask $user');
  @override
  Future<void> block(String user, bool on) async => did.add('block $user $on');
}

class _Owner extends OwnerApi {
  final did = <String>[];
  @override
  Future<List<PictureToCheck>> pictures() async => [
        PictureToCheck.fromRow(
            {'id': 'k', 'username': 'kato', 'avatar': 'k/x.jpg', 'pictures': 2, 'names': 0})
      ];
  @override
  Future<void> answerPicture(String user, {required bool remove}) async =>
      did.add('$user $remove');
}

final _kato = PlayerCard.fromJson({
  'id': 'k', 'name': 'kato', 'avatar': 'k/x.jpg', 'since': '2026-03-02T10:00:00Z',
  'ratings': {'russian/blitz': [1712.4, false, 31], 'english/rapid': [1500, true, 2]},
  'won': 20, 'drawn': 3, 'lost': 10,
});

const _amina = Account('a', 'amina@example.com', 'amina');

Future<void> _show(WidgetTester tester, Widget page,
    {Account? who = _amina,
    _Player? player,
    List<Override> more = const [],
    String code = 'en',
    Size size = const Size(360, 740)}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      accountProvider.overrideWith(() => player ?? _Player(who)),
      balanceProvider.overrideWith((_) async => 0),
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

/// Left half red, right half blue.
Future<ui.Image> _twoColours(int w, int h) async {
  final r = ui.PictureRecorder();
  Canvas(r)
    ..drawRect(Rect.fromLTWH(0, 0, w / 2, h + .0), Paint()..color = const Color(0xFFFF0000))
    ..drawRect(Rect.fromLTWH(w / 2, 0, w / 2, h + .0), Paint()..color = const Color(0xFF0000FF));
  return r.endRecording().toImage(w, h);
}

void main() {
  for (final code in supportedCodes) {
    testWidgets('profile pages fit a small phone in "$code"', (tester) async {
      final friends = friendsApiProvider.overrideWithValue(_Friends());
      final card = playerCardProvider.overrideWith((_, _) async => _kato);
      for (final (what, page) in [
        ('profile', const ProfileScreen()),
        ('off', const SwitchOffScreen()),
        ('on', const SwitchOnScreen()),
        ('email', const ChangeEmailScreen()),
        ('password', const ChangePasswordScreen()),
        ('new password', const ChangePasswordScreen(fromEmail: true)),
        ('player', const PlayerScreen(id: 'k')),
      ]) {
        await _show(tester, page, code: code, more: [friends, card]);
        expect(tester.takeException(), isNull, reason: what);
      }
      final picture = (await tester.runAsync(() => _twoColours(300, 200)))!;
      await _show(tester, CropPictureScreen(picture: picture), code: code);
      expect(tester.takeException(), isNull, reason: 'crop');
      await _show(tester, const SizedBox());
    });
  }

  testWidgets('a big photo is made small, square, and free of hidden data', (tester) async {
    await tester.runAsync(() async {
      final photo = await _twoColours(3000, 1500);
      final png = (await photo.toByteData(format: ui.ImageByteFormat.png))!;
      final opened = await openPicture(png.buffer.asUint8List());
      expect((opened.width, opened.height), (1280, 640));
      final jpg = await cutPicture(opened, const Rect.fromLTWH(320, 0, 640, 640));
      expect(jpg.length, lessThan(100 * 1024)); // the store refuses more
      final out = img.decodeJpg(jpg)!;
      expect((out.width, out.height), (pictureSize, pictureSize));
      expect(out.getPixel(20, 128).r, greaterThan(200));
      expect(out.getPixel(235, 128).b, greaterThan(200));
      expect(out.exif.isEmpty, isTrue);
      await expectLater(openPicture(Uint8List.fromList([1, 2, 3])), throwsA(anything));
    });
  });

  testWidgets('the crop page starts in the middle and follows the finger', (tester) async {
    final picture = (await tester.runAsync(() => _twoColours(800, 400)))!;
    Uint8List? jpg;
    await _show(tester, Builder(builder: (context) => TextButton(
        onPressed: () async => jpg = await Navigator.of(context).push(
            MaterialPageRoute<Uint8List>(builder: (_) => CropPictureScreen(picture: picture))),
        child: const Text('go'))));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    // Pull far to the right: the red side fills the window.
    await tester.drag(find.byType(InteractiveViewer), const Offset(500, 0));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();
    final out = img.decodeJpg(jpg!)!;
    expect(out.getPixel(20, 128).r, greaterThan(200));
    expect(out.getPixel(235, 128).r, greaterThan(200));
  });

  testWidgets('switching off, and the reason when it cannot', (tester) async {
    final p = _Player(_amina)
      ..fail = const PostgrestException(message: 'leave your tournaments first');
    await _show(tester, const SwitchOffScreen(), player: p);
    await tester.tap(find.text('Deactivate now'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    p.fail = null;
    await tester.tap(find.text('Deactivate now'));
    await tester.pumpAndSettle();
    expect(p.did, ['off']);
    expect(find.textContaining('Sign in any time'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 9));
  });

  testWidgets('an account that is off sees one page, until it is on', (tester) async {
    final p = _Player(const Account('a', 'x@y.z', 'amina', off: true));
    await _show(tester, const HomeScreen(), player: p);
    expect(find.byType(SwitchOnScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await tester.tap(find.text('Activate my account'));
    await tester.pumpAndSettle();
    expect(p.did, ['on']);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('after "forgot password" the app asks for the new one', (tester) async {
    final p = _Player(_amina);
    await _show(tester, const HomeScreen(),
        player: p, more: [newPasswordProvider.overrideWith((_) => true)]);
    expect(find.byType(TextField), findsOneWidget, reason: 'not the forgotten one');
    await tester.enterText(find.byType(TextField), 'short');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(p.did, isEmpty);
    await tester.enterText(find.byType(TextField), 'long enough');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(p.did, ['password null>long enough']);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a new email or password needs the password of now', (tester) async {
    final p = _Player(_amina);
    await _show(tester, const ChangePasswordScreen(), player: p);
    await tester.enterText(find.byType(TextField).first, 'a guess');
    await tester.enterText(find.byType(TextField).last, 'long enough');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('not your password'), findsOneWidget);
    expect(p.did, isEmpty);

    final q = _Player(_amina);
    await _show(tester, const ChangeEmailScreen(), player: q);
    await tester.enterText(find.byType(TextField).first, 'new@example.com');
    await tester.enterText(find.byType(TextField).last, 'old password');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(q.did, ['email new@example.com']);
    expect(find.textContaining('We sent an email to new@example.com'), findsOneWidget);
  });

  testWidgets('a player with only Google can add a password', (tester) async {
    await _show(tester, const ProfileScreen(),
        who: const Account('a', 'x@gmail.com', 'amina', hasPassword: false),
        size: const Size(400, 2400));
    expect(find.text('Change email'), findsNothing);
    expect(find.text('Choose a password'), findsOneWidget);
  });

  testWidgets('the page of a player: results, friend, report', (tester) async {
    final p = _Player(_amina), f = _Friends();
    await _show(tester, const PlayerScreen(id: 'k'), player: p, size: const Size(400, 1400), more: [
      friendsApiProvider.overrideWithValue(f),
      playerCardProvider.overrideWith((_, id) async => id == 'k' ? _kato : null),
    ]);
    expect(find.text('Russian · Blitz'), findsOneWidget);
    expect(find.text('1712'), findsOneWidget);
    expect(find.text('1500?'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.person_add_alt_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report this picture'));
    await tester.pumpAndSettle();
    expect(f.did, ['ask k']);
    expect(p.did, ['report k picture']);

    await _show(tester, const PlayerScreen(id: 'gone'),
        more: [playerCardProvider.overrideWith((_, _) async => null)]);
    expect(find.text('This player is not here now.'), findsOneWidget);
  });

  testWidgets('the owner removes a picture', (tester) async {
    final o = _Owner();
    await _show(tester, const OwnerScreen(), more: [
      ownerApiProvider.overrideWithValue(o),
      ownerOverviewProvider.overrideWith((_) => throw StateError('not needed')),
    ]);
    await tester.ensureVisible(find.text('Pictures'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pictures'));
    await tester.pumpAndSettle();
    expect(find.text('Picture reported: 2'), findsOneWidget);
    await tester.tap(find.text('Remove picture'));
    await tester.pumpAndSettle();
    expect(o.did, ['k true']);
  });
}
