import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/src/i18n.dart';
import 'package:licheckers/src/online/client.dart';
import 'package:licheckers/src/online/online_game.dart';
import 'package:licheckers/src/online/speech.dart';
import 'package:licheckers/src/online/voice.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Client extends OnlineClient {
  final sent = <Map<String, Object?>>[];
  _Client() : super(server: Uri.parse('ws://x'), token: ({renew = false}) => null, guestId: 'g') {
    me = const Me('u1', 'Amina', false);
    link = Link.online;
  }
  @override
  void send(Map<String, Object?> m) => sent.add(m);
}

class _Speaker implements LiveSpeaker {
  final heard = <Float32List>[];
  @override
  void start() {}
  @override
  void play(Float32List sound) => heard.add(sound);
  @override
  void stop() {}
}

class _Mic implements VoiceRecorder {
  bool ok = true;
  int recording = 0;

  /// The sound that the person makes, and how long the microphone takes to open.
  StreamController<Uint8List>? sound;
  Duration slow = Duration.zero;
  @override
  Future<Stream<Uint8List>> live() async {
    if (slow > Duration.zero) await Future<void>.delayed(slow);
    recording++;
    return (sound = StreamController()).stream;
  }

  /// [ms] of a voice.
  void speak(int ms) => sound!.add(Int16List.fromList([
        for (var i = 0; i < micRate * ms ~/ 1000; i++) (sin(i / 9) * 9000).round()
      ]).buffer.asUint8List());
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

GameSnapshot _snap(List<bool>? voice, List<bool> live) => GameSnapshot(
    id: 'g1', variant: 'english',
    white: const PlayerInfo('u1', 'Amina'), black: const PlayerInfo('u2', 'Kato'),
    baseMin: 5, incSec: 3, rated: false, moves: const [], clock: const [300000, 300000],
    sentAt: 0, clockRunning: false, voice: voice, live: live);

void main() {
  late _Client client;
  late _Mic mic;
  late _Speaker speaker;
  late List<Uint8List> played;

  Future<OnlineGame> show(WidgetTester tester, List<bool>? voice,
      {Map<String, Object> saved = const {}, List<bool> live = const [false, false], String code = 'en'}) async {
    SharedPreferences.setMockInitialValues(saved);
    final prefs = await SharedPreferences.getInstance();
    client = _Client();
    mic = _Mic();
    speaker = _Speaker();
    played = [];
    final g = OnlineGame(client, _snap(voice, live));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        voiceRecorderProvider.overrideWithValue(mic),
        liveSpeakerProvider.overrideWithValue(speaker),
        voicePlayerProvider.overrideWithValue((c) async => played.add(c)),
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedCodes.map(Locale.new),
        locale: Locale(code),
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
    expect(client.sent.single, {'t': Msg.voiceAllow, 'game': 'g1', 'on': true, 'live': true});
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

  const both = [true, true];
  Map<String, Object> mode(VoiceMode m) =>
      {'settings.v1': jsonEncode({'voiceMode': m.name})};
  Iterable<Map<String, Object?>> pieces() => client.sent.where((m) => m['t'] == Msg.voiceLive);

  testWidgets('live: heard while the button is held, mute when it is let go', (tester) async {
    await show(tester, both, live: both);
    final button = tester.getSemantics(find.bySemanticsLabel('Hold to talk'));
    expect(button.rect.height, lessThan(80), reason: 'not the whole page');
    final hold = await tester.startGesture(tester.getCenter(find.text('Hold to talk')));
    await tester.pump();
    expect(find.text('You are live. Let go to mute.'), findsOneWidget);
    mic.speak(450);
    await tester.pump();
    expect(pieces(), hasLength(2), reason: 'sent before the button is let go');
    await hold.up();
    await tester.pumpAndSettle();
    expect(pieces(), hasLength(3), reason: 'the end of the last word too');
    expect(mic.recording, 0);
    expect(find.text('Hold to talk'), findsOneWidget);
    expect(client.sent.any((m) => m['t'] == Msg.voiceClip), isFalse);
    expect(decodeSpeech(base64Decode(pieces().first['data']! as String)), hasLength(pieceSamples));
  });

  testWidgets('let go before the microphone is open: it does not stay on', (tester) async {
    await show(tester, both, live: both);
    mic.slow = const Duration(milliseconds: 300);
    final hold = await tester.startGesture(tester.getCenter(find.text('Hold to talk')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('One moment…'), findsOneWidget);
    await hold.up();
    await tester.pump(const Duration(milliseconds: 500));
    expect(mic.recording, 0);
    expect(find.text('Hold to talk'), findsOneWidget);
  });

  testWidgets('open conversation: tap to speak, tap to mute, and another app mutes', (tester) async {
    final g = await show(tester, both, live: both, saved: mode(VoiceMode.open));
    await tester.tap(find.text('You are muted. Tap to speak'));
    await tester.pump();
    expect(find.text('Microphone on. Tap to mute'), findsOneWidget);
    mic.speak(400);
    await tester.pump();
    expect(pieces(), hasLength(2));
    await tester.tap(find.text('Microphone on. Tap to mute'));
    await tester.pump();
    expect(mic.recording, 0);

    await tester.tap(find.text('You are muted. Tap to speak'));
    await tester.pump();
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(mic.recording, 0, reason: 'nobody is heard without knowing it');
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();

    // The other player stops the talk: the microphone closes.
    await tester.tap(find.text('You are muted. Tap to speak'));
    await tester.pump();
    expect(mic.recording, 1);
    g.handle({'t': Msg.voiceState, 'on': [true, false], 'live': [true, false]});
    await tester.pump();
    expect(mic.recording, 0);
  });

  testWidgets('live sound is played at once; the other player can be muted', (tester) async {
    final g = await show(tester, both, live: both);
    final piece = {'t': Msg.voiceLive, 'data': base64Encode(encodeSpeech(Int16List(pieceSamples)))};
    g.handle(piece);
    await tester.pump();
    expect(speaker.heard, hasLength(1));
    expect(find.text('Kato is talking'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Hold to talk'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hear Kato'));
    await tester.pumpAndSettle();
    g.handle(piece);
    expect(speaker.heard, hasLength(1));
  });

  testWidgets('choose a way to talk; it is kept for the next game', (tester) async {
    await show(tester, both, live: both);
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    expect(find.textContaining('hears you at once while you hold'), findsOneWidget);
    await tester.tap(find.text('Open conversation'));
    await tester.pumpAndSettle();
    expect(find.text('You are muted. Tap to speak'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('settings.v1'), contains('"voiceMode":"open"'));
  });

  testWidgets('an old app on the other side: the radio call', (tester) async {
    await show(tester, both, live: [true, false]);
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot play live sound yet'), findsOneWidget);
  });

  testWidgets('a full server: the microphone closes, and the radio call is there', (tester) async {
    final g = await show(tester, both, live: both, saved: mode(VoiceMode.open));
    await tester.tap(find.text('You are muted. Tap to speak'));
    await tester.pump();
    g.handle({'t': Msg.error, 'for': Msg.voiceLive, 'code': ErrorCode.voiceFull});
    await tester.pumpAndSettle();
    expect(mic.recording, 0);
    expect(find.text('Hold to talk'), findsOneWidget, reason: 'the radio call');
  });

  for (final code in supportedCodes) {
    testWidgets('the choices fit a very small phone in "$code"', (tester) async {
      tester.view.physicalSize = const Size(320, 560);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await show(tester, both, live: [true, false], code: code);
      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  test('kinds of sound', () {
    expect(audioType(Uint8List.fromList([0x1A, 0x45, 0xDF, 0xA3, 0])), 'audio/webm');
    expect(audioType(Uint8List.fromList([0, 0, 0, 32, 0x66, 0x74, 0x79, 0x70])), 'audio/mp4');
    expect(audioType(Uint8List(0)), 'audio/aac');
  });
}
