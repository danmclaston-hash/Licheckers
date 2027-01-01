import 'dart:math';
import 'dart:typed_data';

/// Live speech, small enough for a mobile data bundle.
///
/// The microphone gives 16,000 samples a second. They become 12,000 (clear
/// speech) and then 4 bits each (IMA ADPCM, an open standard). That is about
/// 6 KB a second. Every piece can be played on its own, so a lost one is only
/// a short gap.
const micRate = 16000, speechRate = 12000;

/// One piece of live speech.
const pieceTime = Duration(milliseconds: 200);
const pieceSamples = 2400;

const _steps = [
  7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31, 34, 37, 41, 45, 50, 55, 60, 66, 73, 80, //
  88, 97, 107, 118, 130, 143, 157, 173, 190, 209, 230, 253, 279, 307, 337, 371, 408, 449, 494, 544, 598,
  658, 724, 796, 876, 963, 1060, 1166, 1282, 1411, 1552, 1707, 1878, 2066, 2272, 2499, 2749, 3024, 3327,
  3660, 4026, 4428, 4871, 5358, 5894, 6484, 7132, 7845, 8630, 9493, 10442, 11487, 12635, 13899, 15289,
  16818, 18500, 20350, 22385, 24623, 27086, 29794, 32767,
];
const _turn = [-1, -1, -1, -1, 2, 4, 6, 8];

/// The state that the two sides of ADPCM keep in step.
class _Adpcm {
  int value, index;
  _Adpcm(this.value, this.index);

  int decode(int code) {
    final step = _steps[index];
    var d = step >> 3;
    if (code & 4 != 0) d += step;
    if (code & 2 != 0) d += step >> 1;
    if (code & 1 != 0) d += step >> 2;
    value = (code & 8 != 0 ? value - d : value + d).clamp(-32768, 32767);
    index = (index + _turn[code & 7]).clamp(0, 88);
    return value;
  }

  int encode(int sample) {
    var step = _steps[index], d = sample - value, code = 0;
    if (d < 0) {
      code = 8;
      d = -d;
    }
    for (var bit = 4; bit > 0; bit >>= 1, step >>= 1) {
      if (d >= step) {
        code |= bit;
        d -= step;
      }
    }
    decode(code);
    return code;
  }
}

/// Samples to bytes: 3 bytes with the state at the start, then 2 samples in
/// each byte.
Uint8List encodeSpeech(Int16List samples, {int index = 0}) {
  final a = _Adpcm(samples.isEmpty ? 0 : samples.first, index);
  final out = Uint8List(3 + (samples.length + 1) ~/ 2);
  out.buffer.asByteData().setInt16(0, a.value, Endian.little);
  out[2] = a.index;
  for (var i = 0; i < samples.length; i++) {
    final code = a.encode(samples[i]);
    out[3 + i ~/ 2] |= i.isEven ? code : code << 4;
  }
  return out;
}

/// The sound of one piece, from -1 to 1. Null: these bytes are not speech.
Float32List? decodeSpeech(Uint8List bytes) {
  if (bytes.length < 4 || bytes[2] > 88) return null;
  final a = _Adpcm(ByteData.sublistView(bytes).getInt16(0, Endian.little), bytes[2]);
  final out = Float32List((bytes.length - 3) * 2);
  for (var i = 0; i < out.length; i++) {
    final b = bytes[3 + i ~/ 2];
    out[i] = a.decode(i.isEven ? b & 15 : b >> 4) / 32768;
  }
  return out;
}

/// Turns the sound of the microphone into pieces to send.
class SpeechSender {
  final void Function(Uint8List piece) send;

  /// Send nothing while the person is silent (an open microphone).
  final bool skipSilence;
  SpeechSender(this.send, {this.skipSilence = false});

  final _piece = Int16List(pieceSamples);
  int _filled = 0;

  // 16,000 to 12,000: one step is 4/3 of a sample. [_a] and [_b] are the last
  // two samples after a soft filter, [_x] the three before it.
  int? _odd;
  int _at = 0; // in thirds of a sample
  double _a = 0, _b = 0;
  final _x = [0, 0, 0];

  // Silence follows the noise of the room, so a fan does not count as speech.
  double _room = 200;
  int _tail = 0;

  /// 16-bit samples, in parts of any length.
  void add(Uint8List bytes) {
    for (final byte in bytes) {
      final low = _odd;
      if (low == null) {
        _odd = byte;
        continue;
      }
      _odd = null;
      _sample((byte << 8 | low).toSigned(16));
    }
  }

  void _sample(int s) {
    _x
      ..[0] = _x[1]
      ..[1] = _x[2]
      ..[2] = s;
    _a = _b;
    _b = (_x[0] + 2 * _x[1] + _x[2]) / 4;
    // The next output lies at _at between the samples a (0) and b (1).
    if (_at < 3) {
      _piece[_filled++] = (_a + (_b - _a) * _at / 3).round();
      _at += 3 * micRate ~/ speechRate;
      if (_filled == pieceSamples) flush();
    }
    _at -= 3;
  }

  /// Sends what is there (the last word when the person lets go).
  void flush() {
    if (_filled == 0) return;
    final part = Int16List.sublistView(_piece, 0, _filled);
    _filled = 0;
    if (skipSilence && !_speaks(part)) return;
    send(encodeSpeech(part, index: 40));
  }

  bool _speaks(Int16List part) {
    var sum = 0.0;
    for (final s in part) {
      sum += s * s;
    }
    final loud = sqrt(sum / part.length);
    _room = loud < _room ? loud * .5 + _room * .5 : min(_room * 1.02 + 1, 1500);
    if (loud > max(250, _room * 2.5)) _tail = 4; // the end of a word is soft
    return _tail-- > 0;
  }
}
