import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:licheckers/src/friends/friends_api.dart';
import 'package:licheckers/src/friends/player_screen.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/online/account.dart';
import 'package:licheckers/src/online/leaked.dart';
import 'package:licheckers/src/online/leave_screens.dart';
import 'package:licheckers/src/online/picture_screen.dart';
import 'package:licheckers/src/online/profile_screen.dart';
import 'package:licheckers/src/online/prove.dart';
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

  MySecurity secure = const MySecurity(password: true, fresh: true);
  @override
  Future<MySecurity> security() async => secure;
  @override
  Future<void> provePassword(String password) async {
    if (password != 'old password') throw const WrongPassword();
    _do('proved');
  }

  @override
  Future<void> proveWithGoogle() async => _do('proved with Google');
  @override
  Future<void> signOutDevice(String id) async {
    _do('out $id');
    secure = MySecurity(password: true, devices: [for (final d in secure.devices) if (d.id != id) d]);
  }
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
      googleReadyProvider.overrideWith((_) async => true),
      leakCheckProvider.overrideWithValue((p) async => p == 'password123'),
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
        ('devices', const DevicesScreen()),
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

  testWidgets('the old password is always asked when there is one, also with Google', (tester) async {
    // Google made the account; the password came later. The server knows it.
    final p = _Player(_amina)..secure = const MySecurity(password: true, fresh: false);
    await _show(tester, const ChangePasswordScreen(), player: p);
    expect(find.text('Your password now'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'old password');
    await tester.enterText(find.byType(TextField).last, 'password123');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Thieves know this password'), findsOneWidget);
    expect(p.did, isEmpty);
    await tester.enterText(find.byType(TextField).last, 'boda stage 7');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(p.did, ['password old password>boda stage 7']);
  });

  testWidgets('no answer from the server: no form, and never a guess', (tester) async {
    await _show(tester, const ChangePasswordScreen(),
        more: [mySecurityProvider.overrideWith((_) async => throw Exception('no internet'))]);
    expect(find.byType(TextField), findsNothing);
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });

  testWidgets('the first password of a Google account: Google shows who it is', (tester) async {
    final p = _Player(_amina)..secure = const MySecurity(password: false, fresh: false);
    await _show(tester, const ChangePasswordScreen(), player: p);
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'boda stage 7');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Is it you?'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10)); // no
    await tester.pumpAndSettle();
    expect(p.did, isEmpty);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(p.did, ['proved with Google', 'password null>boda stage 7']);
  });

  testWidgets('the database asks for a proof: once, then the work goes on', (tester) async {
    final p = _Player(_amina);
    var tries = 0;
    int? answer;
    await _show(
      tester,
      Consumer(
        builder: (c, ref, _) => TextButton(
          onPressed: () async => answer = await withProof(c, ref, () async {
            if (tries++ == 0) throw const PostgrestException(message: 'prove it is you');
            return 7;
          }),
          child: const Text('go'),
        ),
      ),
      player: p,
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'a guess');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('not your password'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'old password');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(p.did, ['proved']);
    expect((tries, answer), (2, 7));
  });

  testWidgets('the devices: what they are, and a button for each', (tester) async {
    final now = DateTime.now();
    final p = _Player(_amina)
      ..secure = MySecurity(password: true, devices: [
        SignedInDevice('1', 'Dart/3.14 (dart:io)', now, here: true),
        SignedInDevice('2', 'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0 Mobile Safari/537.36', now),
        SignedInDevice('3', 'Mozilla/5.0 (Windows NT 10.0) AppleWebKit/537.36 Chrome/143 Safari/537.36 Edg/143', now),
        SignedInDevice('4', 'curl/8', now),
      ], events: [(kind: 'password_changed', at: now)]);
    await _show(tester, const DevicesScreen(), player: p, size: const Size(360, 1200));
    for (final t in ['Licheckers app', 'This device', 'Chrome, Android', 'Edge, Windows', 'Unknown device', 'Password changed']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    expect(find.text('Sign out'), findsNWidgets(3), reason: 'not for this device');
    await tester.tap(find.text('Sign out').first);
    await tester.pumpAndSettle();
    expect(p.did, ['out 2']);
    expect(find.text('Chrome, Android'), findsNothing);
  });

  testWidgets('the owner pages ask once a day, and say why', (tester) async {
    final p = _Player(_amina);
    var tries = 0;
    await _show(tester, const OwnerScreen(), player: p, more: [
      ownerOverviewProvider.overrideWith((_) async =>
          tries++ == 0 ? throw const PostgrestException(message: 'prove it is you') : throw StateError('later')),
    ]);
    expect(find.textContaining('once a day'), findsOneWidget);
    await tester.tap(find.text('It is me'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(p.did, ['proved with Google']);
    expect(tries, 2);
  });

  test('the leak check sends 5 signs, and a silent list stops nobody', () async {
    Uri? asked;
    final list = MockClient((r) async {
      asked = r.url;
      return http.Response('0018A45C4D1DEF81644B54AB7F969B88D65:1\r\n1E4C9B93F3F0682250B6CF8331B7EE68FD8:9', 200);
    });
    expect(await isLeaked('password', client: list), isTrue);
    expect(asked!.path, '/range/5BAA6');
    expect(await isLeaked('boda stage 7', client: list), isFalse);
    expect(await isLeaked('password', client: MockClient((_) async => throw Exception('offline'))), isFalse);
    expect(await isLeaked('password', client: MockClient((_) async => http.Response('', 503))), isFalse);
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
