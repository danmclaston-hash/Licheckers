import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'game_controller.dart';

/// Plays the short game sounds and a small vibration on phones.
/// Sounds are made by tools/sounds/make_sounds.py (about 70 KB in total).
class Sounds {
  Sounds._();
  static final instance = Sounds._();

  /// The two switches in Settings (copied in by the app).
  bool sound = true, vibration = true;

  /// What the pieces are made of in the place where you play (see Place):
  /// cap, wood or stone. null = the usual sounds.
  String? material;

  final Map<String, Future<AudioPlayer>> _players = {};

  static const _files = {
    GameSound.move: 'sounds/move.wav',
    GameSound.capture: 'sounds/capture.wav',
    GameSound.king: 'sounds/king.wav',
    GameSound.lowTime: 'sounds/lowtime.wav',
    GameSound.end: 'sounds/end.wav',
  };

  String _file(GameSound s) => switch (s) {
        GameSound.move || GameSound.capture when material != null =>
          'sounds/${s.name}_$material.wav',
        _ => _files[s]!,
      };

  /// Each sound is loaded once and kept ready, so a move sounds at once
  /// instead of after the file is read again.
  Future<AudioPlayer> _player(String file) => _players.putIfAbsent(file, () async {
        final p = AudioPlayer();
        await p.setReleaseMode(ReleaseMode.stop);
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
          // Android has a faster mode made for short game sounds.
          await p.setPlayerMode(PlayerMode.lowLatency);
        }
        await p.setVolume(.8);
        await p.setSource(AssetSource(file));
        return p;
      });

  /// Load every sound in the background when the app starts.
  void warmUp() {
    for (final s in GameSound.values) {
      _player(_file(s)).ignore();
    }
  }

  Future<void> play(GameSound s) async {
    if (vibration) _buzz(s);
    if (!sound) return;
    final file = _file(s);
    try {
      final p = await _player(file);
      await p.stop();
      await p.resume();
    } catch (_) {
      // No sound device, or the browser blocked it until the first tap.
      _players.remove(file); // try loading it again next time
    }
  }

  void _buzz(GameSound s) {
    if (kIsWeb) return;
    switch (s) {
      case GameSound.move:
        HapticFeedback.selectionClick();
      case GameSound.capture || GameSound.king:
        HapticFeedback.mediumImpact();
      case GameSound.lowTime || GameSound.end:
        HapticFeedback.heavyImpact();
    }
  }
}
