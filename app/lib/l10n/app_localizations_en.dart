// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LEn extends L {
  LEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Licheckers';

  @override
  String get navPlay => 'Play';

  @override
  String get navTournaments => 'Tournaments';

  @override
  String get navLearn => 'Learn';

  @override
  String get navSettings => 'Settings';

  @override
  String get infoTooltip => 'What is this?';

  @override
  String get gotIt => 'Got it';

  @override
  String get cancel => 'Cancel';

  @override
  String get back => 'Back';

  @override
  String get create => 'Create';

  @override
  String get add => 'Add';

  @override
  String get remove => 'Remove';

  @override
  String get join => 'Join';

  @override
  String get white => 'White';

  @override
  String get black => 'Black';

  @override
  String get you => 'You';

  @override
  String get free => 'Free';

  @override
  String get none => 'None';

  @override
  String get all => 'All';

  @override
  String get variant_english => 'English (American)';

  @override
  String get variant_international => 'International';

  @override
  String get variant_brazilian => 'Brazilian';

  @override
  String get variant_russian => 'Russian';

  @override
  String get variant_italian => 'Italian';

  @override
  String get variant_spanish => 'Spanish';

  @override
  String get variant_turkish => 'Turkish (Dama)';

  @override
  String get variant_frisian => 'Frisian';

  @override
  String get variant_canadian => 'Canadian';

  @override
  String get tagFlyingKings => 'flying kings';

  @override
  String get tagShortKings => 'short kings';

  @override
  String get tagStraightMoves => 'straight moves';

  @override
  String get tagCaptures8 => 'captures in 8 directions';

  @override
  String get tagMenNoKings => 'men cannot take kings';

  @override
  String get tagFreeChoice => 'free choice of capture';

  @override
  String get tagMenForward => 'men capture forward only';

  @override
  String get tagMustTakeMost => 'must take the most pieces';

  @override
  String get howToPlay => 'How to play';

  @override
  String ruleBoardDiag(int size, int count) {
    return 'Board: ${size}x$size. Each player starts with $count men on the dark squares.';
  }

  @override
  String ruleBoardAll(int size, int count) {
    return 'Board: ${size}x$size. Each player starts with $count men, using every square.';
  }

  @override
  String get ruleWhiteFirst => 'White moves first.';

  @override
  String get ruleBlackFirst => 'Black moves first.';

  @override
  String get ruleMenMoveDiag => 'Men move one square diagonally forward.';

  @override
  String get ruleMenMoveStraight =>
      'Men move one square straight forward or sideways.';

  @override
  String get ruleMenCapture8 =>
      'Men capture in all 8 directions: diagonally and in straight lines.';

  @override
  String get ruleMenCaptureStraight =>
      'Men capture by jumping straight forward or sideways.';

  @override
  String get ruleMenCaptureBoth => 'Men capture forward and backward.';

  @override
  String get ruleMenCaptureForward => 'Men capture forward only.';

  @override
  String get ruleMenNoKings => 'A man is not allowed to capture a king.';

  @override
  String get ruleKingsFlyDiag =>
      'Kings fly: they slide any number of empty squares diagonally, and can capture from far away.';

  @override
  String get ruleKingsFlyStraight =>
      'Kings fly: they slide any number of empty squares in a straight line, and can capture from far away.';

  @override
  String get ruleKingsShort =>
      'Kings move one square in any diagonal direction.';

  @override
  String get ruleMustCapture =>
      'If you can capture, you must. A capture chain must be finished.';

  @override
  String get rulePriorityNone =>
      'If several captures are possible, you choose which one.';

  @override
  String get rulePriorityMax =>
      'You must choose the capture that takes the most pieces.';

  @override
  String get rulePrioritySpanish =>
      'You must take the most pieces. If equal, the capture with the most kings.';

  @override
  String get rulePriorityItalian =>
      'You must take the most pieces. If equal: capture with a king, then take the most kings, then the chain that meets a king first.';

  @override
  String get rulePriorityFrisian =>
      'You must take the highest value (a king counts a little less than two men). If equal, a king must do the capturing.';

  @override
  String get ruleRemoveAsJumped =>
      'A captured piece leaves the board the moment it is jumped.';

  @override
  String get ruleRemoveAfter =>
      'Captured pieces are lifted off together after the move. Until then they block the way and cannot be jumped twice.';

  @override
  String get ruleNoTurnBack =>
      'Inside one capture you may not turn back 180 degrees.';

  @override
  String get rulePromoStop =>
      'A man that reaches the last row becomes a king and the move ends.';

  @override
  String get rulePromoAsMan =>
      'A man becomes a king only if its move ENDS on the last row. If it passes through during a capture, it stays a man.';

  @override
  String get rulePromoAsKing =>
      'A man that reaches the last row during a capture becomes a king at once and keeps capturing as a king.';

  @override
  String ruleKingLimit(int n) {
    return 'The same king may make only $n quiet moves in a row while you still have men.';
  }

  @override
  String get ruleLose => 'You lose if you have no pieces or no legal move.';

  @override
  String ruleDraw(int n) {
    return 'Draw: the same position three times, or $n moves each with no capture and no man move.';
  }

  @override
  String get sectionGame => 'Game';

  @override
  String get variantsInfoTitle => 'Variants';

  @override
  String get variantsInfoText =>
      'Checkers is played with different rules around the world. Pick one here. Open Learn to read the rules of each game.';

  @override
  String get opponent => 'Opponent';

  @override
  String get computer => 'Computer';

  @override
  String get twoPlayers => 'Two players';

  @override
  String get botLevelsTitle => 'Bot levels';

  @override
  String get botLevelsText =>
      'There are 18 computer players. Level 1 plays almost at random. Higher levels look more moves ahead and make fewer mistakes. The top levels think for a few seconds.';

  @override
  String levelN(int n) {
    return 'Level $n';
  }

  @override
  String get passDevice => 'Pass the device after each move.';

  @override
  String get yourColour => 'Your colour';

  @override
  String get startGame => 'Start game';

  @override
  String get bot1 => 'Moves mostly at random and loves giving pieces away.';

  @override
  String get bot2 => 'Just here for a good time. Often walks into your jumps.';

  @override
  String get bot3 => 'Learning the basics. Understands that jumping is good.';

  @override
  String get bot4 => 'Your average park player. Solid but predictable.';

  @override
  String get bot5 => 'Starts looking for double jumps and center control.';

  @override
  String get bot6 => 'Very cautious. Prefers keeping pieces in the back row.';

  @override
  String get bot7 => 'Aggressively attacking. Likes to force exchanges.';

  @override
  String get bot8 => 'A regular at the local checkers club.';

  @override
  String get bot9 => 'Studies the theory. Very efficient in the endgame.';

  @override
  String get bot10 => 'A regional champion. Very few mistakes.';

  @override
  String get bot11 => 'Deep tactical vision. Will trap your king easily.';

  @override
  String get bot12 => 'Looks far ahead. Controls the board rhythm.';

  @override
  String get bot13 => 'National level strength. Incredibly hard to beat.';

  @override
  String get bot14 => 'World-class positioning. Every move has a purpose.';

  @override
  String get bot15 => 'Pattern recognition like a machine. Unyielding.';

  @override
  String get bot16 => 'A beast of a player. Punishes the slightest inaccuracy.';

  @override
  String get bot17 => 'Supercomputer-level calculation.';

  @override
  String get bot18 => 'The strongest bot here: thinks as deep as time allows.';

  @override
  String get noGame => 'No game';

  @override
  String get moves => 'Moves';

  @override
  String get mustCapture => 'You must capture';

  @override
  String isThinking(String name) {
    return '$name is thinking…';
  }

  @override
  String toMove(String name) {
    return '$name to move';
  }

  @override
  String drawBecause(String reason) {
    return 'Draw · $reason';
  }

  @override
  String wonBecause(String name, String reason) {
    return '$name won · $reason';
  }

  @override
  String get reasonResign => 'resignation';

  @override
  String get reasonNoMoves => 'no legal moves';

  @override
  String get reasonRepetition => 'same position three times';

  @override
  String reasonNoProgress(int n) {
    return '$n moves each without progress';
  }

  @override
  String get undo => 'Undo';

  @override
  String get playAgain => 'Play again';

  @override
  String get resign => 'Resign';

  @override
  String get resignQ => 'Resign this game?';

  @override
  String get resignBody => 'Your opponent wins.';

  @override
  String get keepPlaying => 'Keep playing';

  @override
  String get noMovesYet => 'No moves yet';

  @override
  String get language => 'Language';

  @override
  String get languagePhone => 'Phone language';

  @override
  String get translationNote =>
      'Translations are new. Some words may still need checking by a native speaker.';

  @override
  String get display => 'Display';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get textSize => 'Text size';

  @override
  String get showInfo => 'Show info buttons';

  @override
  String get showInfoSub => 'The small (i) buttons that explain things';

  @override
  String get boardAndPieces => 'Board and pieces';

  @override
  String get yourLookTitle => 'Your look only';

  @override
  String get yourLookText =>
      'These choices change only your screen. In an online game your opponent keeps their own board and pieces.';

  @override
  String get board => 'Board';

  @override
  String get pieces => 'Pieces';

  @override
  String get squareNumbers => 'Square numbers';

  @override
  String get showLegal => 'Show legal moves';

  @override
  String get showLegalSub =>
      'Dots where a piece can go, and a ring on pieces that must capture';

  @override
  String get pieceAnimation => 'Piece animation';

  @override
  String get animOff => 'Off';

  @override
  String get animFast => 'Fast';

  @override
  String get animNormal => 'Normal';

  @override
  String get animSlow => 'Slow';

  @override
  String get rulesOfVariants => 'Rules of every variant';

  @override
  String get rulesOfVariantsSub => 'How each of the 9 games is played';

  @override
  String get installApp => 'Install app';

  @override
  String get installAppSub =>
      'Put Licheckers on your home screen. Works offline.';

  @override
  String get board_walnut => 'Walnut';

  @override
  String get board_forest => 'Forest';

  @override
  String get board_ocean => 'Ocean';

  @override
  String get board_midnight => 'Midnight';

  @override
  String get board_sunset => 'Sunset';

  @override
  String get board_clear_green => 'Clear Green';

  @override
  String get board_clear_brown => 'Clear Brown';

  @override
  String get board_clear_blue => 'Clear Blue';

  @override
  String get board_clear_red => 'Clear Red';

  @override
  String get board_contrast => 'High contrast';

  @override
  String get piece_classic => 'Classic';

  @override
  String get piece_wood => 'Wood';

  @override
  String get piece_glass => 'Glass';

  @override
  String get piece_ruby => 'Ivory & Ruby';

  @override
  String get piece_flat => 'Flat';

  @override
  String get installTitle => 'Install Licheckers';

  @override
  String get installBody =>
      'Faster to open, works offline, no app store needed.';

  @override
  String get installNow => 'Install';

  @override
  String get notNow => 'Not now';

  @override
  String get installIosTitle => 'Add to your Home Screen';

  @override
  String get installIosBody =>
      'In Safari, tap the Share button, then “Add to Home Screen”.';

  @override
  String get installDone => 'Licheckers is installed.';

  @override
  String get clock_bullet => 'Bullet';

  @override
  String get clock_blitz => 'Blitz';

  @override
  String get clock_rapid => 'Rapid';

  @override
  String get clock_classic => 'Classic';

  @override
  String startsIn(String time) {
    return 'Starts in $time';
  }

  @override
  String liveEndsIn(String time) {
    return 'Live: ends in $time';
  }

  @override
  String get finished => 'Finished';

  @override
  String leftHM(int h, int m) {
    return '${h}h ${m}m';
  }

  @override
  String leftMS(int m, int s) {
    return '${m}m ${s}s';
  }

  @override
  String durM(int m) {
    return '$m min';
  }

  @override
  String durH(int h) {
    return '$h h';
  }

  @override
  String durHM(int h, int m) {
    return '$h h $m min';
  }

  @override
  String place(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': '1st',
      '2': '2nd',
      '3': '3rd',
      'other': '${n}th',
    });
    return '$_temp0';
  }

  @override
  String get arena => 'Arena';

  @override
  String get swiss => 'Swiss';

  @override
  String get createTournament => 'Create a tournament';

  @override
  String get clockTypesText =>
      'Bullet: 1 to 2 minutes each, very fast.\nBlitz: 3 to 5 minutes each.\nRapid: 10 to 15 minutes each.\nClassic: 20 to 30 minutes each.\n\nA second number like 3+2 means 2 seconds are added after every move.';

  @override
  String get yours => 'Yours';

  @override
  String get joinedTag => 'Joined';

  @override
  String presentedBy(String names) {
    return 'Presented by $names';
  }

  @override
  String hostedBy(String host) {
    return 'Hosted by $host';
  }

  @override
  String get entry => 'Entry';

  @override
  String get prizePool => 'Prize pool';

  @override
  String get players => 'Players';

  @override
  String get createTitle => 'Create tournament';

  @override
  String get secAbout => '1. About';

  @override
  String get tournamentName => 'Tournament name';

  @override
  String get secFormat => '2. Format';

  @override
  String get arenaInfo =>
      'Join any time before the end. Play as many games as you can. A win is 3 points, a draw 1, a loss 0. Most points when the clock ends wins.\n\nBest for big crowds, because people can arrive late.';

  @override
  String get swissInfo =>
      'A fixed number of rounds. Each round you are matched with someone who has a similar score. Everyone plays every round. Most points after the last round wins.\n\nBest for smaller, serious events (up to about 200 players). You can only join before round 1 starts.';

  @override
  String get notEnoughRounds =>
      'Not enough time for 3 rounds. Make the tournament longer or the clock faster.';

  @override
  String roundsFit(int n, int max) {
    return 'Rounds: $n (up to $max fit)';
  }

  @override
  String get secClock => '3. Clock';

  @override
  String get clockTitle => 'Clock';

  @override
  String get clockInfo =>
      'Every tournament game has a clock, so a slow player cannot stall the whole event. The second number is extra seconds added after every move.';

  @override
  String minutesPerPlayer(int n) {
    return 'Minutes per player: $n';
  }

  @override
  String secondsAdded(int n) {
    return 'Seconds added after each move: $n';
  }

  @override
  String longGame(String clock, int n) {
    return '$clock. A long game lasts about $n minutes.';
  }

  @override
  String get secWhen => '4. When';

  @override
  String get whenTitle => 'Start and length';

  @override
  String get whenInfo =>
      'Tournaments are short on purpose: 30 minutes to 4 hours. Players see a live countdown to the start, then to the end. No new games are paired in the last minutes; games already running may finish.';

  @override
  String get in1h => 'In 1 hour';

  @override
  String get in3h => 'In 3 hours';

  @override
  String get in8h => 'In 8 hours';

  @override
  String get pickDateTime => 'Pick date and time';

  @override
  String startsAt(String time) {
    return 'Starts: $time';
  }

  @override
  String lengthIs(String d) {
    return 'Length: $d';
  }

  @override
  String endsAt(String time) {
    return 'Ends: $time';
  }

  @override
  String roundsFitIn(int n, String d) {
    return 'About $n rounds fit in $d.';
  }

  @override
  String get secMoney => '5. Players and money';

  @override
  String get moneyTitle => 'How the money works';

  @override
  String moneyInfo(int pct) {
    return 'You lock the whole prize pool when you create the tournament. Players pay the entry fee to join. Winners are paid from your locked prize pool. The entry fees are yours. The platform takes $pct% of your profit only (entry fees minus prize pool). If the entries do not cover the pool, the platform takes nothing.\n\nIf the tournament is cancelled before it starts, everyone is refunded. Once it starts, the money is locked.';
  }

  @override
  String get minPlayers => 'Min players';

  @override
  String get maxPlayers => 'Max players';

  @override
  String get entryFee => 'Entry fee';

  @override
  String get winnerSplit => 'Winner split';

  @override
  String get winnerSplitInfo =>
      'How the prize pool is shared between the top places. Rounding leftovers go to first place.';

  @override
  String get split_winner => 'Winner takes all';

  @override
  String get split_top3 => 'Top 3';

  @override
  String get split_top5 => 'Top 5';

  @override
  String get whatIf => 'What if this many players join?';

  @override
  String get whatIfTitle => 'Your money, worked out';

  @override
  String get whatIfInfo =>
      'Move the slider to see what you would earn. The platform cut is taken from your profit only.';

  @override
  String get feesCollected => 'Entry fees collected';

  @override
  String get poolYouLocked => 'Prize pool you locked';

  @override
  String platformShare(int pct) {
    return 'Platform share ($pct% of profit)';
  }

  @override
  String get youEndWith => 'You end with';

  @override
  String breakEven(int n) {
    return 'You break even at $n players. Below that you lose part of the pool.';
  }

  @override
  String get secSponsor => '6. Advertising (optional)';

  @override
  String get upload => 'Upload';

  @override
  String get fromLink => 'From a link';

  @override
  String get linkTitle => 'Add a picture from a link';

  @override
  String get linkHelp =>
      'Paste the address of the picture itself (it usually ends in .png or .jpg). Some websites block other apps from using their pictures. If that happens, download the picture and use Upload instead.';

  @override
  String somethingWrong(String error) {
    return 'Something went wrong: $error';
  }

  @override
  String get secOptions => '7. Options';

  @override
  String get allowVoice => 'Allow voice chat in games';

  @override
  String get allowVoiceSub => 'Players can still choose to talk or not';

  @override
  String get watchDelay => 'Live watching delay';

  @override
  String get watchDelayTitle => 'Watching delay';

  @override
  String get watchDelayInfo =>
      'Other people can watch the top games live. In paid tournaments their view is a few seconds late, so nobody can pass the best move to a player.';

  @override
  String seconds(int n) {
    return '$n s';
  }

  @override
  String moreProblems(String first, int n) {
    return '$first  (+$n more)';
  }

  @override
  String get youPayNow => 'You pay now';

  @override
  String get lockAndCreate => 'Lock prize pool and create';

  @override
  String get confirmTitle => 'Lock the prize pool and create?';

  @override
  String confirmPay(String total) {
    return 'You pay $total now:';
  }

  @override
  String confirmPool(String amount) {
    return 'Prize pool (locked): $amount';
  }

  @override
  String confirmFee(String amount) {
    return 'Creation fee: $amount';
  }

  @override
  String get confirmRules =>
      'If the tournament is cancelled before it starts, every player gets their entry fee back and your prize pool returns to you. Once it starts, the prize pool stays locked until the winners are paid.';

  @override
  String get p_nameShort => 'Give the tournament a name (3+ letters).';

  @override
  String p_clockRange(String type) {
    return 'The clock is outside the $type range.';
  }

  @override
  String get p_lengthRange => 'Length must be between 30 minutes and 4 hours.';

  @override
  String get p_startSoon => 'Start at least 30 minutes from now.';

  @override
  String get p_sponsoredStartSoon =>
      'Sponsored tournaments must start at least 6 hours from now, so the artwork can be checked.';

  @override
  String p_swissFew(int n) {
    return 'Only $n Swiss rounds fit. Make it longer or the clock faster.';
  }

  @override
  String p_swissTooMany(int n) {
    return 'At most $n rounds fit in this time.';
  }

  @override
  String get p_arenaTooSlow =>
      'This clock is too slow for this time window. Make the tournament longer or the clock faster.';

  @override
  String get p_minPlayers => 'At least 2 players are needed.';

  @override
  String get p_maxBelowMin => 'Maximum players must be at least the minimum.';

  @override
  String p_poolTooSmall(String amount) {
    return 'The prize pool must be at least $amount.';
  }

  @override
  String p_prizesNeedPlayers(int n) {
    return '$n prizes need at least $n players.';
  }

  @override
  String get e_svg =>
      'SVG files will be accepted once the server can convert them safely. For now please use PNG or JPG.';

  @override
  String get e_type => 'Please use a PNG, JPG or WebP picture.';

  @override
  String get e_big => 'The picture is too big. Keep it under 2 MB.';

  @override
  String get e_empty => 'The file is empty.';

  @override
  String get e_https => 'Use a full link that starts with https://';

  @override
  String get e_link =>
      'Could not load that link. Some websites block other apps from using their pictures. Download the picture and use Upload instead.';

  @override
  String e_http(String code) {
    return 'The website answered with an error ($code).';
  }

  @override
  String get e_webpage =>
      'That link is a web page, not a picture. Open the picture itself and copy its address.';

  @override
  String get e_notPicture => 'This file is not a picture we can read.';

  @override
  String get joinForFree => 'Join for free';

  @override
  String joinFor(String price) {
    return 'Join for $price';
  }

  @override
  String get created =>
      'Tournament created. Share the link below so people can join.';

  @override
  String fromTo(String start, String end, String d) {
    return '$start to $end  ($d)';
  }

  @override
  String get invitePeople => 'Invite people';

  @override
  String get shareLinkTitle => 'Share link';

  @override
  String get shareLinkInfo =>
      'Send this link on WhatsApp or anywhere. It opens this tournament. New people make an account first, then they enter.';

  @override
  String get copyLink => 'Copy link';

  @override
  String get linkCopied => 'Link copied.';

  @override
  String get prizes => 'Prizes';

  @override
  String joinedCount(int n, int min, int max) {
    return '$n joined (min $min, max $max)';
  }

  @override
  String get howItWorks => 'How it works';

  @override
  String get pointsTitle => 'Points and ties';

  @override
  String get pointsInfo =>
      'Win 3 points, draw 1, loss 0. If players have the same points, more wins ranks higher, then the head-to-head result, then the strength of opponents, then fewer games, then who reached the score first. So there is always only one first place.';

  @override
  String get arenaShort =>
      'Arena: play as many games as you can. Most points when the clock ends wins.';

  @override
  String swissShort(int n) {
    return 'Swiss: $n rounds. Each round you meet someone with a similar score. Join before round 1.';
  }

  @override
  String get pointsLine => 'Win = 3 points · Draw = 1 · Loss = 0';

  @override
  String get voiceOn => 'Voice chat is allowed (opt-in for both players).';

  @override
  String get voiceOff => 'Voice chat is off in this tournament.';

  @override
  String get watchNoDelay => 'Live watching: no delay.';

  @override
  String watchDelayed(int n) {
    return 'Live watching is $n seconds late.';
  }

  @override
  String get quickEasy => 'Easy';

  @override
  String get quickMedium => 'Medium';

  @override
  String get quickHard => 'Hard';

  @override
  String get twoPlayersSub => 'one device';

  @override
  String get customTile => 'Custom';

  @override
  String get customSub => 'your choices';

  @override
  String get customTitle => 'Custom game';

  @override
  String get chooseVariant => 'Choose a game';

  @override
  String get nextTournament => 'Next tournament';

  @override
  String get noClock => 'No clock';

  @override
  String get reasonTimeout => 'time ran out';

  @override
  String get newGame => 'New game';

  @override
  String get sounds => 'Sounds and vibration';

  @override
  String get soundsSub => 'Moves, captures, kings, low time and game end';

  @override
  String get prevMove => 'Previous move';

  @override
  String get nextMove => 'Next move';

  @override
  String get backToGame => 'Back to the game';

  @override
  String get flipBoard => 'Turn the board';

  @override
  String get reviewGame => 'Review the game';

  @override
  String get more => 'More';

  @override
  String get copyPdn => 'Copy game (PDN)';

  @override
  String get pdnCopied => 'Game copied. Paste it anywhere to share it.';

  @override
  String get qBest => 'Best';

  @override
  String get qGood => 'Good';

  @override
  String get qInaccuracy => 'Inaccuracy';

  @override
  String get qMistake => 'Mistake';

  @override
  String get qBlunder => 'Blunder';

  @override
  String accuracy(int pct) {
    return '$pct% accuracy';
  }

  @override
  String reviewing(int done, int steps) {
    return 'Checking move $done of $steps…';
  }

  @override
  String get nextMistake => 'Next mistake';

  @override
  String get onlyMove => 'The only legal move.';

  @override
  String bestWas(String move) {
    return 'Better was $move.';
  }

  @override
  String get showBest => 'Show best';

  @override
  String get showPlayed => 'Show played';

  @override
  String get dailyPuzzle => 'Daily puzzle';

  @override
  String get dailySub => 'One new puzzle every day.';

  @override
  String get dailyDone => 'Solved today. Come back tomorrow!';

  @override
  String get puzzles => 'Puzzles';

  @override
  String puzzlesSub(String r, int n) {
    return 'Rating $r · $n solved';
  }

  @override
  String get noPuzzles => 'No puzzles for this game yet.';

  @override
  String findBest(String side) {
    return 'Find the best move for $side.';
  }

  @override
  String get keepGoing => 'Good! Keep going.';

  @override
  String get notBest => 'That\'s not the best move.';

  @override
  String get solved => 'Solved!';

  @override
  String get solutionShown => 'Here is the solution.';

  @override
  String puzzleRating(String r) {
    return 'Rating $r';
  }

  @override
  String streak(int n) {
    return 'Streak $n';
  }

  @override
  String puzzleLevel(int n) {
    return 'Level $n';
  }

  @override
  String get hint => 'Hint';

  @override
  String get tryAgain => 'Try again';

  @override
  String get showSolution => 'Show solution';

  @override
  String get nextPuzzle => 'Next puzzle';

  @override
  String get lessons => 'Lessons';

  @override
  String get rulesTitle => 'Rules of each game';

  @override
  String stepOf(int done, int steps) {
    return 'Step $done of $steps';
  }

  @override
  String stepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get lessonWellDone => 'Well done!';

  @override
  String get lessonNotQuite => 'Not quite. Try again.';

  @override
  String get next => 'Next';

  @override
  String get finish => 'Finish';

  @override
  String get lsMoveTitle => 'Moving your men';

  @override
  String get lsMove1 =>
      'Men move one square diagonally forward. Tap your man, then tap a dot.';

  @override
  String get lsMove2 => 'Now move your man to the marked square.';

  @override
  String get lsCaptureTitle => 'Capturing';

  @override
  String get lsCapture1 =>
      'Jump over an enemy piece to an empty square behind it. The piece is captured.';

  @override
  String get lsCapture2 =>
      'When you can capture, you must. The ringed piece has to jump.';

  @override
  String get lsMultiTitle => 'Multiple jumps';

  @override
  String get lsMulti1 =>
      'After a jump, keep jumping if you can. Take both pieces in one move.';

  @override
  String get lsMulti2 => 'Now take three pieces in one move.';

  @override
  String get lsKingTitle => 'Kings';

  @override
  String get lsKing1 => 'Reach the far row and your man becomes a king.';

  @override
  String get lsKing2 =>
      'Kings move and capture backwards too. Capture with your king.';

  @override
  String get lsFlyTitle => 'Flying kings';

  @override
  String get lsShotTitle => 'Your first tactic: two for one';

  @override
  String get lsShot1 =>
      'Give one man away so your opponent must take it. Then you take two! Find the move.';

  @override
  String get lsWinTitle => 'Winning the game';

  @override
  String get lsWin1 =>
      'You win when your opponent has no pieces left or cannot move. Capture the last piece.';

  @override
  String get myGames => 'My games';

  @override
  String get recentGames => 'Recent games';

  @override
  String get seeAll => 'See all';

  @override
  String get noGamesYet => 'Your finished games appear here, ready to review.';

  @override
  String gamesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n games',
      one: '1 game',
    );
    return '$_temp0';
  }

  @override
  String get importPdn => 'Open a PDN game';

  @override
  String get pastePdnHint => 'Paste the game text here';

  @override
  String get pdnInvalid => 'This text is not a game we can read.';

  @override
  String pdnBadMove(int n) {
    return 'Move $n is not legal in this game.';
  }

  @override
  String get deleteGame => 'Delete';

  @override
  String get reasonAbandoned => 'the opponent left';

  @override
  String get reasonAgreed => 'agreement';

  @override
  String get reasonAborted => 'aborted';

  @override
  String get playOnline => 'Play online';

  @override
  String playersOnline(int n) {
    return '$n online';
  }

  @override
  String get offline => 'Offline';

  @override
  String get connecting => 'Connecting…';

  @override
  String get guestCasual =>
      'Playing as a guest: casual games only. Sign in for rated games.';

  @override
  String get playFriend => 'Play a friend';

  @override
  String get watchTv => 'Watch';

  @override
  String get continueGame => 'Your game is still on: continue';

  @override
  String get lookingForOpponent => 'Looking for an opponent…';

  @override
  String get clockLabel => 'Clock';

  @override
  String get randomColour => 'Random';

  @override
  String get makeLink => 'Make an invite link';

  @override
  String get sendThisLink => 'Send this link to your friend:';

  @override
  String orCode(String code) {
    return 'or the code $code';
  }

  @override
  String get waitingForFriend => 'Waiting for your friend to open it…';

  @override
  String get haveCode => 'Got a code from a friend?';

  @override
  String get enterCode => 'Code or link';

  @override
  String get watching => 'You are watching this game.';

  @override
  String get drawOffered => 'Your opponent offers a draw.';

  @override
  String get takebackOffered => 'Your opponent asks to take back a move.';

  @override
  String get rematchOffered => 'Your opponent wants a rematch.';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'No';

  @override
  String get drawDeclined => 'Draw offer declined.';

  @override
  String get takebackDeclined => 'Takeback declined.';

  @override
  String get rematchDeclined => 'Rematch declined.';

  @override
  String opponentLeftWait(int n) {
    return 'Your opponent left. You can claim the win in $n s.';
  }

  @override
  String get opponentLeft => 'Your opponent left.';

  @override
  String get claimWin => 'Claim the win';

  @override
  String ratingChange(String rating, String change) {
    return 'Your rating: $rating ($change)';
  }

  @override
  String get newOpponent => 'New opponent';

  @override
  String get rematch => 'Rematch';

  @override
  String get rematchSent => 'Rematch sent';

  @override
  String get abort => 'Cancel game';

  @override
  String get offerDraw => 'Offer draw';

  @override
  String get drawSent => 'Draw offered';

  @override
  String get askTakeback => 'Ask to take back';

  @override
  String get chat => 'Chat';

  @override
  String get showChat => 'Show';

  @override
  String get hideChat => 'Hide';

  @override
  String get noChat => 'Say hello!';

  @override
  String get typeMessage => 'Message';

  @override
  String get send => 'Send';

  @override
  String get chatHello => 'Hello!';

  @override
  String get chatGoodLuck => 'Good luck!';

  @override
  String get chatHaveFun => 'Have fun!';

  @override
  String get chatThanks => 'Thank you!';

  @override
  String get chatWellPlayed => 'Well played!';

  @override
  String get chatOops => 'Oops!';

  @override
  String get chatGoodGame => 'Good game!';

  @override
  String get chatRematch => 'Rematch?';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

  @override
  String get errNoChallenge => 'That code is not valid or has expired.';

  @override
  String get errNeedsAccount => 'Sign in to do this.';

  @override
  String get errNeedsEntry => 'Enter the tournament first.';

  @override
  String get errTournamentFull => 'The tournament is full.';

  @override
  String get errTournamentClosed => 'The tournament is over.';

  @override
  String get errTooFast => 'Slow down a little.';

  @override
  String get account => 'Account';

  @override
  String get accountsOff => 'Online accounts are not switched on yet.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInWhy =>
      'An account keeps your rating, lets you enter paid tournaments and use the wallet.';

  @override
  String get createAccount => 'Create account';

  @override
  String get username => 'Username';

  @override
  String get usernameRule => '3 to 20 letters, numbers or _';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get passwordRule => 'Use at least 8 characters.';

  @override
  String get checkEmail =>
      'Check your email to confirm your account, then sign in.';

  @override
  String get signInGoogle => 'Sign in with Google';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get noAccount => 'New here? Create an account';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetSent => 'We sent you an email to set a new password.';

  @override
  String get signOut => 'Sign out';

  @override
  String get changeUsername => 'Change username';

  @override
  String get usernameTaken => 'That username is taken.';

  @override
  String get ratings => 'Ratings';

  @override
  String get noRatingsYet => 'Play a rated game to get a rating.';

  @override
  String get wallet => 'Wallet';

  @override
  String get balance => 'Balance';

  @override
  String get addMoney => 'Add money';

  @override
  String get takeOut => 'Take out';

  @override
  String get payoutDetails => 'Payout details';

  @override
  String get history => 'History';

  @override
  String get noHistory => 'Nothing yet.';

  @override
  String get walletSafety =>
      'Money moves only through MTN, Airtel and other mobile money networks. We never ask for your PIN.';

  @override
  String get approveOnPhone => 'Approve the payment on your phone';

  @override
  String get approveOnPhoneSub =>
      'Enter your mobile money PIN in the message that pops up. This screen updates by itself.';

  @override
  String get phoneNumber => 'Mobile money number';

  @override
  String get amountUgx => 'Amount (UGX)';

  @override
  String get continueText => 'Continue';

  @override
  String get soon => 'soon';

  @override
  String get testMoney => 'Test money';

  @override
  String get paymentFailed => 'The payment did not go through.';

  @override
  String get paymentSlow =>
      'No answer from the network yet. Check your history in a few minutes.';

  @override
  String get withdrawSent => 'Sent. The money arrives on your phone shortly.';

  @override
  String sendsTo(String network, String number) {
    return 'Sends to $network $number';
  }

  @override
  String get networkNotConnected => 'This network is not connected yet.';

  @override
  String get badAmount => 'Check the amount.';

  @override
  String get badNumber => 'Check the phone number.';

  @override
  String get notEnoughMoney => 'Not enough money in your wallet.';

  @override
  String get addPayoutFirst => 'Add your payout details first.';

  @override
  String get nameTooShort => 'Write your full name.';

  @override
  String get payoutWhy =>
      'Prizes and withdrawals go only to this number. Write your name exactly as it is registered on the number, so the money cannot go to someone else. Only you can see this.';

  @override
  String get legalName => 'Full name (as on the number)';

  @override
  String get save => 'Save';

  @override
  String get ledgerDeposit => 'Money added';

  @override
  String get ledgerWithdrawal => 'Money taken out';

  @override
  String get ledgerWithdrawalBack => 'Withdrawal returned';

  @override
  String get ledgerEntry => 'Tournament entry';

  @override
  String get ledgerRefund => 'Entry refunded';

  @override
  String get ledgerPrize => 'Prize';

  @override
  String get ledgerPool => 'Prize pool locked';

  @override
  String get ledgerPoolBack => 'Prize pool returned';

  @override
  String get ledgerHost => 'Entry fees (host)';

  @override
  String get ledgerCreation => 'Creation fee';

  @override
  String get ledgerSponsor => 'Sponsor look';

  @override
  String get signInToEnter => 'Sign in to enter';

  @override
  String get enterTournament => 'Enter';

  @override
  String enterPays(String amount) {
    return '$amount will be paid from your wallet. If you leave before the start, you get it all back.';
  }

  @override
  String get youAreIn => 'You are in! Come back at the start time.';

  @override
  String get leaveRefund => 'Leave and get my entry fee back';

  @override
  String get refunded => 'You left. The entry fee is back in your wallet.';

  @override
  String get standings => 'Standings';

  @override
  String get noStandingsYet => 'The table appears when the tournament starts.';

  @override
  String gamesPlayed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n games',
      one: '1 game',
    );
    return '$_temp0';
  }

  @override
  String points(int n) {
    return '$n pts';
  }

  @override
  String get paidFromWallet => 'This is paid from your wallet now.';

  @override
  String get premoveTitle => 'Premove';

  @override
  String get premoveSub =>
      'Choose your next move while the opponent thinks. It is played the moment it is your turn, if still allowed.';

  @override
  String get autoCaptureTitle => 'Play the only capture by itself';

  @override
  String get autoCaptureSub =>
      'When a capture is your only legal move, the app plays it for you.';

  @override
  String get chooseWay => 'Two ways end there: tap the square to pass through';

  @override
  String get premoveSet => 'Premove ready. Tap the board to cancel it.';

  @override
  String get botFailed => 'The computer could not move.';

  @override
  String get reasonShortEndgame => 'the endgame was not won in time';

  @override
  String get payoutHold =>
      'Your payout details changed less than 48 hours ago. For your safety, withdrawals open again after that.';

  @override
  String get payoutHoldNote =>
      'For your safety: after you add or change these details, withdrawals wait 48 hours.';

  @override
  String get appColours => 'App colours';

  @override
  String get style_green => 'Green & gold';

  @override
  String get style_wood => 'Warm wood';

  @override
  String get style_ocean => 'Ocean';

  @override
  String get style_sunset => 'Sunset';

  @override
  String get namesOff => 'Off';

  @override
  String get namesEdges => 'Edges';

  @override
  String get namesAll => 'All';

  @override
  String get solvePuzzle => 'Solve it';

  @override
  String get appearance => 'Appearance';

  @override
  String get groupLook => 'Look';

  @override
  String get groupPlay => 'Play';

  @override
  String get groupYou => 'You';

  @override
  String get lightOrDark => 'Light or dark';

  @override
  String get playing => 'Playing';

  @override
  String get playingSub => 'Moves, hints, piece speed';

  @override
  String get rulesMenuSub => 'How each of the 9 games works';

  @override
  String get soundsOnly => 'Sounds';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationSub => 'A short buzz with moves and captures, on phones';

  @override
  String get on => 'on';

  @override
  String get off => 'off';

  @override
  String get accessibility => 'Accessibility';

  @override
  String get accessibilitySub => 'Text size, contrast, motion';

  @override
  String get highContrast => 'High contrast';

  @override
  String get highContrastSub => 'Black and white screens and a clearer board';

  @override
  String get contrastWins =>
      'High contrast is on, so the board and pieces use the clearest look. Turn it off in Accessibility to use your own choice.';

  @override
  String get reduceMotion => 'Less motion';

  @override
  String get reduceMotionSub =>
      'Pieces and pages change at once, without sliding';

  @override
  String get confirmMoveTitle => 'Confirm each move';

  @override
  String get confirmMoveSub =>
      'Asks before a move is played, so a slip costs nothing';

  @override
  String get playThisMove => 'Play this move';

  @override
  String get privacy => 'Privacy and data';

  @override
  String get privacySub => 'Chat, your data, delete account';

  @override
  String get privacyWho =>
      'Everyone can see your username, your ratings and your online games. Only you can see your email, your wallet and your payout number.';

  @override
  String get privacySignIn =>
      'Sign in to download your data or delete your account';

  @override
  String get yourData => 'Your data';

  @override
  String get chatOn => 'Chat in online games';

  @override
  String get chatOnSub => 'Turn off to hide all messages';

  @override
  String get downloadData => 'Download my data';

  @override
  String get downloadDataSub =>
      'A file with your profile, games and wallet history';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountSub => 'You have 10 days to change your mind';

  @override
  String deleteOn(String date) {
    return 'Your account will be deleted on $date.';
  }

  @override
  String get deleteStep1 => 'First, 10 days of waiting';

  @override
  String get deleteStep1Sub =>
      'You are signed out now. Sign in within 10 days to keep the account.';

  @override
  String get deleteStep2 => 'Then, you are erased';

  @override
  String get deleteStep2Sub =>
      'Your name, email, ratings and payout number are deleted. Your name disappears from old games.';

  @override
  String get deleteStep3 => 'Money records stay';

  @override
  String get deleteStep3Sub =>
      'We keep payment records for our accounts. They no longer show who you are.';

  @override
  String deleteTypeName(String name) {
    return 'To confirm, type your username: $name';
  }

  @override
  String get deleteConfirm => 'Delete my account';

  @override
  String deleteScheduled(String date) {
    return 'Done. Your account will be deleted on $date. Sign in before then to keep it.';
  }

  @override
  String get keepAccount => 'Keep my account';

  @override
  String get accountKept => 'Your account is safe. Nothing was deleted.';

  @override
  String get deleteHasMoney =>
      'There is still money in your wallet. Withdraw it first.';

  @override
  String get deletePending =>
      'A payment is still in progress. Try again when it is finished.';

  @override
  String get deleteHosting =>
      'You host a tournament that is not finished. Finish or cancel it first.';

  @override
  String get deleteEntered =>
      'You have entered a tournament. Leave it first, or wait until it ends.';

  @override
  String get deleteNotReady =>
      'Deleting accounts is not switched on yet. Please try again soon.';

  @override
  String signOutAsk(String name) {
    return 'Sign out of $name?';
  }

  @override
  String get signOutKeeps =>
      'Your settings and offline games stay on this device';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get continueGoogle => 'Continue with Google';

  @override
  String get orWithEmail => 'or with email';

  @override
  String get showPassword => 'Show password';

  @override
  String get typeEmailFirst => 'Type your email first';

  @override
  String get about => 'About';

  @override
  String versionIs(String v) {
    return 'Version $v';
  }

  @override
  String get aboutBook => 'Opening book';

  @override
  String get aboutBookSub =>
      'The club and master bots open like real players: their first moves come from 22,621 games in the Open Checkers Archive';

  @override
  String get licences => 'Licences';

  @override
  String get licencesSub => 'Free software used in this app';

  @override
  String get country => 'Country';

  @override
  String get network => 'Network';

  @override
  String get countryUG => 'Uganda';

  @override
  String get countryKE => 'Kenya';

  @override
  String get countryTZ => 'Tanzania';

  @override
  String get countryRW => 'Rwanda';

  @override
  String get opensLater => 'opens later';

  @override
  String get testModeNote =>
      'Test mode: this is not real money. Nothing leaves your mobile money account.';

  @override
  String get testNumbers =>
      'To test: a number that ends in 0 refuses, in 9 never answers, in 8 answers slowly. Any other number pays after 5 seconds.';

  @override
  String wrongNetwork(String network) {
    return 'This number belongs to $network. Choose that network.';
  }

  @override
  String minAmount(String amount) {
    return 'From $amount';
  }

  @override
  String canTakeOut(String amount) {
    return 'You can take out $amount now';
  }

  @override
  String get onItsWay => 'Your money is on its way';

  @override
  String get onItsWaySub =>
      'We are waiting for the network. This screen updates by itself.';

  @override
  String get prizeHold =>
      'New prizes can be taken out after 24 hours. This keeps the games fair.';

  @override
  String get accountPaused =>
      'Your account is paused while we check something. You can still play for fun.';

  @override
  String get tooManyTries => 'Too many tries. Please wait an hour.';

  @override
  String get networkDown =>
      'The network does not answer now. Nothing was taken. Try again later.';

  @override
  String get chooseName => 'Choose your player name';

  @override
  String get chooseNameWhy =>
      'Everyone sees this name, and friends can find you by it. No two players have the same name.';

  @override
  String get nameFree => 'This name is free';

  @override
  String get nameReserved => 'This name is reserved. Choose another.';

  @override
  String get nameWait => 'You can change your name once every 30 days.';

  @override
  String get reportPlayer => 'Report player';

  @override
  String get reportAsk => 'What happened?';

  @override
  String get reportCheating => 'Cheating (computer help)';

  @override
  String get reportAbuse => 'Rude or abusive chat';

  @override
  String get reportOther => 'Something else';

  @override
  String get reportThanks => 'Thank you. A person will look at this game.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicySub => 'What we keep, why, and your rights';

  @override
  String get voiceTalk => 'Talk by voice';

  @override
  String voiceAsks(String name) {
    return '$name wants to talk by voice';
  }

  @override
  String voiceWaiting(String name) {
    return 'Waiting until $name says yes to voice';
  }

  @override
  String get voiceHold => 'Hold to talk';

  @override
  String get voiceSpeak => 'Speak. Let go to send.';

  @override
  String get voiceStop => 'Turn voice off';

  @override
  String get voiceNoMic =>
      'The microphone is blocked. Allow it in the settings of your browser or phone.';

  @override
  String voiceTalking(String name) {
    return '$name is talking';
  }

  @override
  String get voiceSetting => 'Voice with friends and in tournaments';

  @override
  String get voiceSettingSub =>
      'Both players must say yes in each game. Sound is never kept.';

  @override
  String get board_timber => 'Real wood';

  @override
  String get board_marble => 'Marble';

  @override
  String get board_barkcloth => 'Bark cloth';

  @override
  String get piece_marble => 'Marble';

  @override
  String get piece_beads => 'Beads';

  @override
  String get piece_caps => 'Bottle tops';

  @override
  String get boardView => 'Board view';

  @override
  String get viewFlat => 'From above';

  @override
  String get view3d => '3D';

  @override
  String get friends => 'Friends';

  @override
  String get findPlayer => 'Find a player by name';

  @override
  String get askFriend => 'Ask to be friends';

  @override
  String get wantsFriend => 'Wants to be your friend';

  @override
  String get waitingAnswer => 'Waiting for an answer';

  @override
  String get noFriends => 'No friends yet. Find a player by name above.';

  @override
  String get noPlayerFound => 'Nobody has a name that starts like this';

  @override
  String get playNow => 'Play now';

  @override
  String get planGame => 'Plan a game';

  @override
  String get unfriend => 'Remove friend';

  @override
  String get blockPlayer => 'Block';

  @override
  String get blockWhy =>
      'This player can no longer ask you for anything. They are not told.';

  @override
  String get unblock => 'Unblock';

  @override
  String get blockedPlayers => 'Blocked players';

  @override
  String get plannedGames => 'Planned games';

  @override
  String wantsPlayNow(String name) {
    return '$name wants to play now';
  }

  @override
  String gameWith(String name) {
    return 'Game with $name';
  }

  @override
  String get dayAndTime => 'Day and time';

  @override
  String localTime(String name) {
    return 'Your local time. $name sees it in their own local time.';
  }

  @override
  String get requestSent => 'Sent. You see the answer here.';

  @override
  String get goPlay => 'Go to the game';

  @override
  String waitingFor(String name) {
    return 'Waiting for $name. The game starts as soon as you are both here.';
  }

  @override
  String get cancelGame => 'Cancel this game';

  @override
  String get notifyOn => 'Tell me about requests and games';

  @override
  String get notifySub =>
      'A message 10 minutes before a planned game, and when it starts';

  @override
  String get notifyBlocked =>
      'Notifications are blocked. Allow them for this site in the settings of your browser.';

  @override
  String get notifyInstall =>
      'For notifications on iPhone, add Licheckers to the Home Screen first';

  @override
  String get errTimeWindow =>
      'Choose a time from 5 minutes to 60 days from now';

  @override
  String get errTooManyAsks => 'You have too many open requests';

  @override
  String get ratedGame => 'Rated game';

  @override
  String get leaderboard => 'Leaderboard';

  @override
  String get noLeaders =>
      'Nobody has a settled rating here yet. Play rated games to be the first.';

  @override
  String get tooEarly => 'Come back from 10 minutes before the time';

  @override
  String get sponsorLink => 'Website (optional)';

  @override
  String get sponsorLinkBad =>
      'Write the whole website address. It starts with https://';

  @override
  String get sponsorWaiting =>
      'The sponsor waits for approval. Players do not see it yet.';

  @override
  String sponsorRefused(String why) {
    return 'The sponsor was refused: $why. The sponsor fee is back in your wallet.';
  }

  @override
  String sponsorNumbers(String seen, String tapped) {
    return 'Seen by $seen players, opened by $tapped';
  }

  @override
  String get lsCapture3 =>
      'A man moves only forward, but it may capture backward too. Take the piece behind your man.';

  @override
  String get lsMoveStraight =>
      'Men move one square straight forward or sideways. Tap your man, then tap a dot.';

  @override
  String get lsCaptureForward =>
      'In this game a man captures forward only. It cannot take the piece behind it. Take the piece in front.';

  @override
  String get lsCaptureSide =>
      'A man can also capture sideways, but never backward. Take the piece beside your man.';

  @override
  String get lsCapture8 =>
      'In this game men also capture in straight lines: ahead, back and sideways. Jump straight over the piece.';

  @override
  String get lsCaptureNoKing =>
      'In this game a man may not capture a king. Leave the king and take the man.';

  @override
  String get lsChoiceTitle => 'Which capture?';

  @override
  String get lsChoiceFree =>
      'In this game you may choose any capture, even a smaller one. Here the bigger one is better: take two.';

  @override
  String get lsMostRule =>
      'In this game you must take the most pieces you can. Find the capture that takes two.';

  @override
  String get lsMostKings =>
      'If two captures take the same number, you must take the one with more kings. Take the king.';

  @override
  String get lsKingFirst =>
      'If two captures take the same number, you must capture with your king, not with a man. Use your king.';

  @override
  String get lsHighestValue =>
      'You must take the highest value. A king counts a little less than two men. So leave the king and take the two men.';

  @override
  String get lsKingShort =>
      'In this game a king moves one square at a time, forward or backward. Move your king back to the marked square.';

  @override
  String get lsFlyRule =>
      'In this game kings fly: they move many squares and capture from far away. Capture!';

  @override
  String get lsPromoStop =>
      'When a man reaches the last row it becomes a king, and the move ends there. Capture and get your king.';

  @override
  String get lsPromoAsMan =>
      'A man that only passes the last row during a capture stays a man. Take both pieces and see.';

  @override
  String get lsPromoAsKing =>
      'A man that reaches the last row during a capture becomes a king at once, and goes on as a king. Take both pieces.';

  @override
  String get errInviteTaken => 'Somebody else is using this link now.';

  @override
  String get watchNoGame =>
      'This game is over, or it is not open for watching.';

  @override
  String get watchFull => 'Too many people are watching this game.';

  @override
  String get watchClosed => 'The players closed this game for watching.';

  @override
  String letWatchAsks(String name) {
    return '$name wants to let people watch this game.';
  }

  @override
  String letWatchWaiting(String name) {
    return 'Waiting for $name to say yes.';
  }

  @override
  String get letWatch => 'Let people watch this game';

  @override
  String get letWatchSub =>
      'Both players must say yes, and one can stop it at any time. People who watch cannot read your chat or write to you.';

  @override
  String get letWatchTour =>
      'Tournament games are open for everybody to watch.';

  @override
  String get nextWhite => 'Next game you play White.';

  @override
  String get nextBlack => 'Next game you play Black.';

  @override
  String get coloursSwap =>
      'This is for the first game. When you play again, you swap colours.';

  @override
  String scoreIs(String points) {
    return 'Score $points';
  }

  @override
  String get watchChat =>
      'Chat of the people watching. The players do not see it.';

  @override
  String get setWatch => 'Let people watch my games';

  @override
  String get setWatchSub =>
      'For games against new opponents. A game with a friend stays private until you both say yes. The eye button in a game closes it at any time.';

  @override
  String inviteLeft(String name) {
    return '$name opened your link, but is away now. The game starts when you are both here.';
  }

  @override
  String inviteWait(String name) {
    return 'Waiting for $name. The game starts by itself.';
  }

  @override
  String get inviteStays =>
      'You can leave this page or close the app. The link works for 24 hours, and we show you when your friend is here.';

  @override
  String get inviteCancel => 'Cancel this link';

  @override
  String inviteHere(String name) {
    return '$name is here. Tap to play!';
  }

  @override
  String get inviteYours => 'Your invite link is open';

  @override
  String get liveTitle => 'Live games';

  @override
  String get livePlaying => 'Being played now';

  @override
  String get liveNone => 'No open games right now';

  @override
  String get liveNoneSub =>
      'A game shows here when both players let people watch. Tournament games are always here.';

  @override
  String watchersN(int n) {
    return '$n watching';
  }

  @override
  String get watchLink => 'Copy the link to watch';

  @override
  String get profile => 'Profile';

  @override
  String get player => 'Player';

  @override
  String get myPage => 'My public page';

  @override
  String get myPageSub => 'What other players see about you';

  @override
  String get profilePicture => 'Profile picture';

  @override
  String get choosePicture => 'Choose a picture';

  @override
  String get removePicture => 'Remove my picture';

  @override
  String get pictureRules =>
      'Everybody can see your picture. No nudity, no hate, and no picture of somebody else.';

  @override
  String get pictureHint => 'Move the picture. Use two fingers to zoom.';

  @override
  String get pictureSaved => 'Your picture is saved.';

  @override
  String get pictureBad =>
      'We cannot read this file. Choose a JPG or PNG picture.';

  @override
  String get pictureWait =>
      'Your last picture broke the rules and was removed. You can add a new one after 30 days.';

  @override
  String get friendsRowSub => 'Requests, planned games and blocked players';

  @override
  String get security => 'Sign-in and security';

  @override
  String get changeEmail => 'Change email';

  @override
  String get changePassword => 'Change password';

  @override
  String get setPassword => 'Choose a password';

  @override
  String get signOutOthers => 'Sign out on all other devices';

  @override
  String get othersOut => 'All other devices are signed out.';

  @override
  String get currentPassword => 'Your password now';

  @override
  String get newPassword => 'New password';

  @override
  String get newPasswordWhy =>
      'You are signed in. Now choose a new password, so you can come back next time.';

  @override
  String get passwordChanged =>
      'Your password is saved. Other devices are signed out.';

  @override
  String get wrongPassword => 'That is not your password now. Try again.';

  @override
  String get newEmail => 'New email';

  @override
  String emailChanged(String address) {
    return 'Your email is now $address.';
  }

  @override
  String emailSent(String address) {
    return 'We sent an email to $address. Open the link in it to finish. A link can also come to your old address.';
  }

  @override
  String get leaveTitle => 'Leave';

  @override
  String get switchOff => 'Deactivate my account';

  @override
  String get switchOffSub => 'Take a break. Nothing is deleted.';

  @override
  String get switchOffNow => 'Deactivate now';

  @override
  String get switchedOff =>
      'Your account is deactivated. Sign in any time to come back.';

  @override
  String get offStep1 => 'Nobody can find you';

  @override
  String get offStep1Sub =>
      'Your page, picture and ratings are hidden. Planned games are cancelled.';

  @override
  String get offStep2 => 'Everything is kept';

  @override
  String get offStep2Sub =>
      'Your games, friends, ratings and money stay in your account.';

  @override
  String get offStep3 => 'Come back any time';

  @override
  String get offStep3Sub =>
      'You are signed out now. Sign in again and tap one button.';

  @override
  String get isOff =>
      'Your account is deactivated. Nobody can see you. Do you want to play again?';

  @override
  String get switchOn => 'Activate my account';

  @override
  String get deleteOwner =>
      'This account runs Licheckers, so it cannot be deleted.';

  @override
  String get playerGone => 'This player is not here now.';

  @override
  String memberSince(String date) {
    return 'Here since $date';
  }

  @override
  String get gamesWon => 'Won';

  @override
  String get gamesDrawn => 'Draws';

  @override
  String get gamesLost => 'Lost';

  @override
  String get isFriend => 'You are friends';

  @override
  String get done => 'Done.';

  @override
  String get reportPicture => 'Report this picture';

  @override
  String get reportName => 'Report this name';

  @override
  String get reportSent => 'Thank you. A person will look at it.';

  @override
  String get olderGames => 'Older games';

  @override
  String get onlineGamesFailed =>
      'We could not load your online games. Check your internet.';

  @override
  String get viewPlaces => 'Places';

  @override
  String get choosePlace =>
      'Where do you want to play? The board, pieces, light and sound come with the place.';

  @override
  String get place_bench => 'Village bench';

  @override
  String get place_stage => 'Boda stage';

  @override
  String get place_veranda => 'Veranda at night';

  @override
  String get place_desk => 'Study desk';

  @override
  String get tourLate => 'You can still enter until half of the time is over.';

  @override
  String get tourGone => 'This tournament does not exist.';

  @override
  String get tourLoadError =>
      'We could not load the tournaments. Check your internet.';

  @override
  String get tourCalledOff =>
      'This tournament did not take place. There were too few players, or the host cancelled it. Every entry fee was given back.';

  @override
  String get tourInBefore =>
      'You are in. Be in the app at the start: your games open by themselves.';

  @override
  String get tourStarting => 'It starts in a moment…';

  @override
  String get tourReady => 'You are ready. Your next game opens by itself.';

  @override
  String get tourPlaying => 'Your game is being played now.';

  @override
  String get tourOpenGame => 'Open my game';

  @override
  String get tourBreak => 'Take a break';

  @override
  String get tourOnBreak =>
      'You are on a break. You get no new game until you come back.';

  @override
  String get tourBack => 'I am back, pair me';

  @override
  String tourPlace(int n) {
    return 'You finished in place $n';
  }

  @override
  String get tourFinalTable => 'Final table';

  @override
  String tourWho(int n) {
    return 'Players who entered ($n)';
  }

  @override
  String tourRound(int n, int m) {
    return 'Round $n of $m';
  }

  @override
  String get tourCancel => 'Cancel the tournament';

  @override
  String get tourCancelAsk =>
      'Everybody gets their entry fee back and a message. You cannot undo this.';

  @override
  String get tourCancelled => 'The tournament is cancelled.';

  @override
  String get tourLeft => 'You left the tournament.';

  @override
  String get tourLeave => 'Leave the tournament';

  @override
  String get tourNone => 'No tournaments now. Create one and share its link.';

  @override
  String get tourOver => 'Finished tournaments';

  @override
  String get tourNoPrize => 'No prize money. You play for the first place.';

  @override
  String get tourReturn => 'Back to the tournament';

  @override
  String get tourShut => 'You cannot enter this tournament any more.';

  @override
  String get voiceHow => 'How do you want to talk?';

  @override
  String get voiceHoldLive => 'Hold to talk, live';

  @override
  String voiceHoldLiveSub(String name) {
    return '$name hears you at once while you hold the button. Let go to mute yourself. About 0.5 MB for each minute.';
  }

  @override
  String get voiceRadio => 'Radio call';

  @override
  String voiceRadioSub(String name) {
    return 'Hold and speak, up to 15 seconds. $name hears it after you let go. Best for a slow network. About 0.3 MB for each minute.';
  }

  @override
  String get voiceOpen => 'Open conversation';

  @override
  String get voiceOpenSub =>
      'Your microphone stays on, like a phone call. Tap to mute it. It turns off by itself when you leave the app. About 0.5 MB for each minute that you speak.';

  @override
  String get voiceLive => 'You are live. Let go to mute.';

  @override
  String get voiceWait => 'One moment…';

  @override
  String get voiceMuted => 'You are muted. Tap to speak';

  @override
  String get voiceMicOn => 'Microphone on. Tap to mute';

  @override
  String voiceHear(String name) {
    return 'Hear $name';
  }

  @override
  String get voiceHearSub =>
      'Turn this off to mute the other player. They can still hear you.';

  @override
  String voiceNoLive(String name) {
    return 'The app of $name cannot play live sound yet. Use the radio call.';
  }

  @override
  String get voiceFull =>
      'Too many people talk live now. Use the radio call for a minute.';

  @override
  String get adPlain => 'Plain tournament';

  @override
  String get adPlainSub => 'The normal look of Licheckers.';

  @override
  String get adWith => 'Tournament with advertising';

  @override
  String adWithSub(String price) {
    return 'Your brand on the tournament page and in every game. From $price.';
  }

  @override
  String get adDesign => 'Design the look';

  @override
  String get adTryFree =>
      'Try every look for free. You pay only when you create the tournament.';

  @override
  String get adOne => 'One brand';

  @override
  String get adTwo => 'Two brands';

  @override
  String adTwoSub(String price) {
    return 'Each brand pays $price and has its own side of the pieces.';
  }

  @override
  String get adBrand1 => 'Brand 1 (light pieces)';

  @override
  String get adBrand2 => 'Brand 2 (dark pieces)';

  @override
  String get adBrand => 'Your brand';

  @override
  String get adName => 'Name of the brand';

  @override
  String get adPicture => 'Logo or picture';

  @override
  String get adPictureSub =>
      'PNG, JPG or WebP, under 2 MB. A person checks it before players see it.';

  @override
  String get adColour => 'Colour of the tournament';

  @override
  String get adPieces => 'On the pieces';

  @override
  String get adNothing => 'Nothing';

  @override
  String get adWords => 'Words';

  @override
  String get adLogo => 'Logo';

  @override
  String get adWordsOn => 'Words on the pieces';

  @override
  String get adTwoWords => 'Different words on the dark pieces';

  @override
  String get adDarkWords => 'Words on the dark pieces';

  @override
  String get adFits => 'Fits well.';

  @override
  String get adSmall =>
      'It fits, but it is small. Shorter words are easier to read.';

  @override
  String get adTooSmall => 'Too long to read on a phone. Use fewer letters.';

  @override
  String get adLogoOk =>
      'Your logo is printed in one colour, so it is clear on both sides.';

  @override
  String get adLogoNeeds => 'Add a logo or picture first.';

  @override
  String get adLogoNo =>
      'This picture is not clear on a small piece, so your words are used. A simple logo on a plain background works best.';

  @override
  String get adPieceColours => 'Colours of the pieces';

  @override
  String get adClassic => 'Classic';

  @override
  String get adBrandColours => 'Brand colours';

  @override
  String get adOwn => 'My own';

  @override
  String get adLight => 'Light side';

  @override
  String get adDark => 'Dark side';

  @override
  String get adMoved =>
      'We move the colours a little, so nobody mixes up the two sides.';

  @override
  String get adWall => 'Picture behind the pages';

  @override
  String get adWallSub => 'Soft and calm. It never touches the board.';

  @override
  String get adWallOther => 'Use another picture';

  @override
  String get adBoard => 'Board for everybody';

  @override
  String get adPage => 'Page';

  @override
  String get adGame => 'Game';

  @override
  String get adSee => 'Can people see the game?';

  @override
  String get adcText => 'Texts and buttons';

  @override
  String get adcLight => 'Light pieces on the board';

  @override
  String get adcDark => 'Dark pieces on the board';

  @override
  String get adcSides => 'The two sides look different';

  @override
  String get adcCalm => 'A calm background';

  @override
  String get adNotReady =>
      'The advert is not complete. Open it and correct it.';

  @override
  String get adNeedName => 'Write the name of the brand.';

  @override
  String get adNeedWords => 'Write the words for the pieces.';

  @override
  String get adUse => 'Use this look';

  @override
  String adCost(String price) {
    return 'Advertising: $price';
  }

  @override
  String get adRules =>
      'The owner of Licheckers checks the advert before players see it. If it is refused, the advertising money comes back to your wallet. If the tournament is cancelled after the advert was approved, the advertising money does not come back.';

  @override
  String adInfo(String theme, String pieces, String wall) {
    return 'Advertising changes the look for this tournament only. There are no pop-ups, videos or sounds, and nothing covers the board or the clocks. Outside the tournament the app looks normal.\n\nStrip and colours: $theme for each brand.\nWords, a logo or colours on the pieces: $pieces for each brand.\nA picture behind the pages: $wall.\n\nThe tournament must start at least 6 hours from now, so that a person can check the advert.';
  }

  @override
  String adAdds(String price) {
    return '+ $price';
  }

  @override
  String get devices => 'Your devices';

  @override
  String get devicesSub => 'See who is signed in. Sign out a phone you lost.';

  @override
  String get deviceHere => 'This device';

  @override
  String deviceSeen(String when) {
    return 'Last used: $when';
  }

  @override
  String get deviceApp => 'Licheckers app';

  @override
  String get deviceUnknown => 'Unknown device';

  @override
  String get eventsTitle => 'What changed';

  @override
  String get eventPassword => 'Password changed';

  @override
  String get eventPayout => 'Prize number changed';

  @override
  String get eventsWhy =>
      'Was this not you? Sign out the other devices and choose a new password.';

  @override
  String get proveTitle => 'Is it you?';

  @override
  String get proveWhy =>
      'This is important. Show once more that this is your account.';

  @override
  String get proveBack => 'Thank you. Now do it once more.';

  @override
  String proveOther(String email) {
    return 'That is another Google account. Sign in with $email.';
  }

  @override
  String get signInPassword => 'I have a password';

  @override
  String get newWithGoogle =>
      'New here? One tap with Google makes your account.';

  @override
  String get leakedPassword =>
      'Thieves know this password: it is on a public list. Choose another one.';

  @override
  String get samePassword => 'This is your password already. Choose a new one.';

  @override
  String get wrongSignIn => 'The email or the password is not right.';

  @override
  String get seatHere => 'Here';

  @override
  String get seatNotYet => 'Not here yet';

  @override
  String get yourFriend => 'Your friend';

  @override
  String get ownLink =>
      'You opened your own link. Your friend must open it, on their phone and with their own account or as a guest.';
}
