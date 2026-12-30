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

  final Map<GameSound, Future<AudioPlayer>> _players = {};

  static const _files = {
    GameSound.move: 'sounds/move.wav',
    GameSound.capture: 'sounds/capture.wav',
    GameSound.king: 'sounds/king.wav',
    GameSound.lowTime: 'sounds/lowtime.wav',
    GameSound.end: 'sounds/end.wav',
  };

  /// Each sound is loaded once and kept ready, so a move sounds at once
  /// instead of after the file is read again.
  Future<AudioPlayer> _player(GameSound s) => _players.putIfAbsent(s, () async {
        final p = AudioPlayer();
        await p.setReleaseMode(ReleaseMode.stop);
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
          // Android has a faster mode made for short game sounds.
          await p.setPlayerMode(PlayerMode.lowLatency);
        }
        await p.setVolume(.8);
        await p.setSource(AssetSource(_files[s]!));
        return p;
      });

  /// Load every sound in the background when the app starts.
  void warmUp() {
    for (final s in GameSound.values) {
      _player(s).ignore();
    }
  }

  Future<void> play(GameSound s) async {
    if (vibration) _buzz(s);
    if (!sound) return;
    try {
      final p = await _player(s);
      await p.stop();
      await p.resume();
    } catch (_) {
      // No sound device, or the browser blocked it until the first tap.
      _players.remove(s); // try loading it again next time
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
