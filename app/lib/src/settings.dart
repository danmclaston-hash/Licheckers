import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';

/// Everything the user can change in Settings. Saved on the device, so it
/// works offline. Each player's choices only change THEIR screen.
class AppSettings {
  final ThemeMode themeMode;

  /// The colours of the app around the board (see appStyles).
  final String appStyle;
  final String boardTheme;
  final String pieceStyle;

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

  /// Sounds and vibration for moves, captures, kings, low time, game end.
  final bool sound;

  /// The variant last played from the home screen (remembered).
  final String variant;

  /// Choose your next move while the opponent thinks; it is played the
  /// moment it is your turn (if still legal).
  final bool premove;

  /// When the only legal move is a capture, play it by itself.
  final bool autoCapture;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.appStyle = 'green',
    this.boardTheme = 'walnut',
    this.pieceStyle = 'classic',
    this.animMs = 220,
    this.squareNames = SquareNames.edges,
    this.showLegalMoves = true,
    this.showInfo = true,
    this.textScale = 1.0,
    this.locale,
    this.sound = true,
    this.variant = 'english',
    this.premove = true,
    this.autoCapture = false,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? appStyle,
    String? boardTheme,
    String? pieceStyle,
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
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        appStyle: appStyle ?? this.appStyle,
        boardTheme: boardTheme ?? this.boardTheme,
        pieceStyle: pieceStyle ?? this.pieceStyle,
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
      );

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'appStyle': appStyle,
        'boardTheme': boardTheme,
        'pieceStyle': pieceStyle,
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
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    const d = AppSettings();
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
          (m) => m.name == j['themeMode'],
          orElse: () => d.themeMode),
      appStyle: j['appStyle'] as String? ?? d.appStyle,
      boardTheme: j['boardTheme'] as String? ?? d.boardTheme,
      pieceStyle: j['pieceStyle'] as String? ?? d.pieceStyle,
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
      variant: j['variant'] as String? ?? d.variant,
      premove: j['premove'] as bool? ?? d.premove,
      autoCapture: j['autoCapture'] as bool? ?? d.autoCapture,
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
