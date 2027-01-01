// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class LFr extends L {
  LFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Licheckers';

  @override
  String get navPlay => 'Jouer';

  @override
  String get navTournaments => 'Tournois';

  @override
  String get navLearn => 'Apprendre';

  @override
  String get navSettings => 'Réglages';

  @override
  String get infoTooltip => 'Qu\'est-ce que c\'est ?';

  @override
  String get gotIt => 'Compris';

  @override
  String get cancel => 'Annuler';

  @override
  String get back => 'Retour';

  @override
  String get create => 'Créer';

  @override
  String get add => 'Ajouter';

  @override
  String get remove => 'Retirer';

  @override
  String get join => 'Rejoindre';

  @override
  String get white => 'Blancs';

  @override
  String get black => 'Noirs';

  @override
  String get you => 'Vous';

  @override
  String get free => 'Gratuit';

  @override
  String get none => 'Aucun';

  @override
  String get all => 'Tous';

  @override
  String get variant_english => 'Anglaises (américaines)';

  @override
  String get variant_international => 'Internationales';

  @override
  String get variant_brazilian => 'Brésiliennes';

  @override
  String get variant_russian => 'Russes';

  @override
  String get variant_italian => 'Italiennes';

  @override
  String get variant_spanish => 'Espagnoles';

  @override
  String get variant_turkish => 'Turques (Dama)';

  @override
  String get variant_frisian => 'Frisonnes';

  @override
  String get variant_canadian => 'Canadiennes';

  @override
  String get tagFlyingKings => 'dames volantes';

  @override
  String get tagShortKings => 'dames courtes';

  @override
  String get tagStraightMoves => 'coups en ligne droite';

  @override
  String get tagCaptures8 => 'prises dans 8 directions';

  @override
  String get tagMenNoKings => 'les pions ne prennent pas les dames';

  @override
  String get tagFreeChoice => 'prise au choix';

  @override
  String get tagMenForward => 'les pions prennent seulement vers l\'avant';

  @override
  String get tagMustTakeMost => 'prise du plus grand nombre obligatoire';

  @override
  String get howToPlay => 'Comment jouer';

  @override
  String ruleBoardDiag(int size, int count) {
    return 'Damier : ${size}x$size. Chaque joueur commence avec $count pions sur les cases foncées.';
  }

  @override
  String ruleBoardAll(int size, int count) {
    return 'Damier : ${size}x$size. Chaque joueur commence avec $count pions, et toutes les cases sont utilisées.';
  }

  @override
  String get ruleWhiteFirst => 'Les Blancs jouent en premier.';

  @override
  String get ruleBlackFirst => 'Les Noirs jouent en premier.';

  @override
  String get ruleMenMoveDiag => 'Les pions avancent d\'une case en diagonale.';

  @override
  String get ruleMenMoveStraight =>
      'Les pions avancent d\'une case tout droit ou sur le côté.';

  @override
  String get ruleMenCapture8 =>
      'Les pions prennent dans les 8 directions : en diagonale et en ligne droite.';

  @override
  String get ruleMenCaptureStraight =>
      'Les pions prennent en sautant tout droit vers l\'avant ou sur le côté.';

  @override
  String get ruleMenCaptureBoth =>
      'Les pions prennent vers l\'avant et vers l\'arrière.';

  @override
  String get ruleMenCaptureForward =>
      'Les pions prennent seulement vers l\'avant.';

  @override
  String get ruleMenNoKings => 'Un pion n\'a pas le droit de prendre une dame.';

  @override
  String get ruleKingsFlyDiag =>
      'Les dames volent : elles glissent d\'autant de cases vides qu\'elles veulent en diagonale et peuvent prendre de loin.';

  @override
  String get ruleKingsFlyStraight =>
      'Les dames volent : elles glissent d\'autant de cases vides qu\'elles veulent en ligne droite et peuvent prendre de loin.';

  @override
  String get ruleKingsShort =>
      'Les dames avancent d\'une case dans n\'importe quelle diagonale.';

  @override
  String get ruleMustCapture =>
      'Si vous pouvez prendre, vous devez prendre. Une rafle doit être terminée.';

  @override
  String get rulePriorityNone =>
      'Si plusieurs prises sont possibles, vous choisissez laquelle.';

  @override
  String get rulePriorityMax =>
      'Vous devez choisir la prise qui enlève le plus de pièces.';

  @override
  String get rulePrioritySpanish =>
      'Vous devez prendre le plus de pièces. À égalité, la prise avec le plus de dames.';

  @override
  String get rulePriorityItalian =>
      'Vous devez prendre le plus de pièces. À égalité : prendre avec une dame, puis prendre le plus de dames, puis la rafle qui rencontre une dame en premier.';

  @override
  String get rulePriorityFrisian =>
      'Vous devez prendre la plus grande valeur (une dame vaut un peu moins que deux pions). À égalité, c\'est une dame qui doit prendre.';

  @override
  String get ruleRemoveAsJumped =>
      'Une pièce prise quitte le damier dès qu\'elle est sautée.';

  @override
  String get ruleRemoveAfter =>
      'Les pièces prises sont enlevées ensemble après le coup. Jusque-là, elles bloquent le passage et ne peuvent pas être sautées deux fois.';

  @override
  String get ruleNoTurnBack =>
      'Pendant une prise, vous ne pouvez pas faire demi-tour.';

  @override
  String get rulePromoStop =>
      'Un pion qui atteint la dernière rangée devient dame et le coup s\'arrête.';

  @override
  String get rulePromoAsMan =>
      'Un pion devient dame seulement si son coup SE TERMINE sur la dernière rangée. S\'il ne fait qu\'y passer pendant une prise, il reste pion.';

  @override
  String get rulePromoAsKing =>
      'Un pion qui atteint la dernière rangée pendant une prise devient dame tout de suite et continue de prendre comme une dame.';

  @override
  String ruleKingLimit(int n) {
    return 'La même dame ne peut faire que $n coups sans prise d\'affilée tant qu\'il vous reste des pions.';
  }

  @override
  String get ruleLose =>
      'Vous perdez si vous n\'avez plus de pièces ou plus de coup possible.';

  @override
  String ruleDraw(int n) {
    return 'Nulle : la même position trois fois, ou $n coups chacun sans prise ni mouvement de pion.';
  }

  @override
  String get sectionGame => 'Partie';

  @override
  String get variantsInfoTitle => 'Variantes';

  @override
  String get variantsInfoText =>
      'Les dames se jouent avec des règles différentes à travers le monde. Choisissez-en une ici. Ouvrez Apprendre pour lire les règles de chaque jeu.';

  @override
  String get opponent => 'Adversaire';

  @override
  String get computer => 'Ordinateur';

  @override
  String get twoPlayers => 'Deux joueurs';

  @override
  String get botLevelsTitle => 'Niveaux des robots';

  @override
  String get botLevelsText =>
      'Il y a 18 joueurs ordinateur. Le niveau 1 joue presque au hasard. Les niveaux plus élevés calculent plus loin et font moins d\'erreurs. Les meilleurs niveaux réfléchissent quelques secondes.';

  @override
  String levelN(int n) {
    return 'Niveau $n';
  }

  @override
  String get passDevice => 'Passez l\'appareil après chaque coup.';

  @override
  String get yourColour => 'Votre couleur';

  @override
  String get startGame => 'Commencer la partie';

  @override
  String get bot1 => 'Joue surtout au hasard et adore donner ses pièces.';

  @override
  String get bot2 => 'Ici pour s\'amuser. Tombe souvent dans vos prises.';

  @override
  String get bot3 => 'Apprend les bases. Sait que prendre, c\'est bien.';

  @override
  String get bot4 => 'Le joueur moyen du parc. Solide mais prévisible.';

  @override
  String get bot5 =>
      'Commence à chercher les doubles prises et le contrôle du centre.';

  @override
  String get bot6 => 'Très prudent. Préfère garder ses pièces au fond.';

  @override
  String get bot7 => 'Attaque sans arrêt. Aime forcer les échanges.';

  @override
  String get bot8 => 'Un habitué du club de dames du quartier.';

  @override
  String get bot9 => 'Étudie la théorie. Très efficace en fin de partie.';

  @override
  String get bot10 => 'Champion régional. Très peu d\'erreurs.';

  @override
  String get bot11 => 'Grande vision tactique. Piégera facilement votre dame.';

  @override
  String get bot12 => 'Voit loin. Contrôle le rythme du jeu.';

  @override
  String get bot13 =>
      'Force de niveau national. Incroyablement difficile à battre.';

  @override
  String get bot14 => 'Placement de niveau mondial. Chaque coup a un but.';

  @override
  String get bot15 => 'Reconnaît les motifs comme une machine. Inflexible.';

  @override
  String get bot16 => 'Un monstre. Punit la moindre imprécision.';

  @override
  String get bot17 => 'Calcul de niveau superordinateur.';

  @override
  String get bot18 =>
      'Le robot le plus fort : il réfléchit aussi loin que le temps le permet.';

  @override
  String get noGame => 'Aucune partie';

  @override
  String get moves => 'Coups';

  @override
  String get mustCapture => 'Vous devez prendre';

  @override
  String isThinking(String name) {
    return '$name réfléchit…';
  }

  @override
  String toMove(String name) {
    return 'Au tour de $name';
  }

  @override
  String drawBecause(String reason) {
    return 'Nulle · $reason';
  }

  @override
  String wonBecause(String name, String reason) {
    return '$name gagne · $reason';
  }

  @override
  String get reasonResign => 'abandon';

  @override
  String get reasonNoMoves => 'plus de coup possible';

  @override
  String get reasonRepetition => 'même position trois fois';

  @override
  String reasonNoProgress(int n) {
    return '$n coups chacun sans progrès';
  }

  @override
  String get undo => 'Annuler le coup';

  @override
  String get playAgain => 'Rejouer';

  @override
  String get resign => 'Abandonner';

  @override
  String get resignQ => 'Abandonner cette partie ?';

  @override
  String get resignBody => 'Votre adversaire gagne.';

  @override
  String get keepPlaying => 'Continuer';

  @override
  String get noMovesYet => 'Aucun coup pour l\'instant';

  @override
  String get language => 'Langue';

  @override
  String get languagePhone => 'Langue du téléphone';

  @override
  String get translationNote =>
      'Les traductions sont nouvelles. Certains mots doivent encore être vérifiés par un locuteur natif.';

  @override
  String get display => 'Affichage';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get textSize => 'Taille du texte';

  @override
  String get showInfo => 'Afficher les boutons d\'info';

  @override
  String get showInfoSub => 'Les petits boutons (i) qui expliquent les choses';

  @override
  String get boardAndPieces => 'Damier et pièces';

  @override
  String get yourLookTitle => 'Seulement votre écran';

  @override
  String get yourLookText =>
      'Ces choix changent seulement votre écran. En ligne, votre adversaire garde son propre damier et ses pièces.';

  @override
  String get board => 'Damier';

  @override
  String get pieces => 'Pièces';

  @override
  String get squareNumbers => 'Numéros des cases';

  @override
  String get showLegal => 'Afficher les coups possibles';

  @override
  String get showLegalSub =>
      'Des points là où une pièce peut aller, et un anneau sur les pièces qui doivent prendre';

  @override
  String get pieceAnimation => 'Animation des pièces';

  @override
  String get animOff => 'Non';

  @override
  String get animFast => 'Rapide';

  @override
  String get animNormal => 'Normale';

  @override
  String get animSlow => 'Lente';

  @override
  String get rulesOfVariants => 'Règles de chaque variante';

  @override
  String get rulesOfVariantsSub => 'Comment se joue chacun des 9 jeux';

  @override
  String get installApp => 'Installer l\'appli';

  @override
  String get installAppSub =>
      'Mettez Licheckers sur votre écran d\'accueil. Fonctionne hors ligne.';

  @override
  String get board_walnut => 'Noyer';

  @override
  String get board_forest => 'Forêt';

  @override
  String get board_ocean => 'Océan';

  @override
  String get board_midnight => 'Minuit';

  @override
  String get board_sunset => 'Couchant';

  @override
  String get board_clear_green => 'Vert net';

  @override
  String get board_clear_brown => 'Brun net';

  @override
  String get board_clear_blue => 'Bleu net';

  @override
  String get board_clear_red => 'Rouge net';

  @override
  String get board_contrast => 'Contraste élevé';

  @override
  String get piece_classic => 'Classiques';

  @override
  String get piece_wood => 'Bois';

  @override
  String get piece_glass => 'Verre';

  @override
  String get piece_ruby => 'Ivoire et rubis';

  @override
  String get piece_flat => 'Plates';

  @override
  String get installTitle => 'Installer Licheckers';

  @override
  String get installBody =>
      'Plus rapide à ouvrir, fonctionne hors ligne, sans magasin d\'applications.';

  @override
  String get installNow => 'Installer';

  @override
  String get notNow => 'Plus tard';

  @override
  String get installIosTitle => 'Ajouter à l\'écran d\'accueil';

  @override
  String get installIosBody =>
      'Dans Safari, touchez le bouton Partager, puis « Sur l\'écran d\'accueil ».';

  @override
  String get installDone => 'Licheckers est installé.';

  @override
  String get clock_bullet => 'Bullet';

  @override
  String get clock_blitz => 'Blitz';

  @override
  String get clock_rapid => 'Rapide';

  @override
  String get clock_classic => 'Classique';

  @override
  String startsIn(String time) {
    return 'Commence dans $time';
  }

  @override
  String liveEndsIn(String time) {
    return 'En cours : finit dans $time';
  }

  @override
  String get finished => 'Terminé';

  @override
  String leftHM(int h, int m) {
    return '$h h $m min';
  }

  @override
  String leftMS(int m, int s) {
    return '$m min $s s';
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
    String _temp0 = intl.Intl.selectLogic(n, {'1': '1er', 'other': '${n}e'});
    return '$_temp0';
  }

  @override
  String get arena => 'Arène';

  @override
  String get swiss => 'Suisse';

  @override
  String get createTournament => 'Créer un tournoi';

  @override
  String get clockTypesText =>
      'Bullet : 1 à 2 minutes chacun, très rapide.\nBlitz : 3 à 5 minutes chacun.\nRapide : 10 à 15 minutes chacun.\nClassique : 20 à 30 minutes chacun.\n\nUn deuxième nombre comme 3+2 veut dire que 2 secondes sont ajoutées après chaque coup.';

  @override
  String get yours => 'À vous';

  @override
  String get joinedTag => 'Inscrit';

  @override
  String presentedBy(String names) {
    return 'Présenté par $names';
  }

  @override
  String hostedBy(String host) {
    return 'Organisé par $host';
  }

  @override
  String get entry => 'Inscription';

  @override
  String get prizePool => 'Cagnotte';

  @override
  String get players => 'Joueurs';

  @override
  String get createTitle => 'Créer un tournoi';

  @override
  String get secAbout => '1. Présentation';

  @override
  String get tournamentName => 'Nom du tournoi';

  @override
  String get secFormat => '2. Format';

  @override
  String get arenaInfo =>
      'Rejoignez quand vous voulez avant la fin. Jouez autant de parties que possible. Une victoire vaut 3 points, une nulle 1, une défaite 0. Le plus de points à la fin gagne.\n\nIdéal pour les grandes foules, car on peut arriver en retard.';

  @override
  String get swissInfo =>
      'Un nombre fixe de rondes. À chaque ronde, vous jouez contre quelqu\'un qui a un score proche. Tout le monde joue chaque ronde. Le plus de points après la dernière ronde gagne.\n\nIdéal pour les petits tournois sérieux (jusqu\'à environ 200 joueurs). On ne peut s\'inscrire qu\'avant la ronde 1.';

  @override
  String get notEnoughRounds =>
      'Pas assez de temps pour 3 rondes. Allongez le tournoi ou accélérez la pendule.';

  @override
  String roundsFit(int n, int max) {
    return 'Rondes : $n (jusqu\'à $max possibles)';
  }

  @override
  String get secClock => '3. Pendule';

  @override
  String get clockTitle => 'Pendule';

  @override
  String get clockInfo =>
      'Chaque partie de tournoi a une pendule, pour qu\'un joueur lent ne bloque pas tout le tournoi. Le deuxième nombre est le temps ajouté après chaque coup.';

  @override
  String minutesPerPlayer(int n) {
    return 'Minutes par joueur : $n';
  }

  @override
  String secondsAdded(int n) {
    return 'Secondes ajoutées après chaque coup : $n';
  }

  @override
  String longGame(String clock, int n) {
    return '$clock. Une longue partie dure environ $n minutes.';
  }

  @override
  String get secWhen => '4. Quand';

  @override
  String get whenTitle => 'Début et durée';

  @override
  String get whenInfo =>
      'Les tournois sont courts exprès : de 30 minutes à 4 heures. Les joueurs voient un compte à rebours jusqu\'au début, puis jusqu\'à la fin. Aucune nouvelle partie n\'est lancée dans les dernières minutes ; les parties en cours peuvent finir.';

  @override
  String get in1h => 'Dans 1 heure';

  @override
  String get in3h => 'Dans 3 heures';

  @override
  String get in8h => 'Dans 8 heures';

  @override
  String get pickDateTime => 'Choisir la date et l\'heure';

  @override
  String startsAt(String time) {
    return 'Début : $time';
  }

  @override
  String lengthIs(String d) {
    return 'Durée : $d';
  }

  @override
  String endsAt(String time) {
    return 'Fin : $time';
  }

  @override
  String roundsFitIn(int n, String d) {
    return 'Environ $n rondes tiennent en $d.';
  }

  @override
  String get secMoney => '5. Joueurs et argent';

  @override
  String get moneyTitle => 'Comment fonctionne l\'argent';

  @override
  String moneyInfo(int pct) {
    return 'Vous bloquez toute la cagnotte en créant le tournoi. Les joueurs paient l\'inscription pour participer. Les gagnants sont payés avec votre cagnotte bloquée. Les inscriptions sont à vous. La plateforme prend $pct % de votre bénéfice seulement (inscriptions moins cagnotte). Si les inscriptions ne couvrent pas la cagnotte, la plateforme ne prend rien.\n\nSi le tournoi est annulé avant de commencer, tout le monde est remboursé. Une fois commencé, l\'argent est bloqué.';
  }

  @override
  String get minPlayers => 'Joueurs min';

  @override
  String get maxPlayers => 'Joueurs max';

  @override
  String get entryFee => 'Inscription';

  @override
  String get winnerSplit => 'Partage des prix';

  @override
  String get winnerSplitInfo =>
      'Comment la cagnotte est partagée entre les premières places. Les restes d\'arrondi vont à la première place.';

  @override
  String get split_winner => 'Tout au gagnant';

  @override
  String get split_top3 => 'Top 3';

  @override
  String get split_top5 => 'Top 5';

  @override
  String get whatIf => 'Et si ce nombre de joueurs s\'inscrit ?';

  @override
  String get whatIfTitle => 'Votre argent, calculé';

  @override
  String get whatIfInfo =>
      'Déplacez le curseur pour voir ce que vous gagneriez. La part de la plateforme est prise seulement sur votre bénéfice.';

  @override
  String get feesCollected => 'Inscriptions reçues';

  @override
  String get poolYouLocked => 'Cagnotte bloquée';

  @override
  String platformShare(int pct) {
    return 'Part de la plateforme ($pct % du bénéfice)';
  }

  @override
  String get youEndWith => 'Il vous reste';

  @override
  String breakEven(int n) {
    return 'Vous êtes à l\'équilibre à $n joueurs. En dessous, vous perdez une partie de la cagnotte.';
  }

  @override
  String get secSponsor => '6. Publicité (facultatif)';

  @override
  String get upload => 'Importer';

  @override
  String get fromLink => 'Depuis un lien';

  @override
  String get linkTitle => 'Ajouter une image depuis un lien';

  @override
  String get linkHelp =>
      'Collez l\'adresse de l\'image elle-même (elle finit souvent par .png ou .jpg). Certains sites empêchent d\'autres applis d\'utiliser leurs images. Dans ce cas, téléchargez l\'image et utilisez Importer.';

  @override
  String somethingWrong(String error) {
    return 'Un problème est survenu : $error';
  }

  @override
  String get secOptions => '7. Options';

  @override
  String get allowVoice => 'Autoriser le chat vocal en partie';

  @override
  String get allowVoiceSub =>
      'Les joueurs choisissent quand même de parler ou non';

  @override
  String get watchDelay => 'Retard de diffusion';

  @override
  String get watchDelayTitle => 'Retard de diffusion';

  @override
  String get watchDelayInfo =>
      'D\'autres personnes peuvent regarder les meilleures parties en direct. Dans les tournois payants, leur vue a quelques secondes de retard, pour que personne ne souffle le meilleur coup à un joueur.';

  @override
  String seconds(int n) {
    return '$n s';
  }

  @override
  String moreProblems(String first, int n) {
    return '$first  (+$n autres)';
  }

  @override
  String get youPayNow => 'À payer maintenant';

  @override
  String get lockAndCreate => 'Bloquer la cagnotte et créer';

  @override
  String get confirmTitle => 'Bloquer la cagnotte et créer ?';

  @override
  String confirmPay(String total) {
    return 'Vous payez $total maintenant :';
  }

  @override
  String confirmPool(String amount) {
    return 'Cagnotte (bloquée) : $amount';
  }

  @override
  String confirmFee(String amount) {
    return 'Frais de création : $amount';
  }

  @override
  String get confirmRules =>
      'Si le tournoi est annulé avant de commencer, chaque joueur récupère son inscription et votre cagnotte vous revient. Une fois commencé, la cagnotte reste bloquée jusqu\'au paiement des gagnants.';

  @override
  String get p_nameShort => 'Donnez un nom au tournoi (3 lettres ou plus).';

  @override
  String p_clockRange(String type) {
    return 'La pendule sort de la plage $type.';
  }

  @override
  String get p_lengthRange =>
      'La durée doit être entre 30 minutes et 4 heures.';

  @override
  String get p_startSoon => 'Commencez au moins 30 minutes plus tard.';

  @override
  String get p_sponsoredStartSoon =>
      'Les tournois sponsorisés doivent commencer au moins 6 heures plus tard, pour vérifier les images.';

  @override
  String p_swissFew(int n) {
    return 'Seulement $n rondes suisses tiennent. Allongez le tournoi ou accélérez la pendule.';
  }

  @override
  String p_swissTooMany(int n) {
    return 'Au plus $n rondes tiennent dans ce temps.';
  }

  @override
  String get p_arenaTooSlow =>
      'Cette pendule est trop lente pour cette durée. Allongez le tournoi ou accélérez la pendule.';

  @override
  String get p_minPlayers => 'Il faut au moins 2 joueurs.';

  @override
  String get p_maxBelowMin =>
      'Le maximum de joueurs doit être au moins égal au minimum.';

  @override
  String p_poolTooSmall(String amount) {
    return 'La cagnotte doit être d\'au moins $amount.';
  }

  @override
  String p_prizesNeedPlayers(int n) {
    return '$n prix demandent au moins $n joueurs.';
  }

  @override
  String get e_svg =>
      'Les fichiers SVG seront acceptés quand le serveur pourra les convertir en toute sécurité. Pour l\'instant, utilisez PNG ou JPG.';

  @override
  String get e_type => 'Utilisez une image PNG, JPG ou WebP.';

  @override
  String get e_big => 'L\'image est trop lourde. Gardez-la sous 2 Mo.';

  @override
  String get e_empty => 'Le fichier est vide.';

  @override
  String get e_https => 'Utilisez un lien complet qui commence par https://';

  @override
  String get e_link =>
      'Impossible de charger ce lien. Certains sites empêchent d\'autres applis d\'utiliser leurs images. Téléchargez l\'image et utilisez Importer.';

  @override
  String e_http(String code) {
    return 'Le site a répondu par une erreur ($code).';
  }

  @override
  String get e_webpage =>
      'Ce lien est une page web, pas une image. Ouvrez l\'image elle-même et copiez son adresse.';

  @override
  String get e_notPicture => 'Ce fichier n\'est pas une image lisible.';

  @override
  String get joinForFree => 'Rejoindre gratuitement';

  @override
  String joinFor(String price) {
    return 'Rejoindre pour $price';
  }

  @override
  String get created =>
      'Tournoi créé. Partagez le lien ci-dessous pour que les gens s\'inscrivent.';

  @override
  String fromTo(String start, String end, String d) {
    return '$start à $end  ($d)';
  }

  @override
  String get invitePeople => 'Inviter des gens';

  @override
  String get shareLinkTitle => 'Lien de partage';

  @override
  String get shareLinkInfo =>
      'Envoyez ce lien sur WhatsApp ou ailleurs. Il ouvre ce tournoi. Les nouveaux créent d\'abord un compte, puis s\'inscrivent.';

  @override
  String get copyLink => 'Copier le lien';

  @override
  String get linkCopied => 'Lien copié.';

  @override
  String get prizes => 'Prix';

  @override
  String joinedCount(int n, int min, int max) {
    return '$n inscrits (min $min, max $max)';
  }

  @override
  String get howItWorks => 'Fonctionnement';

  @override
  String get pointsTitle => 'Points et égalités';

  @override
  String get pointsInfo =>
      'Victoire 3 points, nulle 1, défaite 0. À égalité de points, le plus de victoires passe devant, puis la confrontation directe, puis la force des adversaires, puis le moins de parties, puis celui qui a atteint le score en premier. Il n\'y a donc toujours qu\'une seule première place.';

  @override
  String get arenaShort =>
      'Arena : jouez autant de parties que possible. Le plus de points à la fin du temps gagne.';

  @override
  String swissShort(int n) {
    return 'Suisse : $n rondes. À chaque ronde, vous jouez contre quelqu\'un avec un score proche. Inscription avant la ronde 1.';
  }

  @override
  String get pointsLine => 'Victoire = 3 points · Nulle = 1 · Défaite = 0';

  @override
  String get voiceOn =>
      'Le chat vocal est autorisé (si les deux joueurs l\'acceptent).';

  @override
  String get voiceOff => 'Le chat vocal est désactivé dans ce tournoi.';

  @override
  String get watchNoDelay => 'Diffusion en direct : sans retard.';

  @override
  String watchDelayed(int n) {
    return 'La diffusion a $n secondes de retard.';
  }

  @override
  String get quickEasy => 'Facile';

  @override
  String get quickMedium => 'Moyen';

  @override
  String get quickHard => 'Difficile';

  @override
  String get twoPlayersSub => 'un seul appareil';

  @override
  String get customTile => 'Sur mesure';

  @override
  String get customSub => 'vos choix';

  @override
  String get customTitle => 'Partie sur mesure';

  @override
  String get chooseVariant => 'Choisir un jeu';

  @override
  String get nextTournament => 'Prochain tournoi';

  @override
  String get noClock => 'Sans pendule';

  @override
  String get reasonTimeout => 'temps écoulé';

  @override
  String get newGame => 'Nouvelle partie';

  @override
  String get sounds => 'Sons et vibrations';

  @override
  String get soundsSub => 'Coups, prises, dames, temps court et fin de partie';

  @override
  String get prevMove => 'Coup précédent';

  @override
  String get nextMove => 'Coup suivant';

  @override
  String get backToGame => 'Retour à la partie';

  @override
  String get flipBoard => 'Tourner le damier';

  @override
  String get reviewGame => 'Analyser la partie';

  @override
  String get more => 'Plus';

  @override
  String get copyPdn => 'Copier la partie (PDN)';

  @override
  String get pdnCopied =>
      'Partie copiée. Collez-la où vous voulez pour la partager.';

  @override
  String get qBest => 'Meilleur';

  @override
  String get qGood => 'Bon';

  @override
  String get qInaccuracy => 'Imprécision';

  @override
  String get qMistake => 'Erreur';

  @override
  String get qBlunder => 'Gaffe';

  @override
  String accuracy(int pct) {
    return '$pct % de précision';
  }

  @override
  String reviewing(int done, int steps) {
    return 'Analyse du coup $done sur $steps…';
  }

  @override
  String get nextMistake => 'Erreur suivante';

  @override
  String get onlyMove => 'Le seul coup légal.';

  @override
  String bestWas(String move) {
    return 'Mieux : $move.';
  }

  @override
  String get showBest => 'Voir le meilleur';

  @override
  String get showPlayed => 'Voir le coup joué';

  @override
  String get dailyPuzzle => 'Problème du jour';

  @override
  String get dailySub => 'Un nouveau problème chaque jour.';

  @override
  String get dailyDone => 'Résolu aujourd\'hui. Revenez demain !';

  @override
  String get puzzles => 'Problèmes';

  @override
  String puzzlesSub(String r, int n) {
    return 'Classement $r · $n résolus';
  }

  @override
  String get noPuzzles => 'Pas encore de problèmes pour ce jeu.';

  @override
  String findBest(String side) {
    return 'Trouvez le meilleur coup pour les $side.';
  }

  @override
  String get keepGoing => 'Bien ! Continuez.';

  @override
  String get notBest => 'Ce n\'est pas le meilleur coup.';

  @override
  String get solved => 'Résolu !';

  @override
  String get solutionShown => 'Voici la solution.';

  @override
  String puzzleRating(String r) {
    return 'Classement $r';
  }

  @override
  String streak(int n) {
    return 'Série $n';
  }

  @override
  String puzzleLevel(int n) {
    return 'Niveau $n';
  }

  @override
  String get hint => 'Indice';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get showSolution => 'Voir la solution';

  @override
  String get nextPuzzle => 'Problème suivant';

  @override
  String get lessons => 'Leçons';

  @override
  String get rulesTitle => 'Les règles de chaque jeu';

  @override
  String stepOf(int done, int steps) {
    return 'Étape $done sur $steps';
  }

  @override
  String stepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n étapes',
      one: '1 étape',
    );
    return '$_temp0';
  }

  @override
  String get lessonWellDone => 'Bravo !';

  @override
  String get lessonNotQuite => 'Pas tout à fait. Réessayez.';

  @override
  String get next => 'Suivant';

  @override
  String get finish => 'Terminer';

  @override
  String get lsMoveTitle => 'Déplacer vos pions';

  @override
  String get lsMove1 =>
      'Les pions avancent d\'une case en diagonale. Touchez votre pion, puis un point.';

  @override
  String get lsMove2 => 'Maintenant, amenez votre pion sur la case marquée.';

  @override
  String get lsCaptureTitle => 'Prendre';

  @override
  String get lsCapture1 =>
      'Sautez par-dessus une pièce adverse vers la case vide derrière elle. La pièce est prise.';

  @override
  String get lsCapture2 =>
      'Quand vous pouvez prendre, vous devez. La pièce entourée doit sauter.';

  @override
  String get lsMultiTitle => 'Rafles';

  @override
  String get lsMulti1 =>
      'Après un saut, continuez si vous pouvez. Prenez les deux pièces en un coup.';

  @override
  String get lsMulti2 => 'Maintenant, prenez trois pièces en un coup.';

  @override
  String get lsKingTitle => 'Les dames';

  @override
  String get lsKing1 =>
      'Atteignez la dernière rangée et votre pion devient une dame.';

  @override
  String get lsKing2 =>
      'Les dames avancent et prennent aussi en arrière. Prenez avec votre dame.';

  @override
  String get lsFlyTitle => 'Dames volantes';

  @override
  String get lsShotTitle => 'Votre premier coup tactique : deux pour un';

  @override
  String get lsShot1 =>
      'Donnez un pion : l\'adversaire doit le prendre. Ensuite vous en prenez deux ! Trouvez le coup.';

  @override
  String get lsWinTitle => 'Gagner la partie';

  @override
  String get lsWin1 =>
      'Vous gagnez quand l\'adversaire n\'a plus de pièces ou ne peut plus jouer. Prenez la dernière pièce.';

  @override
  String get myGames => 'Mes parties';

  @override
  String get recentGames => 'Parties récentes';

  @override
  String get seeAll => 'Tout voir';

  @override
  String get noGamesYet =>
      'Vos parties terminées apparaissent ici, prêtes à être analysées.';

  @override
  String gamesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n parties',
      one: '1 partie',
    );
    return '$_temp0';
  }

  @override
  String get importPdn => 'Ouvrir une partie PDN';

  @override
  String get pastePdnHint => 'Collez le texte de la partie ici';

  @override
  String get pdnInvalid => 'Ce texte n\'est pas une partie lisible.';

  @override
  String pdnBadMove(int n) {
    return 'Le coup $n n\'est pas légal dans ce jeu.';
  }

  @override
  String get deleteGame => 'Supprimer';

  @override
  String get reasonAbandoned => 'l\'adversaire est parti';

  @override
  String get reasonAgreed => 'accord';

  @override
  String get reasonAborted => 'annulée';

  @override
  String get playOnline => 'Jouer en ligne';

  @override
  String playersOnline(int n) {
    return '$n en ligne';
  }

  @override
  String get offline => 'Hors ligne';

  @override
  String get connecting => 'Connexion…';

  @override
  String get guestCasual =>
      'Vous jouez en invité : parties amicales seulement. Connectez-vous pour les parties classées.';

  @override
  String get playFriend => 'Jouer avec un ami';

  @override
  String get watchTv => 'Regarder';

  @override
  String get continueGame => 'Votre partie continue : reprendre';

  @override
  String get lookingForOpponent => 'Recherche d\'un adversaire…';

  @override
  String get clockLabel => 'Pendule';

  @override
  String get randomColour => 'Au hasard';

  @override
  String get makeLink => 'Créer un lien d\'invitation';

  @override
  String get sendThisLink => 'Envoyez ce lien à votre ami :';

  @override
  String orCode(String code) {
    return 'ou le code $code';
  }

  @override
  String get waitingForFriend => 'En attente de votre ami…';

  @override
  String get haveCode => 'Un ami vous a donné un code ?';

  @override
  String get enterCode => 'Code ou lien';

  @override
  String get watching => 'Vous regardez cette partie.';

  @override
  String get drawOffered => 'Votre adversaire propose nulle.';

  @override
  String get takebackOffered => 'Votre adversaire demande à reprendre un coup.';

  @override
  String get rematchOffered => 'Votre adversaire veut une revanche.';

  @override
  String get accept => 'Accepter';

  @override
  String get decline => 'Non';

  @override
  String get drawDeclined => 'Nulle refusée.';

  @override
  String get takebackDeclined => 'Reprise refusée.';

  @override
  String get rematchDeclined => 'Revanche refusée.';

  @override
  String opponentLeftWait(int n) {
    return 'Votre adversaire est parti. Vous pourrez réclamer la victoire dans $n s.';
  }

  @override
  String get opponentLeft => 'Votre adversaire est parti.';

  @override
  String get claimWin => 'Réclamer la victoire';

  @override
  String ratingChange(String rating, String change) {
    return 'Votre classement : $rating ($change)';
  }

  @override
  String get newOpponent => 'Nouvel adversaire';

  @override
  String get rematch => 'Revanche';

  @override
  String get rematchSent => 'Revanche proposée';

  @override
  String get abort => 'Annuler la partie';

  @override
  String get offerDraw => 'Proposer nulle';

  @override
  String get drawSent => 'Nulle proposée';

  @override
  String get askTakeback => 'Demander à reprendre';

  @override
  String get chat => 'Discussion';

  @override
  String get showChat => 'Afficher';

  @override
  String get hideChat => 'Masquer';

  @override
  String get noChat => 'Dites bonjour !';

  @override
  String get typeMessage => 'Message';

  @override
  String get send => 'Envoyer';

  @override
  String get chatHello => 'Bonjour !';

  @override
  String get chatGoodLuck => 'Bonne chance !';

  @override
  String get chatHaveFun => 'Amusez-vous bien !';

  @override
  String get chatThanks => 'Merci !';

  @override
  String get chatWellPlayed => 'Bien joué !';

  @override
  String get chatOops => 'Oups !';

  @override
  String get chatGoodGame => 'Belle partie !';

  @override
  String get chatRematch => 'Revanche ?';

  @override
  String get errGeneric => 'Un problème est survenu. Réessayez.';

  @override
  String get errNoChallenge => 'Ce code n\'est pas valide ou a expiré.';

  @override
  String get errNeedsAccount => 'Connectez-vous pour faire cela.';

  @override
  String get errNeedsEntry => 'Inscrivez-vous d\'abord au tournoi.';

  @override
  String get errTournamentFull => 'Le tournoi est complet.';

  @override
  String get errTournamentClosed => 'Le tournoi est terminé.';

  @override
  String get errTooFast => 'Doucement, un peu plus lentement.';

  @override
  String get account => 'Compte';

  @override
  String get accountsOff => 'Les comptes en ligne ne sont pas encore activés.';

  @override
  String get signIn => 'Se connecter';

  @override
  String get signInWhy =>
      'Un compte garde votre classement et donne accès aux tournois payants et au portefeuille.';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get usernameRule => '3 à 20 lettres, chiffres ou _';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get passwordRule => 'Au moins 8 caractères.';

  @override
  String get checkEmail =>
      'Vérifiez vos e-mails pour confirmer le compte, puis connectez-vous.';

  @override
  String get signInGoogle => 'Se connecter avec Google';

  @override
  String get haveAccount => 'J\'ai déjà un compte';

  @override
  String get noAccount => 'Nouveau ? Créez un compte';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get resetSent =>
      'Nous vous avons envoyé un e-mail pour changer le mot de passe.';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get changeUsername => 'Changer de nom';

  @override
  String get usernameTaken => 'Ce nom est déjà pris.';

  @override
  String get ratings => 'Classements';

  @override
  String get noRatingsYet =>
      'Jouez une partie classée pour obtenir un classement.';

  @override
  String get wallet => 'Portefeuille';

  @override
  String get balance => 'Solde';

  @override
  String get addMoney => 'Ajouter';

  @override
  String get takeOut => 'Retirer';

  @override
  String get payoutDetails => 'Coordonnées de paiement';

  @override
  String get history => 'Historique';

  @override
  String get noHistory => 'Rien pour l\'instant.';

  @override
  String get walletSafety =>
      'L\'argent passe uniquement par MTN, Airtel et les autres réseaux mobiles. Nous ne demandons jamais votre code PIN.';

  @override
  String get approveOnPhone => 'Validez le paiement sur votre téléphone';

  @override
  String get approveOnPhoneSub =>
      'Saisissez votre code PIN mobile money dans le message qui s\'affiche. Cet écran se met à jour tout seul.';

  @override
  String get phoneNumber => 'Numéro mobile money';

  @override
  String get amountUgx => 'Montant (UGX)';

  @override
  String get continueText => 'Continuer';

  @override
  String get soon => 'bientôt';

  @override
  String get testMoney => 'Argent de test';

  @override
  String get paymentFailed => 'Le paiement n\'a pas abouti.';

  @override
  String get paymentSlow =>
      'Pas encore de réponse du réseau. Vérifiez l\'historique dans quelques minutes.';

  @override
  String get withdrawSent =>
      'Envoyé. L\'argent arrive bientôt sur votre téléphone.';

  @override
  String sendsTo(String network, String number) {
    return 'Envoi vers $network $number';
  }

  @override
  String get networkNotConnected => 'Ce réseau n\'est pas encore connecté.';

  @override
  String get badAmount => 'Vérifiez le montant.';

  @override
  String get badNumber => 'Vérifiez le numéro.';

  @override
  String get notEnoughMoney => 'Solde insuffisant.';

  @override
  String get addPayoutFirst => 'Ajoutez d\'abord vos coordonnées de paiement.';

  @override
  String get nameTooShort => 'Écrivez votre nom complet.';

  @override
  String get payoutWhy =>
      'Les gains et retraits vont uniquement vers ce numéro. Écrivez votre nom exactement comme il est enregistré sur le numéro, pour que l\'argent ne parte pas chez quelqu\'un d\'autre. Vous seul voyez ces informations.';

  @override
  String get legalName => 'Nom complet (comme sur le numéro)';

  @override
  String get save => 'Enregistrer';

  @override
  String get ledgerDeposit => 'Argent ajouté';

  @override
  String get ledgerWithdrawal => 'Argent retiré';

  @override
  String get ledgerWithdrawalBack => 'Retrait annulé';

  @override
  String get ledgerEntry => 'Inscription au tournoi';

  @override
  String get ledgerRefund => 'Inscription remboursée';

  @override
  String get ledgerPrize => 'Gain';

  @override
  String get ledgerPool => 'Dotation bloquée';

  @override
  String get ledgerPoolBack => 'Dotation rendue';

  @override
  String get ledgerHost => 'Inscriptions (organisateur)';

  @override
  String get ledgerCreation => 'Frais de création';

  @override
  String get ledgerSponsor => 'Habillage sponsor';

  @override
  String get signInToEnter => 'Connectez-vous pour participer';

  @override
  String get enterTournament => 'Participer';

  @override
  String enterPays(String amount) {
    return '$amount seront payés depuis votre portefeuille. Si vous partez avant le début, tout vous est rendu.';
  }

  @override
  String get youAreIn => 'Vous êtes inscrit ! Revenez à l\'heure du début.';

  @override
  String get leaveRefund => 'Partir et récupérer mon inscription';

  @override
  String get refunded =>
      'Vous êtes parti. L\'inscription est revenue dans votre portefeuille.';

  @override
  String get standings => 'Classement';

  @override
  String get noStandingsYet => 'Le tableau apparaît au début du tournoi.';

  @override
  String gamesPlayed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n parties',
      one: '1 partie',
    );
    return '$_temp0';
  }

  @override
  String points(int n) {
    return '$n pts';
  }

  @override
  String get paidFromWallet =>
      'Ceci est payé maintenant depuis votre portefeuille.';

  @override
  String get premoveTitle => 'Coup anticipé';

  @override
  String get premoveSub =>
      'Choisissez votre prochain coup pendant que l\'adversaire réfléchit. Il est joué dès que c\'est votre tour, s\'il est encore permis.';

  @override
  String get autoCaptureTitle => 'Jouer seul la prise unique';

  @override
  String get autoCaptureSub =>
      'Quand une prise est votre seul coup légal, l\'application la joue pour vous.';

  @override
  String get chooseWay =>
      'Deux chemins arrivent là : touchez la case de passage';

  @override
  String get premoveSet =>
      'Coup anticipé prêt. Touchez le damier pour l\'annuler.';

  @override
  String get botFailed => 'L\'ordinateur n\'a pas pu jouer.';

  @override
  String get reasonShortEndgame => 'la finale n\'a pas été gagnée à temps';

  @override
  String get payoutHold =>
      'Vos coordonnées de paiement ont changé il y a moins de 48 heures. Par sécurité, les retraits rouvrent ensuite.';

  @override
  String get payoutHoldNote =>
      'Par sécurité : après un ajout ou un changement, les retraits attendent 48 heures.';

  @override
  String get appColours => 'Couleurs de l\'app';

  @override
  String get style_green => 'Vert et or';

  @override
  String get style_wood => 'Bois chaleureux';

  @override
  String get style_ocean => 'Océan';

  @override
  String get style_sunset => 'Coucher de soleil';

  @override
  String get namesOff => 'Non';

  @override
  String get namesEdges => 'Bords';

  @override
  String get namesAll => 'Toutes';

  @override
  String get solvePuzzle => 'Résoudre';

  @override
  String get appearance => 'Apparence';

  @override
  String get groupLook => 'Style';

  @override
  String get groupPlay => 'Jeu';

  @override
  String get groupYou => 'Vous';

  @override
  String get lightOrDark => 'Clair ou sombre';

  @override
  String get playing => 'Partie';

  @override
  String get playingSub => 'Coups, aides, vitesse des pions';

  @override
  String get rulesMenuSub => 'Les règles des 9 jeux';

  @override
  String get soundsOnly => 'Sons';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationSub =>
      'Une courte vibration aux coups et prises, sur téléphone';

  @override
  String get on => 'oui';

  @override
  String get off => 'non';

  @override
  String get accessibility => 'Accessibilité';

  @override
  String get accessibilitySub => 'Taille du texte, contraste, animations';

  @override
  String get highContrast => 'Contraste élevé';

  @override
  String get highContrastSub => 'Écrans noir et blanc et damier plus net';

  @override
  String get contrastWins =>
      'Le contraste élevé est activé : le damier et les pions sont les plus nets. Désactivez-le dans Accessibilité pour retrouver votre choix.';

  @override
  String get reduceMotion => 'Moins d\'animations';

  @override
  String get reduceMotionSub =>
      'Les pions et les pages changent tout de suite, sans glisser';

  @override
  String get confirmMoveTitle => 'Confirmer chaque coup';

  @override
  String get confirmMoveSub =>
      'Demande avant de jouer, pour éviter les erreurs';

  @override
  String get playThisMove => 'Jouer ce coup';

  @override
  String get privacy => 'Confidentialité et données';

  @override
  String get privacySub => 'Chat, vos données, supprimer le compte';

  @override
  String get privacyWho =>
      'Tout le monde voit votre pseudo, vos classements et vos parties en ligne. Vous seul voyez votre e-mail, votre portefeuille et votre numéro de paiement.';

  @override
  String get privacySignIn =>
      'Connectez-vous pour télécharger vos données ou supprimer votre compte';

  @override
  String get yourData => 'Vos données';

  @override
  String get chatOn => 'Chat des parties en ligne';

  @override
  String get chatOnSub => 'Désactivez pour cacher tous les messages';

  @override
  String get downloadData => 'Télécharger mes données';

  @override
  String get downloadDataSub =>
      'Un fichier avec votre profil, vos parties et votre portefeuille';

  @override
  String get deleteAccount => 'Supprimer mon compte';

  @override
  String get deleteAccountSub => 'Vous avez 10 jours pour changer d\'avis';

  @override
  String deleteOn(String date) {
    return 'Votre compte sera supprimé le $date.';
  }

  @override
  String get deleteStep1 => 'D\'abord, 10 jours d\'attente';

  @override
  String get deleteStep1Sub =>
      'Vous êtes déconnecté maintenant. Reconnectez-vous sous 10 jours pour garder le compte.';

  @override
  String get deleteStep2 => 'Ensuite, vous êtes effacé';

  @override
  String get deleteStep2Sub =>
      'Votre nom, e-mail, classements et numéro de paiement sont supprimés. Votre nom disparaît des anciennes parties.';

  @override
  String get deleteStep3 => 'Les traces d\'argent restent';

  @override
  String get deleteStep3Sub =>
      'Nous gardons les paiements pour notre comptabilité. Ils ne montrent plus qui vous êtes.';

  @override
  String deleteTypeName(String name) {
    return 'Pour confirmer, tapez votre pseudo : $name';
  }

  @override
  String get deleteConfirm => 'Supprimer mon compte';

  @override
  String deleteScheduled(String date) {
    return 'C\'est fait. Votre compte sera supprimé le $date. Connectez-vous avant pour le garder.';
  }

  @override
  String get keepAccount => 'Garder mon compte';

  @override
  String get accountKept => 'Votre compte est sauvé. Rien n\'a été supprimé.';

  @override
  String get deleteHasMoney =>
      'Il reste de l\'argent dans votre portefeuille. Retirez-le d\'abord.';

  @override
  String get deletePending =>
      'Un paiement est en cours. Réessayez quand il sera terminé.';

  @override
  String get deleteHosting =>
      'Vous organisez un tournoi non terminé. Terminez-le ou annulez-le d\'abord.';

  @override
  String get deleteEntered =>
      'Vous êtes inscrit à un tournoi. Quittez-le d\'abord ou attendez la fin.';

  @override
  String get deleteNotReady =>
      'La suppression de compte n\'est pas encore activée. Réessayez bientôt.';

  @override
  String signOutAsk(String name) {
    return 'Déconnecter $name ?';
  }

  @override
  String get signOutKeeps =>
      'Vos réglages et parties hors ligne restent sur cet appareil';

  @override
  String get welcomeBack => 'Bon retour';

  @override
  String get continueGoogle => 'Continuer avec Google';

  @override
  String get orWithEmail => 'ou par e-mail';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get typeEmailFirst => 'Tapez d\'abord votre e-mail';

  @override
  String get about => 'À propos';

  @override
  String versionIs(String v) {
    return 'Version $v';
  }

  @override
  String get aboutBook => 'Livre d\'ouvertures';

  @override
  String get aboutBookSub =>
      'Les robots de club et maîtres ouvrent comme de vrais joueurs : leurs premiers coups viennent de 22 621 parties de l\'Open Checkers Archive';

  @override
  String get licences => 'Licences';

  @override
  String get licencesSub => 'Logiciels libres utilisés dans l\'application';

  @override
  String get country => 'Pays';

  @override
  String get network => 'Réseau';

  @override
  String get countryUG => 'Ouganda';

  @override
  String get countryKE => 'Kenya';

  @override
  String get countryTZ => 'Tanzanie';

  @override
  String get countryRW => 'Rwanda';

  @override
  String get opensLater => 'ouvre plus tard';

  @override
  String get testModeNote =>
      'Mode test : ce n\'est pas de l\'argent réel. Rien ne quitte votre compte mobile money.';

  @override
  String get testNumbers =>
      'Pour tester : un numéro qui finit par 0 refuse, par 9 ne répond jamais, par 8 répond lentement. Tout autre numéro paie après 5 secondes.';

  @override
  String wrongNetwork(String network) {
    return 'Ce numéro appartient à $network. Choisissez ce réseau.';
  }

  @override
  String minAmount(String amount) {
    return 'À partir de $amount';
  }

  @override
  String canTakeOut(String amount) {
    return 'Vous pouvez retirer $amount maintenant';
  }

  @override
  String get onItsWay => 'Votre argent est en route';

  @override
  String get onItsWaySub =>
      'Nous attendons le réseau. Cet écran se met à jour tout seul.';

  @override
  String get prizeHold =>
      'Les nouveaux prix peuvent être retirés après 24 heures. Cela garde les parties équitables.';

  @override
  String get accountPaused =>
      'Votre compte est en pause pendant une vérification. Vous pouvez toujours jouer pour le plaisir.';

  @override
  String get tooManyTries => 'Trop d\'essais. Attendez une heure.';

  @override
  String get networkDown =>
      'Le réseau ne répond pas. Rien n\'a été pris. Réessayez plus tard.';

  @override
  String get chooseName => 'Choisissez votre nom de joueur';

  @override
  String get chooseNameWhy =>
      'Tout le monde voit ce nom et vos amis peuvent vous trouver avec. Deux joueurs n\'ont jamais le même nom.';

  @override
  String get nameFree => 'Ce nom est libre';

  @override
  String get nameReserved => 'Ce nom est réservé. Choisissez-en un autre.';

  @override
  String get nameWait =>
      'Vous pouvez changer de nom une fois tous les 30 jours.';

  @override
  String get reportPlayer => 'Signaler le joueur';

  @override
  String get reportAsk => 'Que s\'est-il passé ?';

  @override
  String get reportCheating => 'Triche (aide d\'un ordinateur)';

  @override
  String get reportAbuse => 'Messages grossiers ou insultants';

  @override
  String get reportOther => 'Autre chose';

  @override
  String get reportThanks => 'Merci. Une personne va regarder cette partie.';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get privacyPolicySub => 'Ce que nous gardons, pourquoi, et vos droits';

  @override
  String get voiceTalk => 'Parler';

  @override
  String voiceAsks(String name) {
    return '$name veut parler avec vous';
  }

  @override
  String voiceWaiting(String name) {
    return 'En attente de l\'accord de $name';
  }

  @override
  String get voiceHold => 'Maintenez pour parler';

  @override
  String get voiceSpeak => 'Parlez. Relâchez pour envoyer.';

  @override
  String get voiceStop => 'Couper la voix';

  @override
  String get voiceNoMic =>
      'Le micro est bloqué. Autorisez-le dans les réglages du navigateur ou du téléphone.';

  @override
  String voiceTalking(String name) {
    return '$name parle';
  }

  @override
  String get voiceSetting => 'Voix avec les amis et en tournoi';

  @override
  String get voiceSettingSub =>
      'Les deux joueurs doivent accepter à chaque partie. Le son n\'est jamais gardé.';

  @override
  String get board_timber => 'Vrai bois';

  @override
  String get board_marble => 'Marbre';

  @override
  String get board_barkcloth => 'Tissu d\'écorce';

  @override
  String get piece_marble => 'Marbre';

  @override
  String get piece_beads => 'Perles';

  @override
  String get piece_caps => 'Capsules';

  @override
  String get boardView => 'Vue du plateau';

  @override
  String get viewFlat => 'De dessus';

  @override
  String get view3d => '3D';

  @override
  String get friends => 'Amis';

  @override
  String get findPlayer => 'Trouver un joueur par son nom';

  @override
  String get askFriend => 'Demander en ami';

  @override
  String get wantsFriend => 'Veut être votre ami';

  @override
  String get waitingAnswer => 'En attente d\'une réponse';

  @override
  String get noFriends =>
      'Pas encore d\'amis. Cherchez un joueur par son nom ci-dessus.';

  @override
  String get noPlayerFound => 'Aucun nom ne commence ainsi';

  @override
  String get playNow => 'Jouer maintenant';

  @override
  String get planGame => 'Prévoir une partie';

  @override
  String get unfriend => 'Retirer cet ami';

  @override
  String get blockPlayer => 'Bloquer';

  @override
  String get blockWhy =>
      'Ce joueur ne pourra plus rien vous demander. Il n\'en est pas informé.';

  @override
  String get unblock => 'Débloquer';

  @override
  String get blockedPlayers => 'Joueurs bloqués';

  @override
  String get plannedGames => 'Parties prévues';

  @override
  String wantsPlayNow(String name) {
    return '$name veut jouer maintenant';
  }

  @override
  String gameWith(String name) {
    return 'Partie avec $name';
  }

  @override
  String get dayAndTime => 'Jour et heure';

  @override
  String localTime(String name) {
    return 'Votre heure locale. $name la voit dans son heure locale.';
  }

  @override
  String get requestSent => 'Envoyé. La réponse s\'affichera ici.';

  @override
  String get goPlay => 'Aller à la partie';

  @override
  String waitingFor(String name) {
    return 'En attente de $name. La partie commence dès que vous êtes là tous les deux.';
  }

  @override
  String get cancelGame => 'Annuler cette partie';

  @override
  String get notifyOn => 'M\'avertir des demandes et des parties';

  @override
  String get notifySub =>
      'Un message 10 minutes avant une partie prévue, et au début';

  @override
  String get notifyBlocked =>
      'Notifications bloquées. Autorisez-les pour ce site dans les réglages du navigateur.';

  @override
  String get notifyInstall =>
      'Pour les notifications sur iPhone, ajoutez d\'abord Licheckers à l\'écran d\'accueil';

  @override
  String get errTimeWindow =>
      'Choisissez une heure entre 5 minutes et 60 jours';

  @override
  String get errTooManyAsks => 'Vous avez trop de demandes ouvertes';

  @override
  String get ratedGame => 'Partie classée';

  @override
  String get leaderboard => 'Classement';

  @override
  String get noLeaders =>
      'Personne n\'a encore de classement établi ici. Jouez des parties classées pour être le premier.';

  @override
  String get tooEarly => 'Revenez 10 minutes avant l\'heure';

  @override
  String get sponsorLink => 'Site web (facultatif)';

  @override
  String get sponsorLinkBad =>
      'Écrivez l\'adresse complète. Elle commence par https://';

  @override
  String get sponsorWaiting =>
      'Le sponsor attend l\'approbation. Les joueurs ne le voient pas encore.';

  @override
  String sponsorRefused(String why) {
    return 'Le sponsor a été refusé : $why. Les frais sont revenus dans votre portefeuille.';
  }

  @override
  String sponsorNumbers(String seen, String tapped) {
    return 'Vu par $seen joueurs, ouvert par $tapped';
  }

  @override
  String get lsCapture3 =>
      'Un pion n\'avance que vers l\'avant, mais il peut aussi prendre en arrière. Prenez la pièce derrière votre pion.';

  @override
  String get lsMoveStraight =>
      'Les pions avancent d\'une case tout droit ou sur le côté. Touchez votre pion, puis un point.';

  @override
  String get lsCaptureForward =>
      'Dans ce jeu, un pion prend seulement vers l\'avant. Il ne peut pas prendre la pièce derrière lui. Prenez la pièce devant.';

  @override
  String get lsCaptureSide =>
      'Un pion peut aussi prendre sur le côté, mais jamais en arrière. Prenez la pièce à côté de votre pion.';

  @override
  String get lsCapture8 =>
      'Dans ce jeu, les pions prennent aussi en ligne droite : devant, derrière et sur le côté. Sautez tout droit par-dessus la pièce.';

  @override
  String get lsCaptureNoKing =>
      'Dans ce jeu, un pion ne peut pas prendre une dame. Laissez la dame et prenez le pion.';

  @override
  String get lsChoiceTitle => 'Quelle prise ?';

  @override
  String get lsChoiceFree =>
      'Dans ce jeu, vous choisissez librement votre prise, même une plus petite. Ici la plus grande est meilleure : prenez-en deux.';

  @override
  String get lsMostRule =>
      'Dans ce jeu, il faut prendre le plus de pièces possible. Trouvez la prise de deux pièces.';

  @override
  String get lsMostKings =>
      'Si deux prises sont égales, il faut choisir celle qui prend le plus de dames. Prenez la dame.';

  @override
  String get lsKingFirst =>
      'Si deux prises sont égales, il faut prendre avec la dame, pas avec un pion. Jouez votre dame.';

  @override
  String get lsHighestValue =>
      'Il faut prendre la plus grande valeur. Une dame vaut un peu moins que deux pions. Laissez donc la dame et prenez les deux pions.';

  @override
  String get lsKingShort =>
      'Dans ce jeu, une dame avance d\'une seule case, en avant ou en arrière. Reculez votre dame sur la case marquée.';

  @override
  String get lsFlyRule =>
      'Dans ce jeu, les dames volent : elles parcourent plusieurs cases et prennent de loin. Prenez !';

  @override
  String get lsPromoStop =>
      'Quand un pion atteint la dernière rangée, il devient une dame et le coup s\'arrête. Prenez et obtenez votre dame.';

  @override
  String get lsPromoAsMan =>
      'Un pion qui ne fait que passer par la dernière rangée pendant une prise reste un pion. Prenez les deux pièces.';

  @override
  String get lsPromoAsKing =>
      'Un pion qui atteint la dernière rangée pendant une prise devient dame aussitôt et continue comme dame. Prenez les deux pièces.';

  @override
  String get errInviteTaken =>
      'Quelqu\'un d\'autre utilise ce lien en ce moment.';

  @override
  String get watchNoGame =>
      'Cette partie est finie ou n\'est pas ouverte aux spectateurs.';

  @override
  String get watchFull => 'Trop de monde regarde cette partie.';

  @override
  String get watchClosed =>
      'Les joueurs ont fermé cette partie aux spectateurs.';

  @override
  String letWatchAsks(String name) {
    return '$name veut laisser des gens regarder cette partie.';
  }

  @override
  String letWatchWaiting(String name) {
    return 'En attente de l\'accord de $name.';
  }

  @override
  String get letWatch => 'Laisser des gens regarder cette partie';

  @override
  String get letWatchSub =>
      'Les deux joueurs doivent accepter, et un seul peut arrêter à tout moment. Les spectateurs ne lisent pas votre chat et ne peuvent pas vous écrire.';

  @override
  String get letWatchTour =>
      'Les parties de tournoi sont ouvertes à tous les spectateurs.';

  @override
  String get nextWhite => 'À la prochaine partie, vous jouez les blancs.';

  @override
  String get nextBlack => 'À la prochaine partie, vous jouez les noirs.';

  @override
  String get coloursSwap =>
      'C\'est pour la première partie. Si vous rejouez, les couleurs s\'échangent.';

  @override
  String scoreIs(String points) {
    return 'Score $points';
  }

  @override
  String get watchChat => 'Chat des spectateurs. Les joueurs ne le voient pas.';

  @override
  String get setWatch => 'Laisser des gens regarder mes parties';

  @override
  String get setWatchSub =>
      'Pour les parties contre de nouveaux adversaires. Une partie avec un ami reste privée tant que vous n\'avez pas accepté tous les deux. Le bouton œil la ferme à tout moment.';

  @override
  String inviteLeft(String name) {
    return '$name a ouvert votre lien, mais n\'est plus là. La partie commence quand vous êtes là tous les deux.';
  }

  @override
  String inviteWait(String name) {
    return 'En attente de $name. La partie commence toute seule.';
  }

  @override
  String get inviteStays =>
      'Vous pouvez quitter cette page ou fermer l\'app. Le lien marche 24 heures, et nous vous montrons quand votre ami est là.';

  @override
  String get inviteCancel => 'Annuler ce lien';

  @override
  String inviteHere(String name) {
    return '$name est là. Touchez pour jouer !';
  }

  @override
  String get inviteYours => 'Votre lien d\'invitation est ouvert';

  @override
  String get liveTitle => 'Parties en direct';

  @override
  String get livePlaying => 'En cours';

  @override
  String get liveNone => 'Aucune partie ouverte pour le moment';

  @override
  String get liveNoneSub =>
      'Une partie apparaît ici quand les deux joueurs acceptent les spectateurs. Les parties de tournoi y sont toujours.';

  @override
  String watchersN(int n) {
    return '$n spectateurs';
  }

  @override
  String get watchLink => 'Copier le lien pour regarder';

  @override
  String get profile => 'Profil';

  @override
  String get player => 'Joueur';

  @override
  String get myPage => 'Ma page publique';

  @override
  String get myPageSub => 'Ce que les autres joueurs voient de vous';

  @override
  String get profilePicture => 'Photo de profil';

  @override
  String get choosePicture => 'Choisir une photo';

  @override
  String get removePicture => 'Supprimer ma photo';

  @override
  String get pictureRules =>
      'Tout le monde voit votre photo. Pas de nudité, pas de haine, pas de photo d\'une autre personne.';

  @override
  String get pictureHint => 'Déplacez la photo. Zoomez avec deux doigts.';

  @override
  String get pictureSaved => 'Votre photo est enregistrée.';

  @override
  String get pictureBad =>
      'Fichier illisible. Choisissez une image JPG ou PNG.';

  @override
  String get pictureWait =>
      'Votre dernière photo ne respectait pas les règles et a été supprimée. Vous pourrez en ajouter une après 30 jours.';

  @override
  String get friendsRowSub => 'Demandes, parties prévues et joueurs bloqués';

  @override
  String get security => 'Connexion et sécurité';

  @override
  String get changeEmail => 'Changer l\'e-mail';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get setPassword => 'Choisir un mot de passe';

  @override
  String get signOutOthers => 'Se déconnecter des autres appareils';

  @override
  String get othersOut => 'Tous les autres appareils sont déconnectés.';

  @override
  String get currentPassword => 'Votre mot de passe actuel';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get newPasswordWhy =>
      'Vous êtes connecté. Choisissez maintenant un nouveau mot de passe pour la prochaine fois.';

  @override
  String get passwordChanged =>
      'Mot de passe enregistré. Les autres appareils sont déconnectés.';

  @override
  String get wrongPassword =>
      'Ce n\'est pas votre mot de passe actuel. Réessayez.';

  @override
  String get newEmail => 'Nouvel e-mail';

  @override
  String emailChanged(String address) {
    return 'Votre e-mail est maintenant $address.';
  }

  @override
  String emailSent(String address) {
    return 'Nous avons envoyé un e-mail à $address. Ouvrez le lien pour terminer. Un lien peut aussi arriver à votre ancienne adresse.';
  }

  @override
  String get leaveTitle => 'Partir';

  @override
  String get switchOff => 'Désactiver mon compte';

  @override
  String get switchOffSub => 'Faites une pause. Rien n\'est supprimé.';

  @override
  String get switchOffNow => 'Désactiver maintenant';

  @override
  String get switchedOff =>
      'Votre compte est désactivé. Connectez-vous quand vous voulez pour revenir.';

  @override
  String get offStep1 => 'Personne ne peut vous trouver';

  @override
  String get offStep1Sub =>
      'Votre page, photo et classements sont cachés. Les parties prévues sont annulées.';

  @override
  String get offStep2 => 'Tout est conservé';

  @override
  String get offStep2Sub =>
      'Vos parties, amis, classements et argent restent dans votre compte.';

  @override
  String get offStep3 => 'Revenez quand vous voulez';

  @override
  String get offStep3Sub =>
      'Vous êtes déconnecté maintenant. Reconnectez-vous et touchez un bouton.';

  @override
  String get isOff =>
      'Votre compte est désactivé. Personne ne vous voit. Voulez-vous rejouer ?';

  @override
  String get switchOn => 'Réactiver mon compte';

  @override
  String get deleteOwner =>
      'Ce compte gère Licheckers, il ne peut donc pas être supprimé.';

  @override
  String get playerGone => 'Ce joueur n\'est pas là actuellement.';

  @override
  String memberSince(String date) {
    return 'Ici depuis $date';
  }

  @override
  String get gamesWon => 'Gagnées';

  @override
  String get gamesDrawn => 'Nulles';

  @override
  String get gamesLost => 'Perdues';

  @override
  String get isFriend => 'Vous êtes amis';

  @override
  String get done => 'C\'est fait.';

  @override
  String get reportPicture => 'Signaler cette photo';

  @override
  String get reportName => 'Signaler ce nom';

  @override
  String get reportSent => 'Merci. Une personne va regarder.';

  @override
  String get olderGames => 'Parties plus anciennes';

  @override
  String get onlineGamesFailed =>
      'Impossible de charger vos parties en ligne. Vérifiez votre connexion.';

  @override
  String get viewPlaces => 'Lieux';

  @override
  String get choosePlace =>
      'Où voulez-vous jouer ? Le plateau, les pions, la lumière et le son vont avec le lieu.';

  @override
  String get place_bench => 'Banc du village';

  @override
  String get place_stage => 'Station de motos';

  @override
  String get place_veranda => 'Véranda la nuit';

  @override
  String get place_desk => 'Bureau';

  @override
  String get tourLate =>
      'Vous pouvez encore entrer jusqu\'à la moitié du temps.';

  @override
  String get tourGone => 'Ce tournoi n\'existe pas.';

  @override
  String get tourLoadError =>
      'Impossible de charger les tournois. Vérifiez votre connexion.';

  @override
  String get tourCalledOff =>
      'Ce tournoi n\'a pas eu lieu. Il y avait trop peu de joueurs, ou l\'organisateur l\'a annulé. Tous les frais d\'entrée ont été rendus.';

  @override
  String get tourInBefore =>
      'Vous êtes inscrit. Soyez dans l\'application au départ : vos parties s\'ouvrent toutes seules.';

  @override
  String get tourStarting => 'Il commence dans un instant…';

  @override
  String get tourReady =>
      'Vous êtes prêt. Votre prochaine partie s\'ouvre toute seule.';

  @override
  String get tourPlaying => 'Votre partie est en cours.';

  @override
  String get tourOpenGame => 'Ouvrir ma partie';

  @override
  String get tourBreak => 'Faire une pause';

  @override
  String get tourOnBreak =>
      'Vous êtes en pause. Pas de nouvelle partie avant votre retour.';

  @override
  String get tourBack => 'Je suis de retour';

  @override
  String tourPlace(int n) {
    return 'Vous avez terminé à la place $n';
  }

  @override
  String get tourFinalTable => 'Classement final';

  @override
  String tourWho(int n) {
    return 'Joueurs inscrits ($n)';
  }

  @override
  String tourRound(int n, int m) {
    return 'Ronde $n sur $m';
  }

  @override
  String get tourCancel => 'Annuler le tournoi';

  @override
  String get tourCancelAsk =>
      'Chacun récupère ses frais d\'entrée et reçoit un message. C\'est définitif.';

  @override
  String get tourCancelled => 'Le tournoi est annulé.';

  @override
  String get tourLeft => 'Vous avez quitté le tournoi.';

  @override
  String get tourLeave => 'Quitter le tournoi';

  @override
  String get tourNone =>
      'Aucun tournoi pour le moment. Créez-en un et partagez son lien.';

  @override
  String get tourOver => 'Tournois terminés';

  @override
  String get tourNoPrize =>
      'Pas de prix en argent. On joue pour la première place.';

  @override
  String get tourReturn => 'Retour au tournoi';

  @override
  String get tourShut => 'Les inscriptions à ce tournoi sont closes.';

  @override
  String get voiceHow => 'Comment voulez-vous parler ?';

  @override
  String get voiceHoldLive => 'Maintenir pour parler, en direct';

  @override
  String voiceHoldLiveSub(String name) {
    return '$name vous entend tout de suite pendant que vous maintenez le bouton. Relâchez pour couper votre micro. Environ 0,5 Mo par minute.';
  }

  @override
  String get voiceRadio => 'Appel radio';

  @override
  String voiceRadioSub(String name) {
    return 'Maintenez et parlez, 15 secondes au plus. $name l\'entend après que vous relâchez. Idéal pour un réseau lent. Environ 0,3 Mo par minute.';
  }

  @override
  String get voiceOpen => 'Conversation ouverte';

  @override
  String get voiceOpenSub =>
      'Votre micro reste ouvert, comme au téléphone. Touchez pour le couper. Il se coupe seul quand vous quittez l\'application. Environ 0,5 Mo par minute de parole.';

  @override
  String get voiceLive => 'Vous êtes en direct. Relâchez pour couper.';

  @override
  String get voiceWait => 'Un instant…';

  @override
  String get voiceMuted => 'Micro coupé. Touchez pour parler';

  @override
  String get voiceMicOn => 'Micro ouvert. Touchez pour couper';

  @override
  String voiceHear(String name) {
    return 'Entendre $name';
  }

  @override
  String get voiceHearSub =>
      'Désactivez pour couper le son de l\'autre joueur. Il vous entend toujours.';

  @override
  String voiceNoLive(String name) {
    return 'L\'application de $name ne peut pas encore jouer le son en direct. Utilisez l\'appel radio.';
  }

  @override
  String get voiceFull =>
      'Trop de personnes parlent en direct. Utilisez l\'appel radio pendant une minute.';

  @override
  String get adPlain => 'Tournoi simple';

  @override
  String get adPlainSub => 'L\'apparence normale de Licheckers.';

  @override
  String get adWith => 'Tournoi avec publicité';

  @override
  String adWithSub(String price) {
    return 'Votre marque sur la page du tournoi et dans chaque partie. À partir de $price.';
  }

  @override
  String get adDesign => 'Créer l\'apparence';

  @override
  String get adTryFree =>
      'Essayez toutes les apparences gratuitement. Vous payez seulement à la création du tournoi.';

  @override
  String get adOne => 'Une marque';

  @override
  String get adTwo => 'Deux marques';

  @override
  String adTwoSub(String price) {
    return 'Chaque marque paie $price et a son propre côté des pions.';
  }

  @override
  String get adBrand1 => 'Marque 1 (pions clairs)';

  @override
  String get adBrand2 => 'Marque 2 (pions foncés)';

  @override
  String get adBrand => 'Votre marque';

  @override
  String get adName => 'Nom de la marque';

  @override
  String get adPicture => 'Logo ou image';

  @override
  String get adPictureSub =>
      'PNG, JPG ou WebP, moins de 2 Mo. Une personne la vérifie avant que les joueurs la voient.';

  @override
  String get adColour => 'Couleur du tournoi';

  @override
  String get adPieces => 'Sur les pions';

  @override
  String get adNothing => 'Rien';

  @override
  String get adWords => 'Mots';

  @override
  String get adLogo => 'Logo';

  @override
  String get adWordsOn => 'Mots sur les pions';

  @override
  String get adTwoWords => 'D\'autres mots sur les pions foncés';

  @override
  String get adDarkWords => 'Mots sur les pions foncés';

  @override
  String get adFits => 'Bonne taille.';

  @override
  String get adSmall =>
      'Ça rentre, mais c\'est petit. Des mots plus courts se lisent mieux.';

  @override
  String get adTooSmall =>
      'Trop long pour être lu sur un téléphone. Utilisez moins de lettres.';

  @override
  String get adLogoOk =>
      'Votre logo est imprimé en une couleur, donc net des deux côtés.';

  @override
  String get adLogoNeeds => 'Ajoutez d\'abord un logo ou une image.';

  @override
  String get adLogoNo =>
      'Cette image n\'est pas nette sur un petit pion, vos mots sont donc utilisés. Un logo simple sur un fond uni convient le mieux.';

  @override
  String get adPieceColours => 'Couleurs des pions';

  @override
  String get adClassic => 'Classique';

  @override
  String get adBrandColours => 'Couleurs de la marque';

  @override
  String get adOwn => 'Les miennes';

  @override
  String get adLight => 'Côté clair';

  @override
  String get adDark => 'Côté foncé';

  @override
  String get adMoved =>
      'Nous ajustons un peu les couleurs pour que personne ne confonde les deux côtés.';

  @override
  String get adWall => 'Image derrière les pages';

  @override
  String get adWallSub => 'Douce et calme. Elle ne touche jamais le damier.';

  @override
  String get adWallOther => 'Utiliser une autre image';

  @override
  String get adBoard => 'Damier pour tous';

  @override
  String get adPage => 'Page';

  @override
  String get adGame => 'Partie';

  @override
  String get adSee => 'Voit-on bien la partie ?';

  @override
  String get adcText => 'Textes et boutons';

  @override
  String get adcLight => 'Pions clairs sur le damier';

  @override
  String get adcDark => 'Pions foncés sur le damier';

  @override
  String get adcSides => 'Les deux côtés sont bien distincts';

  @override
  String get adcCalm => 'Un fond calme';

  @override
  String get adNotReady =>
      'La publicité n\'est pas complète. Ouvrez-la et corrigez-la.';

  @override
  String get adNeedName => 'Écrivez le nom de la marque.';

  @override
  String get adNeedWords => 'Écrivez les mots pour les pions.';

  @override
  String get adUse => 'Utiliser cette apparence';

  @override
  String adCost(String price) {
    return 'Publicité : $price';
  }

  @override
  String get adRules =>
      'Le propriétaire de Licheckers vérifie la publicité avant que les joueurs la voient. Si elle est refusée, l\'argent de la publicité revient dans votre portefeuille. Si le tournoi est annulé après l\'approbation, cet argent ne revient pas.';

  @override
  String adInfo(String theme, String pieces, String wall) {
    return 'La publicité change l\'apparence de ce tournoi seulement. Pas de fenêtres, de vidéos ni de sons, et rien ne couvre le damier ou les pendules. Hors du tournoi, l\'application reste normale.\n\nBandeau et couleurs : $theme par marque.\nMots, logo ou couleurs sur les pions : $pieces par marque.\nImage derrière les pages : $wall.\n\nLe tournoi doit commencer dans au moins 6 heures, pour qu\'une personne vérifie la publicité.';
  }

  @override
  String adAdds(String price) {
    return '+ $price';
  }

  @override
  String get devices => 'Vos appareils';

  @override
  String get devicesSub =>
      'Voyez qui est connecté. Déconnectez un téléphone perdu.';

  @override
  String get deviceHere => 'Cet appareil';

  @override
  String deviceSeen(String when) {
    return 'Dernière utilisation : $when';
  }

  @override
  String get deviceApp => 'Application Licheckers';

  @override
  String get deviceUnknown => 'Appareil inconnu';

  @override
  String get eventsTitle => 'Ce qui a changé';

  @override
  String get eventPassword => 'Mot de passe modifié';

  @override
  String get eventPayout => 'Numéro des gains modifié';

  @override
  String get eventsWhy =>
      'Ce n\'était pas vous ? Déconnectez les autres appareils et choisissez un nouveau mot de passe.';

  @override
  String get proveTitle => 'Est-ce bien vous ?';

  @override
  String get proveWhy =>
      'C\'est important. Confirmez encore une fois que c\'est votre compte.';

  @override
  String get proveBack => 'Merci. Refaites-le maintenant.';

  @override
  String proveOther(String email) {
    return 'C\'est un autre compte Google. Connectez-vous avec $email.';
  }

  @override
  String get signInPassword => 'J\'ai un mot de passe';

  @override
  String get newWithGoogle =>
      'Nouveau ici ? Un seul geste avec Google crée votre compte.';

  @override
  String get leakedPassword =>
      'Les voleurs connaissent ce mot de passe : il est sur une liste publique. Choisissez-en un autre.';

  @override
  String get samePassword =>
      'C\'est déjà votre mot de passe. Choisissez-en un nouveau.';

  @override
  String get wrongSignIn => 'L\'adresse ou le mot de passe est incorrect.';

  @override
  String get seatHere => 'Là';

  @override
  String get seatNotYet => 'Pas encore là';

  @override
  String get yourFriend => 'Votre ami';

  @override
  String get ownLink =>
      'Vous avez ouvert votre propre lien. Votre ami doit l\'ouvrir, sur son téléphone, avec son propre compte ou comme invité.';
}
