import 'dart:typed_data';
import 'dart:ui' show Color;

import '../piece_brand.dart';
import '../theme.dart';
import 'balance.dart';
import 'sponsor_logo.dart';
import 'tournament_rules.dart';

/// The advertising of a tournament while the host designs it (see
/// advert_screen.dart). online/sponsor.dart turns it into what the database
/// keeps and into what players see.

enum SponsorMode { none, single, half }

/// What is printed on the pieces of a brand.
enum PieceText { nothing, words, logo }

/// The colours of the pieces.
enum PieceSet { classic, brand, own }

/// Ready choices when there is no picture yet.
const brandColours = <Color>[
  Color(0xFFE0A800), Color(0xFFD32F2F), Color(0xFF1976D2),
  Color(0xFF2E7D32), Color(0xFF7B1FA2), Color(0xFF00796B),
];

/// The boards that are clear with every allowed piece colour.
const advertBoards = ['timber', 'marble', 'clear-green', 'clear-brown', 'clear-blue', 'clear-red'];

/// Empty, or a normal secure web address (the database checks the same).
bool linkOk(String s) =>
    s.trim().isEmpty || RegExp(r'^https://[^\s"<>@]{4,200}$').hasMatch(s.trim());

const maxPieceWords = 16;

class BrandDraft {
  String name = '', link = '';
  BrandPicture? picture;

  /// The colour that the host picked; null = the main one of the picture.
  Color? pick;
  PieceText print = PieceText.nothing;

  /// Words for the pieces; empty = the name.
  String words = '';

  Color get colour => pick ?? picture?.colours.firstOrNull ?? brandColours[2];

  /// The choices to show: those of the picture, or the ready ones.
  List<Color> get colours {
    final own = picture?.colours ?? const <Color>[];
    return own.isEmpty ? brandColours : own;
  }

  String get pieceWords => words.trim().isEmpty ? name.trim() : words.trim();

  BrandDraft copy() => BrandDraft()
    ..name = name
    ..link = link
    ..picture = picture
    ..pick = pick
    ..print = print
    ..words = words;
}

/// Why an advert cannot be used yet.
enum AdvertIssue { name, link, words, tooSmall }

class Advert {
  SponsorMode mode = SponsorMode.none;
  BrandDraft a = BrandDraft(), b = BrandDraft();

  PieceSet pieces = PieceSet.classic;
  Color ownLight = const Color(0xFFFFF3C4), ownDark = const Color(0xFF1F3A8A);

  /// One brand may write something else on the dark pieces.
  bool twoWords = false;
  String darkWords = '';

  /// The soft picture behind the pages: the logo of the first brand, or
  /// another picture.
  bool wallOn = false;
  BrandPicture? wallOwn;
  String boardId = 'timber';

  bool get half => mode == SponsorMode.half;
  BoardTheme get board => boardThemeById(boardId);
  BrandPicture? get wallPicture =>
      mode == SponsorMode.none || !wallOn ? null : wallOwn ?? a.picture;

  /// The brand of the light, or of the dark pieces.
  BrandDraft brandOf(bool light) => half && !light ? b : a;

  /// Something on the pieces of this side is paid for.
  bool paysPieces(bool light) =>
      mode != SponsorMode.none &&
      (brandOf(light).print != PieceText.nothing || pieces != PieceSet.classic);

  /// The logo, when it can be printed; else the words stand in for it.
  Uint8List? stampOf(bool light) {
    final x = brandOf(light);
    return x.print == PieceText.logo ? x.picture?.stamp : null;
  }

  String wordsOf(bool light) {
    final x = brandOf(light);
    if (x.print == PieceText.nothing || stampOf(light) != null) return '';
    if (!light && !half && twoWords) return darkWords.trim();
    return x.pieceWords;
  }

  Color? pieceColourOf(bool light) => switch (pieces) {
        PieceSet.classic => null,
        PieceSet.own => light ? ownLight : ownDark,
        // A very light and a very dark shade of the brand.
        PieceSet.brand => light
            ? mixed(brandOf(true).colour, const Color(0xFFFFFFFF), .8)
            : mixed(brandOf(false).colour, const Color(0xFF000000), .55),
      };

  int get fee => mode == SponsorMode.none
      ? 0
      : themeFeeUgx * (half ? 2 : 1) +
          (paysPieces(true) ? piecesAddOnUgx : 0) +
          (half && paysPieces(false) ? piecesAddOnUgx : 0) +
          (wallPicture != null ? wallAddOnUgx : 0);

  /// Empty = the advert can be used.
  List<({AdvertIssue issue, bool first})> get issues => mode == SponsorMode.none
      ? const []
      : [
          for (final (x, first) in [(a, true), if (half) (b, false)]) ...[
            if (x.name.trim().isEmpty) (issue: AdvertIssue.name, first: first),
            if (!linkOk(x.link)) (issue: AdvertIssue.link, first: first),
          ],
          for (final light in [true, false])
            if (brandOf(light).print != PieceText.nothing &&
                stampOf(light) == null &&
                brandOf(light).name.trim().isNotEmpty &&
                (light || half || twoWords))
              if (wordsOf(light).isEmpty)
                (issue: AdvertIssue.words, first: light)
              else if (wordsOf(light).length > maxPieceWords ||
                  letterSize(wordsOf(light)) < minLetterSize)
                (issue: AdvertIssue.tooSmall, first: light),
        ];

  Advert copy() => Advert()
    ..mode = mode
    ..a = a.copy()
    ..b = b.copy()
    ..pieces = pieces
    ..ownLight = ownLight
    ..ownDark = ownDark
    ..twoWords = twoWords
    ..darkWords = darkWords
    ..wallOn = wallOn
    ..wallOwn = wallOwn
    ..boardId = boardId;
}
