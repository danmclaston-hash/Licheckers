import 'dart:convert';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'places.dart';
import 'theme.dart';

/// How to look at the board: from above, from your seat, or from your seat
/// at a table in a [Place].
enum BoardLook { flat, seat, place }

/// Three ways to talk.
enum VoiceMode {
  /// Live while the button is held; letting go mutes.
  hold,

  /// Like a radio: the other person hears it after the button is let go.
  radio,

  /// Like a phone call: the microphone stays on until it is muted.
  open,
}

/// Everything the user can change in Settings. Saved on the device, so it
/// works offline, and in the player's account when signed in (cloud_sync).
/// Each player's choices only change THEIR screen.
class AppSettings {
  final ThemeMode themeMode;

  /// The colours of the app around the board (see appStyles).
  final String appStyle;
  final String boardTheme;
  final String pieceStyle;

  final BoardLook look;

  /// The place chosen last (see [places]).
  final String place;

  /// Milliseconds a piece takes to slide one step. 0 = no animation.
  final int animMs;
  final SquareNames squareNames;
  final bool showLegalMoves;

  /// The small (i) buttons that explain things.
  final bool showInfo;
  final double textScale;

  /// App language code ('en', 'fr', 'sw', 'lg', 'ar', 'pt', 'es').
  /// null = follow the phone's language.
  final String? locale;

  /// Sounds for moves, captures, kings, low time, game end.
  final bool sound;

  /// The variant last played from the home screen (remembered).
  final String variant;

  /// Choose your next move while the opponent thinks; it is played the
  /// moment it is your turn (if still legal).
  final bool premove;

  /// When the only legal move is a capture, play it by itself.
  final bool autoCapture;

  /// Accessibility: stronger lines and text, a black-and-white board and
  /// flat pieces (over the look chosen in Board and pieces).
  final bool highContrast;

  /// Accessibility: pieces jump instead of sliding, pages change at once.
  final bool reduceMotion;

  /// Ask "play this move?" before each move, so a slip costs nothing.
  final bool confirmMoves;

  /// A short vibration with moves and captures (phones).
  final bool vibration;

  /// Show the chat in online games.
  final bool chat;

  /// Voice may be used with friends and in tournaments (after both say yes).
  final bool voice;

  /// How this player likes to talk.
  final VoiceMode voiceMode;

  /// People may watch my games against new opponents.
  final bool letWatch;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.appStyle = 'green',
    this.boardTheme = 'timber',
    this.pieceStyle = 'classic',
    this.look = BoardLook.flat,
    this.place = 'bench',
    this.animMs = 220,
    this.squareNames = SquareNames.edges,
    this.showLegalMoves = true,
    this.showInfo = true,
    this.textScale = 1.0,
    this.locale,
    this.sound = true,
    this.variant = Variants.standardId,
    this.premove = true,
    this.autoCapture = false,
    this.highContrast = false,
    this.reduceMotion = false,
    this.confirmMoves = false,
    this.vibration = true,
    this.chat = true,
    this.voice = true,
    this.voiceMode = VoiceMode.hold,
    this.letWatch = true,
  });

  /// Saves of version 1 come from the time when English was the start game.
  static const _version = 2;

  // What the boards really use, after the accessibility choices.
  Place? get shownPlace =>
      look == BoardLook.place && !highContrast ? placeById(place) : null;
  BoardTheme get shownBoard =>
      shownPlace?.board ?? boardThemeById(highContrast ? 'contrast' : boardTheme);
  PieceStyle get shownPieces =>
      shownPlace?.pieces ?? pieceStyleById(highContrast ? 'flat' : pieceStyle);
  bool get shown3d => look != BoardLook.flat && !highContrast;
  int get shownAnimMs => reduceMotion ? 0 : animMs;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? appStyle,
    String? boardTheme,
    String? pieceStyle,
    BoardLook? look,
    String? place,
    int? animMs,
    SquareNames? squareNames,
    bool? showLegalMoves,
    bool? showInfo,
    double? textScale,
    String? Function()? locale,
    bool? sound,
    String? variant,
    bool? premove,
    bool? autoCapture,
    bool? highContrast,
    bool? reduceMotion,
    bool? confirmMoves,
    bool? vibration,
    bool? chat,
    bool? voice,
    VoiceMode? voiceMode,
    bool? letWatch,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        appStyle: appStyle ?? this.appStyle,
        boardTheme: boardTheme ?? this.boardTheme,
        pieceStyle: pieceStyle ?? this.pieceStyle,
        look: look ?? this.look,
        place: place ?? this.place,
        animMs: animMs ?? this.animMs,
        squareNames: squareNames ?? this.squareNames,
        showLegalMoves: showLegalMoves ?? this.showLegalMoves,
        showInfo: showInfo ?? this.showInfo,
        textScale: textScale ?? this.textScale,
        locale: locale != null ? locale() : this.locale,
        sound: sound ?? this.sound,
        variant: variant ?? this.variant,
        premove: premove ?? this.premove,
        autoCapture: autoCapture ?? this.autoCapture,
        highContrast: highContrast ?? this.highContrast,
        reduceMotion: reduceMotion ?? this.reduceMotion,
        confirmMoves: confirmMoves ?? this.confirmMoves,
        vibration: vibration ?? this.vibration,
        chat: chat ?? this.chat,
        voice: voice ?? this.voice,
        voiceMode: voiceMode ?? this.voiceMode,
        letWatch: letWatch ?? this.letWatch,
      );

  Map<String, dynamic> toJson() => {
        'version': _version,
        'themeMode': themeMode.name,
        'appStyle': appStyle,
        'boardTheme': boardTheme,
        'pieceStyle': pieceStyle,
        'look': look.name,
        'place': place,
        'animMs': animMs,
        'squareNames': squareNames.name,
        'showLegalMoves': showLegalMoves,
        'showInfo': showInfo,
        'textScale': textScale,
        'locale': locale,
        'sound': sound,
        'variant': variant,
        'premove': premove,
        'autoCapture': autoCapture,
        'highContrast': highContrast,
        'reduceMotion': reduceMotion,
        'confirmMoves': confirmMoves,
        'vibration': vibration,
        'chat': chat,
        'voice': voice,
        'voiceMode': voiceMode.name,
        'letWatch': letWatch,
      };

  /// Choices that belong to this phone or computer, not to the player: a
  /// muted laptop must not mute the phone, and screens differ in size.
  static const deviceOnly = {'version', 'sound', 'vibration', 'textScale'};

  /// The part that follows the player to other devices.
  Map<String, dynamic> toAccount() =>
      toJson()..removeWhere((k, _) => deviceOnly.contains(k));

  /// The account's choices, with this device's own ones kept.
  AppSettings withAccount(Map<String, dynamic> account) => AppSettings.fromJson({
        ...toJson(),
        for (final e in account.entries)
          if (!deviceOnly.contains(e.key)) e.key: e.value,
      });

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    const d = AppSettings();
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
          (m) => m.name == j['themeMode'],
          orElse: () => d.themeMode),
      appStyle: j['appStyle'] as String? ?? d.appStyle,
      boardTheme: j['boardTheme'] as String? ?? d.boardTheme,
      pieceStyle: j['pieceStyle'] as String? ?? d.pieceStyle,
      // Older saves only knew 3D or not.
      look: BoardLook.values.firstWhere((v) => v.name == j['look'],
          orElse: () => j['view3d'] == true ? BoardLook.seat : d.look),
      place: j['place'] as String? ?? d.place,
      animMs: j['animMs'] as int? ?? d.animMs,
      squareNames: SquareNames.values.firstWhere(
          (m) => m.name == j['squareNames'],
          // Older saves only had on/off: "off" stays off, "on" becomes
          // the new default (edges).
          orElse: () => j['showCoords'] == false ? SquareNames.off : d.squareNames),
      showLegalMoves: j['showLegalMoves'] as bool? ?? d.showLegalMoves,
      showInfo: j['showInfo'] as bool? ?? d.showInfo,
      textScale: (j['textScale'] as num?)?.toDouble() ?? d.textScale,
      locale: j['locale'] as String?,
      sound: j['sound'] as bool? ?? d.sound,
      // A version 1 save always holds a game, chosen or not. English there
      // was nearly always just the old start game, so it moves along once.
      variant: switch (j['variant']) {
        'english' when j['version'] == null => d.variant,
        final String v => v,
        _ => d.variant,
      },
      premove: j['premove'] as bool? ?? d.premove,
      autoCapture: j['autoCapture'] as bool? ?? d.autoCapture,
      highContrast: j['highContrast'] as bool? ?? d.highContrast,
      reduceMotion: j['reduceMotion'] as bool? ?? d.reduceMotion,
      confirmMoves: j['confirmMoves'] as bool? ?? d.confirmMoves,
      vibration: j['vibration'] as bool? ?? d.vibration,
      chat: j['chat'] as bool? ?? d.chat,
      voice: j['voice'] as bool? ?? d.voice,
      voiceMode: VoiceMode.values.asNameMap()[j['voiceMode']] ?? d.voiceMode,
      letWatch: j['letWatch'] as bool? ?? d.letWatch,
    );
  }
}

final prefsProvider = Provider<SharedPreferences>(
    (_) => throw UnimplementedError('set in main()'));

class SettingsNotifier extends Notifier<AppSettings> {
  static const _key = 'settings.v1';

  @override
  AppSettings build() {
    final raw = ref.read(prefsProvider).getString(_key);
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const AppSettings(); // damaged file: start fresh
    }
  }

  void change(AppSettings Function(AppSettings) f) {
    state = f(state);
    ref.read(prefsProvider).setString(_key, jsonEncode(state.toJson()));
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
