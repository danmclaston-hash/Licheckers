import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../i18n.dart';
import '../settings.dart';
import 'online_game.dart';
import 'online_screens.dart' show ConsentBanner;

/// Hold to talk. A clip goes through the game server to the opponent when
/// you let go. The two devices never connect to each other, so strangers do
/// not learn each other's internet address, and it works on every network.

/// The microphone. Tests use a pretend one.
class VoiceRecorder {
  final _mic = AudioRecorder();

  /// Asks for the microphone if needed.
  Future<bool> allowed() => _mic.hasPermission();

  Future<void> start() async {
    // AAC plays everywhere; browsers that cannot make it use Opus.
    final aac = !kIsWeb || await _mic.isEncoderSupported(AudioEncoder.aacLc);
    await _mic.start(
      RecordConfig(
        encoder: aac ? AudioEncoder.aacLc : AudioEncoder.opus,
        bitRate: 32000, // clear speech, about 4 KB a second
        sampleRate: aac ? 44100 : 48000,
        numChannels: 1,
        echoCancel: true,
        noiseSuppress: true,
        autoGain: true,
      ),
      path: kIsWeb ? '' : '${(await getTemporaryDirectory()).path}/voice.m4a',
    );
  }

  Future<Uint8List?> stop() async {
    final path = await _mic.stop();
    return path == null ? null : XFile(path).readAsBytes();
  }

  Future<void> cancel() => _mic.cancel();
  void dispose() => _mic.dispose();
}

final voiceRecorderProvider = Provider.autoDispose<VoiceRecorder>((ref) {
  final r = VoiceRecorder();
  ref.onDispose(r.dispose);
  return r;
});

/// What kind of sound this is, from its first bytes.
String audioType(Uint8List b) {
  bool at(int i, List<int> x) =>
      b.length >= i + x.length && listEquals(b.sublist(i, i + x.length), x);
  if (at(0, [0x1A, 0x45, 0xDF, 0xA3])) return 'audio/webm';
  if (at(0, [0x4F, 0x67, 0x67, 0x53])) return 'audio/ogg';
  if (at(4, [0x66, 0x74, 0x79, 0x70])) return 'audio/mp4';
  return 'audio/aac';
}

/// Plays the clips one after the other.
final voicePlayerProvider = Provider.autoDispose<Future<void> Function(Uint8List)>((ref) {
  final player = AudioPlayer();
  ref.onDispose(player.dispose);
  return (clip) async {
    final done = player.onPlayerComplete.first;
    await player.play(BytesSource(clip, mimeType: audioType(clip)));
    await done.timeout(maxVoiceClip + const Duration(seconds: 2), onTimeout: () {});
  };
});

/// The voice line under the board: ask, answer, or hold to talk.
class VoiceBar extends ConsumerStatefulWidget {
  final OnlineGame game;
  const VoiceBar({super.key, required this.game});

  @override
  ConsumerState<VoiceBar> createState() => _VoiceBarState();
}

class _VoiceBarState extends ConsumerState<VoiceBar> {
  late final VoiceRecorder _mic = ref.read(voiceRecorderProvider);
  late final _play = ref.read(voicePlayerProvider);
  final _waiting = <Uint8List>[];
  bool _playing = false;

  /// When the clip being recorded began, or null.
  DateTime? _since;
  Timer? _limit;

  /// A short tap keeps recording until the next tap (easier for some hands
  /// than holding).
  static const _tap = Duration(milliseconds: 350);
  bool _tapped = false;

  OnlineGame get g => widget.game;

  @override
  void initState() {
    super.initState();
    g.onVoice = _heard;
    ref.listenManual(voiceRecorderProvider, (_, _) {}); // kept while shown
    ref.listenManual(voicePlayerProvider, (_, _) {});
  }

  @override
  void dispose() {
    g.onVoice = null;
    _limit?.cancel();
    if (_since != null) unawaited(_mic.cancel());
    super.dispose();
  }

  Future<void> _heard(Uint8List clip) async {
    if (_waiting.length < 5) _waiting.add(clip);
    if (_playing) return;
    setState(() => _playing = true);
    while (_waiting.isNotEmpty && mounted) {
      try {
        await _play(_waiting.removeAt(0));
      } catch (_) {
        // This device cannot play it: go on with the next one.
      }
    }
    if (mounted) setState(() => _playing = false);
  }

  Future<void> _allow() async {
    // Ask for the microphone now, not in the middle of the first word.
    final ok = await _mic.allowed().catchError((_) => false);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l.voiceNoMic)));
      return;
    }
    g.allowVoice(true);
  }

  Future<void> _down() async {
    if (_since != null) {
      _tapped = true; // the second tap: the next "up" sends
      return;
    }
    setState(() => _since = DateTime.now());
    _tapped = false;
    try {
      await _mic.start();
      _limit = Timer(maxVoiceClip, _finish);
    } catch (_) {
      if (mounted) setState(() => _since = null);
    }
  }

  void _up() {
    final since = _since;
    if (since == null) return;
    if (!_tapped && DateTime.now().difference(since) < _tap) return;
    unawaited(_finish());
  }

  Future<void> _finish() async {
    final since = _since;
    if (since == null) return;
    _limit?.cancel();
    setState(() => _since = null);
    final ms = DateTime.now().difference(since).inMilliseconds;
    try {
      final clip = await _mic.stop();
      if (clip != null && clip.isNotEmpty) g.talk(clip, ms);
    } catch (_) {
      // Nothing was recorded.
    }
  }

  @override
  Widget build(BuildContext context) {
    final on = g.voice, me = g.mySide;
    if (on == null || me == null || !ref.watch(settingsProvider.select((s) => s.voice))) {
      return const SizedBox.shrink();
    }
    final l = context.l;
    final t = Theme.of(context);
    final other = g.playerName(l, 1 - me);
    if (!on[me]) {
      return on[1 - me]
          ? ConsentBanner(text: l.voiceAsks(other), yes: _allow, no: () => g.refuseVoice())
          : Align(
              child: TextButton.icon(
                  onPressed: _allow,
                  icon: const Icon(Icons.mic_none, size: 20),
                  label: Text(l.voiceTalk)));
    }
    final off = IconButton(
        tooltip: l.voiceStop,
        onPressed: () => g.allowVoice(false),
        icon: const Icon(Icons.mic_off_outlined));
    if (!on[1 - me]) {
      return Row(children: [
        const SizedBox(width: 12),
        Expanded(child: Text(l.voiceWaiting(other), style: t.textTheme.bodySmall)),
        off,
      ]);
    }
    final talking = _since != null;
    final s = t.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Expanded(
          child: Semantics(
            button: true,
            label: l.voiceHold,
            onTap: () => talking ? unawaited(_finish()) : unawaited(_down()),
            child: ExcludeSemantics(
              child: Listener(
                onPointerDown: (_) => _down(),
                onPointerUp: (_) => _up(),
                onPointerCancel: (_) => _up(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  height: 48,
                  decoration: BoxDecoration(
                    color: talking ? s.error : s.secondaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(
                        talking
                            ? Icons.mic
                            : _playing
                                ? Icons.volume_up
                                : Icons.mic_none,
                        size: 20,
                        color: talking ? s.onError : s.onSecondaryContainer),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        talking
                            ? l.voiceSpeak
                            : _playing
                                ? l.voiceTalking(other)
                                : l.voiceHold,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: talking ? s.onError : s.onSecondaryContainer),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
        off,
      ]),
    );
  }
}
