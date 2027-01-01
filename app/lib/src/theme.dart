import 'package:flutter/material.dart';

import 'fonts.dart';

/// The app's own font, bundled with the app (see pubspec.yaml).
const appFont = 'Manrope';

/// One set of colours for the app around the board, in a light and a dark
/// version. The player picks the set in Settings; light or dark follows
/// the separate light/dark setting (or the phone).
class AppStyle {
  final String id;
  final StyleColors light, dark;
  const AppStyle(this.id, this.light, this.dark);
}

/// The colours of one version of a style. Every [primary] passes text
/// contrast (4.5:1) with [onPrimary], and [text] with [bg] and [card].
class StyleColors {
  final Color bg, card, high, line, text, muted, primary, onPrimary, gold;
  const StyleColors({
    required this.bg,
    required this.card,
    required this.high,
    required this.line,
    required this.text,
    required this.muted,
    required this.primary,
    required this.onPrimary,
    this.gold = const Color(0xFFD9A441),
  });

  /// For the high contrast setting: pure black or white behind the text,
  /// and lines and small texts as strong as the main text.
  StyleColors stronger(bool dark) {
    final ink = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final paper = dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    return StyleColors(
      bg: paper,
      card: paper,
      high: dark ? const Color(0xFF1C1C1C) : const Color(0xFFEDEDED),
      line: ink,
      text: ink,
      muted: ink,
      primary: primary,
      onPrimary: onPrimary,
      gold: gold,
    );
  }
}

const appStyles = [
  // Green and gold: the Licheckers colours.
  AppStyle(
    'green',
    StyleColors(
      bg: Color(0xFFF2F4EE),
      card: Color(0xFFFFFFFF),
      high: Color(0xFFE6EADF),
      line: Color(0xFFD9DED1),
      text: Color(0xFF161B14),
      muted: Color(0xFF5B6356),
      primary: Color(0xFF3B7420),
      onPrimary: Color(0xFFFFFFFF),
      gold: Color(0xFF8F6210),
    ),
    StyleColors(
      bg: Color(0xFF0E1311),
      card: Color(0xFF161D19),
      high: Color(0xFF1F2823),
      line: Color(0xFF2A352F),
      text: Color(0xFFEAEEE7),
      muted: Color(0xFF9AA69E),
      primary: Color(0xFF7CC25A),
      onPrimary: Color(0xFF0B1A06),
      gold: Color(0xFFE2B33C),
    ),
  ),
  // Warm wood: cream paper and walnut, like a real board.
  AppStyle(
    'wood',
    StyleColors(
      bg: Color(0xFFF5EFE4),
      card: Color(0xFFFFFCF6),
      high: Color(0xFFEDE3D2),
      line: Color(0xFFE0D3BD),
      text: Color(0xFF231A12),
      muted: Color(0xFF6B5B4A),
      primary: Color(0xFF85532E),
      onPrimary: Color(0xFFFFFFFF),
      gold: Color(0xFF8F6210),
    ),
    StyleColors(
      bg: Color(0xFF17110D),
      card: Color(0xFF211913),
      high: Color(0xFF2C221A),
      line: Color(0xFF3A2D22),
      text: Color(0xFFF2E9DD),
      muted: Color(0xFFB5A38F),
      primary: Color(0xFFE3AA6C),
      onPrimary: Color(0xFF2A1606),
      gold: Color(0xFFE8BC55),
    ),
  ),
  // Ocean: cool blue slate.
  AppStyle(
    'ocean',
    StyleColors(
      bg: Color(0xFFEDF2F5),
      card: Color(0xFFFFFFFF),
      high: Color(0xFFDFE8EE),
      line: Color(0xFFD0DCE4),
      text: Color(0xFF111A20),
      muted: Color(0xFF52616B),
      primary: Color(0xFF1D6788),
      onPrimary: Color(0xFFFFFFFF),
      gold: Color(0xFF8F6210),
    ),
    StyleColors(
      bg: Color(0xFF0B1217),
      card: Color(0xFF121C24),
      high: Color(0xFF1A2832),
      line: Color(0xFF243541),
      text: Color(0xFFE6EEF3),
      muted: Color(0xFF93A6B3),
      primary: Color(0xFF6BC4EA),
      onPrimary: Color(0xFF04202D),
      gold: Color(0xFFE2B33C),
    ),
  ),
  // Sunset: terracotta and rose.
  AppStyle(
    'sunset',
    StyleColors(
      bg: Color(0xFFF7EEE9),
      card: Color(0xFFFFFFFF),
      high: Color(0xFFF0E0D7),
      line: Color(0xFFE6D2C7),
      text: Color(0xFF21140F),
      muted: Color(0xFF6E5A52),
      primary: Color(0xFFAE3F35),
      onPrimary: Color(0xFFFFFFFF),
      gold: Color(0xFF8F6210),
    ),
    StyleColors(
      bg: Color(0xFF170E0F),
      card: Color(0xFF221617),
      high: Color(0xFF2D1E1F),
      line: Color(0xFF3B292A),
      text: Color(0xFFF4E8E5),
      muted: Color(0xFFBBA39F),
      primary: Color(0xFFF08C7C),
      onPrimary: Color(0xFF2E0904),
      gold: Color(0xFFE8BC55),
    ),
  ),
];

AppStyle appStyleById(String id) =>
    appStyles.firstWhere((s) => s.id == id, orElse: () => appStyles.first);

/// Corner radius of cards and tiles everywhere.
const kRadius = 16.0;

ThemeData appTheme(Brightness b, [String styleId = 'green', bool highContrast = false]) {
  final dark = b == Brightness.dark;
  final style = appStyleById(styleId);
  final c = highContrast
      ? (dark ? style.dark : style.light).stronger(dark)
      : (dark ? style.dark : style.light);
  final scheme = ColorScheme.fromSeed(seedColor: c.primary, brightness: b).copyWith(
    primary: c.primary,
    onPrimary: c.onPrimary,
    primaryContainer: Color.alphaBlend(c.primary.withValues(alpha: dark ? .22 : .14), c.card),
    onPrimaryContainer: c.text,
    secondary: c.gold, // results and money only
    surface: c.bg,
    onSurface: c.text,
    onSurfaceVariant: c.muted,
    surfaceContainerLowest: c.bg,
    surfaceContainerLow: c.card,
    surfaceContainer: c.card,
    surfaceContainerHigh: c.high,
    surfaceContainerHighest: c.high,
    outline: c.muted,
    outlineVariant: c.line,
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: b,
    fontFamily: appFont,
    // Arabic letters come from this font once it is loaded (fonts.dart).
    fontFamilyFallback: const [arabicFont],
    colorScheme: scheme,
  );
  final text = base.textTheme.copyWith(
    headlineLarge: base.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.5),
    headlineMedium: base.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.4),
    headlineSmall: base.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.3),
    titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    titleMedium: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    titleSmall: base.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    labelLarge: base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
  );
  final round = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  return base.copyWith(
    textTheme: text,
    scaffoldBackgroundColor: c.bg,
    dividerTheme: DividerThemeData(color: c.line, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      foregroundColor: c.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge?.copyWith(color: c.text, fontWeight: FontWeight.w800),
    ),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      // A thin line instead of a shadow, in both modes.
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kRadius),
        side: BorderSide(color: c.line),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.primaryContainer,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontFamily: appFont,
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
            color: s.contains(WidgetState.selected) ? c.text : c.muted,
          )),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? c.primary : c.muted)),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: c.card,
      indicatorColor: scheme.primaryContainer,
      selectedIconTheme: IconThemeData(color: c.primary),
      unselectedIconTheme: IconThemeData(color: c.muted),
      selectedLabelTextStyle: TextStyle(
          fontFamily: appFont, fontSize: 12, fontWeight: FontWeight.w800, color: c.text),
      unselectedLabelTextStyle: TextStyle(
          fontFamily: appFont, fontSize: 12, fontWeight: FontWeight.w600, color: c.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: round,
        textStyle: const TextStyle(fontFamily: appFont, fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        shape: round,
        side: BorderSide(color: c.line),
        foregroundColor: c.text,
        textStyle: const TextStyle(fontFamily: appFont, fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.card,
      selectedColor: scheme.primaryContainer,
      side: BorderSide(color: c.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      labelStyle: TextStyle(fontFamily: appFont, fontWeight: FontWeight.w600, color: c.text),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.muted,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.line)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.line)),
    ),
  );
}

/// Which squares show their names (numbers like 11 or letters like c3).
enum SquareNames {
  off,

  /// Only around the edge of the board: enough to find any square, without
  /// covering the middle (like lichess).
  edges,
  all,
}

/// Colours of a board. Each square colour is a gentle gradient across the
/// whole board (top-left to bottom-right).
class BoardTheme {
  final String id, name;
  final Color lightA, lightB, darkA, darkB, frame;

  /// A rendered material (see art.dart): the picture's left half is for the
  /// light squares, the right half for the dark ones. null = plain colours.
  final String? art;

  /// Games on every square (Turkish) have a board of one colour. Usually the
  /// light one; the dark one where light pieces would be lost on it.
  final bool darkPlain;
  const BoardTheme(this.id, this.name, this.lightA, this.lightB, this.darkA,
      this.darkB, this.frame, {this.art, this.darkPlain = false});
}

const boardThemes = [
  BoardTheme('timber', 'Real wood', Color(0xFFE9D3A4), Color(0xFFDDC48F),
      Color(0xFFA4683C), Color(0xFF8E562F), Color(0xFF4A2C18), art: 'board_timber'),
  BoardTheme('marble', 'Marble', Color(0xFFE4E4E3), Color(0xFFD9D9D9),
      Color(0xFF2A6350), Color(0xFF235443), Color(0xFF16302A), art: 'board_marble'),
  BoardTheme('barkcloth', 'Bark cloth', Color(0xFFDCC391), Color(0xFFD3B783),
      Color(0xFF93552D), Color(0xFF834923), Color(0xFF3F2212), art: 'board_barkcloth'),
  BoardTheme('walnut', 'Walnut', Color(0xFFF0D9B5), Color(0xFFE3C79C),
      Color(0xFFB58863), Color(0xFF8F6645), Color(0xFF4A3526)),
  BoardTheme('forest', 'Forest', Color(0xFFEEEED2), Color(0xFFDDE0BD),
      Color(0xFF86A666), Color(0xFF5F8245), Color(0xFF2F4226)),
  BoardTheme('ocean', 'Ocean', Color(0xFFDEE3E6), Color(0xFFC9D3DA),
      Color(0xFF8CA2AD), Color(0xFF5E7C8C), Color(0xFF2B3B45)),
  BoardTheme('midnight', 'Midnight', Color(0xFF9AA3B5), Color(0xFF848EA3),
      Color(0xFF3F4A63), Color(0xFF262F45), Color(0xFF141A28)),
  BoardTheme('sunset', 'Sunset', Color(0xFFFBE3C4), Color(0xFFF6CFA6),
      Color(0xFFD9825B), Color(0xFFA9506A), Color(0xFF4B2338)),
  // The four "Clear" boards are built to pass the tournament readability
  // checks with the Flat and Classic pieces (see tournament_rules.dart).
  BoardTheme('clear-green', 'Clear Green', Color(0xFFEEEED2), Color(0xFFE2E4C4),
      Color(0xFF688C50), Color(0xFF64874E), Color(0xFF2F4226)),
  BoardTheme('clear-brown', 'Clear Brown', Color(0xFFF2E3C6), Color(0xFFE8D3AC),
      Color(0xFFA27A51), Color(0xFF9D764E), Color(0xFF4A3526)),
  BoardTheme('clear-blue', 'Clear Blue', Color(0xFFE3ECF2), Color(0xFFD3E0EA),
      Color(0xFF63869E), Color(0xFF608298), Color(0xFF2B3B45)),
  BoardTheme('clear-red', 'Clear Red', Color(0xFFFBE8DD), Color(0xFFF3D3C2),
      Color(0xFFBF6B53), Color(0xFFB96751), Color(0xFF4B2338)),
  BoardTheme('contrast', 'High contrast', Color(0xFFFFFFFF), Color(0xFFFFFFFF),
      Color(0xFF777777), Color(0xFF777777), Color(0xFF000000)),
];

BoardTheme boardThemeById(String id) =>
    boardThemes.firstWhere((t) => t.id == id, orElse: () => boardThemes.firstWhere((t) => t.id == 'walnut'));

/// How the pieces are drawn: as a simple drawing in these colours, or as a
/// rendered picture (see art.dart).
class PieceStyle {
  final String id, name;
  final Color whiteA, whiteB, blackA, blackB, crown;
  final bool glossy, flat;

  /// Also use the rendered picture when looking from above.
  final bool rendered;

  /// The classic set in the colours of a sponsor.
  final bool tinted;

  /// A thin light edge around the dark pieces: clear on every board.
  final bool edged;
  const PieceStyle(this.id, this.name, this.whiteA, this.whiteB, this.blackA,
      this.blackB, this.crown,
      {this.glossy = false, this.flat = false, this.rendered = false, this.tinted = false,
      this.edged = false});

  /// The picture of this set. The 3D board always needs one.
  String get art => 'pieces_${flat ? 'classic' : id}';
}

const pieceStyles = [
  PieceStyle('classic', 'Classic', Color(0xFFFDFBF5), Color(0xFFD8D0BC),
      Color(0xFF4A4A4A), Color(0xFF1C1C1C), Color(0xFFE2B33C)),
  PieceStyle('wood', 'Wood', Color(0xFFF3D9A6), Color(0xFFC99A55),
      Color(0xFF5A3322), Color(0xFF2A140B), Color(0xFFFFD86B), rendered: true),
  PieceStyle('marble', 'Marble', Color(0xFFF1F1EF), Color(0xFFD5D5D3),
      Color(0xFF3A3C40), Color(0xFF17181A), Color(0xFFE2B33C), rendered: true),
  PieceStyle('beads', 'Beads', Color(0xFFF1E5CB), Color(0xFFD3BF97),
      Color(0xFF5A4639), Color(0xFF2A1E17), Color(0xFFE2B33C), rendered: true),
  PieceStyle('caps', 'Bottle tops', Color(0xFFF0F0EE), Color(0xFFCFCFCD),
      Color(0xFF3F78B8), Color(0xFF1C447C), Color(0xFFE2B33C), rendered: true),
  PieceStyle('glass', 'Glass', Color(0xFFEAF6FF), Color(0xFF9CC6E8),
      Color(0xFFE8656F), Color(0xFF96222F), Color(0xFFFFE08A), glossy: true),
  PieceStyle('ruby', 'Ivory & Ruby', Color(0xFFFFF8E7), Color(0xFFE5D3A8),
      Color(0xFFC7372F), Color(0xFF7B1612), Color(0xFFFFD257)),
  PieceStyle('flat', 'Flat', Color(0xFFF5F5F5), Color(0xFFF5F5F5),
      Color(0xFF2B2B2B), Color(0xFF2B2B2B), Color(0xFFE2B33C), flat: true),
];

/// The classic pieces as they are in an advertised tournament.
const edgedPieces = PieceStyle('classic', 'Classic', Color(0xFFFDFBF5), Color(0xFFD8D0BC),
    Color(0xFF4A4A4A), Color(0xFF1C1C1C), Color(0xFFE2B33C), edged: true);

/// The same in other colours.
PieceStyle tintedPieces(Color light, Color dark) {
  Color shade(Color c, Color to, double t) => Color.lerp(c, to, t)!;
  const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
  return PieceStyle('classic', 'Sponsor', shade(light, white, .3), shade(light, black, .1),
      shade(dark, white, .1), shade(dark, black, .35), pieceStyles.first.crown,
      tinted: true, edged: true);
}

/// The colour of that edge.
const pieceEdge = Color(0xFFECE8DE);

PieceStyle pieceStyleById(String id) =>
    pieceStyles.firstWhere((t) => t.id == id, orElse: () => pieceStyles.first);
