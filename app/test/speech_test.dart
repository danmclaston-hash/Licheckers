import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/src/online/speech.dart';
import 'package:licheckers_shared/licheckers_shared.dart';

/// A tone as the microphone gives it.
Uint8List tone(double hz, double loud, int ms) => Int16List.fromList([
      for (var i = 0; i < micRate * ms ~/ 1000; i++) (sin(2 * pi * hz * i / micRate) * loud * 32767).round()
    ]).buffer.asUint8List();

double strength(Iterable<double> x, double hz) {
  var a = 0.0, b = 0.0, n = 0;
  for (final s in x) {
    a += s * sin(2 * pi * hz * n / speechRate);
    b += s * cos(2 * pi * hz * n / speechRate);
    n++;
  }
  return 2 * sqrt(a * a + b * b) / n;
}

void main() {
  for (final hz in [200.0, 700.0, 2500.0]) {
    test('a tone of $hz Hz arrives as the same tone', () {
      final out = <double>[];
      var pieces = 0;
      final s = SpeechSender((p) {
        pieces++;
        out.addAll(decodeSpeech(p)!);
      });
      final sound = tone(hz, .5, 1000);
      for (var i = 0; i < sound.length; i += 333) {
        s.add(Uint8List.sublistView(sound, i, min(i + 333, sound.length))); // odd parts too
      }
      s.flush();
      expect(out.length, closeTo(speechRate, 4));
      expect(pieces, 5);
      expect(strength(out, hz), closeTo(.5, hz > 2000 ? .15 : .04));
      // What is not the tone is much weaker.
      final all = sqrt(out.fold(0.0, (a, x) => a + x * x) / out.length), clean = strength(out, hz) / sqrt2;
      expect(sqrt(max(0, all * all - clean * clean)), lessThan(clean / (hz > 2000 ? 6 : 15)));
    });
  }

  test('one piece fits in a message, and a second is about 8 KB', () {
    final p = encodeSpeech(Int16List(pieceSamples));
    expect(p.length, 1203);
    expect((p.length / 3).ceil() * 4, lessThan(maxLivePiece));
  });

  test('strange bytes are refused, loud sound does not overflow', () {
    expect(decodeSpeech(Uint8List(0)), isNull);
    expect(decodeSpeech(Uint8List.fromList([0, 0, 200, 1])), isNull);
    final loud = Int16List.fromList([for (var i = 0; i < 400; i++) i.isEven ? 32767 : -32768]);
    expect(decodeSpeech(encodeSpeech(loud))!.every((x) => x >= -1 && x <= 1), isTrue);
  });

  test('an open microphone sends speech, not the silence or a fan', () {
    var sent = 0;
    final s = SpeechSender((_) => sent++, skipSilence: true);
    s.add(tone(120, .01, 5000)); // a fan
    final fan = sent;
    expect(fan, lessThan(6));
    s.add(tone(300, .2, 1000)); // a voice
    expect(sent - fan, inInclusiveRange(5, 6));
    s.add(tone(120, .01, 5000));
    expect(sent - fan, lessThan(10));
  });
}
