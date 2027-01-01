import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:mp_audio_stream/mp_audio_stream.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../i18n.dart';
import '../settings.dart';
import 'client.dart' show Link;
import 'online_game.dart';
import 'online_screens.dart' show ConsentBanner;
import 'speech.dart';

/// Talking during a game, in one of three ways ([VoiceMode]). All sound goes
/// through the game server. The two devices never connect to each other, so
/// players do not learn each other's internet address, and it works on every
/// network.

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

  /// The sound while it is spoken: 16-bit samples, [micRate] a second.
  Future<Stream<Uint8List>> live() => _mic.startStream(const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: micRate,
        numChannels: 1,
        echoCancel: true,
        noiseSuppress: true,
        autoGain: true,
        // The phone then removes its own loudspeaker from the sound.
        androidConfig: AndroidRecordConfig(audioSource: AndroidAudioSource.voiceCommunication),
      ));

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

/// Plays live sound. Tests use a pretend one.
class LiveSpeaker {
  /// Sound waits this long, so that a small delay on the network is no gap.
  static const _wait = Duration(milliseconds: 250);

  /// More than this is late: skip pieces until we are back in time.
  static const _late = Duration(milliseconds: 1200);

  final AudioStream _out = getAudioStream();
  bool _on = false;
  DateTime _until = DateTime(2000);
  Timer? _end;

  /// Browsers allow sound only after a tap: call it from one.
  void start() {
    if (!_on) {
      _on = true;
      _out.init(
          bufferMilliSec: 3000,
          waitingBufferMilliSec: _wait.inMilliseconds,
          sampleRate: speechRate,
          fadeOnExhaust: true);
      // The web player opens a moment later, still inside the same tap.
      Timer(const Duration(milliseconds: 50), () => _on ? _out.resume() : null);
      return;
    }
    _out.resume();
  }

  void play(Float32List sound) {
    start();
    final now = DateTime.now();
    if (_until.isBefore(now)) _until = now;
    if (_until.difference(now) > _late) return;
    _until = _until.add(Duration(milliseconds: sound.length * 1000 ~/ speechRate));
    _out.push(sound);
    // The player holds back the last part until more comes: push it out.
    _end?.cancel();
    _end = Timer(pieceTime * 2, () => _out.push(Float32List(speechRate * _wait.inMilliseconds ~/ 1000)));
  }

  void stop() {
    _end?.cancel();
    if (_on) _out.uninit();
    _on = false;
  }
}

final liveSpeakerProvider = Provider.autoDispose<LiveSpeaker>((ref) {
  final s = LiveSpeaker();
  ref.onDispose(s.stop);
  return s;
});

String voiceModeName(L l, VoiceMode m) => switch (m) {
      VoiceMode.hold => l.voiceHoldLive,
      VoiceMode.radio => l.voiceRadio,
      VoiceMode.open => l.voiceOpen,
    };

String voiceModeText(L l, VoiceMode m, String other) => switch (m) {
      VoiceMode.hold => l.voiceHoldLiveSub(other),
      VoiceMode.radio => l.voiceRadioSub(other),
      VoiceMode.open => l.voiceOpenSub,
    };

/// What the microphone of this player does now.
enum _Mic { off, starting, on }

/// The voice line under the board: ask, answer, and talk.
class VoiceBar extends ConsumerStatefulWidget {
  final OnlineGame game;
  const VoiceBar({super.key, required this.game});

  @override
  ConsumerState<VoiceBar> createState() => _VoiceBarState();
}

class _VoiceBarState extends ConsumerState<VoiceBar> {
  late final VoiceRecorder _mic = ref.read(voiceRecorderProvider);
  late final _play = ref.read(voicePlayerProvider);
  late final LiveSpeaker _speaker = ref.read(liveSpeakerProvider);
  late final AppLifecycleListener _life;

  var _state = _Mic.off;

  /// The way of talking that is going on.
  VoiceMode? _active;

  /// Counts every start and stop, so a slow microphone that opens after the
  /// button was let go is closed again.
  int _take = 0;

  // ---- radio call
  final _waiting = <Uint8List>[];
  bool _playing = false;
  DateTime? _since;
  Timer? _limit;

  /// A short tap keeps recording until the next tap (easier for some hands
  /// than holding).
  static const _tap = Duration(milliseconds: 350);
  bool _tapped = false;

  // ---- live
  StreamSubscription<Uint8List>? _sound;
  SpeechSender? _sender;
  bool _hearOther = true, _heardNow = false;
  Timer? _quiet;

  OnlineGame get g => widget.game;
  bool get _both => g.voice != null && !g.voice!.contains(false);

  /// Live sound needs an app on the other side that can play it, and a free
  /// place on the server.
  bool get _canLive => g.mySide != null && g.live[1 - g.mySide!] && !g.liveFull;
  VoiceMode get _mode => _canLive ? ref.read(settingsProvider).voiceMode : VoiceMode.radio;

  @override
  void initState() {
    super.initState();
    g
      ..onVoice = _heard
      ..onLive = _heardLive
      ..addListener(_check);
    ref.listenManual(voiceRecorderProvider, (_, _) {}); // kept while shown
    ref.listenManual(voicePlayerProvider, (_, _) {});
    ref.listenManual(liveSpeakerProvider, (_, _) {});
    // Nobody is heard without knowing it: another app or page mutes.
    _life = AppLifecycleListener(onHide: _stop);
  }

  @override
  void dispose() {
    g
      ..onVoice = null
      ..onLive = null
      ..removeListener(_check);
    _life.dispose();
    _quiet?.cancel();
    _limit?.cancel();
    _take++;
    unawaited(_sound?.cancel());
    if (_state != _Mic.off) unawaited(_mic.cancel());
    super.dispose();
  }

  /// One of the two stopped the talk, or the server has no place for it.
  void _check() {
    if (_state != _Mic.off && (!_both || (_active != VoiceMode.radio && !_canLive))) _stop();
  }

  // ---- hearing

  Future<void> _heard(Uint8List clip) async {
    if (!_hearOther) return;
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

  void _heardLive(Uint8List piece) {
    final sound = _hearOther && _both ? decodeSpeech(piece) : null;
    if (sound == null) return;
    _speaker.play(sound);
    if (!_heardNow) setState(() => _heardNow = true);
    _quiet?.cancel();
    _quiet = Timer(pieceTime * 4, () {
      if (mounted) setState(() => _heardNow = false);
    });
  }

  // ---- talking

  Future<void> _allow() async {
    _speaker.start();
    // Ask for the microphone now, not in the middle of the first word.
    final ok = await _mic.allowed().catchError((_) => false);
    if (!mounted) return;
    if (!ok) return _say(context.l.voiceNoMic);
    g.allowVoice(true);
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _start() async {
    if (_state != _Mic.off) return;
    final mode = _active = _mode, take = ++_take;
    _tapped = false;
    _speaker.start(); // this is a tap: the browser lets us play from now on
    setState(() => _state = _Mic.starting);
    try {
      if (mode == VoiceMode.radio) {
        _since = DateTime.now();
        await _mic.start();
        _limit = Timer(maxVoiceClip, _stop);
      } else {
        final sound = await _mic.live();
        if (take == _take) {
          final sender = _sender = SpeechSender(_sendLive, skipSilence: mode == VoiceMode.open);
          _sound = sound.listen(sender.add, onError: (_) => _stop(), onDone: _stop);
        }
      }
      if (take != _take) return unawaited(_mic.cancel());
      if (mounted) setState(() => _state = _Mic.on);
    } catch (_) {
      if (take != _take || !mounted) return;
      setState(() => _state = _Mic.off);
      _since = null;
      _say(context.l.voiceNoMic);
    }
  }

  void _sendLive(Uint8List piece) {
    // Without a connection nobody hears it: show that we are mute.
    if (g.client.link != Link.online) return scheduleMicrotask(_stop);
    g.talkLive(piece);
  }

  Future<void> _stop() async {
    if (_state == _Mic.off) return;
    final opened = _state == _Mic.on, since = _since, sender = _sender;
    _take++;
    _limit?.cancel();
    _since = null;
    _sender = null;
    unawaited(_sound?.cancel());
    _sound = null;
    if (mounted) setState(() => _state = _Mic.off);
    if (!opened) return; // _start sees the new take and closes it
    sender?.flush();
    try {
      final clip = await _mic.stop();
      if (since == null || clip == null || clip.isEmpty) return;
      g.talk(clip, DateTime.now().difference(since).inMilliseconds);
    } catch (_) {
      // Nothing was recorded.
    }
  }

  void _toggle() => _state == _Mic.off ? _start() : _stop();

  void _down() {
    if (_mode == VoiceMode.open) return;
    if (_state == _Mic.off) {
      unawaited(_start());
    } else {
      _tapped = true; // the second tap of a radio call: the next "up" sends
    }
  }

  void _up() {
    if (_state == _Mic.off) return;
    if (_active == VoiceMode.open) return;
    final since = _since;
    if (since != null && !_tapped && DateTime.now().difference(since) < _tap) return;
    unawaited(_stop());
  }

  Future<void> _choose() async {
    final other = g.playerName(context.l, 1 - g.mySide!);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, redraw) => _VoiceSheet(
          other: other,
          mode: _mode,
          why: _canLive ? null : (g.liveFull ? context.l.voiceFull : context.l.voiceNoLive(other)),
          hear: _hearOther,
          onMode: (m) {
            _stop();
            ref.read(settingsProvider.notifier).change((s) => s.copyWith(voiceMode: m));
            Navigator.pop(context);
          },
          onHear: (v) {
            setState(() => _hearOther = v);
            redraw(() {});
          },
          onOff: () {
            g.allowVoice(false);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final on = g.voice, me = g.mySide;
    ref.watch(settingsProvider.select((s) => s.voiceMode));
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
    if (!on[1 - me]) {
      return Row(children: [
        const SizedBox(width: 12),
        Expanded(child: Text(l.voiceWaiting(other), style: t.textTheme.bodySmall)),
        IconButton(
            tooltip: l.voiceStop,
            onPressed: () => g.allowVoice(false),
            icon: const Icon(Icons.mic_off_outlined)),
      ]);
    }
    final mode = _mode, talking = _state == _Mic.on, hearing = _playing || _heardNow;
    final s = t.colorScheme;
    final text = switch ((_state, mode)) {
      (_Mic.starting, _) => l.voiceWait,
      (_Mic.on, VoiceMode.radio) => l.voiceSpeak,
      (_Mic.on, VoiceMode.hold) => l.voiceLive,
      (_Mic.on, VoiceMode.open) => hearing ? l.voiceTalking(other) : l.voiceMicOn,
      (_Mic.off, _) when hearing => l.voiceTalking(other),
      (_Mic.off, VoiceMode.open) => l.voiceMuted,
      (_Mic.off, _) => l.voiceHold,
    };
    final ink = talking ? s.onError : s.onSecondaryContainer;
    final button = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: talking ? s.error : s.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(
            talking
                ? Icons.mic
                : hearing
                    ? Icons.volume_up
                    : mode == VoiceMode.open
                        ? Icons.mic_off
                        : Icons.mic_none,
            size: 20,
            color: ink),
        const SizedBox(width: 8),
        Flexible(
          child: Text(text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w700, color: ink)),
        ),
      ]),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Expanded(
          child: Semantics(
            container: true, // else the whole page becomes this button
            button: true,
            label: text,
            onTap: _toggle,
            child: ExcludeSemantics(
              child: mode == VoiceMode.open
                  ? GestureDetector(onTap: _toggle, child: button)
                  : Listener(
                      onPointerDown: (_) => _down(),
                      onPointerUp: (_) => _up(),
                      onPointerCancel: (_) => _up(),
                      child: button),
            ),
          ),
        ),
        IconButton(
            tooltip: l.voiceHow,
            onPressed: _choose,
            icon: Icon(_hearOther ? Icons.tune : Icons.volume_off)),
      ]),
    );
  }
}

/// Choose how to talk. Every choice says what the other person hears.
class _VoiceSheet extends StatelessWidget {
  final String other;
  final VoiceMode mode;

  /// Why live sound is not possible now, or null.
  final String? why;
  final bool hear;
  final ValueChanged<VoiceMode> onMode;
  final ValueChanged<bool> onHear;
  final VoidCallback onOff;
  const _VoiceSheet({
    required this.other,
    required this.mode,
    required this.why,
    required this.hear,
    required this.onMode,
    required this.onHear,
    required this.onOff,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(l.voiceHow, style: t.textTheme.titleLarge),
          ),
          if (why != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(why!, style: TextStyle(color: t.colorScheme.error)),
            ),
          RadioGroup<VoiceMode>(
            groupValue: mode,
            onChanged: (m) => m == null ? null : onMode(m),
            child: Column(children: [
              for (final m in VoiceMode.values)
                RadioListTile<VoiceMode>(
                  value: m,
                  enabled: why == null || m == VoiceMode.radio,
                  title: Text(voiceModeName(l, m),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(voiceModeText(l, m, other)),
                ),
            ]),
          ),
          const Divider(),
          SwitchListTile(
            value: hear,
            onChanged: onHear,
            title: Text(l.voiceHear(other)),
            subtitle: Text(l.voiceHearSub),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: OutlinedButton.icon(
                onPressed: onOff, icon: const Icon(Icons.mic_off_outlined), label: Text(l.voiceStop)),
          ),
        ]),
      ),
    );
  }
}
