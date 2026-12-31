import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/online/client.dart';
import 'package:licheckers/src/online/online_game.dart';
import 'package:licheckers/src/online/voice.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Client extends OnlineClient {
  final sent = <Map<String, Object?>>[];
  _Client() : super(server: Uri.parse('ws://x'), token: () => null, guestId: 'g') {
    me = const Me('u1', 'Amina', false);
  }
  @override
  void send(Map<String, Object?> m) => sent.add(m);
}

class _Mic implements VoiceRecorder {
  bool ok = true;
  int recording = 0;
  @override
  Future<bool> allowed() async => ok;
  @override
  Future<void> start() async => recording++;
  @override
  Future<Uint8List?> stop() async {
    recording--;
    return Uint8List.fromList([1, 2, 3]);
  }
  @override
  Future<void> cancel() async => recording--;
  @override
  void dispose() {}
}

GameSnapshot _snap(List<bool>? voice) => GameSnapshot(
    id: 'g1', variant: 'english',
    white: const PlayerInfo('u1', 'Amina'), black: const PlayerInfo('u2', 'Kato'),
    baseMin: 5, incSec: 3, rated: false, moves: const [], clock: const [300000, 300000],
    sentAt: 0, clockRunning: false, voice: voice);

void main() {
  late _Client client;
  late _Mic mic;
  late List<Uint8List> played;

  Future<OnlineGame> show(WidgetTester tester, List<bool>? voice,
      {Map<String, Object> saved = const {}}) async {
    SharedPreferences.setMockInitialValues(saved);
    final prefs = await SharedPreferences.getInstance();
    client = _Client();
    mic = _Mic();
    played = [];
    final g = OnlineGame(client, _snap(voice));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        voiceRecorderProvider.overrideWithValue(mic),
        voicePlayerProvider.overrideWithValue((c) async => played.add(c)),
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedCodes.map(Locale.new),
        locale: const Locale('en'),
        home: Scaffold(
            body: ListenableBuilder(listenable: g, builder: (_, _) => VoiceBar(game: g))),
      ),
    ));
    await tester.pumpAndSettle();
    return g;
  }

  testWidgets('strangers, and players who turned it off, see nothing', (tester) async {
    await show(tester, null);
    expect(find.byType(Text), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await show(tester, [false, true], saved: {'settings.v1': jsonEncode({'voice': false})});
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('both must say yes; a blocked microphone is explained', (tester) async {
    final g = await show(tester, [false, false]);
    mic.ok = false;
    await tester.tap(find.text('Talk by voice'));
    await tester.pumpAndSettle();
    expect(client.sent, isEmpty);
    expect(find.textContaining('microphone is blocked'), findsOneWidget);
    mic.ok = true;
    await tester.tap(find.text('Talk by voice'));
    await tester.pumpAndSettle();
    expect(client.sent.single, {'t': Msg.voiceAllow, 'game': 'g1', 'on': true});
    g.handle({'t': Msg.voiceState, 'on': [true, false]});
    await tester.pump();
    expect(find.text('Waiting until Kato says yes to voice'), findsOneWidget);
    g.handle({'t': Msg.voiceState, 'on': [false, true]});
    await tester.pump();
    expect(find.text('Kato wants to talk by voice'), findsOneWidget);
    await tester.tap(find.byType(TextButton));
    await tester.pump();
    expect(client.sent.last['on'], false);
    expect(find.text('Kato wants to talk by voice'), findsNothing);
  });

  testWidgets('hold and let go sends; a tap starts and the next tap sends', (tester) async {
    await show(tester, [true, true]);
    final hold = await tester.startGesture(tester.getCenter(find.text('Hold to talk')));
    await tester.pump();
    expect(find.text('Speak. Let go to send.'), findsOneWidget);
    expect(mic.recording, 1);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
    await hold.up();
    await tester.pumpAndSettle();
    expect(client.sent.single['t'], Msg.voiceClip);
    expect(client.sent.single['data'], base64Encode([1, 2, 3]));
    expect(client.sent.single['ms'], greaterThan(350));

    await tester.tap(find.text('Hold to talk'));
    await tester.pump();
    expect(find.text('Speak. Let go to send.'), findsOneWidget, reason: 'still recording');
    await tester.tap(find.text('Speak. Let go to send.'));
    await tester.pumpAndSettle();
    expect(client.sent.length, 2);

    // Nobody has to remember to stop: 15 seconds, then it is sent.
    await tester.tap(find.text('Hold to talk'));
    await tester.pump(const Duration(seconds: 16));
    await tester.pumpAndSettle();
    expect(client.sent.length, 3);
    expect(mic.recording, 0);
  });

  testWidgets('a clip from the opponent is played; leaving stops the microphone', (tester) async {
    final g = await show(tester, [true, true]);
    g.handle({'t': Msg.voiceClip, 'ms': 900, 'data': base64Encode([9, 9])});
    await tester.pumpAndSettle();
    expect(played.single, [9, 9]);
    await tester.tap(find.text('Hold to talk'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(mic.recording, 0);
  });

  test('kinds of sound', () {
    expect(audioType(Uint8List.fromList([0x1A, 0x45, 0xDF, 0xA3, 0])), 'audio/webm');
    expect(audioType(Uint8List.fromList([0, 0, 0, 32, 0x66, 0x74, 0x79, 0x70])), 'audio/mp4');
    expect(audioType(Uint8List(0)), 'audio/aac');
  });
}
