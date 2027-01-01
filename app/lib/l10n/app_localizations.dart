import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_lg.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_sw.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L
/// returned by `L.of(context)`.
///
/// Applications need to include `L.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L.localizationsDelegates,
///   supportedLocales: L.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L.supportedLocales
/// property.
abstract class L {
  L(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L of(BuildContext context) {
    return Localizations.of<L>(context, L)!;
  }

  static const LocalizationsDelegate<L> delegate = _LDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('lg'),
    Locale('pt'),
    Locale('sw'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Licheckers'**
  String get appTitle;

  /// No description provided for @navPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get navPlay;

  /// No description provided for @navTournaments.
  ///
  /// In en, this message translates to:
  /// **'Tournaments'**
  String get navTournaments;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @infoTooltip.
  ///
  /// In en, this message translates to:
  /// **'What is this?'**
  String get infoTooltip;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @white.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get white;

  /// No description provided for @black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get black;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @variant_english.
  ///
  /// In en, this message translates to:
  /// **'English (American)'**
  String get variant_english;

  /// No description provided for @variant_international.
  ///
  /// In en, this message translates to:
  /// **'International'**
  String get variant_international;

  /// No description provided for @variant_brazilian.
  ///
  /// In en, this message translates to:
  /// **'Brazilian'**
  String get variant_brazilian;

  /// No description provided for @variant_russian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get variant_russian;

  /// No description provided for @variant_italian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get variant_italian;

  /// No description provided for @variant_spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get variant_spanish;

  /// No description provided for @variant_turkish.
  ///
  /// In en, this message translates to:
  /// **'Turkish (Dama)'**
  String get variant_turkish;

  /// No description provided for @variant_frisian.
  ///
  /// In en, this message translates to:
  /// **'Frisian'**
  String get variant_frisian;

  /// No description provided for @variant_canadian.
  ///
  /// In en, this message translates to:
  /// **'Canadian'**
  String get variant_canadian;

  /// No description provided for @tagFlyingKings.
  ///
  /// In en, this message translates to:
  /// **'flying kings'**
  String get tagFlyingKings;

  /// No description provided for @tagShortKings.
  ///
  /// In en, this message translates to:
  /// **'short kings'**
  String get tagShortKings;

  /// No description provided for @tagStraightMoves.
  ///
  /// In en, this message translates to:
  /// **'straight moves'**
  String get tagStraightMoves;

  /// No description provided for @tagCaptures8.
  ///
  /// In en, this message translates to:
  /// **'captures in 8 directions'**
  String get tagCaptures8;

  /// No description provided for @tagMenNoKings.
  ///
  /// In en, this message translates to:
  /// **'men cannot take kings'**
  String get tagMenNoKings;

  /// No description provided for @tagFreeChoice.
  ///
  /// In en, this message translates to:
  /// **'free choice of capture'**
  String get tagFreeChoice;

  /// No description provided for @tagMenForward.
  ///
  /// In en, this message translates to:
  /// **'men capture forward only'**
  String get tagMenForward;

  /// No description provided for @tagMustTakeMost.
  ///
  /// In en, this message translates to:
  /// **'must take the most pieces'**
  String get tagMustTakeMost;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToPlay;

  /// No description provided for @ruleBoardDiag.
  ///
  /// In en, this message translates to:
  /// **'Board: {size}x{size}. Each player starts with {count} men on the dark squares.'**
  String ruleBoardDiag(int size, int count);

  /// No description provided for @ruleBoardAll.
  ///
  /// In en, this message translates to:
  /// **'Board: {size}x{size}. Each player starts with {count} men, using every square.'**
  String ruleBoardAll(int size, int count);

  /// No description provided for @ruleWhiteFirst.
  ///
  /// In en, this message translates to:
  /// **'White moves first.'**
  String get ruleWhiteFirst;

  /// No description provided for @ruleBlackFirst.
  ///
  /// In en, this message translates to:
  /// **'Black moves first.'**
  String get ruleBlackFirst;

  /// No description provided for @ruleMenMoveDiag.
  ///
  /// In en, this message translates to:
  /// **'Men move one square diagonally forward.'**
  String get ruleMenMoveDiag;

  /// No description provided for @ruleMenMoveStraight.
  ///
  /// In en, this message translates to:
  /// **'Men move one square straight forward or sideways.'**
  String get ruleMenMoveStraight;

  /// No description provided for @ruleMenCapture8.
  ///
  /// In en, this message translates to:
  /// **'Men capture in all 8 directions: diagonally and in straight lines.'**
  String get ruleMenCapture8;

  /// No description provided for @ruleMenCaptureStraight.
  ///
  /// In en, this message translates to:
  /// **'Men capture by jumping straight forward or sideways.'**
  String get ruleMenCaptureStraight;

  /// No description provided for @ruleMenCaptureBoth.
  ///
  /// In en, this message translates to:
  /// **'Men capture forward and backward.'**
  String get ruleMenCaptureBoth;

  /// No description provided for @ruleMenCaptureForward.
  ///
  /// In en, this message translates to:
  /// **'Men capture forward only.'**
  String get ruleMenCaptureForward;

  /// No description provided for @ruleMenNoKings.
  ///
  /// In en, this message translates to:
  /// **'A man is not allowed to capture a king.'**
  String get ruleMenNoKings;

  /// No description provided for @ruleKingsFlyDiag.
  ///
  /// In en, this message translates to:
  /// **'Kings fly: they slide any number of empty squares diagonally, and can capture from far away.'**
  String get ruleKingsFlyDiag;

  /// No description provided for @ruleKingsFlyStraight.
  ///
  /// In en, this message translates to:
  /// **'Kings fly: they slide any number of empty squares in a straight line, and can capture from far away.'**
  String get ruleKingsFlyStraight;

  /// No description provided for @ruleKingsShort.
  ///
  /// In en, this message translates to:
  /// **'Kings move one square in any diagonal direction.'**
  String get ruleKingsShort;

  /// No description provided for @ruleMustCapture.
  ///
  /// In en, this message translates to:
  /// **'If you can capture, you must. A capture chain must be finished.'**
  String get ruleMustCapture;

  /// No description provided for @rulePriorityNone.
  ///
  /// In en, this message translates to:
  /// **'If several captures are possible, you choose which one.'**
  String get rulePriorityNone;

  /// No description provided for @rulePriorityMax.
  ///
  /// In en, this message translates to:
  /// **'You must choose the capture that takes the most pieces.'**
  String get rulePriorityMax;

  /// No description provided for @rulePrioritySpanish.
  ///
  /// In en, this message translates to:
  /// **'You must take the most pieces. If equal, the capture with the most kings.'**
  String get rulePrioritySpanish;

  /// No description provided for @rulePriorityItalian.
  ///
  /// In en, this message translates to:
  /// **'You must take the most pieces. If equal: capture with a king, then take the most kings, then the chain that meets a king first.'**
  String get rulePriorityItalian;

  /// No description provided for @rulePriorityFrisian.
  ///
  /// In en, this message translates to:
  /// **'You must take the highest value (a king counts a little less than two men). If equal, a king must do the capturing.'**
  String get rulePriorityFrisian;

  /// No description provided for @ruleRemoveAsJumped.
  ///
  /// In en, this message translates to:
  /// **'A captured piece leaves the board the moment it is jumped.'**
  String get ruleRemoveAsJumped;

  /// No description provided for @ruleRemoveAfter.
  ///
  /// In en, this message translates to:
  /// **'Captured pieces are lifted off together after the move. Until then they block the way and cannot be jumped twice.'**
  String get ruleRemoveAfter;

  /// No description provided for @ruleNoTurnBack.
  ///
  /// In en, this message translates to:
  /// **'Inside one capture you may not turn back 180 degrees.'**
  String get ruleNoTurnBack;

  /// No description provided for @rulePromoStop.
  ///
  /// In en, this message translates to:
  /// **'A man that reaches the last row becomes a king and the move ends.'**
  String get rulePromoStop;

  /// No description provided for @rulePromoAsMan.
  ///
  /// In en, this message translates to:
  /// **'A man becomes a king only if its move ENDS on the last row. If it passes through during a capture, it stays a man.'**
  String get rulePromoAsMan;

  /// No description provided for @rulePromoAsKing.
  ///
  /// In en, this message translates to:
  /// **'A man that reaches the last row during a capture becomes a king at once and keeps capturing as a king.'**
  String get rulePromoAsKing;

  /// No description provided for @ruleKingLimit.
  ///
  /// In en, this message translates to:
  /// **'The same king may make only {n} quiet moves in a row while you still have men.'**
  String ruleKingLimit(int n);

  /// No description provided for @ruleLose.
  ///
  /// In en, this message translates to:
  /// **'You lose if you have no pieces or no legal move.'**
  String get ruleLose;

  /// No description provided for @ruleDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw: the same position three times, or {n} moves each with no capture and no man move.'**
  String ruleDraw(int n);

  /// No description provided for @sectionGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get sectionGame;

  /// No description provided for @variantsInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Variants'**
  String get variantsInfoTitle;

  /// No description provided for @variantsInfoText.
  ///
  /// In en, this message translates to:
  /// **'Checkers is played with different rules around the world. Pick one here. Open Learn to read the rules of each game.'**
  String get variantsInfoText;

  /// No description provided for @opponent.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get opponent;

  /// No description provided for @computer.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get computer;

  /// No description provided for @twoPlayers.
  ///
  /// In en, this message translates to:
  /// **'Two players'**
  String get twoPlayers;

  /// No description provided for @botLevelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bot levels'**
  String get botLevelsTitle;

  /// No description provided for @botLevelsText.
  ///
  /// In en, this message translates to:
  /// **'There are 18 computer players. Level 1 plays almost at random. Higher levels look more moves ahead and make fewer mistakes. The top levels think for a few seconds.'**
  String get botLevelsText;

  /// No description provided for @levelN.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String levelN(int n);

  /// No description provided for @passDevice.
  ///
  /// In en, this message translates to:
  /// **'Pass the device after each move.'**
  String get passDevice;

  /// No description provided for @yourColour.
  ///
  /// In en, this message translates to:
  /// **'Your colour'**
  String get yourColour;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get startGame;

  /// No description provided for @bot1.
  ///
  /// In en, this message translates to:
  /// **'Moves mostly at random and loves giving pieces away.'**
  String get bot1;

  /// No description provided for @bot2.
  ///
  /// In en, this message translates to:
  /// **'Just here for a good time. Often walks into your jumps.'**
  String get bot2;

  /// No description provided for @bot3.
  ///
  /// In en, this message translates to:
  /// **'Learning the basics. Understands that jumping is good.'**
  String get bot3;

  /// No description provided for @bot4.
  ///
  /// In en, this message translates to:
  /// **'Your average park player. Solid but predictable.'**
  String get bot4;

  /// No description provided for @bot5.
  ///
  /// In en, this message translates to:
  /// **'Starts looking for double jumps and center control.'**
  String get bot5;

  /// No description provided for @bot6.
  ///
  /// In en, this message translates to:
  /// **'Very cautious. Prefers keeping pieces in the back row.'**
  String get bot6;

  /// No description provided for @bot7.
  ///
  /// In en, this message translates to:
  /// **'Aggressively attacking. Likes to force exchanges.'**
  String get bot7;

  /// No description provided for @bot8.
  ///
  /// In en, this message translates to:
  /// **'A regular at the local checkers club.'**
  String get bot8;

  /// No description provided for @bot9.
  ///
  /// In en, this message translates to:
  /// **'Studies the theory. Very efficient in the endgame.'**
  String get bot9;

  /// No description provided for @bot10.
  ///
  /// In en, this message translates to:
  /// **'A regional champion. Very few mistakes.'**
  String get bot10;

  /// No description provided for @bot11.
  ///
  /// In en, this message translates to:
  /// **'Deep tactical vision. Will trap your king easily.'**
  String get bot11;

  /// No description provided for @bot12.
  ///
  /// In en, this message translates to:
  /// **'Looks far ahead. Controls the board rhythm.'**
  String get bot12;

  /// No description provided for @bot13.
  ///
  /// In en, this message translates to:
  /// **'National level strength. Incredibly hard to beat.'**
  String get bot13;

  /// No description provided for @bot14.
  ///
  /// In en, this message translates to:
  /// **'World-class positioning. Every move has a purpose.'**
  String get bot14;

  /// No description provided for @bot15.
  ///
  /// In en, this message translates to:
  /// **'Pattern recognition like a machine. Unyielding.'**
  String get bot15;

  /// No description provided for @bot16.
  ///
  /// In en, this message translates to:
  /// **'A beast of a player. Punishes the slightest inaccuracy.'**
  String get bot16;

  /// No description provided for @bot17.
  ///
  /// In en, this message translates to:
  /// **'Supercomputer-level calculation.'**
  String get bot17;

  /// No description provided for @bot18.
  ///
  /// In en, this message translates to:
  /// **'The strongest bot here: thinks as deep as time allows.'**
  String get bot18;

  /// No description provided for @noGame.
  ///
  /// In en, this message translates to:
  /// **'No game'**
  String get noGame;

  /// No description provided for @moves.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get moves;

  /// No description provided for @mustCapture.
  ///
  /// In en, this message translates to:
  /// **'You must capture'**
  String get mustCapture;

  /// No description provided for @isThinking.
  ///
  /// In en, this message translates to:
  /// **'{name} is thinking…'**
  String isThinking(String name);

  /// No description provided for @toMove.
  ///
  /// In en, this message translates to:
  /// **'{name} to move'**
  String toMove(String name);

  /// No description provided for @drawBecause.
  ///
  /// In en, this message translates to:
  /// **'Draw · {reason}'**
  String drawBecause(String reason);

  /// No description provided for @wonBecause.
  ///
  /// In en, this message translates to:
  /// **'{name} won · {reason}'**
  String wonBecause(String name, String reason);

  /// No description provided for @reasonResign.
  ///
  /// In en, this message translates to:
  /// **'resignation'**
  String get reasonResign;

  /// No description provided for @reasonNoMoves.
  ///
  /// In en, this message translates to:
  /// **'no legal moves'**
  String get reasonNoMoves;

  /// No description provided for @reasonRepetition.
  ///
  /// In en, this message translates to:
  /// **'same position three times'**
  String get reasonRepetition;

  /// No description provided for @reasonNoProgress.
  ///
  /// In en, this message translates to:
  /// **'{n} moves each without progress'**
  String reasonNoProgress(int n);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @resign.
  ///
  /// In en, this message translates to:
  /// **'Resign'**
  String get resign;

  /// No description provided for @resignQ.
  ///
  /// In en, this message translates to:
  /// **'Resign this game?'**
  String get resignQ;

  /// No description provided for @resignBody.
  ///
  /// In en, this message translates to:
  /// **'Your opponent wins.'**
  String get resignBody;

  /// No description provided for @keepPlaying.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get keepPlaying;

  /// No description provided for @noMovesYet.
  ///
  /// In en, this message translates to:
  /// **'No moves yet'**
  String get noMovesYet;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languagePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languagePhone;

  /// No description provided for @translationNote.
  ///
  /// In en, this message translates to:
  /// **'Translations are new. Some words may still need checking by a native speaker.'**
  String get translationNote;

  /// No description provided for @display.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get display;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @showInfo.
  ///
  /// In en, this message translates to:
  /// **'Show info buttons'**
  String get showInfo;

  /// No description provided for @showInfoSub.
  ///
  /// In en, this message translates to:
  /// **'The small (i) buttons that explain things'**
  String get showInfoSub;

  /// No description provided for @boardAndPieces.
  ///
  /// In en, this message translates to:
  /// **'Board and pieces'**
  String get boardAndPieces;

  /// No description provided for @yourLookTitle.
  ///
  /// In en, this message translates to:
  /// **'Your look only'**
  String get yourLookTitle;

  /// No description provided for @yourLookText.
  ///
  /// In en, this message translates to:
  /// **'These choices change only your screen. In an online game your opponent keeps their own board and pieces.'**
  String get yourLookText;

  /// No description provided for @board.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get board;

  /// No description provided for @pieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get pieces;

  /// No description provided for @squareNumbers.
  ///
  /// In en, this message translates to:
  /// **'Square numbers'**
  String get squareNumbers;

  /// No description provided for @showLegal.
  ///
  /// In en, this message translates to:
  /// **'Show legal moves'**
  String get showLegal;

  /// No description provided for @showLegalSub.
  ///
  /// In en, this message translates to:
  /// **'Dots where a piece can go, and a ring on pieces that must capture'**
  String get showLegalSub;

  /// No description provided for @pieceAnimation.
  ///
  /// In en, this message translates to:
  /// **'Piece animation'**
  String get pieceAnimation;

  /// No description provided for @animOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get animOff;

  /// No description provided for @animFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get animFast;

  /// No description provided for @animNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get animNormal;

  /// No description provided for @animSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get animSlow;

  /// No description provided for @rulesOfVariants.
  ///
  /// In en, this message translates to:
  /// **'Rules of every variant'**
  String get rulesOfVariants;

  /// No description provided for @rulesOfVariantsSub.
  ///
  /// In en, this message translates to:
  /// **'How each of the 9 games is played'**
  String get rulesOfVariantsSub;

  /// No description provided for @installApp.
  ///
  /// In en, this message translates to:
  /// **'Install app'**
  String get installApp;

  /// No description provided for @installAppSub.
  ///
  /// In en, this message translates to:
  /// **'Put Licheckers on your home screen. Works offline.'**
  String get installAppSub;

  /// No description provided for @board_walnut.
  ///
  /// In en, this message translates to:
  /// **'Walnut'**
  String get board_walnut;

  /// No description provided for @board_forest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get board_forest;

  /// No description provided for @board_ocean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get board_ocean;

  /// No description provided for @board_midnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get board_midnight;

  /// No description provided for @board_sunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get board_sunset;

  /// No description provided for @board_clear_green.
  ///
  /// In en, this message translates to:
  /// **'Clear Green'**
  String get board_clear_green;

  /// No description provided for @board_clear_brown.
  ///
  /// In en, this message translates to:
  /// **'Clear Brown'**
  String get board_clear_brown;

  /// No description provided for @board_clear_blue.
  ///
  /// In en, this message translates to:
  /// **'Clear Blue'**
  String get board_clear_blue;

  /// No description provided for @board_clear_red.
  ///
  /// In en, this message translates to:
  /// **'Clear Red'**
  String get board_clear_red;

  /// No description provided for @board_contrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get board_contrast;

  /// No description provided for @piece_classic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get piece_classic;

  /// No description provided for @piece_wood.
  ///
  /// In en, this message translates to:
  /// **'Wood'**
  String get piece_wood;

  /// No description provided for @piece_glass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get piece_glass;

  /// No description provided for @piece_ruby.
  ///
  /// In en, this message translates to:
  /// **'Ivory & Ruby'**
  String get piece_ruby;

  /// No description provided for @piece_flat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get piece_flat;

  /// No description provided for @installTitle.
  ///
  /// In en, this message translates to:
  /// **'Install Licheckers'**
  String get installTitle;

  /// No description provided for @installBody.
  ///
  /// In en, this message translates to:
  /// **'Faster to open, works offline, no app store needed.'**
  String get installBody;

  /// No description provided for @installNow.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get installNow;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @installIosTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to your Home Screen'**
  String get installIosTitle;

  /// No description provided for @installIosBody.
  ///
  /// In en, this message translates to:
  /// **'In Safari, tap the Share button, then “Add to Home Screen”.'**
  String get installIosBody;

  /// No description provided for @installDone.
  ///
  /// In en, this message translates to:
  /// **'Licheckers is installed.'**
  String get installDone;

  /// No description provided for @clock_bullet.
  ///
  /// In en, this message translates to:
  /// **'Bullet'**
  String get clock_bullet;

  /// No description provided for @clock_blitz.
  ///
  /// In en, this message translates to:
  /// **'Blitz'**
  String get clock_blitz;

  /// No description provided for @clock_rapid.
  ///
  /// In en, this message translates to:
  /// **'Rapid'**
  String get clock_rapid;

  /// No description provided for @clock_classic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get clock_classic;

  /// No description provided for @startsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in {time}'**
  String startsIn(String time);

  /// No description provided for @liveEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Live: ends in {time}'**
  String liveEndsIn(String time);

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @leftHM.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m'**
  String leftHM(int h, int m);

  /// No description provided for @leftMS.
  ///
  /// In en, this message translates to:
  /// **'{m}m {s}s'**
  String leftMS(int m, int s);

  /// No description provided for @durM.
  ///
  /// In en, this message translates to:
  /// **'{m} min'**
  String durM(int m);

  /// No description provided for @durH.
  ///
  /// In en, this message translates to:
  /// **'{h} h'**
  String durH(int h);

  /// No description provided for @durHM.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min'**
  String durHM(int h, int m);

  /// No description provided for @place.
  ///
  /// In en, this message translates to:
  /// **'{n, select, 1{1st} 2{2nd} 3{3rd} other{{n}th}}'**
  String place(String n);

  /// No description provided for @arena.
  ///
  /// In en, this message translates to:
  /// **'Arena'**
  String get arena;

  /// No description provided for @swiss.
  ///
  /// In en, this message translates to:
  /// **'Swiss'**
  String get swiss;

  /// No description provided for @createTournament.
  ///
  /// In en, this message translates to:
  /// **'Create a tournament'**
  String get createTournament;

  /// No description provided for @clockTypesText.
  ///
  /// In en, this message translates to:
  /// **'Bullet: 1 to 2 minutes each, very fast.\nBlitz: 3 to 5 minutes each.\nRapid: 10 to 15 minutes each.\nClassic: 20 to 30 minutes each.\n\nA second number like 3+2 means 2 seconds are added after every move.'**
  String get clockTypesText;

  /// No description provided for @yours.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get yours;

  /// No description provided for @joinedTag.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get joinedTag;

  /// No description provided for @presentedBy.
  ///
  /// In en, this message translates to:
  /// **'Presented by {names}'**
  String presentedBy(String names);

  /// No description provided for @hostedBy.
  ///
  /// In en, this message translates to:
  /// **'Hosted by {host}'**
  String hostedBy(String host);

  /// No description provided for @entry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get entry;

  /// No description provided for @prizePool.
  ///
  /// In en, this message translates to:
  /// **'Prize pool'**
  String get prizePool;

  /// No description provided for @players.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get players;

  /// No description provided for @createTitle.
  ///
  /// In en, this message translates to:
  /// **'Create tournament'**
  String get createTitle;

  /// No description provided for @secAbout.
  ///
  /// In en, this message translates to:
  /// **'1. About'**
  String get secAbout;

  /// No description provided for @tournamentName.
  ///
  /// In en, this message translates to:
  /// **'Tournament name'**
  String get tournamentName;

  /// No description provided for @secFormat.
  ///
  /// In en, this message translates to:
  /// **'2. Format'**
  String get secFormat;

  /// No description provided for @arenaInfo.
  ///
  /// In en, this message translates to:
  /// **'Join any time before the end. Play as many games as you can. A win is 3 points, a draw 1, a loss 0. Most points when the clock ends wins.\n\nBest for big crowds, because people can arrive late.'**
  String get arenaInfo;

  /// No description provided for @swissInfo.
  ///
  /// In en, this message translates to:
  /// **'A fixed number of rounds. Each round you are matched with someone who has a similar score. Everyone plays every round. Most points after the last round wins.\n\nBest for smaller, serious events (up to about 200 players). You can only join before round 1 starts.'**
  String get swissInfo;

  /// No description provided for @notEnoughRounds.
  ///
  /// In en, this message translates to:
  /// **'Not enough time for 3 rounds. Make the tournament longer or the clock faster.'**
  String get notEnoughRounds;

  /// No description provided for @roundsFit.
  ///
  /// In en, this message translates to:
  /// **'Rounds: {n} (up to {max} fit)'**
  String roundsFit(int n, int max);

  /// No description provided for @secClock.
  ///
  /// In en, this message translates to:
  /// **'3. Clock'**
  String get secClock;

  /// No description provided for @clockTitle.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get clockTitle;

  /// No description provided for @clockInfo.
  ///
  /// In en, this message translates to:
  /// **'Every tournament game has a clock, so a slow player cannot stall the whole event. The second number is extra seconds added after every move.'**
  String get clockInfo;

  /// No description provided for @minutesPerPlayer.
  ///
  /// In en, this message translates to:
  /// **'Minutes per player: {n}'**
  String minutesPerPlayer(int n);

  /// No description provided for @secondsAdded.
  ///
  /// In en, this message translates to:
  /// **'Seconds added after each move: {n}'**
  String secondsAdded(int n);

  /// No description provided for @longGame.
  ///
  /// In en, this message translates to:
  /// **'{clock}. A long game lasts about {n} minutes.'**
  String longGame(String clock, int n);

  /// No description provided for @secWhen.
  ///
  /// In en, this message translates to:
  /// **'4. When'**
  String get secWhen;

  /// No description provided for @whenTitle.
  ///
  /// In en, this message translates to:
  /// **'Start and length'**
  String get whenTitle;

  /// No description provided for @whenInfo.
  ///
  /// In en, this message translates to:
  /// **'Tournaments are short on purpose: 30 minutes to 4 hours. Players see a live countdown to the start, then to the end. No new games are paired in the last minutes; games already running may finish.'**
  String get whenInfo;

  /// No description provided for @in1h.
  ///
  /// In en, this message translates to:
  /// **'In 1 hour'**
  String get in1h;

  /// No description provided for @in3h.
  ///
  /// In en, this message translates to:
  /// **'In 3 hours'**
  String get in3h;

  /// No description provided for @in8h.
  ///
  /// In en, this message translates to:
  /// **'In 8 hours'**
  String get in8h;

  /// No description provided for @pickDateTime.
  ///
  /// In en, this message translates to:
  /// **'Pick date and time'**
  String get pickDateTime;

  /// No description provided for @startsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts: {time}'**
  String startsAt(String time);

  /// No description provided for @lengthIs.
  ///
  /// In en, this message translates to:
  /// **'Length: {d}'**
  String lengthIs(String d);

  /// No description provided for @endsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends: {time}'**
  String endsAt(String time);

  /// No description provided for @roundsFitIn.
  ///
  /// In en, this message translates to:
  /// **'About {n} rounds fit in {d}.'**
  String roundsFitIn(int n, String d);

  /// No description provided for @secMoney.
  ///
  /// In en, this message translates to:
  /// **'5. Players and money'**
  String get secMoney;

  /// No description provided for @moneyTitle.
  ///
  /// In en, this message translates to:
  /// **'How the money works'**
  String get moneyTitle;

  /// No description provided for @moneyInfo.
  ///
  /// In en, this message translates to:
  /// **'You lock the whole prize pool when you create the tournament. Players pay the entry fee to join. Winners are paid from your locked prize pool. The entry fees are yours. The platform takes {pct}% of your profit only (entry fees minus prize pool). If the entries do not cover the pool, the platform takes nothing.\n\nIf the tournament is cancelled before it starts, everyone is refunded. Once it starts, the money is locked.'**
  String moneyInfo(int pct);

  /// No description provided for @minPlayers.
  ///
  /// In en, this message translates to:
  /// **'Min players'**
  String get minPlayers;

  /// No description provided for @maxPlayers.
  ///
  /// In en, this message translates to:
  /// **'Max players'**
  String get maxPlayers;

  /// No description provided for @entryFee.
  ///
  /// In en, this message translates to:
  /// **'Entry fee'**
  String get entryFee;

  /// No description provided for @winnerSplit.
  ///
  /// In en, this message translates to:
  /// **'Winner split'**
  String get winnerSplit;

  /// No description provided for @winnerSplitInfo.
  ///
  /// In en, this message translates to:
  /// **'How the prize pool is shared between the top places. Rounding leftovers go to first place.'**
  String get winnerSplitInfo;

  /// No description provided for @split_winner.
  ///
  /// In en, this message translates to:
  /// **'Winner takes all'**
  String get split_winner;

  /// No description provided for @split_top3.
  ///
  /// In en, this message translates to:
  /// **'Top 3'**
  String get split_top3;

  /// No description provided for @split_top5.
  ///
  /// In en, this message translates to:
  /// **'Top 5'**
  String get split_top5;

  /// No description provided for @whatIf.
  ///
  /// In en, this message translates to:
  /// **'What if this many players join?'**
  String get whatIf;

  /// No description provided for @whatIfTitle.
  ///
  /// In en, this message translates to:
  /// **'Your money, worked out'**
  String get whatIfTitle;

  /// No description provided for @whatIfInfo.
  ///
  /// In en, this message translates to:
  /// **'Move the slider to see what you would earn. The platform cut is taken from your profit only.'**
  String get whatIfInfo;

  /// No description provided for @feesCollected.
  ///
  /// In en, this message translates to:
  /// **'Entry fees collected'**
  String get feesCollected;

  /// No description provided for @poolYouLocked.
  ///
  /// In en, this message translates to:
  /// **'Prize pool you locked'**
  String get poolYouLocked;

  /// No description provided for @platformShare.
  ///
  /// In en, this message translates to:
  /// **'Platform share ({pct}% of profit)'**
  String platformShare(int pct);

  /// No description provided for @youEndWith.
  ///
  /// In en, this message translates to:
  /// **'You end with'**
  String get youEndWith;

  /// No description provided for @breakEven.
  ///
  /// In en, this message translates to:
  /// **'You break even at {n} players. Below that you lose part of the pool.'**
  String breakEven(int n);

  /// No description provided for @secSponsor.
  ///
  /// In en, this message translates to:
  /// **'6. Advertising (optional)'**
  String get secSponsor;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @fromLink.
  ///
  /// In en, this message translates to:
  /// **'From a link'**
  String get fromLink;

  /// No description provided for @linkTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a picture from a link'**
  String get linkTitle;

  /// No description provided for @linkHelp.
  ///
  /// In en, this message translates to:
  /// **'Paste the address of the picture itself (it usually ends in .png or .jpg). Some websites block other apps from using their pictures. If that happens, download the picture and use Upload instead.'**
  String get linkHelp;

  /// No description provided for @somethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String somethingWrong(String error);

  /// No description provided for @secOptions.
  ///
  /// In en, this message translates to:
  /// **'7. Options'**
  String get secOptions;

  /// No description provided for @allowVoice.
  ///
  /// In en, this message translates to:
  /// **'Allow voice chat in games'**
  String get allowVoice;

  /// No description provided for @allowVoiceSub.
  ///
  /// In en, this message translates to:
  /// **'Players can still choose to talk or not'**
  String get allowVoiceSub;

  /// No description provided for @watchDelay.
  ///
  /// In en, this message translates to:
  /// **'Live watching delay'**
  String get watchDelay;

  /// No description provided for @watchDelayTitle.
  ///
  /// In en, this message translates to:
  /// **'Watching delay'**
  String get watchDelayTitle;

  /// No description provided for @watchDelayInfo.
  ///
  /// In en, this message translates to:
  /// **'Other people can watch the top games live. In paid tournaments their view is a few seconds late, so nobody can pass the best move to a player.'**
  String get watchDelayInfo;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String seconds(int n);

  /// No description provided for @moreProblems.
  ///
  /// In en, this message translates to:
  /// **'{first}  (+{n} more)'**
  String moreProblems(String first, int n);

  /// No description provided for @youPayNow.
  ///
  /// In en, this message translates to:
  /// **'You pay now'**
  String get youPayNow;

  /// No description provided for @lockAndCreate.
  ///
  /// In en, this message translates to:
  /// **'Lock prize pool and create'**
  String get lockAndCreate;

  /// No description provided for @confirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock the prize pool and create?'**
  String get confirmTitle;

  /// No description provided for @confirmPay.
  ///
  /// In en, this message translates to:
  /// **'You pay {total} now:'**
  String confirmPay(String total);

  /// No description provided for @confirmPool.
  ///
  /// In en, this message translates to:
  /// **'Prize pool (locked): {amount}'**
  String confirmPool(String amount);

  /// No description provided for @confirmFee.
  ///
  /// In en, this message translates to:
  /// **'Creation fee: {amount}'**
  String confirmFee(String amount);

  /// No description provided for @confirmRules.
  ///
  /// In en, this message translates to:
  /// **'If the tournament is cancelled before it starts, every player gets their entry fee back and your prize pool returns to you. Once it starts, the prize pool stays locked until the winners are paid.'**
  String get confirmRules;

  /// No description provided for @p_nameShort.
  ///
  /// In en, this message translates to:
  /// **'Give the tournament a name (3+ letters).'**
  String get p_nameShort;

  /// No description provided for @p_clockRange.
  ///
  /// In en, this message translates to:
  /// **'The clock is outside the {type} range.'**
  String p_clockRange(String type);

  /// No description provided for @p_lengthRange.
  ///
  /// In en, this message translates to:
  /// **'Length must be between 30 minutes and 4 hours.'**
  String get p_lengthRange;

  /// No description provided for @p_startSoon.
  ///
  /// In en, this message translates to:
  /// **'Start at least 30 minutes from now.'**
  String get p_startSoon;

  /// No description provided for @p_sponsoredStartSoon.
  ///
  /// In en, this message translates to:
  /// **'Sponsored tournaments must start at least 6 hours from now, so the artwork can be checked.'**
  String get p_sponsoredStartSoon;

  /// No description provided for @p_swissFew.
  ///
  /// In en, this message translates to:
  /// **'Only {n} Swiss rounds fit. Make it longer or the clock faster.'**
  String p_swissFew(int n);

  /// No description provided for @p_swissTooMany.
  ///
  /// In en, this message translates to:
  /// **'At most {n} rounds fit in this time.'**
  String p_swissTooMany(int n);

  /// No description provided for @p_arenaTooSlow.
  ///
  /// In en, this message translates to:
  /// **'This clock is too slow for this time window. Make the tournament longer or the clock faster.'**
  String get p_arenaTooSlow;

  /// No description provided for @p_minPlayers.
  ///
  /// In en, this message translates to:
  /// **'At least 2 players are needed.'**
  String get p_minPlayers;

  /// No description provided for @p_maxBelowMin.
  ///
  /// In en, this message translates to:
  /// **'Maximum players must be at least the minimum.'**
  String get p_maxBelowMin;

  /// No description provided for @p_poolTooSmall.
  ///
  /// In en, this message translates to:
  /// **'The prize pool must be at least {amount}.'**
  String p_poolTooSmall(String amount);

  /// No description provided for @p_prizesNeedPlayers.
  ///
  /// In en, this message translates to:
  /// **'{n} prizes need at least {n} players.'**
  String p_prizesNeedPlayers(int n);

  /// No description provided for @e_svg.
  ///
  /// In en, this message translates to:
  /// **'SVG files will be accepted once the server can convert them safely. For now please use PNG or JPG.'**
  String get e_svg;

  /// No description provided for @e_type.
  ///
  /// In en, this message translates to:
  /// **'Please use a PNG, JPG or WebP picture.'**
  String get e_type;

  /// No description provided for @e_big.
  ///
  /// In en, this message translates to:
  /// **'The picture is too big. Keep it under 2 MB.'**
  String get e_big;

  /// No description provided for @e_empty.
  ///
  /// In en, this message translates to:
  /// **'The file is empty.'**
  String get e_empty;

  /// No description provided for @e_https.
  ///
  /// In en, this message translates to:
  /// **'Use a full link that starts with https://'**
  String get e_https;

  /// No description provided for @e_link.
  ///
  /// In en, this message translates to:
  /// **'Could not load that link. Some websites block other apps from using their pictures. Download the picture and use Upload instead.'**
  String get e_link;

  /// No description provided for @e_http.
  ///
  /// In en, this message translates to:
  /// **'The website answered with an error ({code}).'**
  String e_http(String code);

  /// No description provided for @e_webpage.
  ///
  /// In en, this message translates to:
  /// **'That link is a web page, not a picture. Open the picture itself and copy its address.'**
  String get e_webpage;

  /// No description provided for @e_notPicture.
  ///
  /// In en, this message translates to:
  /// **'This file is not a picture we can read.'**
  String get e_notPicture;

  /// No description provided for @joinForFree.
  ///
  /// In en, this message translates to:
  /// **'Join for free'**
  String get joinForFree;

  /// No description provided for @joinFor.
  ///
  /// In en, this message translates to:
  /// **'Join for {price}'**
  String joinFor(String price);

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'Tournament created. Share the link below so people can join.'**
  String get created;

  /// No description provided for @fromTo.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}  ({d})'**
  String fromTo(String start, String end, String d);

  /// No description provided for @invitePeople.
  ///
  /// In en, this message translates to:
  /// **'Invite people'**
  String get invitePeople;

  /// No description provided for @shareLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get shareLinkTitle;

  /// No description provided for @shareLinkInfo.
  ///
  /// In en, this message translates to:
  /// **'Send this link on WhatsApp or anywhere. It opens this tournament. New people make an account first, then they enter.'**
  String get shareLinkInfo;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get linkCopied;

  /// No description provided for @prizes.
  ///
  /// In en, this message translates to:
  /// **'Prizes'**
  String get prizes;

  /// No description provided for @joinedCount.
  ///
  /// In en, this message translates to:
  /// **'{n} joined (min {min}, max {max})'**
  String joinedCount(int n, int min, int max);

  /// No description provided for @howItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howItWorks;

  /// No description provided for @pointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Points and ties'**
  String get pointsTitle;

  /// No description provided for @pointsInfo.
  ///
  /// In en, this message translates to:
  /// **'Win 3 points, draw 1, loss 0. If players have the same points, more wins ranks higher, then the head-to-head result, then the strength of opponents, then fewer games, then who reached the score first. So there is always only one first place.'**
  String get pointsInfo;

  /// No description provided for @arenaShort.
  ///
  /// In en, this message translates to:
  /// **'Arena: play as many games as you can. Most points when the clock ends wins.'**
  String get arenaShort;

  /// No description provided for @swissShort.
  ///
  /// In en, this message translates to:
  /// **'Swiss: {n} rounds. Each round you meet someone with a similar score. Join before round 1.'**
  String swissShort(int n);

  /// No description provided for @pointsLine.
  ///
  /// In en, this message translates to:
  /// **'Win = 3 points · Draw = 1 · Loss = 0'**
  String get pointsLine;

  /// No description provided for @voiceOn.
  ///
  /// In en, this message translates to:
  /// **'Voice chat is allowed (opt-in for both players).'**
  String get voiceOn;

  /// No description provided for @voiceOff.
  ///
  /// In en, this message translates to:
  /// **'Voice chat is off in this tournament.'**
  String get voiceOff;

  /// No description provided for @watchNoDelay.
  ///
  /// In en, this message translates to:
  /// **'Live watching: no delay.'**
  String get watchNoDelay;

  /// No description provided for @watchDelayed.
  ///
  /// In en, this message translates to:
  /// **'Live watching is {n} seconds late.'**
  String watchDelayed(int n);

  /// No description provided for @quickEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get quickEasy;

  /// No description provided for @quickMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get quickMedium;

  /// No description provided for @quickHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get quickHard;

  /// No description provided for @twoPlayersSub.
  ///
  /// In en, this message translates to:
  /// **'one device'**
  String get twoPlayersSub;

  /// No description provided for @customTile.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customTile;

  /// No description provided for @customSub.
  ///
  /// In en, this message translates to:
  /// **'your choices'**
  String get customSub;

  /// No description provided for @customTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom game'**
  String get customTitle;

  /// No description provided for @chooseVariant.
  ///
  /// In en, this message translates to:
  /// **'Choose a game'**
  String get chooseVariant;

  /// No description provided for @nextTournament.
  ///
  /// In en, this message translates to:
  /// **'Next tournament'**
  String get nextTournament;

  /// No description provided for @noClock.
  ///
  /// In en, this message translates to:
  /// **'No clock'**
  String get noClock;

  /// No description provided for @reasonTimeout.
  ///
  /// In en, this message translates to:
  /// **'time ran out'**
  String get reasonTimeout;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @sounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds and vibration'**
  String get sounds;

  /// No description provided for @soundsSub.
  ///
  /// In en, this message translates to:
  /// **'Moves, captures, kings, low time and game end'**
  String get soundsSub;

  /// No description provided for @prevMove.
  ///
  /// In en, this message translates to:
  /// **'Previous move'**
  String get prevMove;

  /// No description provided for @nextMove.
  ///
  /// In en, this message translates to:
  /// **'Next move'**
  String get nextMove;

  /// No description provided for @backToGame.
  ///
  /// In en, this message translates to:
  /// **'Back to the game'**
  String get backToGame;

  /// No description provided for @flipBoard.
  ///
  /// In en, this message translates to:
  /// **'Turn the board'**
  String get flipBoard;

  /// No description provided for @reviewGame.
  ///
  /// In en, this message translates to:
  /// **'Review the game'**
  String get reviewGame;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @copyPdn.
  ///
  /// In en, this message translates to:
  /// **'Copy game (PDN)'**
  String get copyPdn;

  /// No description provided for @pdnCopied.
  ///
  /// In en, this message translates to:
  /// **'Game copied. Paste it anywhere to share it.'**
  String get pdnCopied;

  /// No description provided for @qBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get qBest;

  /// No description provided for @qGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get qGood;

  /// No description provided for @qInaccuracy.
  ///
  /// In en, this message translates to:
  /// **'Inaccuracy'**
  String get qInaccuracy;

  /// No description provided for @qMistake.
  ///
  /// In en, this message translates to:
  /// **'Mistake'**
  String get qMistake;

  /// No description provided for @qBlunder.
  ///
  /// In en, this message translates to:
  /// **'Blunder'**
  String get qBlunder;

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'{pct}% accuracy'**
  String accuracy(int pct);

  /// No description provided for @reviewing.
  ///
  /// In en, this message translates to:
  /// **'Checking move {done} of {steps}…'**
  String reviewing(int done, int steps);

  /// No description provided for @nextMistake.
  ///
  /// In en, this message translates to:
  /// **'Next mistake'**
  String get nextMistake;

  /// No description provided for @onlyMove.
  ///
  /// In en, this message translates to:
  /// **'The only legal move.'**
  String get onlyMove;

  /// No description provided for @bestWas.
  ///
  /// In en, this message translates to:
  /// **'Better was {move}.'**
  String bestWas(String move);

  /// No description provided for @showBest.
  ///
  /// In en, this message translates to:
  /// **'Show best'**
  String get showBest;

  /// No description provided for @showPlayed.
  ///
  /// In en, this message translates to:
  /// **'Show played'**
  String get showPlayed;

  /// No description provided for @dailyPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Daily puzzle'**
  String get dailyPuzzle;

  /// No description provided for @dailySub.
  ///
  /// In en, this message translates to:
  /// **'One new puzzle every day.'**
  String get dailySub;

  /// No description provided for @dailyDone.
  ///
  /// In en, this message translates to:
  /// **'Solved today. Come back tomorrow!'**
  String get dailyDone;

  /// No description provided for @puzzles.
  ///
  /// In en, this message translates to:
  /// **'Puzzles'**
  String get puzzles;

  /// No description provided for @puzzlesSub.
  ///
  /// In en, this message translates to:
  /// **'Rating {r} · {n} solved'**
  String puzzlesSub(String r, int n);

  /// No description provided for @noPuzzles.
  ///
  /// In en, this message translates to:
  /// **'No puzzles for this game yet.'**
  String get noPuzzles;

  /// No description provided for @findBest.
  ///
  /// In en, this message translates to:
  /// **'Find the best move for {side}.'**
  String findBest(String side);

  /// No description provided for @keepGoing.
  ///
  /// In en, this message translates to:
  /// **'Good! Keep going.'**
  String get keepGoing;

  /// No description provided for @notBest.
  ///
  /// In en, this message translates to:
  /// **'That\'s not the best move.'**
  String get notBest;

  /// No description provided for @solved.
  ///
  /// In en, this message translates to:
  /// **'Solved!'**
  String get solved;

  /// No description provided for @solutionShown.
  ///
  /// In en, this message translates to:
  /// **'Here is the solution.'**
  String get solutionShown;

  /// No description provided for @puzzleRating.
  ///
  /// In en, this message translates to:
  /// **'Rating {r}'**
  String puzzleRating(String r);

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak {n}'**
  String streak(int n);

  /// No description provided for @puzzleLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String puzzleLevel(int n);

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @showSolution.
  ///
  /// In en, this message translates to:
  /// **'Show solution'**
  String get showSolution;

  /// No description provided for @nextPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Next puzzle'**
  String get nextPuzzle;

  /// No description provided for @lessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessons;

  /// No description provided for @rulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Rules of each game'**
  String get rulesTitle;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {done} of {steps}'**
  String stepOf(int done, int steps);

  /// No description provided for @stepsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 step} other{{n} steps}}'**
  String stepsCount(int n);

  /// No description provided for @lessonWellDone.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get lessonWellDone;

  /// No description provided for @lessonNotQuite.
  ///
  /// In en, this message translates to:
  /// **'Not quite. Try again.'**
  String get lessonNotQuite;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @lsMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Moving your men'**
  String get lsMoveTitle;

  /// No description provided for @lsMove1.
  ///
  /// In en, this message translates to:
  /// **'Men move one square diagonally forward. Tap your man, then tap a dot.'**
  String get lsMove1;

  /// No description provided for @lsMove2.
  ///
  /// In en, this message translates to:
  /// **'Now move your man to the marked square.'**
  String get lsMove2;

  /// No description provided for @lsCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Capturing'**
  String get lsCaptureTitle;

  /// No description provided for @lsCapture1.
  ///
  /// In en, this message translates to:
  /// **'Jump over an enemy piece to an empty square behind it. The piece is captured.'**
  String get lsCapture1;

  /// No description provided for @lsCapture2.
  ///
  /// In en, this message translates to:
  /// **'When you can capture, you must. The ringed piece has to jump.'**
  String get lsCapture2;

  /// No description provided for @lsMultiTitle.
  ///
  /// In en, this message translates to:
  /// **'Multiple jumps'**
  String get lsMultiTitle;

  /// No description provided for @lsMulti1.
  ///
  /// In en, this message translates to:
  /// **'After a jump, keep jumping if you can. Take both pieces in one move.'**
  String get lsMulti1;

  /// No description provided for @lsMulti2.
  ///
  /// In en, this message translates to:
  /// **'Now take three pieces in one move.'**
  String get lsMulti2;

  /// No description provided for @lsKingTitle.
  ///
  /// In en, this message translates to:
  /// **'Kings'**
  String get lsKingTitle;

  /// No description provided for @lsKing1.
  ///
  /// In en, this message translates to:
  /// **'Reach the far row and your man becomes a king.'**
  String get lsKing1;

  /// No description provided for @lsKing2.
  ///
  /// In en, this message translates to:
  /// **'Kings move and capture backwards too. Capture with your king.'**
  String get lsKing2;

  /// No description provided for @lsFlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Flying kings'**
  String get lsFlyTitle;

  /// No description provided for @lsShotTitle.
  ///
  /// In en, this message translates to:
  /// **'Your first tactic: two for one'**
  String get lsShotTitle;

  /// No description provided for @lsShot1.
  ///
  /// In en, this message translates to:
  /// **'Give one man away so your opponent must take it. Then you take two! Find the move.'**
  String get lsShot1;

  /// No description provided for @lsWinTitle.
  ///
  /// In en, this message translates to:
  /// **'Winning the game'**
  String get lsWinTitle;

  /// No description provided for @lsWin1.
  ///
  /// In en, this message translates to:
  /// **'You win when your opponent has no pieces left or cannot move. Capture the last piece.'**
  String get lsWin1;

  /// No description provided for @myGames.
  ///
  /// In en, this message translates to:
  /// **'My games'**
  String get myGames;

  /// No description provided for @recentGames.
  ///
  /// In en, this message translates to:
  /// **'Recent games'**
  String get recentGames;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @noGamesYet.
  ///
  /// In en, this message translates to:
  /// **'Your finished games appear here, ready to review.'**
  String get noGamesYet;

  /// No description provided for @gamesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 game} other{{n} games}}'**
  String gamesCount(int n);

  /// No description provided for @importPdn.
  ///
  /// In en, this message translates to:
  /// **'Open a PDN game'**
  String get importPdn;

  /// No description provided for @pastePdnHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the game text here'**
  String get pastePdnHint;

  /// No description provided for @pdnInvalid.
  ///
  /// In en, this message translates to:
  /// **'This text is not a game we can read.'**
  String get pdnInvalid;

  /// No description provided for @pdnBadMove.
  ///
  /// In en, this message translates to:
  /// **'Move {n} is not legal in this game.'**
  String pdnBadMove(int n);

  /// No description provided for @deleteGame.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteGame;

  /// No description provided for @reasonAbandoned.
  ///
  /// In en, this message translates to:
  /// **'the opponent left'**
  String get reasonAbandoned;

  /// No description provided for @reasonAgreed.
  ///
  /// In en, this message translates to:
  /// **'agreement'**
  String get reasonAgreed;

  /// No description provided for @reasonAborted.
  ///
  /// In en, this message translates to:
  /// **'aborted'**
  String get reasonAborted;

  /// No description provided for @playOnline.
  ///
  /// In en, this message translates to:
  /// **'Play online'**
  String get playOnline;

  /// No description provided for @playersOnline.
  ///
  /// In en, this message translates to:
  /// **'{n} online'**
  String playersOnline(int n);

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connecting;

  /// No description provided for @guestCasual.
  ///
  /// In en, this message translates to:
  /// **'Playing as a guest: casual games only. Sign in for rated games.'**
  String get guestCasual;

  /// No description provided for @playFriend.
  ///
  /// In en, this message translates to:
  /// **'Play a friend'**
  String get playFriend;

  /// No description provided for @watchTv.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get watchTv;

  /// No description provided for @continueGame.
  ///
  /// In en, this message translates to:
  /// **'Your game is still on: continue'**
  String get continueGame;

  /// No description provided for @lookingForOpponent.
  ///
  /// In en, this message translates to:
  /// **'Looking for an opponent…'**
  String get lookingForOpponent;

  /// No description provided for @clockLabel.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get clockLabel;

  /// No description provided for @randomColour.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get randomColour;

  /// No description provided for @makeLink.
  ///
  /// In en, this message translates to:
  /// **'Make an invite link'**
  String get makeLink;

  /// No description provided for @sendThisLink.
  ///
  /// In en, this message translates to:
  /// **'Send this link to your friend:'**
  String get sendThisLink;

  /// No description provided for @orCode.
  ///
  /// In en, this message translates to:
  /// **'or the code {code}'**
  String orCode(String code);

  /// No description provided for @waitingForFriend.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your friend to open it…'**
  String get waitingForFriend;

  /// No description provided for @haveCode.
  ///
  /// In en, this message translates to:
  /// **'Got a code from a friend?'**
  String get haveCode;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Code or link'**
  String get enterCode;

  /// No description provided for @watching.
  ///
  /// In en, this message translates to:
  /// **'You are watching this game.'**
  String get watching;

  /// No description provided for @drawOffered.
  ///
  /// In en, this message translates to:
  /// **'Your opponent offers a draw.'**
  String get drawOffered;

  /// No description provided for @takebackOffered.
  ///
  /// In en, this message translates to:
  /// **'Your opponent asks to take back a move.'**
  String get takebackOffered;

  /// No description provided for @rematchOffered.
  ///
  /// In en, this message translates to:
  /// **'Your opponent wants a rematch.'**
  String get rematchOffered;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get decline;

  /// No description provided for @drawDeclined.
  ///
  /// In en, this message translates to:
  /// **'Draw offer declined.'**
  String get drawDeclined;

  /// No description provided for @takebackDeclined.
  ///
  /// In en, this message translates to:
  /// **'Takeback declined.'**
  String get takebackDeclined;

  /// No description provided for @rematchDeclined.
  ///
  /// In en, this message translates to:
  /// **'Rematch declined.'**
  String get rematchDeclined;

  /// No description provided for @opponentLeftWait.
  ///
  /// In en, this message translates to:
  /// **'Your opponent left. You can claim the win in {n} s.'**
  String opponentLeftWait(int n);

  /// No description provided for @opponentLeft.
  ///
  /// In en, this message translates to:
  /// **'Your opponent left.'**
  String get opponentLeft;

  /// No description provided for @claimWin.
  ///
  /// In en, this message translates to:
  /// **'Claim the win'**
  String get claimWin;

  /// No description provided for @ratingChange.
  ///
  /// In en, this message translates to:
  /// **'Your rating: {rating} ({change})'**
  String ratingChange(String rating, String change);

  /// No description provided for @newOpponent.
  ///
  /// In en, this message translates to:
  /// **'New opponent'**
  String get newOpponent;

  /// No description provided for @rematch.
  ///
  /// In en, this message translates to:
  /// **'Rematch'**
  String get rematch;

  /// No description provided for @rematchSent.
  ///
  /// In en, this message translates to:
  /// **'Rematch sent'**
  String get rematchSent;

  /// No description provided for @abort.
  ///
  /// In en, this message translates to:
  /// **'Cancel game'**
  String get abort;

  /// No description provided for @offerDraw.
  ///
  /// In en, this message translates to:
  /// **'Offer draw'**
  String get offerDraw;

  /// No description provided for @drawSent.
  ///
  /// In en, this message translates to:
  /// **'Draw offered'**
  String get drawSent;

  /// No description provided for @askTakeback.
  ///
  /// In en, this message translates to:
  /// **'Ask to take back'**
  String get askTakeback;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @showChat.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get showChat;

  /// No description provided for @hideChat.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hideChat;

  /// No description provided for @noChat.
  ///
  /// In en, this message translates to:
  /// **'Say hello!'**
  String get noChat;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get typeMessage;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @chatHello.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get chatHello;

  /// No description provided for @chatGoodLuck.
  ///
  /// In en, this message translates to:
  /// **'Good luck!'**
  String get chatGoodLuck;

  /// No description provided for @chatHaveFun.
  ///
  /// In en, this message translates to:
  /// **'Have fun!'**
  String get chatHaveFun;

  /// No description provided for @chatThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get chatThanks;

  /// No description provided for @chatWellPlayed.
  ///
  /// In en, this message translates to:
  /// **'Well played!'**
  String get chatWellPlayed;

  /// No description provided for @chatOops.
  ///
  /// In en, this message translates to:
  /// **'Oops!'**
  String get chatOops;

  /// No description provided for @chatGoodGame.
  ///
  /// In en, this message translates to:
  /// **'Good game!'**
  String get chatGoodGame;

  /// No description provided for @chatRematch.
  ///
  /// In en, this message translates to:
  /// **'Rematch?'**
  String get chatRematch;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errGeneric;

  /// No description provided for @errNoChallenge.
  ///
  /// In en, this message translates to:
  /// **'That code is not valid or has expired.'**
  String get errNoChallenge;

  /// No description provided for @errNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in to do this.'**
  String get errNeedsAccount;

  /// No description provided for @errNeedsEntry.
  ///
  /// In en, this message translates to:
  /// **'Enter the tournament first.'**
  String get errNeedsEntry;

  /// No description provided for @errTournamentFull.
  ///
  /// In en, this message translates to:
  /// **'The tournament is full.'**
  String get errTournamentFull;

  /// No description provided for @errTournamentClosed.
  ///
  /// In en, this message translates to:
  /// **'The tournament is over.'**
  String get errTournamentClosed;

  /// No description provided for @errTooFast.
  ///
  /// In en, this message translates to:
  /// **'Slow down a little.'**
  String get errTooFast;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountsOff.
  ///
  /// In en, this message translates to:
  /// **'Online accounts are not switched on yet.'**
  String get accountsOff;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signInWhy.
  ///
  /// In en, this message translates to:
  /// **'An account keeps your rating, lets you enter paid tournaments and use the wallet.'**
  String get signInWhy;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @usernameRule.
  ///
  /// In en, this message translates to:
  /// **'3 to 20 letters, numbers or _'**
  String get usernameRule;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordRule.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get passwordRule;

  /// No description provided for @checkEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm your account, then sign in.'**
  String get checkEmail;

  /// No description provided for @signInGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInGoogle;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get noAccount;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'We sent you an email to set a new password.'**
  String get resetSent;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @changeUsername.
  ///
  /// In en, this message translates to:
  /// **'Change username'**
  String get changeUsername;

  /// No description provided for @usernameTaken.
  ///
  /// In en, this message translates to:
  /// **'That username is taken.'**
  String get usernameTaken;

  /// No description provided for @ratings.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get ratings;

  /// No description provided for @noRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'Play a rated game to get a rating.'**
  String get noRatingsYet;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @addMoney.
  ///
  /// In en, this message translates to:
  /// **'Add money'**
  String get addMoney;

  /// No description provided for @takeOut.
  ///
  /// In en, this message translates to:
  /// **'Take out'**
  String get takeOut;

  /// No description provided for @payoutDetails.
  ///
  /// In en, this message translates to:
  /// **'Payout details'**
  String get payoutDetails;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet.'**
  String get noHistory;

  /// No description provided for @walletSafety.
  ///
  /// In en, this message translates to:
  /// **'Money moves only through MTN, Airtel and other mobile money networks. We never ask for your PIN.'**
  String get walletSafety;

  /// No description provided for @approveOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Approve the payment on your phone'**
  String get approveOnPhone;

  /// No description provided for @approveOnPhoneSub.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile money PIN in the message that pops up. This screen updates by itself.'**
  String get approveOnPhoneSub;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile money number'**
  String get phoneNumber;

  /// No description provided for @amountUgx.
  ///
  /// In en, this message translates to:
  /// **'Amount (UGX)'**
  String get amountUgx;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @soon.
  ///
  /// In en, this message translates to:
  /// **'soon'**
  String get soon;

  /// No description provided for @testMoney.
  ///
  /// In en, this message translates to:
  /// **'Test money'**
  String get testMoney;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment did not go through.'**
  String get paymentFailed;

  /// No description provided for @paymentSlow.
  ///
  /// In en, this message translates to:
  /// **'No answer from the network yet. Check your history in a few minutes.'**
  String get paymentSlow;

  /// No description provided for @withdrawSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. The money arrives on your phone shortly.'**
  String get withdrawSent;

  /// No description provided for @sendsTo.
  ///
  /// In en, this message translates to:
  /// **'Sends to {network} {number}'**
  String sendsTo(String network, String number);

  /// No description provided for @networkNotConnected.
  ///
  /// In en, this message translates to:
  /// **'This network is not connected yet.'**
  String get networkNotConnected;

  /// No description provided for @badAmount.
  ///
  /// In en, this message translates to:
  /// **'Check the amount.'**
  String get badAmount;

  /// No description provided for @badNumber.
  ///
  /// In en, this message translates to:
  /// **'Check the phone number.'**
  String get badNumber;

  /// No description provided for @notEnoughMoney.
  ///
  /// In en, this message translates to:
  /// **'Not enough money in your wallet.'**
  String get notEnoughMoney;

  /// No description provided for @addPayoutFirst.
  ///
  /// In en, this message translates to:
  /// **'Add your payout details first.'**
  String get addPayoutFirst;

  /// No description provided for @nameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Write your full name.'**
  String get nameTooShort;

  /// No description provided for @payoutWhy.
  ///
  /// In en, this message translates to:
  /// **'Prizes and withdrawals go only to this number. Write your name exactly as it is registered on the number, so the money cannot go to someone else. Only you can see this.'**
  String get payoutWhy;

  /// No description provided for @legalName.
  ///
  /// In en, this message translates to:
  /// **'Full name (as on the number)'**
  String get legalName;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @ledgerDeposit.
  ///
  /// In en, this message translates to:
  /// **'Money added'**
  String get ledgerDeposit;

  /// No description provided for @ledgerWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Money taken out'**
  String get ledgerWithdrawal;

  /// No description provided for @ledgerWithdrawalBack.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal returned'**
  String get ledgerWithdrawalBack;

  /// No description provided for @ledgerEntry.
  ///
  /// In en, this message translates to:
  /// **'Tournament entry'**
  String get ledgerEntry;

  /// No description provided for @ledgerRefund.
  ///
  /// In en, this message translates to:
  /// **'Entry refunded'**
  String get ledgerRefund;

  /// No description provided for @ledgerPrize.
  ///
  /// In en, this message translates to:
  /// **'Prize'**
  String get ledgerPrize;

  /// No description provided for @ledgerPool.
  ///
  /// In en, this message translates to:
  /// **'Prize pool locked'**
  String get ledgerPool;

  /// No description provided for @ledgerPoolBack.
  ///
  /// In en, this message translates to:
  /// **'Prize pool returned'**
  String get ledgerPoolBack;

  /// No description provided for @ledgerHost.
  ///
  /// In en, this message translates to:
  /// **'Entry fees (host)'**
  String get ledgerHost;

  /// No description provided for @ledgerCreation.
  ///
  /// In en, this message translates to:
  /// **'Creation fee'**
  String get ledgerCreation;

  /// No description provided for @ledgerSponsor.
  ///
  /// In en, this message translates to:
  /// **'Sponsor look'**
  String get ledgerSponsor;

  /// No description provided for @signInToEnter.
  ///
  /// In en, this message translates to:
  /// **'Sign in to enter'**
  String get signInToEnter;

  /// No description provided for @enterTournament.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get enterTournament;

  /// No description provided for @enterPays.
  ///
  /// In en, this message translates to:
  /// **'{amount} will be paid from your wallet. If you leave before the start, you get it all back.'**
  String enterPays(String amount);

  /// No description provided for @youAreIn.
  ///
  /// In en, this message translates to:
  /// **'You are in! Come back at the start time.'**
  String get youAreIn;

  /// No description provided for @leaveRefund.
  ///
  /// In en, this message translates to:
  /// **'Leave and get my entry fee back'**
  String get leaveRefund;

  /// No description provided for @refunded.
  ///
  /// In en, this message translates to:
  /// **'You left. The entry fee is back in your wallet.'**
  String get refunded;

  /// No description provided for @standings.
  ///
  /// In en, this message translates to:
  /// **'Standings'**
  String get standings;

  /// No description provided for @noStandingsYet.
  ///
  /// In en, this message translates to:
  /// **'The table appears when the tournament starts.'**
  String get noStandingsYet;

  /// No description provided for @gamesPlayed.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 game} other{{n} games}}'**
  String gamesPlayed(int n);

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'{n} pts'**
  String points(int n);

  /// No description provided for @paidFromWallet.
  ///
  /// In en, this message translates to:
  /// **'This is paid from your wallet now.'**
  String get paidFromWallet;

  /// No description provided for @premoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Premove'**
  String get premoveTitle;

  /// No description provided for @premoveSub.
  ///
  /// In en, this message translates to:
  /// **'Choose your next move while the opponent thinks. It is played the moment it is your turn, if still allowed.'**
  String get premoveSub;

  /// No description provided for @autoCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Play the only capture by itself'**
  String get autoCaptureTitle;

  /// No description provided for @autoCaptureSub.
  ///
  /// In en, this message translates to:
  /// **'When a capture is your only legal move, the app plays it for you.'**
  String get autoCaptureSub;

  /// No description provided for @chooseWay.
  ///
  /// In en, this message translates to:
  /// **'Two ways end there: tap the square to pass through'**
  String get chooseWay;

  /// No description provided for @premoveSet.
  ///
  /// In en, this message translates to:
  /// **'Premove ready. Tap the board to cancel it.'**
  String get premoveSet;

  /// No description provided for @botFailed.
  ///
  /// In en, this message translates to:
  /// **'The computer could not move.'**
  String get botFailed;

  /// No description provided for @reasonShortEndgame.
  ///
  /// In en, this message translates to:
  /// **'the endgame was not won in time'**
  String get reasonShortEndgame;

  /// No description provided for @payoutHold.
  ///
  /// In en, this message translates to:
  /// **'Your payout details changed less than 48 hours ago. For your safety, withdrawals open again after that.'**
  String get payoutHold;

  /// No description provided for @payoutHoldNote.
  ///
  /// In en, this message translates to:
  /// **'For your safety: after you add or change these details, withdrawals wait 48 hours.'**
  String get payoutHoldNote;

  /// No description provided for @appColours.
  ///
  /// In en, this message translates to:
  /// **'App colours'**
  String get appColours;

  /// No description provided for @style_green.
  ///
  /// In en, this message translates to:
  /// **'Green & gold'**
  String get style_green;

  /// No description provided for @style_wood.
  ///
  /// In en, this message translates to:
  /// **'Warm wood'**
  String get style_wood;

  /// No description provided for @style_ocean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get style_ocean;

  /// No description provided for @style_sunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get style_sunset;

  /// No description provided for @namesOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get namesOff;

  /// No description provided for @namesEdges.
  ///
  /// In en, this message translates to:
  /// **'Edges'**
  String get namesEdges;

  /// No description provided for @namesAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get namesAll;

  /// No description provided for @solvePuzzle.
  ///
  /// In en, this message translates to:
  /// **'Solve it'**
  String get solvePuzzle;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @groupLook.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get groupLook;

  /// No description provided for @groupPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get groupPlay;

  /// No description provided for @groupYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get groupYou;

  /// No description provided for @lightOrDark.
  ///
  /// In en, this message translates to:
  /// **'Light or dark'**
  String get lightOrDark;

  /// No description provided for @playing.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get playing;

  /// No description provided for @playingSub.
  ///
  /// In en, this message translates to:
  /// **'Moves, hints, piece speed'**
  String get playingSub;

  /// No description provided for @rulesMenuSub.
  ///
  /// In en, this message translates to:
  /// **'How each of the 9 games works'**
  String get rulesMenuSub;

  /// No description provided for @soundsOnly.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get soundsOnly;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @vibrationSub.
  ///
  /// In en, this message translates to:
  /// **'A short buzz with moves and captures, on phones'**
  String get vibrationSub;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get on;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get off;

  /// No description provided for @accessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibility;

  /// No description provided for @accessibilitySub.
  ///
  /// In en, this message translates to:
  /// **'Text size, contrast, motion'**
  String get accessibilitySub;

  /// No description provided for @highContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get highContrast;

  /// No description provided for @highContrastSub.
  ///
  /// In en, this message translates to:
  /// **'Black and white screens and a clearer board'**
  String get highContrastSub;

  /// No description provided for @contrastWins.
  ///
  /// In en, this message translates to:
  /// **'High contrast is on, so the board and pieces use the clearest look. Turn it off in Accessibility to use your own choice.'**
  String get contrastWins;

  /// No description provided for @reduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Less motion'**
  String get reduceMotion;

  /// No description provided for @reduceMotionSub.
  ///
  /// In en, this message translates to:
  /// **'Pieces and pages change at once, without sliding'**
  String get reduceMotionSub;

  /// No description provided for @confirmMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm each move'**
  String get confirmMoveTitle;

  /// No description provided for @confirmMoveSub.
  ///
  /// In en, this message translates to:
  /// **'Asks before a move is played, so a slip costs nothing'**
  String get confirmMoveSub;

  /// No description provided for @playThisMove.
  ///
  /// In en, this message translates to:
  /// **'Play this move'**
  String get playThisMove;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get privacy;

  /// No description provided for @privacySub.
  ///
  /// In en, this message translates to:
  /// **'Chat, your data, delete account'**
  String get privacySub;

  /// No description provided for @privacyWho.
  ///
  /// In en, this message translates to:
  /// **'Everyone can see your username, your ratings and your online games. Only you can see your email, your wallet and your payout number.'**
  String get privacyWho;

  /// No description provided for @privacySignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to download your data or delete your account'**
  String get privacySignIn;

  /// No description provided for @yourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get yourData;

  /// No description provided for @chatOn.
  ///
  /// In en, this message translates to:
  /// **'Chat in online games'**
  String get chatOn;

  /// No description provided for @chatOnSub.
  ///
  /// In en, this message translates to:
  /// **'Turn off to hide all messages'**
  String get chatOnSub;

  /// No description provided for @downloadData.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get downloadData;

  /// No description provided for @downloadDataSub.
  ///
  /// In en, this message translates to:
  /// **'A file with your profile, games and wallet history'**
  String get downloadDataSub;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSub.
  ///
  /// In en, this message translates to:
  /// **'You have 10 days to change your mind'**
  String get deleteAccountSub;

  /// No description provided for @deleteOn.
  ///
  /// In en, this message translates to:
  /// **'Your account will be deleted on {date}.'**
  String deleteOn(String date);

  /// No description provided for @deleteStep1.
  ///
  /// In en, this message translates to:
  /// **'First, 10 days of waiting'**
  String get deleteStep1;

  /// No description provided for @deleteStep1Sub.
  ///
  /// In en, this message translates to:
  /// **'You are signed out now. Sign in within 10 days to keep the account.'**
  String get deleteStep1Sub;

  /// No description provided for @deleteStep2.
  ///
  /// In en, this message translates to:
  /// **'Then, you are erased'**
  String get deleteStep2;

  /// No description provided for @deleteStep2Sub.
  ///
  /// In en, this message translates to:
  /// **'Your name, email, ratings and payout number are deleted. Your name disappears from old games.'**
  String get deleteStep2Sub;

  /// No description provided for @deleteStep3.
  ///
  /// In en, this message translates to:
  /// **'Money records stay'**
  String get deleteStep3;

  /// No description provided for @deleteStep3Sub.
  ///
  /// In en, this message translates to:
  /// **'We keep payment records for our accounts. They no longer show who you are.'**
  String get deleteStep3Sub;

  /// No description provided for @deleteTypeName.
  ///
  /// In en, this message translates to:
  /// **'To confirm, type your username: {name}'**
  String deleteTypeName(String name);

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteConfirm;

  /// No description provided for @deleteScheduled.
  ///
  /// In en, this message translates to:
  /// **'Done. Your account will be deleted on {date}. Sign in before then to keep it.'**
  String deleteScheduled(String date);

  /// No description provided for @keepAccount.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get keepAccount;

  /// No description provided for @accountKept.
  ///
  /// In en, this message translates to:
  /// **'Your account is safe. Nothing was deleted.'**
  String get accountKept;

  /// No description provided for @deleteHasMoney.
  ///
  /// In en, this message translates to:
  /// **'There is still money in your wallet. Withdraw it first.'**
  String get deleteHasMoney;

  /// No description provided for @deletePending.
  ///
  /// In en, this message translates to:
  /// **'A payment is still in progress. Try again when it is finished.'**
  String get deletePending;

  /// No description provided for @deleteHosting.
  ///
  /// In en, this message translates to:
  /// **'You host a tournament that is not finished. Finish or cancel it first.'**
  String get deleteHosting;

  /// No description provided for @deleteEntered.
  ///
  /// In en, this message translates to:
  /// **'You have entered a tournament. Leave it first, or wait until it ends.'**
  String get deleteEntered;

  /// No description provided for @deleteNotReady.
  ///
  /// In en, this message translates to:
  /// **'Deleting accounts is not switched on yet. Please try again soon.'**
  String get deleteNotReady;

  /// No description provided for @signOutAsk.
  ///
  /// In en, this message translates to:
  /// **'Sign out of {name}?'**
  String signOutAsk(String name);

  /// No description provided for @signOutKeeps.
  ///
  /// In en, this message translates to:
  /// **'Your settings and offline games stay on this device'**
  String get signOutKeeps;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @continueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueGoogle;

  /// No description provided for @orWithEmail.
  ///
  /// In en, this message translates to:
  /// **'or with email'**
  String get orWithEmail;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @typeEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Type your email first'**
  String get typeEmailFirst;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @versionIs.
  ///
  /// In en, this message translates to:
  /// **'Version {v}'**
  String versionIs(String v);

  /// No description provided for @aboutBook.
  ///
  /// In en, this message translates to:
  /// **'Opening book'**
  String get aboutBook;

  /// No description provided for @aboutBookSub.
  ///
  /// In en, this message translates to:
  /// **'The club and master bots open like real players: their first moves come from 22,621 games in the Open Checkers Archive'**
  String get aboutBookSub;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licences;

  /// No description provided for @licencesSub.
  ///
  /// In en, this message translates to:
  /// **'Free software used in this app'**
  String get licencesSub;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @network.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get network;

  /// No description provided for @countryUG.
  ///
  /// In en, this message translates to:
  /// **'Uganda'**
  String get countryUG;

  /// No description provided for @countryKE.
  ///
  /// In en, this message translates to:
  /// **'Kenya'**
  String get countryKE;

  /// No description provided for @countryTZ.
  ///
  /// In en, this message translates to:
  /// **'Tanzania'**
  String get countryTZ;

  /// No description provided for @countryRW.
  ///
  /// In en, this message translates to:
  /// **'Rwanda'**
  String get countryRW;

  /// No description provided for @opensLater.
  ///
  /// In en, this message translates to:
  /// **'opens later'**
  String get opensLater;

  /// No description provided for @testModeNote.
  ///
  /// In en, this message translates to:
  /// **'Test mode: this is not real money. Nothing leaves your mobile money account.'**
  String get testModeNote;

  /// No description provided for @testNumbers.
  ///
  /// In en, this message translates to:
  /// **'To test: a number that ends in 0 refuses, in 9 never answers, in 8 answers slowly. Any other number pays after 5 seconds.'**
  String get testNumbers;

  /// No description provided for @wrongNetwork.
  ///
  /// In en, this message translates to:
  /// **'This number belongs to {network}. Choose that network.'**
  String wrongNetwork(String network);

  /// No description provided for @minAmount.
  ///
  /// In en, this message translates to:
  /// **'From {amount}'**
  String minAmount(String amount);

  /// No description provided for @canTakeOut.
  ///
  /// In en, this message translates to:
  /// **'You can take out {amount} now'**
  String canTakeOut(String amount);

  /// No description provided for @onItsWay.
  ///
  /// In en, this message translates to:
  /// **'Your money is on its way'**
  String get onItsWay;

  /// No description provided for @onItsWaySub.
  ///
  /// In en, this message translates to:
  /// **'We are waiting for the network. This screen updates by itself.'**
  String get onItsWaySub;

  /// No description provided for @prizeHold.
  ///
  /// In en, this message translates to:
  /// **'New prizes can be taken out after 24 hours. This keeps the games fair.'**
  String get prizeHold;

  /// No description provided for @accountPaused.
  ///
  /// In en, this message translates to:
  /// **'Your account is paused while we check something. You can still play for fun.'**
  String get accountPaused;

  /// No description provided for @tooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Please wait an hour.'**
  String get tooManyTries;

  /// No description provided for @networkDown.
  ///
  /// In en, this message translates to:
  /// **'The network does not answer now. Nothing was taken. Try again later.'**
  String get networkDown;

  /// No description provided for @chooseName.
  ///
  /// In en, this message translates to:
  /// **'Choose your player name'**
  String get chooseName;

  /// No description provided for @chooseNameWhy.
  ///
  /// In en, this message translates to:
  /// **'Everyone sees this name, and friends can find you by it. No two players have the same name.'**
  String get chooseNameWhy;

  /// No description provided for @nameFree.
  ///
  /// In en, this message translates to:
  /// **'This name is free'**
  String get nameFree;

  /// No description provided for @nameReserved.
  ///
  /// In en, this message translates to:
  /// **'This name is reserved. Choose another.'**
  String get nameReserved;

  /// No description provided for @nameWait.
  ///
  /// In en, this message translates to:
  /// **'You can change your name once every 30 days.'**
  String get nameWait;

  /// No description provided for @reportPlayer.
  ///
  /// In en, this message translates to:
  /// **'Report player'**
  String get reportPlayer;

  /// No description provided for @reportAsk.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get reportAsk;

  /// No description provided for @reportCheating.
  ///
  /// In en, this message translates to:
  /// **'Cheating (computer help)'**
  String get reportCheating;

  /// No description provided for @reportAbuse.
  ///
  /// In en, this message translates to:
  /// **'Rude or abusive chat'**
  String get reportAbuse;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportOther;

  /// No description provided for @reportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you. A person will look at this game.'**
  String get reportThanks;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicySub.
  ///
  /// In en, this message translates to:
  /// **'What we keep, why, and your rights'**
  String get privacyPolicySub;

  /// No description provided for @voiceTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk by voice'**
  String get voiceTalk;

  /// No description provided for @voiceAsks.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to talk by voice'**
  String voiceAsks(String name);

  /// No description provided for @voiceWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting until {name} says yes to voice'**
  String voiceWaiting(String name);

  /// No description provided for @voiceHold.
  ///
  /// In en, this message translates to:
  /// **'Hold to talk'**
  String get voiceHold;

  /// No description provided for @voiceSpeak.
  ///
  /// In en, this message translates to:
  /// **'Speak. Let go to send.'**
  String get voiceSpeak;

  /// No description provided for @voiceStop.
  ///
  /// In en, this message translates to:
  /// **'Turn voice off'**
  String get voiceStop;

  /// No description provided for @voiceNoMic.
  ///
  /// In en, this message translates to:
  /// **'The microphone is blocked. Allow it in the settings of your browser or phone.'**
  String get voiceNoMic;

  /// No description provided for @voiceTalking.
  ///
  /// In en, this message translates to:
  /// **'{name} is talking'**
  String voiceTalking(String name);

  /// No description provided for @voiceSetting.
  ///
  /// In en, this message translates to:
  /// **'Voice with friends and in tournaments'**
  String get voiceSetting;

  /// No description provided for @voiceSettingSub.
  ///
  /// In en, this message translates to:
  /// **'Both players must say yes in each game. Sound is never kept.'**
  String get voiceSettingSub;

  /// No description provided for @board_timber.
  ///
  /// In en, this message translates to:
  /// **'Real wood'**
  String get board_timber;

  /// No description provided for @board_marble.
  ///
  /// In en, this message translates to:
  /// **'Marble'**
  String get board_marble;

  /// No description provided for @board_barkcloth.
  ///
  /// In en, this message translates to:
  /// **'Bark cloth'**
  String get board_barkcloth;

  /// No description provided for @piece_marble.
  ///
  /// In en, this message translates to:
  /// **'Marble'**
  String get piece_marble;

  /// No description provided for @piece_beads.
  ///
  /// In en, this message translates to:
  /// **'Beads'**
  String get piece_beads;

  /// No description provided for @piece_caps.
  ///
  /// In en, this message translates to:
  /// **'Bottle tops'**
  String get piece_caps;

  /// No description provided for @boardView.
  ///
  /// In en, this message translates to:
  /// **'Board view'**
  String get boardView;

  /// No description provided for @viewFlat.
  ///
  /// In en, this message translates to:
  /// **'From above'**
  String get viewFlat;

  /// No description provided for @view3d.
  ///
  /// In en, this message translates to:
  /// **'3D'**
  String get view3d;

  /// No description provided for @friends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friends;

  /// No description provided for @findPlayer.
  ///
  /// In en, this message translates to:
  /// **'Find a player by name'**
  String get findPlayer;

  /// No description provided for @askFriend.
  ///
  /// In en, this message translates to:
  /// **'Ask to be friends'**
  String get askFriend;

  /// No description provided for @wantsFriend.
  ///
  /// In en, this message translates to:
  /// **'Wants to be your friend'**
  String get wantsFriend;

  /// No description provided for @waitingAnswer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an answer'**
  String get waitingAnswer;

  /// No description provided for @noFriends.
  ///
  /// In en, this message translates to:
  /// **'No friends yet. Find a player by name above.'**
  String get noFriends;

  /// No description provided for @noPlayerFound.
  ///
  /// In en, this message translates to:
  /// **'Nobody has a name that starts like this'**
  String get noPlayerFound;

  /// No description provided for @playNow.
  ///
  /// In en, this message translates to:
  /// **'Play now'**
  String get playNow;

  /// No description provided for @planGame.
  ///
  /// In en, this message translates to:
  /// **'Plan a game'**
  String get planGame;

  /// No description provided for @unfriend.
  ///
  /// In en, this message translates to:
  /// **'Remove friend'**
  String get unfriend;

  /// No description provided for @blockPlayer.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockPlayer;

  /// No description provided for @blockWhy.
  ///
  /// In en, this message translates to:
  /// **'This player can no longer ask you for anything. They are not told.'**
  String get blockWhy;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @blockedPlayers.
  ///
  /// In en, this message translates to:
  /// **'Blocked players'**
  String get blockedPlayers;

  /// No description provided for @plannedGames.
  ///
  /// In en, this message translates to:
  /// **'Planned games'**
  String get plannedGames;

  /// No description provided for @wantsPlayNow.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to play now'**
  String wantsPlayNow(String name);

  /// No description provided for @gameWith.
  ///
  /// In en, this message translates to:
  /// **'Game with {name}'**
  String gameWith(String name);

  /// No description provided for @dayAndTime.
  ///
  /// In en, this message translates to:
  /// **'Day and time'**
  String get dayAndTime;

  /// No description provided for @localTime.
  ///
  /// In en, this message translates to:
  /// **'Your local time. {name} sees it in their own local time.'**
  String localTime(String name);

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. You see the answer here.'**
  String get requestSent;

  /// No description provided for @goPlay.
  ///
  /// In en, this message translates to:
  /// **'Go to the game'**
  String get goPlay;

  /// No description provided for @waitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}. The game starts as soon as you are both here.'**
  String waitingFor(String name);

  /// No description provided for @cancelGame.
  ///
  /// In en, this message translates to:
  /// **'Cancel this game'**
  String get cancelGame;

  /// No description provided for @notifyOn.
  ///
  /// In en, this message translates to:
  /// **'Tell me about requests and games'**
  String get notifyOn;

  /// No description provided for @notifySub.
  ///
  /// In en, this message translates to:
  /// **'A message 10 minutes before a planned game, and when it starts'**
  String get notifySub;

  /// No description provided for @notifyBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked. Allow them for this site in the settings of your browser.'**
  String get notifyBlocked;

  /// No description provided for @notifyInstall.
  ///
  /// In en, this message translates to:
  /// **'For notifications on iPhone, add Licheckers to the Home Screen first'**
  String get notifyInstall;

  /// No description provided for @errTimeWindow.
  ///
  /// In en, this message translates to:
  /// **'Choose a time from 5 minutes to 60 days from now'**
  String get errTimeWindow;

  /// No description provided for @errTooManyAsks.
  ///
  /// In en, this message translates to:
  /// **'You have too many open requests'**
  String get errTooManyAsks;

  /// No description provided for @ratedGame.
  ///
  /// In en, this message translates to:
  /// **'Rated game'**
  String get ratedGame;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// No description provided for @noLeaders.
  ///
  /// In en, this message translates to:
  /// **'Nobody has a settled rating here yet. Play rated games to be the first.'**
  String get noLeaders;

  /// No description provided for @tooEarly.
  ///
  /// In en, this message translates to:
  /// **'Come back from 10 minutes before the time'**
  String get tooEarly;

  /// No description provided for @sponsorLink.
  ///
  /// In en, this message translates to:
  /// **'Website (optional)'**
  String get sponsorLink;

  /// No description provided for @sponsorLinkBad.
  ///
  /// In en, this message translates to:
  /// **'Write the whole website address. It starts with https://'**
  String get sponsorLinkBad;

  /// No description provided for @sponsorWaiting.
  ///
  /// In en, this message translates to:
  /// **'The sponsor waits for approval. Players do not see it yet.'**
  String get sponsorWaiting;

  /// No description provided for @sponsorRefused.
  ///
  /// In en, this message translates to:
  /// **'The sponsor was refused: {why}. The sponsor fee is back in your wallet.'**
  String sponsorRefused(String why);

  /// No description provided for @sponsorNumbers.
  ///
  /// In en, this message translates to:
  /// **'Seen by {seen} players, opened by {tapped}'**
  String sponsorNumbers(String seen, String tapped);

  /// No description provided for @lsCapture3.
  ///
  /// In en, this message translates to:
  /// **'A man moves only forward, but it may capture backward too. Take the piece behind your man.'**
  String get lsCapture3;

  /// No description provided for @lsMoveStraight.
  ///
  /// In en, this message translates to:
  /// **'Men move one square straight forward or sideways. Tap your man, then tap a dot.'**
  String get lsMoveStraight;

  /// No description provided for @lsCaptureForward.
  ///
  /// In en, this message translates to:
  /// **'In this game a man captures forward only. It cannot take the piece behind it. Take the piece in front.'**
  String get lsCaptureForward;

  /// No description provided for @lsCaptureSide.
  ///
  /// In en, this message translates to:
  /// **'A man can also capture sideways, but never backward. Take the piece beside your man.'**
  String get lsCaptureSide;

  /// No description provided for @lsCapture8.
  ///
  /// In en, this message translates to:
  /// **'In this game men also capture in straight lines: ahead, back and sideways. Jump straight over the piece.'**
  String get lsCapture8;

  /// No description provided for @lsCaptureNoKing.
  ///
  /// In en, this message translates to:
  /// **'In this game a man may not capture a king. Leave the king and take the man.'**
  String get lsCaptureNoKing;

  /// No description provided for @lsChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Which capture?'**
  String get lsChoiceTitle;

  /// No description provided for @lsChoiceFree.
  ///
  /// In en, this message translates to:
  /// **'In this game you may choose any capture, even a smaller one. Here the bigger one is better: take two.'**
  String get lsChoiceFree;

  /// No description provided for @lsMostRule.
  ///
  /// In en, this message translates to:
  /// **'In this game you must take the most pieces you can. Find the capture that takes two.'**
  String get lsMostRule;

  /// No description provided for @lsMostKings.
  ///
  /// In en, this message translates to:
  /// **'If two captures take the same number, you must take the one with more kings. Take the king.'**
  String get lsMostKings;

  /// No description provided for @lsKingFirst.
  ///
  /// In en, this message translates to:
  /// **'If two captures take the same number, you must capture with your king, not with a man. Use your king.'**
  String get lsKingFirst;

  /// No description provided for @lsHighestValue.
  ///
  /// In en, this message translates to:
  /// **'You must take the highest value. A king counts a little less than two men. So leave the king and take the two men.'**
  String get lsHighestValue;

  /// No description provided for @lsKingShort.
  ///
  /// In en, this message translates to:
  /// **'In this game a king moves one square at a time, forward or backward. Move your king back to the marked square.'**
  String get lsKingShort;

  /// No description provided for @lsFlyRule.
  ///
  /// In en, this message translates to:
  /// **'In this game kings fly: they move many squares and capture from far away. Capture!'**
  String get lsFlyRule;

  /// No description provided for @lsPromoStop.
  ///
  /// In en, this message translates to:
  /// **'When a man reaches the last row it becomes a king, and the move ends there. Capture and get your king.'**
  String get lsPromoStop;

  /// No description provided for @lsPromoAsMan.
  ///
  /// In en, this message translates to:
  /// **'A man that only passes the last row during a capture stays a man. Take both pieces and see.'**
  String get lsPromoAsMan;

  /// No description provided for @lsPromoAsKing.
  ///
  /// In en, this message translates to:
  /// **'A man that reaches the last row during a capture becomes a king at once, and goes on as a king. Take both pieces.'**
  String get lsPromoAsKing;

  /// No description provided for @errInviteTaken.
  ///
  /// In en, this message translates to:
  /// **'Somebody else is using this link now.'**
  String get errInviteTaken;

  /// No description provided for @watchNoGame.
  ///
  /// In en, this message translates to:
  /// **'This game is over, or it is not open for watching.'**
  String get watchNoGame;

  /// No description provided for @watchFull.
  ///
  /// In en, this message translates to:
  /// **'Too many people are watching this game.'**
  String get watchFull;

  /// No description provided for @watchClosed.
  ///
  /// In en, this message translates to:
  /// **'The players closed this game for watching.'**
  String get watchClosed;

  /// No description provided for @letWatchAsks.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to let people watch this game.'**
  String letWatchAsks(String name);

  /// No description provided for @letWatchWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to say yes.'**
  String letWatchWaiting(String name);

  /// No description provided for @letWatch.
  ///
  /// In en, this message translates to:
  /// **'Let people watch this game'**
  String get letWatch;

  /// No description provided for @letWatchSub.
  ///
  /// In en, this message translates to:
  /// **'Both players must say yes, and one can stop it at any time. People who watch cannot read your chat or write to you.'**
  String get letWatchSub;

  /// No description provided for @letWatchTour.
  ///
  /// In en, this message translates to:
  /// **'Tournament games are open for everybody to watch.'**
  String get letWatchTour;

  /// No description provided for @nextWhite.
  ///
  /// In en, this message translates to:
  /// **'Next game you play White.'**
  String get nextWhite;

  /// No description provided for @nextBlack.
  ///
  /// In en, this message translates to:
  /// **'Next game you play Black.'**
  String get nextBlack;

  /// No description provided for @coloursSwap.
  ///
  /// In en, this message translates to:
  /// **'This is for the first game. When you play again, you swap colours.'**
  String get coloursSwap;

  /// No description provided for @scoreIs.
  ///
  /// In en, this message translates to:
  /// **'Score {points}'**
  String scoreIs(String points);

  /// No description provided for @watchChat.
  ///
  /// In en, this message translates to:
  /// **'Chat of the people watching. The players do not see it.'**
  String get watchChat;

  /// No description provided for @setWatch.
  ///
  /// In en, this message translates to:
  /// **'Let people watch my games'**
  String get setWatch;

  /// No description provided for @setWatchSub.
  ///
  /// In en, this message translates to:
  /// **'For games against new opponents. A game with a friend stays private until you both say yes. The eye button in a game closes it at any time.'**
  String get setWatchSub;

  /// No description provided for @inviteLeft.
  ///
  /// In en, this message translates to:
  /// **'{name} opened your link, but is away now. The game starts when you are both here.'**
  String inviteLeft(String name);

  /// No description provided for @inviteWait.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}. The game starts by itself.'**
  String inviteWait(String name);

  /// No description provided for @inviteStays.
  ///
  /// In en, this message translates to:
  /// **'You can leave this page or close the app. The link works for 24 hours, and we show you when your friend is here.'**
  String get inviteStays;

  /// No description provided for @inviteCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel this link'**
  String get inviteCancel;

  /// No description provided for @inviteHere.
  ///
  /// In en, this message translates to:
  /// **'{name} is here. Tap to play!'**
  String inviteHere(String name);

  /// No description provided for @inviteYours.
  ///
  /// In en, this message translates to:
  /// **'Your invite link is open'**
  String get inviteYours;

  /// No description provided for @liveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live games'**
  String get liveTitle;

  /// No description provided for @livePlaying.
  ///
  /// In en, this message translates to:
  /// **'Being played now'**
  String get livePlaying;

  /// No description provided for @liveNone.
  ///
  /// In en, this message translates to:
  /// **'No open games right now'**
  String get liveNone;

  /// No description provided for @liveNoneSub.
  ///
  /// In en, this message translates to:
  /// **'A game shows here when both players let people watch. Tournament games are always here.'**
  String get liveNoneSub;

  /// No description provided for @watchersN.
  ///
  /// In en, this message translates to:
  /// **'{n} watching'**
  String watchersN(int n);

  /// No description provided for @watchLink.
  ///
  /// In en, this message translates to:
  /// **'Copy the link to watch'**
  String get watchLink;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @player.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get player;

  /// No description provided for @myPage.
  ///
  /// In en, this message translates to:
  /// **'My public page'**
  String get myPage;

  /// No description provided for @myPageSub.
  ///
  /// In en, this message translates to:
  /// **'What other players see about you'**
  String get myPageSub;

  /// No description provided for @profilePicture.
  ///
  /// In en, this message translates to:
  /// **'Profile picture'**
  String get profilePicture;

  /// No description provided for @choosePicture.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture'**
  String get choosePicture;

  /// No description provided for @removePicture.
  ///
  /// In en, this message translates to:
  /// **'Remove my picture'**
  String get removePicture;

  /// No description provided for @pictureRules.
  ///
  /// In en, this message translates to:
  /// **'Everybody can see your picture. No nudity, no hate, and no picture of somebody else.'**
  String get pictureRules;

  /// No description provided for @pictureHint.
  ///
  /// In en, this message translates to:
  /// **'Move the picture. Use two fingers to zoom.'**
  String get pictureHint;

  /// No description provided for @pictureSaved.
  ///
  /// In en, this message translates to:
  /// **'Your picture is saved.'**
  String get pictureSaved;

  /// No description provided for @pictureBad.
  ///
  /// In en, this message translates to:
  /// **'We cannot read this file. Choose a JPG or PNG picture.'**
  String get pictureBad;

  /// No description provided for @pictureWait.
  ///
  /// In en, this message translates to:
  /// **'Your last picture broke the rules and was removed. You can add a new one after 30 days.'**
  String get pictureWait;

  /// No description provided for @friendsRowSub.
  ///
  /// In en, this message translates to:
  /// **'Requests, planned games and blocked players'**
  String get friendsRowSub;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Sign-in and security'**
  String get security;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get changeEmail;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @setPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a password'**
  String get setPassword;

  /// No description provided for @signOutOthers.
  ///
  /// In en, this message translates to:
  /// **'Sign out on all other devices'**
  String get signOutOthers;

  /// No description provided for @othersOut.
  ///
  /// In en, this message translates to:
  /// **'All other devices are signed out.'**
  String get othersOut;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Your password now'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @newPasswordWhy.
  ///
  /// In en, this message translates to:
  /// **'You are signed in. Now choose a new password, so you can come back next time.'**
  String get newPasswordWhy;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Your password is saved. Other devices are signed out.'**
  String get passwordChanged;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That is not your password now. Try again.'**
  String get wrongPassword;

  /// No description provided for @newEmail.
  ///
  /// In en, this message translates to:
  /// **'New email'**
  String get newEmail;

  /// No description provided for @emailChanged.
  ///
  /// In en, this message translates to:
  /// **'Your email is now {address}.'**
  String emailChanged(String address);

  /// No description provided for @emailSent.
  ///
  /// In en, this message translates to:
  /// **'We sent an email to {address}. Open the link in it to finish. A link can also come to your old address.'**
  String emailSent(String address);

  /// No description provided for @leaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveTitle;

  /// No description provided for @switchOff.
  ///
  /// In en, this message translates to:
  /// **'Deactivate my account'**
  String get switchOff;

  /// No description provided for @switchOffSub.
  ///
  /// In en, this message translates to:
  /// **'Take a break. Nothing is deleted.'**
  String get switchOffSub;

  /// No description provided for @switchOffNow.
  ///
  /// In en, this message translates to:
  /// **'Deactivate now'**
  String get switchOffNow;

  /// No description provided for @switchedOff.
  ///
  /// In en, this message translates to:
  /// **'Your account is deactivated. Sign in any time to come back.'**
  String get switchedOff;

  /// No description provided for @offStep1.
  ///
  /// In en, this message translates to:
  /// **'Nobody can find you'**
  String get offStep1;

  /// No description provided for @offStep1Sub.
  ///
  /// In en, this message translates to:
  /// **'Your page, picture and ratings are hidden. Planned games are cancelled.'**
  String get offStep1Sub;

  /// No description provided for @offStep2.
  ///
  /// In en, this message translates to:
  /// **'Everything is kept'**
  String get offStep2;

  /// No description provided for @offStep2Sub.
  ///
  /// In en, this message translates to:
  /// **'Your games, friends, ratings and money stay in your account.'**
  String get offStep2Sub;

  /// No description provided for @offStep3.
  ///
  /// In en, this message translates to:
  /// **'Come back any time'**
  String get offStep3;

  /// No description provided for @offStep3Sub.
  ///
  /// In en, this message translates to:
  /// **'You are signed out now. Sign in again and tap one button.'**
  String get offStep3Sub;

  /// No description provided for @isOff.
  ///
  /// In en, this message translates to:
  /// **'Your account is deactivated. Nobody can see you. Do you want to play again?'**
  String get isOff;

  /// No description provided for @switchOn.
  ///
  /// In en, this message translates to:
  /// **'Activate my account'**
  String get switchOn;

  /// No description provided for @deleteOwner.
  ///
  /// In en, this message translates to:
  /// **'This account runs Licheckers, so it cannot be deleted.'**
  String get deleteOwner;

  /// No description provided for @playerGone.
  ///
  /// In en, this message translates to:
  /// **'This player is not here now.'**
  String get playerGone;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Here since {date}'**
  String memberSince(String date);

  /// No description provided for @gamesWon.
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get gamesWon;

  /// No description provided for @gamesDrawn.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get gamesDrawn;

  /// No description provided for @gamesLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get gamesLost;

  /// No description provided for @isFriend.
  ///
  /// In en, this message translates to:
  /// **'You are friends'**
  String get isFriend;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done.'**
  String get done;

  /// No description provided for @reportPicture.
  ///
  /// In en, this message translates to:
  /// **'Report this picture'**
  String get reportPicture;

  /// No description provided for @reportName.
  ///
  /// In en, this message translates to:
  /// **'Report this name'**
  String get reportName;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you. A person will look at it.'**
  String get reportSent;

  /// No description provided for @olderGames.
  ///
  /// In en, this message translates to:
  /// **'Older games'**
  String get olderGames;

  /// No description provided for @onlineGamesFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not load your online games. Check your internet.'**
  String get onlineGamesFailed;

  /// No description provided for @viewPlaces.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get viewPlaces;

  /// No description provided for @choosePlace.
  ///
  /// In en, this message translates to:
  /// **'Where do you want to play? The board, pieces, light and sound come with the place.'**
  String get choosePlace;

  /// No description provided for @place_bench.
  ///
  /// In en, this message translates to:
  /// **'Village bench'**
  String get place_bench;

  /// No description provided for @place_stage.
  ///
  /// In en, this message translates to:
  /// **'Boda stage'**
  String get place_stage;

  /// No description provided for @place_veranda.
  ///
  /// In en, this message translates to:
  /// **'Veranda at night'**
  String get place_veranda;

  /// No description provided for @place_desk.
  ///
  /// In en, this message translates to:
  /// **'Study desk'**
  String get place_desk;

  /// No description provided for @tourLate.
  ///
  /// In en, this message translates to:
  /// **'You can still enter until half of the time is over.'**
  String get tourLate;

  /// No description provided for @tourGone.
  ///
  /// In en, this message translates to:
  /// **'This tournament does not exist.'**
  String get tourGone;

  /// No description provided for @tourLoadError.
  ///
  /// In en, this message translates to:
  /// **'We could not load the tournaments. Check your internet.'**
  String get tourLoadError;

  /// No description provided for @tourCalledOff.
  ///
  /// In en, this message translates to:
  /// **'This tournament did not take place. There were too few players, or the host cancelled it. Every entry fee was given back.'**
  String get tourCalledOff;

  /// No description provided for @tourInBefore.
  ///
  /// In en, this message translates to:
  /// **'You are in. Be in the app at the start: your games open by themselves.'**
  String get tourInBefore;

  /// No description provided for @tourStarting.
  ///
  /// In en, this message translates to:
  /// **'It starts in a moment…'**
  String get tourStarting;

  /// No description provided for @tourReady.
  ///
  /// In en, this message translates to:
  /// **'You are ready. Your next game opens by itself.'**
  String get tourReady;

  /// No description provided for @tourPlaying.
  ///
  /// In en, this message translates to:
  /// **'Your game is being played now.'**
  String get tourPlaying;

  /// No description provided for @tourOpenGame.
  ///
  /// In en, this message translates to:
  /// **'Open my game'**
  String get tourOpenGame;

  /// No description provided for @tourBreak.
  ///
  /// In en, this message translates to:
  /// **'Take a break'**
  String get tourBreak;

  /// No description provided for @tourOnBreak.
  ///
  /// In en, this message translates to:
  /// **'You are on a break. You get no new game until you come back.'**
  String get tourOnBreak;

  /// No description provided for @tourBack.
  ///
  /// In en, this message translates to:
  /// **'I am back, pair me'**
  String get tourBack;

  /// No description provided for @tourPlace.
  ///
  /// In en, this message translates to:
  /// **'You finished in place {n}'**
  String tourPlace(int n);

  /// No description provided for @tourFinalTable.
  ///
  /// In en, this message translates to:
  /// **'Final table'**
  String get tourFinalTable;

  /// No description provided for @tourWho.
  ///
  /// In en, this message translates to:
  /// **'Players who entered ({n})'**
  String tourWho(int n);

  /// No description provided for @tourRound.
  ///
  /// In en, this message translates to:
  /// **'Round {n} of {m}'**
  String tourRound(int n, int m);

  /// No description provided for @tourCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel the tournament'**
  String get tourCancel;

  /// No description provided for @tourCancelAsk.
  ///
  /// In en, this message translates to:
  /// **'Everybody gets their entry fee back and a message. You cannot undo this.'**
  String get tourCancelAsk;

  /// No description provided for @tourCancelled.
  ///
  /// In en, this message translates to:
  /// **'The tournament is cancelled.'**
  String get tourCancelled;

  /// No description provided for @tourLeft.
  ///
  /// In en, this message translates to:
  /// **'You left the tournament.'**
  String get tourLeft;

  /// No description provided for @tourLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave the tournament'**
  String get tourLeave;

  /// No description provided for @tourNone.
  ///
  /// In en, this message translates to:
  /// **'No tournaments now. Create one and share its link.'**
  String get tourNone;

  /// No description provided for @tourOver.
  ///
  /// In en, this message translates to:
  /// **'Finished tournaments'**
  String get tourOver;

  /// No description provided for @tourNoPrize.
  ///
  /// In en, this message translates to:
  /// **'No prize money. You play for the first place.'**
  String get tourNoPrize;

  /// No description provided for @tourReturn.
  ///
  /// In en, this message translates to:
  /// **'Back to the tournament'**
  String get tourReturn;

  /// No description provided for @tourShut.
  ///
  /// In en, this message translates to:
  /// **'You cannot enter this tournament any more.'**
  String get tourShut;

  /// No description provided for @voiceHow.
  ///
  /// In en, this message translates to:
  /// **'How do you want to talk?'**
  String get voiceHow;

  /// No description provided for @voiceHoldLive.
  ///
  /// In en, this message translates to:
  /// **'Hold to talk, live'**
  String get voiceHoldLive;

  /// No description provided for @voiceHoldLiveSub.
  ///
  /// In en, this message translates to:
  /// **'{name} hears you at once while you hold the button. Let go to mute yourself. About 0.5 MB for each minute.'**
  String voiceHoldLiveSub(String name);

  /// No description provided for @voiceRadio.
  ///
  /// In en, this message translates to:
  /// **'Radio call'**
  String get voiceRadio;

  /// No description provided for @voiceRadioSub.
  ///
  /// In en, this message translates to:
  /// **'Hold and speak, up to 15 seconds. {name} hears it after you let go. Best for a slow network. About 0.3 MB for each minute.'**
  String voiceRadioSub(String name);

  /// No description provided for @voiceOpen.
  ///
  /// In en, this message translates to:
  /// **'Open conversation'**
  String get voiceOpen;

  /// No description provided for @voiceOpenSub.
  ///
  /// In en, this message translates to:
  /// **'Your microphone stays on, like a phone call. Tap to mute it. It turns off by itself when you leave the app. About 0.5 MB for each minute that you speak.'**
  String get voiceOpenSub;

  /// No description provided for @voiceLive.
  ///
  /// In en, this message translates to:
  /// **'You are live. Let go to mute.'**
  String get voiceLive;

  /// No description provided for @voiceWait.
  ///
  /// In en, this message translates to:
  /// **'One moment…'**
  String get voiceWait;

  /// No description provided for @voiceMuted.
  ///
  /// In en, this message translates to:
  /// **'You are muted. Tap to speak'**
  String get voiceMuted;

  /// No description provided for @voiceMicOn.
  ///
  /// In en, this message translates to:
  /// **'Microphone on. Tap to mute'**
  String get voiceMicOn;

  /// No description provided for @voiceHear.
  ///
  /// In en, this message translates to:
  /// **'Hear {name}'**
  String voiceHear(String name);

  /// No description provided for @voiceHearSub.
  ///
  /// In en, this message translates to:
  /// **'Turn this off to mute the other player. They can still hear you.'**
  String get voiceHearSub;

  /// No description provided for @voiceNoLive.
  ///
  /// In en, this message translates to:
  /// **'The app of {name} cannot play live sound yet. Use the radio call.'**
  String voiceNoLive(String name);

  /// No description provided for @voiceFull.
  ///
  /// In en, this message translates to:
  /// **'Too many people talk live now. Use the radio call for a minute.'**
  String get voiceFull;

  /// No description provided for @adPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain tournament'**
  String get adPlain;

  /// No description provided for @adPlainSub.
  ///
  /// In en, this message translates to:
  /// **'The normal look of Licheckers.'**
  String get adPlainSub;

  /// No description provided for @adWith.
  ///
  /// In en, this message translates to:
  /// **'Tournament with advertising'**
  String get adWith;

  /// No description provided for @adWithSub.
  ///
  /// In en, this message translates to:
  /// **'Your brand on the tournament page and in every game. From {price}.'**
  String adWithSub(String price);

  /// No description provided for @adDesign.
  ///
  /// In en, this message translates to:
  /// **'Design the look'**
  String get adDesign;

  /// No description provided for @adTryFree.
  ///
  /// In en, this message translates to:
  /// **'Try every look for free. You pay only when you create the tournament.'**
  String get adTryFree;

  /// No description provided for @adOne.
  ///
  /// In en, this message translates to:
  /// **'One brand'**
  String get adOne;

  /// No description provided for @adTwo.
  ///
  /// In en, this message translates to:
  /// **'Two brands'**
  String get adTwo;

  /// No description provided for @adTwoSub.
  ///
  /// In en, this message translates to:
  /// **'Each brand pays {price} and has its own side of the pieces.'**
  String adTwoSub(String price);

  /// No description provided for @adBrand1.
  ///
  /// In en, this message translates to:
  /// **'Brand 1 (light pieces)'**
  String get adBrand1;

  /// No description provided for @adBrand2.
  ///
  /// In en, this message translates to:
  /// **'Brand 2 (dark pieces)'**
  String get adBrand2;

  /// No description provided for @adBrand.
  ///
  /// In en, this message translates to:
  /// **'Your brand'**
  String get adBrand;

  /// No description provided for @adName.
  ///
  /// In en, this message translates to:
  /// **'Name of the brand'**
  String get adName;

  /// No description provided for @adPicture.
  ///
  /// In en, this message translates to:
  /// **'Logo or picture'**
  String get adPicture;

  /// No description provided for @adPictureSub.
  ///
  /// In en, this message translates to:
  /// **'PNG, JPG or WebP, under 2 MB. A person checks it before players see it.'**
  String get adPictureSub;

  /// No description provided for @adColour.
  ///
  /// In en, this message translates to:
  /// **'Colour of the tournament'**
  String get adColour;

  /// No description provided for @adPieces.
  ///
  /// In en, this message translates to:
  /// **'On the pieces'**
  String get adPieces;

  /// No description provided for @adNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get adNothing;

  /// No description provided for @adWords.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get adWords;

  /// No description provided for @adLogo.
  ///
  /// In en, this message translates to:
  /// **'Logo'**
  String get adLogo;

  /// No description provided for @adWordsOn.
  ///
  /// In en, this message translates to:
  /// **'Words on the pieces'**
  String get adWordsOn;

  /// No description provided for @adTwoWords.
  ///
  /// In en, this message translates to:
  /// **'Different words on the dark pieces'**
  String get adTwoWords;

  /// No description provided for @adDarkWords.
  ///
  /// In en, this message translates to:
  /// **'Words on the dark pieces'**
  String get adDarkWords;

  /// No description provided for @adFits.
  ///
  /// In en, this message translates to:
  /// **'Fits well.'**
  String get adFits;

  /// No description provided for @adSmall.
  ///
  /// In en, this message translates to:
  /// **'It fits, but it is small. Shorter words are easier to read.'**
  String get adSmall;

  /// No description provided for @adTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Too long to read on a phone. Use fewer letters.'**
  String get adTooSmall;

  /// No description provided for @adLogoOk.
  ///
  /// In en, this message translates to:
  /// **'Your logo is printed in one colour, so it is clear on both sides.'**
  String get adLogoOk;

  /// No description provided for @adLogoNeeds.
  ///
  /// In en, this message translates to:
  /// **'Add a logo or picture first.'**
  String get adLogoNeeds;

  /// No description provided for @adLogoNo.
  ///
  /// In en, this message translates to:
  /// **'This picture is not clear on a small piece, so your words are used. A simple logo on a plain background works best.'**
  String get adLogoNo;

  /// No description provided for @adPieceColours.
  ///
  /// In en, this message translates to:
  /// **'Colours of the pieces'**
  String get adPieceColours;

  /// No description provided for @adClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get adClassic;

  /// No description provided for @adBrandColours.
  ///
  /// In en, this message translates to:
  /// **'Brand colours'**
  String get adBrandColours;

  /// No description provided for @adOwn.
  ///
  /// In en, this message translates to:
  /// **'My own'**
  String get adOwn;

  /// No description provided for @adLight.
  ///
  /// In en, this message translates to:
  /// **'Light side'**
  String get adLight;

  /// No description provided for @adDark.
  ///
  /// In en, this message translates to:
  /// **'Dark side'**
  String get adDark;

  /// No description provided for @adMoved.
  ///
  /// In en, this message translates to:
  /// **'We move the colours a little, so nobody mixes up the two sides.'**
  String get adMoved;

  /// No description provided for @adWall.
  ///
  /// In en, this message translates to:
  /// **'Picture behind the pages'**
  String get adWall;

  /// No description provided for @adWallSub.
  ///
  /// In en, this message translates to:
  /// **'Soft and calm. It never touches the board.'**
  String get adWallSub;

  /// No description provided for @adWallOther.
  ///
  /// In en, this message translates to:
  /// **'Use another picture'**
  String get adWallOther;

  /// No description provided for @adBoard.
  ///
  /// In en, this message translates to:
  /// **'Board for everybody'**
  String get adBoard;

  /// No description provided for @adPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get adPage;

  /// No description provided for @adGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get adGame;

  /// No description provided for @adSee.
  ///
  /// In en, this message translates to:
  /// **'Can people see the game?'**
  String get adSee;

  /// No description provided for @adcText.
  ///
  /// In en, this message translates to:
  /// **'Texts and buttons'**
  String get adcText;

  /// No description provided for @adcLight.
  ///
  /// In en, this message translates to:
  /// **'Light pieces on the board'**
  String get adcLight;

  /// No description provided for @adcDark.
  ///
  /// In en, this message translates to:
  /// **'Dark pieces on the board'**
  String get adcDark;

  /// No description provided for @adcSides.
  ///
  /// In en, this message translates to:
  /// **'The two sides look different'**
  String get adcSides;

  /// No description provided for @adcCalm.
  ///
  /// In en, this message translates to:
  /// **'A calm background'**
  String get adcCalm;

  /// No description provided for @adNotReady.
  ///
  /// In en, this message translates to:
  /// **'The advert is not complete. Open it and correct it.'**
  String get adNotReady;

  /// No description provided for @adNeedName.
  ///
  /// In en, this message translates to:
  /// **'Write the name of the brand.'**
  String get adNeedName;

  /// No description provided for @adNeedWords.
  ///
  /// In en, this message translates to:
  /// **'Write the words for the pieces.'**
  String get adNeedWords;

  /// No description provided for @adUse.
  ///
  /// In en, this message translates to:
  /// **'Use this look'**
  String get adUse;

  /// No description provided for @adCost.
  ///
  /// In en, this message translates to:
  /// **'Advertising: {price}'**
  String adCost(String price);

  /// No description provided for @adRules.
  ///
  /// In en, this message translates to:
  /// **'The owner of Licheckers checks the advert before players see it. If it is refused, the advertising money comes back to your wallet. If the tournament is cancelled after the advert was approved, the advertising money does not come back.'**
  String get adRules;

  /// No description provided for @adInfo.
  ///
  /// In en, this message translates to:
  /// **'Advertising changes the look for this tournament only. There are no pop-ups, videos or sounds, and nothing covers the board or the clocks. Outside the tournament the app looks normal.\n\nStrip and colours: {theme} for each brand.\nWords, a logo or colours on the pieces: {pieces} for each brand.\nA picture behind the pages: {wall}.\n\nThe tournament must start at least 6 hours from now, so that a person can check the advert.'**
  String adInfo(String theme, String pieces, String wall);

  /// No description provided for @adAdds.
  ///
  /// In en, this message translates to:
  /// **'+ {price}'**
  String adAdds(String price);

  /// No description provided for @devices.
  ///
  /// In en, this message translates to:
  /// **'Your devices'**
  String get devices;

  /// No description provided for @devicesSub.
  ///
  /// In en, this message translates to:
  /// **'See who is signed in. Sign out a phone you lost.'**
  String get devicesSub;

  /// No description provided for @deviceHere.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get deviceHere;

  /// No description provided for @deviceSeen.
  ///
  /// In en, this message translates to:
  /// **'Last used: {when}'**
  String deviceSeen(String when);

  /// No description provided for @deviceApp.
  ///
  /// In en, this message translates to:
  /// **'Licheckers app'**
  String get deviceApp;

  /// No description provided for @deviceUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get deviceUnknown;

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'What changed'**
  String get eventsTitle;

  /// No description provided for @eventPassword.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get eventPassword;

  /// No description provided for @eventPayout.
  ///
  /// In en, this message translates to:
  /// **'Prize number changed'**
  String get eventPayout;

  /// No description provided for @eventsWhy.
  ///
  /// In en, this message translates to:
  /// **'Was this not you? Sign out the other devices and choose a new password.'**
  String get eventsWhy;

  /// No description provided for @proveTitle.
  ///
  /// In en, this message translates to:
  /// **'Is it you?'**
  String get proveTitle;

  /// No description provided for @proveWhy.
  ///
  /// In en, this message translates to:
  /// **'This is important. Show once more that this is your account.'**
  String get proveWhy;

  /// No description provided for @proveBack.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Now do it once more.'**
  String get proveBack;

  /// No description provided for @proveOther.
  ///
  /// In en, this message translates to:
  /// **'That is another Google account. Sign in with {email}.'**
  String proveOther(String email);

  /// No description provided for @signInPassword.
  ///
  /// In en, this message translates to:
  /// **'I have a password'**
  String get signInPassword;

  /// No description provided for @newWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'New here? One tap with Google makes your account.'**
  String get newWithGoogle;

  /// No description provided for @leakedPassword.
  ///
  /// In en, this message translates to:
  /// **'Thieves know this password: it is on a public list. Choose another one.'**
  String get leakedPassword;

  /// No description provided for @samePassword.
  ///
  /// In en, this message translates to:
  /// **'This is your password already. Choose a new one.'**
  String get samePassword;

  /// No description provided for @wrongSignIn.
  ///
  /// In en, this message translates to:
  /// **'The email or the password is not right.'**
  String get wrongSignIn;

  /// No description provided for @seatHere.
  ///
  /// In en, this message translates to:
  /// **'Here'**
  String get seatHere;

  /// No description provided for @seatNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not here yet'**
  String get seatNotYet;

  /// No description provided for @yourFriend.
  ///
  /// In en, this message translates to:
  /// **'Your friend'**
  String get yourFriend;

  /// No description provided for @ownLink.
  ///
  /// In en, this message translates to:
  /// **'You opened your own link. Your friend must open it, on their phone and with their own account or as a guest.'**
  String get ownLink;
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'en',
    'es',
    'fr',
    'lg',
    'pt',
    'sw',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return LAr();
    case 'en':
      return LEn();
    case 'es':
      return LEs();
    case 'fr':
      return LFr();
    case 'lg':
      return LLg();
    case 'pt':
      return LPt();
    case 'sw':
      return LSw();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
