// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swahili (`sw`).
class LSw extends L {
  LSw([String locale = 'sw']) : super(locale);

  @override
  String get appTitle => 'Licheckers';

  @override
  String get navPlay => 'Cheza';

  @override
  String get navTournaments => 'Mashindano';

  @override
  String get navLearn => 'Jifunze';

  @override
  String get navSettings => 'Mipangilio';

  @override
  String get infoTooltip => 'Hii ni nini?';

  @override
  String get gotIt => 'Nimeelewa';

  @override
  String get cancel => 'Ghairi';

  @override
  String get back => 'Rudi';

  @override
  String get create => 'Unda';

  @override
  String get add => 'Ongeza';

  @override
  String get remove => 'Ondoa';

  @override
  String get join => 'Jiunge';

  @override
  String get white => 'Nyeupe';

  @override
  String get black => 'Nyeusi';

  @override
  String get you => 'Wewe';

  @override
  String get free => 'Bure';

  @override
  String get none => 'Hakuna';

  @override
  String get all => 'Zote';

  @override
  String get variant_english => 'Kiingereza (Kimarekani)';

  @override
  String get variant_international => 'Kimataifa';

  @override
  String get variant_brazilian => 'Kibrazili';

  @override
  String get variant_russian => 'Kirusi';

  @override
  String get variant_italian => 'Kiitaliano';

  @override
  String get variant_spanish => 'Kihispania';

  @override
  String get variant_turkish => 'Kituruki (Dama)';

  @override
  String get variant_frisian => 'Kifrisia';

  @override
  String get variant_canadian => 'Kikanada';

  @override
  String get tagFlyingKings => 'mafalme wanaoruka';

  @override
  String get tagShortKings => 'mafalme wa hatua moja';

  @override
  String get tagStraightMoves => 'hatua za mstari ulionyooka';

  @override
  String get tagCaptures8 => 'kula pande 8';

  @override
  String get tagMenNoKings => 'vipande havili mafalme';

  @override
  String get tagFreeChoice => 'chaguo huru la kula';

  @override
  String get tagMenForward => 'vipande hula mbele tu';

  @override
  String get tagMustTakeMost => 'lazima ule vipande vingi zaidi';

  @override
  String get howToPlay => 'Jinsi ya kucheza';

  @override
  String ruleBoardDiag(int size, int count) {
    return 'Ubao: ${size}x$size. Kila mchezaji anaanza na vipande $count kwenye miraba myeusi.';
  }

  @override
  String ruleBoardAll(int size, int count) {
    return 'Ubao: ${size}x$size. Kila mchezaji anaanza na vipande $count, na kila mraba hutumika.';
  }

  @override
  String get ruleWhiteFirst => 'Nyeupe huanza.';

  @override
  String get ruleBlackFirst => 'Nyeusi huanza.';

  @override
  String get ruleMenMoveDiag =>
      'Vipande husogea mraba mmoja kwa mshazari kwenda mbele.';

  @override
  String get ruleMenMoveStraight =>
      'Vipande husogea mraba mmoja moja kwa moja mbele au pembeni.';

  @override
  String get ruleMenCapture8 =>
      'Vipande hula pande zote 8: kwa mshazari na kwa mistari iliyonyooka.';

  @override
  String get ruleMenCaptureStraight =>
      'Vipande hula kwa kuruka moja kwa moja mbele au pembeni.';

  @override
  String get ruleMenCaptureBoth => 'Vipande hula mbele na nyuma.';

  @override
  String get ruleMenCaptureForward => 'Vipande hula mbele tu.';

  @override
  String get ruleMenNoKings => 'Kipande hakiruhusiwi kula mfalme.';

  @override
  String get ruleKingsFlyDiag =>
      'Mafalme huruka: huteleza miraba mitupu yoyote kwa mshazari, na wanaweza kula kutoka mbali.';

  @override
  String get ruleKingsFlyStraight =>
      'Mafalme huruka: huteleza miraba mitupu yoyote kwa mstari ulionyooka, na wanaweza kula kutoka mbali.';

  @override
  String get ruleKingsShort =>
      'Mafalme husogea mraba mmoja kwa mshazari wowote.';

  @override
  String get ruleMustCapture =>
      'Ukiweza kula, lazima ule. Mfululizo wa kula lazima ukamilike.';

  @override
  String get rulePriorityNone =>
      'Kama kuna njia kadhaa za kula, unachagua mwenyewe.';

  @override
  String get rulePriorityMax =>
      'Lazima uchague njia inayokula vipande vingi zaidi.';

  @override
  String get rulePrioritySpanish =>
      'Lazima ule vipande vingi zaidi. Vikilingana, njia yenye mafalme wengi zaidi.';

  @override
  String get rulePriorityItalian =>
      'Lazima ule vipande vingi zaidi. Vikilingana: kula kwa mfalme, kisha ule mafalme wengi zaidi, kisha njia inayokutana na mfalme kwanza.';

  @override
  String get rulePriorityFrisian =>
      'Lazima ule thamani kubwa zaidi (mfalme ni kidogo chini ya vipande viwili). Vikilingana, mfalme ndiye anayekula.';

  @override
  String get ruleRemoveAsJumped =>
      'Kipande kilicholiwa huondoka ubaoni mara tu kinaporukwa.';

  @override
  String get ruleRemoveAfter =>
      'Vipande vilivyoliwa huondolewa pamoja baada ya hatua. Hadi hapo huzuia njia na haviwezi kurukwa mara mbili.';

  @override
  String get ruleNoTurnBack =>
      'Ndani ya mfululizo mmoja wa kula huwezi kurudi nyuma digrii 180.';

  @override
  String get rulePromoStop =>
      'Kipande kinachofika safu ya mwisho kinakuwa mfalme na hatua inaishia hapo.';

  @override
  String get rulePromoAsMan =>
      'Kipande kinakuwa mfalme tu kama hatua yake INAISHIA kwenye safu ya mwisho. Kikipita tu wakati wa kula, kinabaki kipande.';

  @override
  String get rulePromoAsKing =>
      'Kipande kinachofika safu ya mwisho wakati wa kula kinakuwa mfalme papo hapo na kuendelea kula kama mfalme.';

  @override
  String ruleKingLimit(int n) {
    return 'Mfalme yule yule anaweza kufanya hatua $n tu mfululizo bila kula wakati bado una vipande.';
  }

  @override
  String get ruleLose => 'Unashindwa ukikosa vipande au ukikosa hatua halali.';

  @override
  String ruleDraw(int n) {
    return 'Sare: nafasi ile ile mara tatu, au hatua $n kila mmoja bila kula na bila kusogeza kipande.';
  }

  @override
  String get sectionGame => 'Mchezo';

  @override
  String get variantsInfoTitle => 'Aina za mchezo';

  @override
  String get variantsInfoText =>
      'Drafti huchezwa kwa sheria tofauti duniani kote. Chagua moja hapa. Fungua Jifunze kusoma sheria za kila mchezo.';

  @override
  String get opponent => 'Mpinzani';

  @override
  String get computer => 'Kompyuta';

  @override
  String get twoPlayers => 'Wachezaji wawili';

  @override
  String get botLevelsTitle => 'Viwango vya roboti';

  @override
  String get botLevelsText =>
      'Kuna wachezaji 18 wa kompyuta. Kiwango cha 1 hucheza karibu ovyo. Viwango vya juu huona hatua nyingi mbele na hukosea kidogo. Viwango vya juu kabisa hufikiri kwa sekunde chache.';

  @override
  String levelN(int n) {
    return 'Kiwango $n';
  }

  @override
  String get passDevice => 'Mpe mwenzako kifaa baada ya kila hatua.';

  @override
  String get yourColour => 'Rangi yako';

  @override
  String get startGame => 'Anza mchezo';

  @override
  String get bot1 => 'Husogea ovyo na hupenda kutoa vipande.';

  @override
  String get bot2 =>
      'Yupo kujifurahisha tu. Mara nyingi huingia kwenye mitego yako.';

  @override
  String get bot3 => 'Anajifunza misingi. Anajua kula ni jambo zuri.';

  @override
  String get bot4 =>
      'Mchezaji wa kawaida wa bustanini. Imara lakini anatabirika.';

  @override
  String get bot5 => 'Anaanza kutafuta kula mara mbili na kudhibiti katikati.';

  @override
  String get bot6 => 'Mwangalifu sana. Hupenda kuacha vipande safu ya nyuma.';

  @override
  String get bot7 =>
      'Hushambulia kwa nguvu. Hupenda kulazimisha kubadilishana.';

  @override
  String get bot8 => 'Mchezaji wa kawaida wa klabu ya drafti mtaani.';

  @override
  String get bot9 => 'Husoma nadharia. Hodari sana mwishoni mwa mchezo.';

  @override
  String get bot10 => 'Bingwa wa kanda. Hukosea mara chache sana.';

  @override
  String get bot11 =>
      'Ana uoni mkubwa wa mbinu. Atamnasa mfalme wako kwa urahisi.';

  @override
  String get bot12 => 'Huona mbali. Hudhibiti mwendo wa mchezo.';

  @override
  String get bot13 => 'Nguvu ya kitaifa. Ni vigumu sana kumshinda.';

  @override
  String get bot14 => 'Upangaji wa kiwango cha dunia. Kila hatua ina lengo.';

  @override
  String get bot15 => 'Hutambua mifumo kama mashine. Hayumbi.';

  @override
  String get bot16 => 'Mnyama wa mchezo. Huadhibu kosa dogo kabisa.';

  @override
  String get bot17 => 'Hesabu za kiwango cha kompyuta kubwa.';

  @override
  String get bot18 =>
      'Roboti hodari zaidi hapa: hufikiri kwa kina kadri muda unavyoruhusu.';

  @override
  String get noGame => 'Hakuna mchezo';

  @override
  String get moves => 'Hatua';

  @override
  String get mustCapture => 'Lazima ule';

  @override
  String isThinking(String name) {
    return '$name anafikiri…';
  }

  @override
  String toMove(String name) {
    return 'Zamu ya $name';
  }

  @override
  String drawBecause(String reason) {
    return 'Sare · $reason';
  }

  @override
  String wonBecause(String name, String reason) {
    return '$name ameshinda · $reason';
  }

  @override
  String get reasonResign => 'kujisalimisha';

  @override
  String get reasonNoMoves => 'hakuna hatua halali';

  @override
  String get reasonRepetition => 'nafasi ile ile mara tatu';

  @override
  String reasonNoProgress(int n) {
    return 'hatua $n kila mmoja bila maendeleo';
  }

  @override
  String get undo => 'Tendua';

  @override
  String get playAgain => 'Cheza tena';

  @override
  String get resign => 'Jisalimishe';

  @override
  String get resignQ => 'Ujisalimishe mchezo huu?';

  @override
  String get resignBody => 'Mpinzani wako atashinda.';

  @override
  String get keepPlaying => 'Endelea kucheza';

  @override
  String get noMovesYet => 'Bado hakuna hatua';

  @override
  String get language => 'Lugha';

  @override
  String get languagePhone => 'Lugha ya simu';

  @override
  String get translationNote =>
      'Tafsiri ni mpya. Baadhi ya maneno bado yanahitaji kukaguliwa na mzawa wa lugha.';

  @override
  String get display => 'Mwonekano';

  @override
  String get themeSystem => 'Mfumo';

  @override
  String get themeLight => 'Mwanga';

  @override
  String get themeDark => 'Giza';

  @override
  String get textSize => 'Ukubwa wa maandishi';

  @override
  String get showInfo => 'Onyesha vitufe vya maelezo';

  @override
  String get showInfoSub => 'Vitufe vidogo (i) vinavyoeleza mambo';

  @override
  String get boardAndPieces => 'Ubao na vipande';

  @override
  String get yourLookTitle => 'Skrini yako tu';

  @override
  String get yourLookText =>
      'Machaguo haya hubadilisha skrini yako tu. Kwenye mchezo wa mtandaoni mpinzani wako anabaki na ubao na vipande vyake.';

  @override
  String get board => 'Ubao';

  @override
  String get pieces => 'Vipande';

  @override
  String get squareNumbers => 'Namba za miraba';

  @override
  String get showLegal => 'Onyesha hatua halali';

  @override
  String get showLegalSub =>
      'Nukta pale kipande kinapoweza kwenda, na pete kwenye vipande vinavyolazimika kula';

  @override
  String get pieceAnimation => 'Mwendo wa vipande';

  @override
  String get animOff => 'Zima';

  @override
  String get animFast => 'Haraka';

  @override
  String get animNormal => 'Kawaida';

  @override
  String get animSlow => 'Polepole';

  @override
  String get rulesOfVariants => 'Sheria za kila aina';

  @override
  String get rulesOfVariantsSub => 'Jinsi kila moja ya michezo 9 inavyochezwa';

  @override
  String get installApp => 'Sakinisha programu';

  @override
  String get installAppSub =>
      'Weka Licheckers kwenye skrini ya mwanzo. Inafanya kazi bila mtandao.';

  @override
  String get board_walnut => 'Mkoko';

  @override
  String get board_forest => 'Msitu';

  @override
  String get board_ocean => 'Bahari';

  @override
  String get board_midnight => 'Usiku wa manane';

  @override
  String get board_sunset => 'Machweo';

  @override
  String get board_clear_green => 'Kijani safi';

  @override
  String get board_clear_brown => 'Kahawia safi';

  @override
  String get board_clear_blue => 'Bluu safi';

  @override
  String get board_clear_red => 'Nyekundu safi';

  @override
  String get board_contrast => 'Tofauti kubwa';

  @override
  String get piece_classic => 'Asili';

  @override
  String get piece_wood => 'Mbao';

  @override
  String get piece_glass => 'Kioo';

  @override
  String get piece_ruby => 'Pembe na rubi';

  @override
  String get piece_flat => 'Bapa';

  @override
  String get installTitle => 'Sakinisha Licheckers';

  @override
  String get installBody =>
      'Hufunguka haraka, hufanya kazi bila mtandao, bila duka la programu.';

  @override
  String get installNow => 'Sakinisha';

  @override
  String get notNow => 'Si sasa';

  @override
  String get installIosTitle => 'Ongeza kwenye skrini ya mwanzo';

  @override
  String get installIosBody =>
      'Kwenye Safari, gusa kitufe cha Shiriki, kisha “Ongeza kwenye Skrini ya Mwanzo”.';

  @override
  String get installDone => 'Licheckers imesakinishwa.';

  @override
  String get clock_bullet => 'Risasi';

  @override
  String get clock_blitz => 'Blitz';

  @override
  String get clock_rapid => 'Haraka';

  @override
  String get clock_classic => 'Kawaida';

  @override
  String startsIn(String time) {
    return 'Inaanza baada ya $time';
  }

  @override
  String liveEndsIn(String time) {
    return 'Mubashara: inaisha baada ya $time';
  }

  @override
  String get finished => 'Imekwisha';

  @override
  String leftHM(int h, int m) {
    return 'saa $h dk $m';
  }

  @override
  String leftMS(int m, int s) {
    return 'dk $m sek $s';
  }

  @override
  String durM(int m) {
    return 'dakika $m';
  }

  @override
  String durH(int h) {
    return 'saa $h';
  }

  @override
  String durHM(int h, int m) {
    return 'saa $h dakika $m';
  }

  @override
  String place(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {'other': 'wa $n'});
    return '$_temp0';
  }

  @override
  String get arena => 'Uwanja';

  @override
  String get swiss => 'Kiswisi';

  @override
  String get createTournament => 'Unda mashindano';

  @override
  String get clockTypesText =>
      'Risasi: dakika 1 hadi 2 kila mmoja, haraka sana.\nBlitz: dakika 3 hadi 5 kila mmoja.\nHaraka: dakika 10 hadi 15 kila mmoja.\nKawaida: dakika 20 hadi 30 kila mmoja.\n\nNamba ya pili kama 3+2 inamaanisha sekunde 2 huongezwa baada ya kila hatua.';

  @override
  String get yours => 'Yako';

  @override
  String get joinedTag => 'Umejiunga';

  @override
  String presentedBy(String names) {
    return 'Imeletwa na $names';
  }

  @override
  String hostedBy(String host) {
    return 'Mwenyeji: $host';
  }

  @override
  String get entry => 'Kiingilio';

  @override
  String get prizePool => 'Zawadi jumla';

  @override
  String get players => 'Wachezaji';

  @override
  String get createTitle => 'Unda mashindano';

  @override
  String get secAbout => '1. Kuhusu';

  @override
  String get tournamentName => 'Jina la mashindano';

  @override
  String get secFormat => '2. Mfumo';

  @override
  String get arenaInfo =>
      'Jiunge wakati wowote kabla ya mwisho. Cheza michezo mingi kadri uwezavyo. Ushindi ni pointi 3, sare 1, kushindwa 0. Mwenye pointi nyingi saa ikiisha anashinda.\n\nNzuri kwa umati mkubwa, kwa sababu watu wanaweza kuchelewa.';

  @override
  String get swissInfo =>
      'Idadi maalum ya raundi. Kila raundi unakutanishwa na mtu mwenye alama zinazokaribiana. Kila mtu hucheza kila raundi. Mwenye pointi nyingi baada ya raundi ya mwisho anashinda.\n\nNzuri kwa mashindano madogo ya umakini (hadi wachezaji 200 hivi). Unaweza kujiunga kabla ya raundi ya 1 tu.';

  @override
  String get notEnoughRounds =>
      'Muda hautoshi kwa raundi 3. Ongeza muda wa mashindano au fanya saa iwe ya haraka.';

  @override
  String roundsFit(int n, int max) {
    return 'Raundi: $n (hadi $max zinatosha)';
  }

  @override
  String get secClock => '3. Saa';

  @override
  String get clockTitle => 'Saa';

  @override
  String get clockInfo =>
      'Kila mchezo wa mashindano una saa, ili mchezaji wa polepole asisimamishe mashindano yote. Namba ya pili ni sekunde za ziada baada ya kila hatua.';

  @override
  String minutesPerPlayer(int n) {
    return 'Dakika kwa kila mchezaji: $n';
  }

  @override
  String secondsAdded(int n) {
    return 'Sekunde zinazoongezwa kila hatua: $n';
  }

  @override
  String longGame(String clock, int n) {
    return '$clock. Mchezo mrefu huchukua karibu dakika $n.';
  }

  @override
  String get secWhen => '4. Lini';

  @override
  String get whenTitle => 'Kuanza na urefu';

  @override
  String get whenInfo =>
      'Mashindano ni mafupi kwa makusudi: dakika 30 hadi saa 4. Wachezaji wanaona muda unaohesabu kurudi nyuma hadi kuanza, kisha hadi mwisho. Hakuna michezo mipya katika dakika za mwisho; michezo inayoendelea inaweza kumalizika.';

  @override
  String get in1h => 'Baada ya saa 1';

  @override
  String get in3h => 'Baada ya saa 3';

  @override
  String get in8h => 'Baada ya saa 8';

  @override
  String get pickDateTime => 'Chagua tarehe na saa';

  @override
  String startsAt(String time) {
    return 'Inaanza: $time';
  }

  @override
  String lengthIs(String d) {
    return 'Urefu: $d';
  }

  @override
  String endsAt(String time) {
    return 'Inaisha: $time';
  }

  @override
  String roundsFitIn(int n, String d) {
    return 'Karibu raundi $n zinatosha ndani ya $d.';
  }

  @override
  String get secMoney => '5. Wachezaji na pesa';

  @override
  String get moneyTitle => 'Jinsi pesa zinavyofanya kazi';

  @override
  String moneyInfo(int pct) {
    return 'Unafunga zawadi yote unapounda mashindano. Wachezaji hulipa kiingilio ili kujiunga. Washindi hulipwa kutoka kwenye zawadi uliyofunga. Viingilio ni vyako. Jukwaa huchukua $pct% ya faida yako tu (viingilio ukitoa zawadi). Viingilio visipotosha zawadi, jukwaa halichukui chochote.\n\nMashindano yakighairiwa kabla ya kuanza, kila mtu anarudishiwa pesa. Yakishaanza, pesa zimefungwa.';
  }

  @override
  String get minPlayers => 'Wachezaji wa chini';

  @override
  String get maxPlayers => 'Wachezaji wa juu';

  @override
  String get entryFee => 'Kiingilio';

  @override
  String get winnerSplit => 'Mgawanyo wa zawadi';

  @override
  String get winnerSplitInfo =>
      'Jinsi zawadi inavyogawanywa kati ya nafasi za juu. Mabaki ya kukadiria huenda kwa wa kwanza.';

  @override
  String get split_winner => 'Mshindi anachukua yote';

  @override
  String get split_top3 => 'Watatu wa juu';

  @override
  String get split_top5 => 'Watano wa juu';

  @override
  String get whatIf => 'Je, wachezaji hawa wakijiunga?';

  @override
  String get whatIfTitle => 'Pesa zako, zimehesabiwa';

  @override
  String get whatIfInfo =>
      'Sogeza kitelezi kuona utakachopata. Sehemu ya jukwaa huchukuliwa kutoka kwenye faida yako tu.';

  @override
  String get feesCollected => 'Viingilio vilivyokusanywa';

  @override
  String get poolYouLocked => 'Zawadi uliyofunga';

  @override
  String platformShare(int pct) {
    return 'Sehemu ya jukwaa ($pct% ya faida)';
  }

  @override
  String get youEndWith => 'Unabaki na';

  @override
  String breakEven(int n) {
    return 'Unarudisha pesa zako kwa wachezaji $n. Chini ya hapo unapoteza sehemu ya zawadi.';
  }

  @override
  String get secSponsor => '6. Tangazo (si lazima)';

  @override
  String get upload => 'Pakia';

  @override
  String get fromLink => 'Kutoka kiungo';

  @override
  String get linkTitle => 'Ongeza picha kutoka kiungo';

  @override
  String get linkHelp =>
      'Bandika anwani ya picha yenyewe (mara nyingi huishia na .png au .jpg). Baadhi ya tovuti huzuia programu nyingine kutumia picha zao. Ikitokea hivyo, pakua picha kisha tumia Pakia.';

  @override
  String somethingWrong(String error) {
    return 'Kuna tatizo: $error';
  }

  @override
  String get secOptions => '7. Machaguo';

  @override
  String get allowVoice => 'Ruhusu mazungumzo ya sauti kwenye michezo';

  @override
  String get allowVoiceSub => 'Wachezaji bado wanachagua kuongea au la';

  @override
  String get watchDelay => 'Kuchelewesha matangazo mubashara';

  @override
  String get watchDelayTitle => 'Kuchelewesha matangazo';

  @override
  String get watchDelayInfo =>
      'Watu wengine wanaweza kutazama michezo ya juu mubashara. Kwenye mashindano ya kulipia wanaona sekunde chache nyuma, ili mtu asimpe mchezaji hatua bora.';

  @override
  String seconds(int n) {
    return 'sek $n';
  }

  @override
  String moreProblems(String first, int n) {
    return '$first  (+$n zaidi)';
  }

  @override
  String get youPayNow => 'Unalipa sasa';

  @override
  String get lockAndCreate => 'Funga zawadi na unda';

  @override
  String get confirmTitle => 'Ufunge zawadi na uunde?';

  @override
  String confirmPay(String total) {
    return 'Unalipa $total sasa:';
  }

  @override
  String confirmPool(String amount) {
    return 'Zawadi (imefungwa): $amount';
  }

  @override
  String confirmFee(String amount) {
    return 'Ada ya kuunda: $amount';
  }

  @override
  String get confirmRules =>
      'Mashindano yakighairiwa kabla ya kuanza, kila mchezaji anarudishiwa kiingilio na zawadi yako inarudi kwako. Yakishaanza, zawadi inabaki imefungwa hadi washindi walipwe.';

  @override
  String get p_nameShort => 'Yape mashindano jina (herufi 3 au zaidi).';

  @override
  String p_clockRange(String type) {
    return 'Saa iko nje ya kiwango cha $type.';
  }

  @override
  String get p_lengthRange => 'Urefu lazima uwe kati ya dakika 30 na saa 4.';

  @override
  String get p_startSoon => 'Anza angalau dakika 30 kuanzia sasa.';

  @override
  String get p_sponsoredStartSoon =>
      'Mashindano yenye mdhamini lazima yaanze angalau saa 6 kuanzia sasa, ili picha zikaguliwe.';

  @override
  String p_swissFew(int n) {
    return 'Raundi $n tu za Kiswisi zinatosha. Ongeza muda au fanya saa iwe ya haraka.';
  }

  @override
  String p_swissTooMany(int n) {
    return 'Raundi zisizozidi $n ndizo zinatosha kwa muda huu.';
  }

  @override
  String get p_arenaTooSlow =>
      'Saa hii ni ya polepole mno kwa muda huu. Ongeza muda wa mashindano au fanya saa iwe ya haraka.';

  @override
  String get p_minPlayers => 'Wanahitajika angalau wachezaji 2.';

  @override
  String get p_maxBelowMin =>
      'Idadi ya juu ya wachezaji isiwe chini ya idadi ya chini.';

  @override
  String p_poolTooSmall(String amount) {
    return 'Zawadi lazima iwe angalau $amount.';
  }

  @override
  String p_prizesNeedPlayers(int n) {
    return 'Zawadi $n zinahitaji angalau wachezaji $n.';
  }

  @override
  String get e_svg =>
      'Faili za SVG zitakubaliwa seva ikiweza kuzibadilisha kwa usalama. Kwa sasa tumia PNG au JPG.';

  @override
  String get e_type => 'Tafadhali tumia picha ya PNG, JPG au WebP.';

  @override
  String get e_big => 'Picha ni kubwa mno. Iwe chini ya MB 2.';

  @override
  String get e_empty => 'Faili ni tupu.';

  @override
  String get e_https => 'Tumia kiungo kamili kinachoanza na https://';

  @override
  String get e_link =>
      'Imeshindikana kupakia kiungo hicho. Baadhi ya tovuti huzuia programu nyingine kutumia picha zao. Pakua picha kisha tumia Pakia.';

  @override
  String e_http(String code) {
    return 'Tovuti imejibu kwa hitilafu ($code).';
  }

  @override
  String get e_webpage =>
      'Kiungo hicho ni ukurasa wa tovuti, si picha. Fungua picha yenyewe na unakili anwani yake.';

  @override
  String get e_notPicture => 'Faili hii si picha tunayoweza kusoma.';

  @override
  String get joinForFree => 'Jiunge bure';

  @override
  String joinFor(String price) {
    return 'Jiunge kwa $price';
  }

  @override
  String get created =>
      'Mashindano yameundwa. Shiriki kiungo hapa chini ili watu wajiunge.';

  @override
  String fromTo(String start, String end, String d) {
    return '$start hadi $end  ($d)';
  }

  @override
  String get invitePeople => 'Alika watu';

  @override
  String get shareLinkTitle => 'Kiungo cha kushiriki';

  @override
  String get shareLinkInfo =>
      'Tuma kiungo hiki kwa WhatsApp au popote. Kinafungua mashindano haya. Watu wapya hufungua akaunti kwanza, kisha wanaingia.';

  @override
  String get copyLink => 'Nakili kiungo';

  @override
  String get linkCopied => 'Kiungo kimenakiliwa.';

  @override
  String get prizes => 'Zawadi';

  @override
  String joinedCount(int n, int min, int max) {
    return '$n wamejiunga (chini $min, juu $max)';
  }

  @override
  String get howItWorks => 'Jinsi inavyofanya kazi';

  @override
  String get pointsTitle => 'Pointi na sare';

  @override
  String get pointsInfo =>
      'Ushindi pointi 3, sare 1, kushindwa 0. Wachezaji wakiwa na pointi sawa, mwenye ushindi mwingi anatangulia, kisha matokeo yao wenyewe kwa wenyewe, kisha nguvu za wapinzani, kisha michezo michache, kisha aliyefikia alama kwanza. Kwa hiyo daima kuna mshindi mmoja tu wa kwanza.';

  @override
  String get arenaShort =>
      'Arena: cheza michezo mingi uwezavyo. Mwenye pointi nyingi muda ukiisha anashinda.';

  @override
  String swissShort(int n) {
    return 'Kiswisi: raundi $n. Kila raundi unakutana na mtu mwenye alama zinazokaribiana. Jiunge kabla ya raundi ya 1.';
  }

  @override
  String get pointsLine => 'Ushindi = pointi 3 · Sare = 1 · Kushindwa = 0';

  @override
  String get voiceOn =>
      'Mazungumzo ya sauti yanaruhusiwa (wachezaji wote wawili wakikubali).';

  @override
  String get voiceOff =>
      'Mazungumzo ya sauti yamezimwa kwenye mashindano haya.';

  @override
  String get watchNoDelay => 'Kutazama mubashara: bila kuchelewa.';

  @override
  String watchDelayed(int n) {
    return 'Kutazama mubashara kunachelewa sekunde $n.';
  }

  @override
  String get quickEasy => 'Rahisi';

  @override
  String get quickMedium => 'Wastani';

  @override
  String get quickHard => 'Ngumu';

  @override
  String get twoPlayersSub => 'kifaa kimoja';

  @override
  String get customTile => 'Chagua mwenyewe';

  @override
  String get customSub => 'machaguo yako';

  @override
  String get customTitle => 'Mchezo wa machaguo yako';

  @override
  String get chooseVariant => 'Chagua mchezo';

  @override
  String get nextTournament => 'Mashindano yajayo';

  @override
  String get noClock => 'Bila saa';

  @override
  String get reasonTimeout => 'muda umekwisha';

  @override
  String get newGame => 'Mchezo mpya';

  @override
  String get sounds => 'Sauti na mtetemo';

  @override
  String get soundsSub =>
      'Hatua, kula, mafalme, muda mfupi na mwisho wa mchezo';

  @override
  String get prevMove => 'Hatua iliyopita';

  @override
  String get nextMove => 'Hatua inayofuata';

  @override
  String get backToGame => 'Rudi kwenye mchezo';

  @override
  String get flipBoard => 'Geuza ubao';

  @override
  String get reviewGame => 'Chambua mchezo';

  @override
  String get more => 'Zaidi';

  @override
  String get copyPdn => 'Nakili mchezo (PDN)';

  @override
  String get pdnCopied => 'Mchezo umenakiliwa. Ubandike popote kuushiriki.';

  @override
  String get qBest => 'Bora';

  @override
  String get qGood => 'Nzuri';

  @override
  String get qInaccuracy => 'Kasoro';

  @override
  String get qMistake => 'Kosa';

  @override
  String get qBlunder => 'Kosa kubwa';

  @override
  String accuracy(int pct) {
    return 'Usahihi $pct%';
  }

  @override
  String reviewing(int done, int steps) {
    return 'Inachambua hatua $done kati ya $steps…';
  }

  @override
  String get nextMistake => 'Kosa linalofuata';

  @override
  String get onlyMove => 'Hatua pekee halali.';

  @override
  String bestWas(String move) {
    return 'Bora zaidi ilikuwa $move.';
  }

  @override
  String get showBest => 'Onyesha bora';

  @override
  String get showPlayed => 'Onyesha iliyochezwa';

  @override
  String get dailyPuzzle => 'Fumbo la leo';

  @override
  String get dailySub => 'Fumbo jipya kila siku.';

  @override
  String get dailyDone => 'Umelitatua leo. Rudi kesho!';

  @override
  String get puzzles => 'Mafumbo';

  @override
  String puzzlesSub(String r, int n) {
    return 'Kiwango $r · $n yametatuliwa';
  }

  @override
  String get noPuzzles => 'Bado hakuna mafumbo ya mchezo huu.';

  @override
  String findBest(String side) {
    return 'Tafuta hatua bora kwa $side.';
  }

  @override
  String get keepGoing => 'Vizuri! Endelea.';

  @override
  String get notBest => 'Hiyo si hatua bora.';

  @override
  String get solved => 'Umetatua!';

  @override
  String get solutionShown => 'Hili ndilo jibu.';

  @override
  String puzzleRating(String r) {
    return 'Kiwango $r';
  }

  @override
  String streak(int n) {
    return 'Mfululizo $n';
  }

  @override
  String puzzleLevel(int n) {
    return 'Ngazi $n';
  }

  @override
  String get hint => 'Dokezo';

  @override
  String get tryAgain => 'Jaribu tena';

  @override
  String get showSolution => 'Onyesha jibu';

  @override
  String get nextPuzzle => 'Fumbo linalofuata';

  @override
  String get lessons => 'Masomo';

  @override
  String get rulesTitle => 'Sheria za kila mchezo';

  @override
  String stepOf(int done, int steps) {
    return 'Hatua $done kati ya $steps';
  }

  @override
  String stepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Hatua $n',
      one: 'Hatua 1',
    );
    return '$_temp0';
  }

  @override
  String get lessonWellDone => 'Hongera!';

  @override
  String get lessonNotQuite => 'Bado kidogo. Jaribu tena.';

  @override
  String get next => 'Endelea';

  @override
  String get finish => 'Maliza';

  @override
  String get lsMoveTitle => 'Kusogeza vipande';

  @override
  String get lsMove1 =>
      'Vipande husogea mraba mmoja kwa mshazari kwenda mbele. Gusa kipande chako, kisha gusa nukta.';

  @override
  String get lsMove2 => 'Sasa peleka kipande chako kwenye mraba ulioonyeshwa.';

  @override
  String get lsCaptureTitle => 'Kula';

  @override
  String get lsCapture1 =>
      'Ruka juu ya kipande cha adui hadi mraba mtupu nyuma yake. Kipande kimeliwa.';

  @override
  String get lsCapture2 =>
      'Ukiweza kula, lazima ule. Kipande kilichozungushiwa lazima kiruke.';

  @override
  String get lsMultiTitle => 'Kula mfululizo';

  @override
  String get lsMulti1 =>
      'Baada ya kuruka, endelea kuruka ukiweza. Kula vipande viwili kwa hatua moja.';

  @override
  String get lsMulti2 => 'Sasa kula vipande vitatu kwa hatua moja.';

  @override
  String get lsKingTitle => 'Wafalme';

  @override
  String get lsKing1 => 'Fika safu ya mwisho na kipande chako kinakuwa mfalme.';

  @override
  String get lsKing2 =>
      'Wafalme husogea na kula hata kurudi nyuma. Kula kwa mfalme wako.';

  @override
  String get lsFlyTitle => 'Wafalme wanaoruka';

  @override
  String get lsShotTitle => 'Mbinu yako ya kwanza: mbili kwa moja';

  @override
  String get lsShot1 =>
      'Toa kipande kimoja ili mpinzani alazimike kukila. Kisha wewe unakula viwili! Tafuta hatua.';

  @override
  String get lsWinTitle => 'Kushinda mchezo';

  @override
  String get lsWin1 =>
      'Unashinda mpinzani akikosa vipande au akishindwa kusogea. Kula kipande cha mwisho.';

  @override
  String get myGames => 'Michezo yangu';

  @override
  String get recentGames => 'Michezo ya karibuni';

  @override
  String get seeAll => 'Ona yote';

  @override
  String get noGamesYet =>
      'Michezo uliyomaliza itaonekana hapa, tayari kuchambuliwa.';

  @override
  String gamesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Michezo $n',
      one: 'Mchezo 1',
    );
    return '$_temp0';
  }

  @override
  String get importPdn => 'Fungua mchezo wa PDN';

  @override
  String get pastePdnHint => 'Bandika maandishi ya mchezo hapa';

  @override
  String get pdnInvalid => 'Maandishi haya si mchezo unaosomeka.';

  @override
  String pdnBadMove(int n) {
    return 'Hatua ya $n si halali katika mchezo huu.';
  }

  @override
  String get deleteGame => 'Futa';

  @override
  String get reasonAbandoned => 'mpinzani ameondoka';

  @override
  String get reasonAgreed => 'makubaliano';

  @override
  String get reasonAborted => 'umesitishwa';

  @override
  String get playOnline => 'Cheza mtandaoni';

  @override
  String playersOnline(int n) {
    return '$n mtandaoni';
  }

  @override
  String get offline => 'Nje ya mtandao';

  @override
  String get connecting => 'Inaunganisha…';

  @override
  String get guestCasual =>
      'Unacheza kama mgeni: michezo ya kirafiki tu. Ingia kwa michezo ya viwango.';

  @override
  String get playFriend => 'Cheza na rafiki';

  @override
  String get watchTv => 'Tazama';

  @override
  String get continueGame => 'Mchezo wako bado unaendelea: endelea';

  @override
  String get lookingForOpponent => 'Inatafuta mpinzani…';

  @override
  String get clockLabel => 'Saa';

  @override
  String get randomColour => 'Bahati nasibu';

  @override
  String get makeLink => 'Tengeneza kiungo cha mwaliko';

  @override
  String get sendThisLink => 'Mtumie rafiki yako kiungo hiki:';

  @override
  String orCode(String code) {
    return 'au msimbo $code';
  }

  @override
  String get waitingForFriend => 'Inamsubiri rafiki yako akifungue…';

  @override
  String get haveCode => 'Umepewa msimbo na rafiki?';

  @override
  String get enterCode => 'Msimbo au kiungo';

  @override
  String get watching => 'Unatazama mchezo huu.';

  @override
  String get drawOffered => 'Mpinzani wako anapendekeza sare.';

  @override
  String get takebackOffered => 'Mpinzani wako anaomba kurudisha hatua.';

  @override
  String get rematchOffered => 'Mpinzani wako anataka marudiano.';

  @override
  String get accept => 'Kubali';

  @override
  String get decline => 'Hapana';

  @override
  String get drawDeclined => 'Sare imekataliwa.';

  @override
  String get takebackDeclined => 'Kurudisha kumekataliwa.';

  @override
  String get rematchDeclined => 'Marudiano yamekataliwa.';

  @override
  String opponentLeftWait(int n) {
    return 'Mpinzani wako ameondoka. Unaweza kudai ushindi baada ya sekunde $n.';
  }

  @override
  String get opponentLeft => 'Mpinzani wako ameondoka.';

  @override
  String get claimWin => 'Dai ushindi';

  @override
  String ratingChange(String rating, String change) {
    return 'Kiwango chako: $rating ($change)';
  }

  @override
  String get newOpponent => 'Mpinzani mpya';

  @override
  String get rematch => 'Marudiano';

  @override
  String get rematchSent => 'Marudiano yameombwa';

  @override
  String get abort => 'Ghairi mchezo';

  @override
  String get offerDraw => 'Pendekeza sare';

  @override
  String get drawSent => 'Sare imependekezwa';

  @override
  String get askTakeback => 'Omba kurudisha';

  @override
  String get chat => 'Gumzo';

  @override
  String get showChat => 'Onyesha';

  @override
  String get hideChat => 'Ficha';

  @override
  String get noChat => 'Sema jambo!';

  @override
  String get typeMessage => 'Ujumbe';

  @override
  String get send => 'Tuma';

  @override
  String get chatHello => 'Habari!';

  @override
  String get chatGoodLuck => 'Bahati njema!';

  @override
  String get chatHaveFun => 'Furahia!';

  @override
  String get chatThanks => 'Asante!';

  @override
  String get chatWellPlayed => 'Umecheza vizuri!';

  @override
  String get chatOops => 'Lo!';

  @override
  String get chatGoodGame => 'Mchezo mzuri!';

  @override
  String get chatRematch => 'Marudiano?';

  @override
  String get errGeneric => 'Kuna tatizo. Tafadhali jaribu tena.';

  @override
  String get errNoChallenge => 'Msimbo huo si sahihi au umeisha muda.';

  @override
  String get errNeedsAccount => 'Ingia kwanza ili kufanya hivi.';

  @override
  String get errNeedsEntry => 'Ingia kwenye mashindano kwanza.';

  @override
  String get errTournamentFull => 'Mashindano yamejaa.';

  @override
  String get errTournamentClosed => 'Mashindano yamekwisha.';

  @override
  String get errTooFast => 'Punguza kasi kidogo.';

  @override
  String get account => 'Akaunti';

  @override
  String get accountsOff => 'Akaunti za mtandaoni bado hazijawashwa.';

  @override
  String get signIn => 'Ingia';

  @override
  String get signInWhy =>
      'Akaunti huhifadhi kiwango chako, hukuruhusu kuingia mashindano ya kulipia na kutumia pochi.';

  @override
  String get createAccount => 'Fungua akaunti';

  @override
  String get username => 'Jina la mtumiaji';

  @override
  String get usernameRule => 'Herufi, namba au _ 3 hadi 20';

  @override
  String get email => 'Barua pepe';

  @override
  String get password => 'Nenosiri';

  @override
  String get passwordRule => 'Tumia angalau herufi 8.';

  @override
  String get checkEmail =>
      'Angalia barua pepe yako kuthibitisha akaunti, kisha uingie.';

  @override
  String get signInGoogle => 'Ingia kwa Google';

  @override
  String get haveAccount => 'Tayari nina akaunti';

  @override
  String get noAccount => 'Mgeni? Fungua akaunti';

  @override
  String get forgotPassword => 'Umesahau nenosiri?';

  @override
  String get resetSent => 'Tumekutumia barua pepe ya kuweka nenosiri jipya.';

  @override
  String get signOut => 'Toka';

  @override
  String get changeUsername => 'Badilisha jina';

  @override
  String get usernameTaken => 'Jina hilo limeshachukuliwa.';

  @override
  String get ratings => 'Viwango';

  @override
  String get noRatingsYet => 'Cheza mchezo wa viwango upate kiwango.';

  @override
  String get wallet => 'Pochi';

  @override
  String get balance => 'Salio';

  @override
  String get addMoney => 'Ongeza pesa';

  @override
  String get takeOut => 'Toa pesa';

  @override
  String get payoutDetails => 'Taarifa za malipo';

  @override
  String get history => 'Historia';

  @override
  String get noHistory => 'Bado hakuna kitu.';

  @override
  String get walletSafety =>
      'Pesa husafiri kupitia MTN, Airtel na mitandao mingine ya pesa za simu tu. Hatukuombi PIN yako kamwe.';

  @override
  String get approveOnPhone => 'Thibitisha malipo kwenye simu yako';

  @override
  String get approveOnPhoneSub =>
      'Weka PIN ya pesa za simu kwenye ujumbe utakaotokea. Skrini hii itajisasisha yenyewe.';

  @override
  String get phoneNumber => 'Namba ya pesa za simu';

  @override
  String get amountUgx => 'Kiasi (UGX)';

  @override
  String get continueText => 'Endelea';

  @override
  String get soon => 'karibuni';

  @override
  String get testMoney => 'Pesa za majaribio';

  @override
  String get paymentFailed => 'Malipo hayakufanikiwa.';

  @override
  String get paymentSlow =>
      'Mtandao bado haujajibu. Angalia historia baada ya dakika chache.';

  @override
  String get withdrawSent =>
      'Imetumwa. Pesa zitafika kwenye simu yako hivi karibuni.';

  @override
  String sendsTo(String network, String number) {
    return 'Inatuma kwa $network $number';
  }

  @override
  String get networkNotConnected => 'Mtandao huu bado haujaunganishwa.';

  @override
  String get badAmount => 'Angalia kiasi.';

  @override
  String get badNumber => 'Angalia namba ya simu.';

  @override
  String get notEnoughMoney => 'Pesa hazitoshi kwenye pochi yako.';

  @override
  String get addPayoutFirst => 'Weka taarifa za malipo kwanza.';

  @override
  String get nameTooShort => 'Andika jina lako kamili.';

  @override
  String get payoutWhy =>
      'Zawadi na pesa unazotoa huenda kwenye namba hii tu. Andika jina lako kama lilivyosajiliwa kwenye namba, ili pesa zisiende kwa mtu mwingine. Ni wewe tu unayeona taarifa hizi.';

  @override
  String get legalName => 'Jina kamili (kama kwenye namba)';

  @override
  String get save => 'Hifadhi';

  @override
  String get ledgerDeposit => 'Pesa zimeongezwa';

  @override
  String get ledgerWithdrawal => 'Pesa zimetolewa';

  @override
  String get ledgerWithdrawalBack => 'Utoaji umerudishwa';

  @override
  String get ledgerEntry => 'Ada ya mashindano';

  @override
  String get ledgerRefund => 'Ada imerudishwa';

  @override
  String get ledgerPrize => 'Zawadi';

  @override
  String get ledgerPool => 'Zawadi zimefungwa';

  @override
  String get ledgerPoolBack => 'Zawadi zimerudishwa';

  @override
  String get ledgerHost => 'Ada za washiriki (mwandaaji)';

  @override
  String get ledgerCreation => 'Ada ya kuunda';

  @override
  String get ledgerSponsor => 'Muonekano wa mdhamini';

  @override
  String get signInToEnter => 'Ingia ili ushiriki';

  @override
  String get enterTournament => 'Shiriki';

  @override
  String enterPays(String amount) {
    return '$amount zitalipwa kutoka pochi yako. Ukiondoka kabla ya kuanza, utarudishiwa zote.';
  }

  @override
  String get youAreIn => 'Umesajiliwa! Rudi muda wa kuanza.';

  @override
  String get leaveRefund => 'Ondoka nirudishiwe ada';

  @override
  String get refunded => 'Umeondoka. Ada imerudi kwenye pochi yako.';

  @override
  String get standings => 'Msimamo';

  @override
  String get noStandingsYet => 'Jedwali litaonekana mashindano yakianza.';

  @override
  String gamesPlayed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Michezo $n',
      one: 'Mchezo 1',
    );
    return '$_temp0';
  }

  @override
  String points(int n) {
    return 'Alama $n';
  }

  @override
  String get paidFromWallet => 'Hii inalipwa sasa kutoka pochi yako.';

  @override
  String get premoveTitle => 'Hatua ya mapema';

  @override
  String get premoveSub =>
      'Chagua hatua yako ijayo wakati mpinzani anafikiri. Itachezwa mara zamu yako ikifika, ikiwa bado inaruhusiwa.';

  @override
  String get autoCaptureTitle => 'Cheza kula pekee kwa yenyewe';

  @override
  String get autoCaptureSub =>
      'Kula kukiwa ndiyo hatua yako pekee halali, programu inakuchezea.';

  @override
  String get chooseWay => 'Njia mbili zinafika hapo: gusa mraba wa kupitia';

  @override
  String get premoveSet => 'Hatua ya mapema iko tayari. Gusa ubao kuighairi.';

  @override
  String get botFailed => 'Kompyuta imeshindwa kucheza.';

  @override
  String get reasonShortEndgame => 'mwisho wa mchezo haukushindwa kwa wakati';

  @override
  String get payoutHold =>
      'Taarifa zako za malipo zimebadilishwa chini ya saa 48 zilizopita. Kwa usalama wako, utoaji utafunguliwa baada ya hapo.';

  @override
  String get payoutHoldNote =>
      'Kwa usalama wako: ukiongeza au kubadilisha taarifa hizi, utoaji unasubiri saa 48.';

  @override
  String get appColours => 'Rangi za programu';

  @override
  String get style_green => 'Kijani na dhahabu';

  @override
  String get style_wood => 'Mbao';

  @override
  String get style_ocean => 'Bahari';

  @override
  String get style_sunset => 'Machweo';

  @override
  String get namesOff => 'Zima';

  @override
  String get namesEdges => 'Kingoni';

  @override
  String get namesAll => 'Zote';

  @override
  String get solvePuzzle => 'Tatua';

  @override
  String get appearance => 'Mwonekano';

  @override
  String get groupLook => 'Sura';

  @override
  String get groupPlay => 'Mchezo';

  @override
  String get groupYou => 'Wewe';

  @override
  String get lightOrDark => 'Mwanga au giza';

  @override
  String get playing => 'Kucheza';

  @override
  String get playingSub => 'Hatua, vidokezo, kasi ya kete';

  @override
  String get rulesMenuSub => 'Jinsi kila mchezo kati ya 9 unavyochezwa';

  @override
  String get soundsOnly => 'Sauti';

  @override
  String get vibration => 'Mtetemo';

  @override
  String get vibrationSub => 'Mtetemo mfupi kwa hatua na kula, kwenye simu';

  @override
  String get on => 'washa';

  @override
  String get off => 'zima';

  @override
  String get accessibility => 'Ufikivu';

  @override
  String get accessibilitySub => 'Ukubwa wa maandishi, utofauti, mwendo';

  @override
  String get highContrast => 'Utofauti mkubwa';

  @override
  String get highContrastSub =>
      'Skrini nyeusi na nyeupe na ubao ulio wazi zaidi';

  @override
  String get contrastWins =>
      'Utofauti mkubwa umewashwa, hivyo ubao na kete vinatumia sura iliyo wazi zaidi. Uzime kwenye Ufikivu ili kutumia chaguo lako.';

  @override
  String get reduceMotion => 'Mwendo mdogo';

  @override
  String get reduceMotionSub =>
      'Kete na kurasa hubadilika mara moja, bila kuteleza';

  @override
  String get confirmMoveTitle => 'Thibitisha kila hatua';

  @override
  String get confirmMoveSub =>
      'Huuliza kabla ya kucheza hatua, ili kosa lisikugharimu';

  @override
  String get playThisMove => 'Cheza hatua hii';

  @override
  String get privacy => 'Faragha na data';

  @override
  String get privacySub => 'Gumzo, data yako, futa akaunti';

  @override
  String get privacyWho =>
      'Kila mtu anaona jina lako la mtumiaji, viwango vyako na michezo yako ya mtandaoni. Ni wewe tu unayeona barua pepe, pochi na nambari yako ya malipo.';

  @override
  String get privacySignIn => 'Ingia ili kupakua data yako au kufuta akaunti';

  @override
  String get yourData => 'Data yako';

  @override
  String get chatOn => 'Gumzo katika michezo ya mtandaoni';

  @override
  String get chatOnSub => 'Zima ili kuficha ujumbe wote';

  @override
  String get downloadData => 'Pakua data yangu';

  @override
  String get downloadDataSub =>
      'Faili yenye wasifu, michezo na historia ya pochi';

  @override
  String get deleteAccount => 'Futa akaunti yangu';

  @override
  String get deleteAccountSub => 'Una siku 10 za kubadili nia';

  @override
  String deleteOn(String date) {
    return 'Akaunti yako itafutwa tarehe $date.';
  }

  @override
  String get deleteStep1 => 'Kwanza, siku 10 za kusubiri';

  @override
  String get deleteStep1Sub =>
      'Unatolewa sasa. Ingia ndani ya siku 10 ili kubaki na akaunti.';

  @override
  String get deleteStep2 => 'Kisha, unafutwa';

  @override
  String get deleteStep2Sub =>
      'Jina, barua pepe, viwango na nambari ya malipo vinafutwa. Jina lako linaondoka kwenye michezo ya zamani.';

  @override
  String get deleteStep3 => 'Kumbukumbu za pesa zinabaki';

  @override
  String get deleteStep3Sub =>
      'Tunatunza kumbukumbu za malipo kwa hesabu zetu. Hazionyeshi tena wewe ni nani.';

  @override
  String deleteTypeName(String name) {
    return 'Ili kuthibitisha, andika jina lako la mtumiaji: $name';
  }

  @override
  String get deleteConfirm => 'Futa akaunti yangu';

  @override
  String deleteScheduled(String date) {
    return 'Tayari. Akaunti yako itafutwa tarehe $date. Ingia kabla ya hapo ili kubaki nayo.';
  }

  @override
  String get keepAccount => 'Baki na akaunti yangu';

  @override
  String get accountKept => 'Akaunti yako iko salama. Hakuna kilichofutwa.';

  @override
  String get deleteHasMoney =>
      'Bado kuna pesa kwenye pochi yako. Zitoe kwanza.';

  @override
  String get deletePending =>
      'Malipo bado yanaendelea. Jaribu tena yakimalizika.';

  @override
  String get deleteHosting =>
      'Unaandaa mashindano ambayo hayajaisha. Yamalize au yaghairi kwanza.';

  @override
  String get deleteEntered =>
      'Umejiunga na mashindano. Yaondoke kwanza, au subiri yaishe.';

  @override
  String get deleteNotReady =>
      'Kufuta akaunti bado hakujawashwa. Tafadhali jaribu tena hivi karibuni.';

  @override
  String signOutAsk(String name) {
    return 'Kutoka kwenye $name?';
  }

  @override
  String get signOutKeeps =>
      'Mipangilio na michezo ya nje ya mtandao inabaki kwenye kifaa hiki';

  @override
  String get welcomeBack => 'Karibu tena';

  @override
  String get continueGoogle => 'Endelea na Google';

  @override
  String get orWithEmail => 'au kwa barua pepe';

  @override
  String get showPassword => 'Onyesha nenosiri';

  @override
  String get typeEmailFirst => 'Andika barua pepe yako kwanza';

  @override
  String get about => 'Kuhusu';

  @override
  String versionIs(String v) {
    return 'Toleo $v';
  }

  @override
  String get aboutBook => 'Kitabu cha ufunguzi';

  @override
  String get aboutBookSub =>
      'Roboti wa klabu na mabingwa hufungua kama wachezaji halisi: hatua zao za kwanza zinatoka michezo 22,621 ya Open Checkers Archive';

  @override
  String get licences => 'Leseni';

  @override
  String get licencesSub => 'Programu huria zilizotumika katika programu hii';

  @override
  String get country => 'Nchi';

  @override
  String get network => 'Mtandao';

  @override
  String get countryUG => 'Uganda';

  @override
  String get countryKE => 'Kenya';

  @override
  String get countryTZ => 'Tanzania';

  @override
  String get countryRW => 'Rwanda';

  @override
  String get opensLater => 'itafunguliwa baadaye';

  @override
  String get testModeNote =>
      'Hali ya majaribio: hizi si pesa halisi. Hakuna kinachotoka kwenye akaunti yako ya pesa za simu.';

  @override
  String get testNumbers =>
      'Kujaribu: namba inayoishia na 0 inakataa, 9 haijibu kamwe, 8 inajibu polepole. Namba nyingine yoyote inalipa baada ya sekunde 5.';

  @override
  String wrongNetwork(String network) {
    return 'Namba hii ni ya $network. Chagua mtandao huo.';
  }

  @override
  String minAmount(String amount) {
    return 'Kuanzia $amount';
  }

  @override
  String canTakeOut(String amount) {
    return 'Unaweza kutoa $amount sasa';
  }

  @override
  String get onItsWay => 'Pesa zako ziko njiani';

  @override
  String get onItsWaySub =>
      'Tunasubiri mtandao. Skrini hii inajisasisha yenyewe.';

  @override
  String get prizeHold =>
      'Zawadi mpya zinaweza kutolewa baada ya saa 24. Hii inalinda michezo iwe ya haki.';

  @override
  String get accountPaused =>
      'Akaunti yako imesimamishwa kwa muda tunapokagua jambo. Bado unaweza kucheza kwa burudani.';

  @override
  String get tooManyTries => 'Umejaribu mara nyingi mno. Subiri saa moja.';

  @override
  String get networkDown =>
      'Mtandao haujibu sasa. Hakuna kilichochukuliwa. Jaribu tena baadaye.';

  @override
  String get chooseName => 'Chagua jina lako la mchezaji';

  @override
  String get chooseNameWhy =>
      'Kila mtu anaona jina hili, na marafiki wanaweza kukupata kwa jina hilo. Hakuna wachezaji wawili wenye jina moja.';

  @override
  String get nameFree => 'Jina hili liko huru';

  @override
  String get nameReserved => 'Jina hili limehifadhiwa. Chagua lingine.';

  @override
  String get nameWait => 'Unaweza kubadilisha jina mara moja kila siku 30.';

  @override
  String get reportPlayer => 'Ripoti mchezaji';

  @override
  String get reportAsk => 'Nini kilitokea?';

  @override
  String get reportCheating => 'Udanganyifu (msaada wa kompyuta)';

  @override
  String get reportAbuse => 'Ujumbe wa matusi';

  @override
  String get reportOther => 'Jambo lingine';

  @override
  String get reportThanks => 'Asante. Mtu ataangalia mchezo huu.';

  @override
  String get privacyPolicy => 'Sera ya faragha';

  @override
  String get privacyPolicySub => 'Tunachohifadhi, kwa nini, na haki zako';

  @override
  String get voiceTalk => 'Ongea kwa sauti';

  @override
  String voiceAsks(String name) {
    return '$name anataka kuongea kwa sauti';
  }

  @override
  String voiceWaiting(String name) {
    return 'Tunasubiri $name akubali sauti';
  }

  @override
  String get voiceHold => 'Shikilia uongee';

  @override
  String get voiceSpeak => 'Ongea. Achilia kutuma.';

  @override
  String get voiceStop => 'Zima sauti';

  @override
  String get voiceNoMic =>
      'Maikrofoni imezuiwa. Iruhusu kwenye mipangilio ya kivinjari au simu.';

  @override
  String voiceTalking(String name) {
    return '$name anaongea';
  }

  @override
  String get voiceSetting => 'Sauti na marafiki na kwenye mashindano';

  @override
  String get voiceSettingSub =>
      'Wachezaji wote wawili lazima wakubali kila mchezo. Sauti haihifadhiwi.';

  @override
  String get board_timber => 'Mbao halisi';

  @override
  String get board_marble => 'Marumaru';

  @override
  String get board_barkcloth => 'Kitambaa cha gome';

  @override
  String get piece_marble => 'Marumaru';

  @override
  String get piece_beads => 'Shanga';

  @override
  String get piece_caps => 'Vifuniko vya chupa';

  @override
  String get boardView => 'Mwonekano wa ubao';

  @override
  String get viewFlat => 'Kutoka juu';

  @override
  String get view3d => '3D';

  @override
  String get friends => 'Marafiki';

  @override
  String get findPlayer => 'Tafuta mchezaji kwa jina';

  @override
  String get askFriend => 'Omba urafiki';

  @override
  String get wantsFriend => 'Anataka kuwa rafiki yako';

  @override
  String get waitingAnswer => 'Inasubiri jibu';

  @override
  String get noFriends =>
      'Bado huna marafiki. Tafuta mchezaji kwa jina hapo juu.';

  @override
  String get noPlayerFound => 'Hakuna jina linaloanza hivyo';

  @override
  String get playNow => 'Cheza sasa';

  @override
  String get planGame => 'Panga mchezo';

  @override
  String get unfriend => 'Ondoa rafiki';

  @override
  String get blockPlayer => 'Zuia';

  @override
  String get blockWhy => 'Mchezaji huyu hataweza kukuomba chochote. Haambiwi.';

  @override
  String get unblock => 'Ondoa zuio';

  @override
  String get blockedPlayers => 'Wachezaji waliozuiwa';

  @override
  String get plannedGames => 'Michezo iliyopangwa';

  @override
  String wantsPlayNow(String name) {
    return '$name anataka kucheza sasa';
  }

  @override
  String gameWith(String name) {
    return 'Mchezo na $name';
  }

  @override
  String get dayAndTime => 'Siku na saa';

  @override
  String localTime(String name) {
    return 'Saa ya kwako. $name ataiona kwa saa yake.';
  }

  @override
  String get requestSent => 'Imetumwa. Utaona jibu hapa.';

  @override
  String get goPlay => 'Nenda kwenye mchezo';

  @override
  String waitingFor(String name) {
    return 'Tunamsubiri $name. Mchezo utaanza mkiwa wote hapa.';
  }

  @override
  String get cancelGame => 'Ghairi mchezo huu';

  @override
  String get notifyOn => 'Niarifu kuhusu maombi na michezo';

  @override
  String get notifySub => 'Ujumbe dakika 10 kabla ya mchezo, na unapoanza';

  @override
  String get notifyBlocked =>
      'Arifa zimezuiwa. Ziruhusu kwa tovuti hii kwenye mipangilio ya kivinjari.';

  @override
  String get notifyInstall =>
      'Kwa arifa kwenye iPhone, ongeza Licheckers kwenye skrini ya mwanzo kwanza';

  @override
  String get errTimeWindow => 'Chagua muda kati ya dakika 5 na siku 60';

  @override
  String get errTooManyAsks => 'Una maombi mengi mno yaliyo wazi';

  @override
  String get ratedGame => 'Mchezo wa alama';

  @override
  String get leaderboard => 'Orodha ya bora';

  @override
  String get noLeaders =>
      'Hakuna aliye na alama thabiti hapa bado. Cheza michezo ya alama uwe wa kwanza.';

  @override
  String get tooEarly => 'Rudi dakika 10 kabla ya wakati';

  @override
  String get sponsorLink => 'Tovuti (si lazima)';

  @override
  String get sponsorLinkBad =>
      'Andika anwani kamili ya tovuti. Inaanza na https://';

  @override
  String get sponsorWaiting =>
      'Mdhamini anasubiri kuidhinishwa. Wachezaji hawamwoni bado.';

  @override
  String sponsorRefused(String why) {
    return 'Mdhamini amekataliwa: $why. Ada imerudi kwenye pochi yako.';
  }

  @override
  String sponsorNumbers(String seen, String tapped) {
    return 'Ameonwa na wachezaji $seen, amefunguliwa na $tapped';
  }

  @override
  String get lsCapture3 =>
      'Kipande husogea mbele tu, lakini kinaweza kula hata nyuma. Kula kipande kilicho nyuma ya kipande chako.';

  @override
  String get lsMoveStraight =>
      'Vipande husogea mraba mmoja moja kwa moja mbele au pembeni. Gusa kipande chako, kisha gusa nukta.';

  @override
  String get lsCaptureForward =>
      'Katika mchezo huu kipande hula mbele tu. Hakiwezi kula kipande kilicho nyuma yake. Kula kipande kilicho mbele.';

  @override
  String get lsCaptureSide =>
      'Kipande kinaweza kula pembeni pia, lakini kamwe si nyuma. Kula kipande kilicho kando ya kipande chako.';

  @override
  String get lsCapture8 =>
      'Katika mchezo huu vipande hula pia kwa mstari ulionyooka: mbele, nyuma na pembeni. Ruka moja kwa moja juu ya kipande.';

  @override
  String get lsCaptureNoKing =>
      'Katika mchezo huu kipande cha kawaida hakiruhusiwi kula mfalme. Acha mfalme, kula kipande cha kawaida.';

  @override
  String get lsChoiceTitle => 'Kula kupi?';

  @override
  String get lsChoiceFree =>
      'Katika mchezo huu unachagua kula kokote, hata kudogo. Hapa kukubwa ni bora: kula viwili.';

  @override
  String get lsMostRule =>
      'Katika mchezo huu lazima ule vipande vingi kadiri uwezavyo. Tafuta kula kunakochukua viwili.';

  @override
  String get lsMostKings =>
      'Ikiwa kula kuwili ni sawa kwa idadi, lazima uchague kunakochukua wafalme wengi zaidi. Kula mfalme.';

  @override
  String get lsKingFirst =>
      'Ikiwa kula kuwili ni sawa kwa idadi, lazima ule kwa mfalme, si kwa kipande cha kawaida. Tumia mfalme wako.';

  @override
  String get lsHighestValue =>
      'Lazima uchukue thamani kubwa zaidi. Mfalme ana thamani kidogo chini ya vipande viwili. Acha mfalme, kula vipande viwili.';

  @override
  String get lsKingShort =>
      'Katika mchezo huu mfalme husogea mraba mmoja tu kwa wakati, mbele au nyuma. Rudisha mfalme wako kwenye mraba ulioonyeshwa.';

  @override
  String get lsFlyRule =>
      'Katika mchezo huu wafalme huruka: husogea miraba mingi na kula kutoka mbali. Kula!';

  @override
  String get lsPromoStop =>
      'Kipande kikifika safu ya mwisho kinakuwa mfalme, na hatua inaishia hapo. Kula upate mfalme wako.';

  @override
  String get lsPromoAsMan =>
      'Kipande kinachopita tu safu ya mwisho wakati wa kula hubaki kipande cha kawaida. Kula vyote viwili uone.';

  @override
  String get lsPromoAsKing =>
      'Kipande kikifika safu ya mwisho wakati wa kula kinakuwa mfalme papo hapo, na kinaendelea kama mfalme. Kula vyote viwili.';

  @override
  String get errInviteTaken => 'Mtu mwingine anatumia kiungo hiki sasa.';

  @override
  String get watchNoGame => 'Mchezo huu umeisha, au hauruhusu watazamaji.';

  @override
  String get watchFull => 'Watazamaji wa mchezo huu ni wengi mno.';

  @override
  String get watchClosed => 'Wachezaji wamefunga mchezo huu kwa watazamaji.';

  @override
  String letWatchAsks(String name) {
    return '$name anataka kuruhusu watu kutazama mchezo huu.';
  }

  @override
  String letWatchWaiting(String name) {
    return 'Tunasubiri $name akubali.';
  }

  @override
  String get letWatch => 'Ruhusu watu kutazama mchezo huu';

  @override
  String get letWatchSub =>
      'Wachezaji wote wawili lazima wakubali, na mmoja anaweza kusitisha wakati wowote. Watazamaji hawasomi gumzo lenu wala hawawezi kuwaandikia.';

  @override
  String get letWatchTour =>
      'Michezo ya mashindano iko wazi kwa kila mtu kutazama.';

  @override
  String get nextWhite => 'Mchezo ujao utacheza nyeupe.';

  @override
  String get nextBlack => 'Mchezo ujao utacheza nyeusi.';

  @override
  String get coloursSwap =>
      'Hii ni kwa mchezo wa kwanza. Mkicheza tena, mnabadilishana rangi.';

  @override
  String scoreIs(String points) {
    return 'Alama $points';
  }

  @override
  String get watchChat => 'Gumzo la watazamaji. Wachezaji hawalioni.';

  @override
  String get setWatch => 'Ruhusu watu kutazama michezo yangu';

  @override
  String get setWatchSub =>
      'Kwa michezo dhidi ya wapinzani wapya. Mchezo na rafiki hubaki wa siri hadi nyote mkubali. Kitufe cha jicho huufunga wakati wowote.';

  @override
  String inviteLeft(String name) {
    return '$name alifungua kiungo chako, lakini sasa hayupo. Mchezo utaanza mkiwa hapa wote wawili.';
  }

  @override
  String inviteWait(String name) {
    return 'Tunasubiri $name. Mchezo utaanza wenyewe.';
  }

  @override
  String get inviteStays =>
      'Unaweza kuacha ukurasa huu au kufunga programu. Kiungo kinafanya kazi saa 24, na tutakuonyesha rafiki yako akifika.';

  @override
  String get inviteCancel => 'Futa kiungo hiki';

  @override
  String inviteHere(String name) {
    return '$name yuko hapa. Gusa ucheze!';
  }

  @override
  String get inviteYours => 'Kiungo chako cha mwaliko kiko wazi';

  @override
  String get liveTitle => 'Michezo ya moja kwa moja';

  @override
  String get livePlaying => 'Inachezwa sasa';

  @override
  String get liveNone => 'Hakuna michezo iliyo wazi sasa hivi';

  @override
  String get liveNoneSub =>
      'Mchezo huonekana hapa wachezaji wote wawili wakiruhusu watazamaji. Michezo ya mashindano iko hapa daima.';

  @override
  String watchersN(int n) {
    return '$n wanatazama';
  }

  @override
  String get watchLink => 'Nakili kiungo cha kutazama';

  @override
  String get profile => 'Wasifu';

  @override
  String get player => 'Mchezaji';

  @override
  String get myPage => 'Ukurasa wangu wa umma';

  @override
  String get myPageSub => 'Wachezaji wengine wanachokiona kukuhusu';

  @override
  String get profilePicture => 'Picha ya wasifu';

  @override
  String get choosePicture => 'Chagua picha';

  @override
  String get removePicture => 'Ondoa picha yangu';

  @override
  String get pictureRules =>
      'Kila mtu anaweza kuona picha yako. Hakuna uchi, chuki, wala picha ya mtu mwingine.';

  @override
  String get pictureHint => 'Sogeza picha. Tumia vidole viwili kukuza.';

  @override
  String get pictureSaved => 'Picha yako imehifadhiwa.';

  @override
  String get pictureBad =>
      'Hatuwezi kusoma faili hii. Chagua picha ya JPG au PNG.';

  @override
  String get pictureWait =>
      'Picha yako ya mwisho ilivunja kanuni na iliondolewa. Unaweza kuweka mpya baada ya siku 30.';

  @override
  String get friendsRowSub => 'Maombi, michezo iliyopangwa na waliozuiwa';

  @override
  String get security => 'Kuingia na usalama';

  @override
  String get changeEmail => 'Badilisha barua pepe';

  @override
  String get changePassword => 'Badilisha nenosiri';

  @override
  String get setPassword => 'Chagua nenosiri';

  @override
  String get signOutOthers => 'Toka kwenye vifaa vingine vyote';

  @override
  String get othersOut => 'Vifaa vingine vyote vimetolewa.';

  @override
  String get currentPassword => 'Nenosiri lako la sasa';

  @override
  String get newPassword => 'Nenosiri jipya';

  @override
  String get newPasswordWhy =>
      'Umeingia. Sasa chagua nenosiri jipya ili uweze kurudi wakati mwingine.';

  @override
  String get passwordChanged =>
      'Nenosiri lako limehifadhiwa. Vifaa vingine vimetolewa.';

  @override
  String get wrongPassword => 'Hilo si nenosiri lako la sasa. Jaribu tena.';

  @override
  String get newEmail => 'Barua pepe mpya';

  @override
  String emailChanged(String address) {
    return 'Barua pepe yako sasa ni $address.';
  }

  @override
  String emailSent(String address) {
    return 'Tumetuma barua pepe kwa $address. Fungua kiungo kilichomo kumaliza. Kiungo kinaweza pia kufika kwenye anwani yako ya zamani.';
  }

  @override
  String get leaveTitle => 'Kuondoka';

  @override
  String get switchOff => 'Zima akaunti yangu';

  @override
  String get switchOffSub => 'Pumzika kidogo. Hakuna kinachofutwa.';

  @override
  String get switchOffNow => 'Zima sasa';

  @override
  String get switchedOff =>
      'Akaunti yako imezimwa. Ingia wakati wowote kurudi.';

  @override
  String get offStep1 => 'Hakuna anayeweza kukupata';

  @override
  String get offStep1Sub =>
      'Ukurasa, picha na viwango vyako vinafichwa. Michezo iliyopangwa inafutwa.';

  @override
  String get offStep2 => 'Kila kitu kinahifadhiwa';

  @override
  String get offStep2Sub =>
      'Michezo, marafiki, viwango na pesa zako zinabaki kwenye akaunti yako.';

  @override
  String get offStep3 => 'Rudi wakati wowote';

  @override
  String get offStep3Sub =>
      'Utatolewa sasa. Ingia tena na uguse kitufe kimoja.';

  @override
  String get isOff =>
      'Akaunti yako imezimwa. Hakuna anayekuona. Unataka kucheza tena?';

  @override
  String get switchOn => 'Washa akaunti yangu';

  @override
  String get deleteOwner =>
      'Akaunti hii inaendesha Licheckers, kwa hiyo haiwezi kufutwa.';

  @override
  String get playerGone => 'Mchezaji huyu hayupo sasa.';

  @override
  String memberSince(String date) {
    return 'Yuko hapa tangu $date';
  }

  @override
  String get gamesWon => 'Ameshinda';

  @override
  String get gamesDrawn => 'Sare';

  @override
  String get gamesLost => 'Ameshindwa';

  @override
  String get isFriend => 'Ninyi ni marafiki';

  @override
  String get done => 'Imekamilika.';

  @override
  String get reportPicture => 'Ripoti picha hii';

  @override
  String get reportName => 'Ripoti jina hili';

  @override
  String get reportSent => 'Asante. Mtu ataliangalia.';

  @override
  String get olderGames => 'Michezo ya zamani zaidi';

  @override
  String get onlineGamesFailed =>
      'Hatukuweza kupakia michezo yako ya mtandaoni. Angalia intaneti yako.';

  @override
  String get viewPlaces => 'Mahali';

  @override
  String get choosePlace =>
      'Unataka kucheza wapi? Ubao, kete, mwanga na sauti huja na mahali.';

  @override
  String get place_bench => 'Benchi la kijijini';

  @override
  String get place_stage => 'Kituo cha bodaboda';

  @override
  String get place_veranda => 'Baraza usiku';

  @override
  String get place_desk => 'Meza ya kusomea';

  @override
  String get tourLate => 'Bado unaweza kuingia hadi nusu ya muda ipite.';

  @override
  String get tourGone => 'Mashindano haya hayapo.';

  @override
  String get tourLoadError =>
      'Hatukuweza kupakia mashindano. Angalia intaneti yako.';

  @override
  String get tourCalledOff =>
      'Mashindano haya hayakufanyika. Wachezaji walikuwa wachache, au mwandaaji aliyafuta. Ada zote za kuingia zimerudishwa.';

  @override
  String get tourInBefore =>
      'Umeingia. Uwe ndani ya programu wakati wa kuanza: michezo yako inafunguka yenyewe.';

  @override
  String get tourStarting => 'Yanaanza hivi punde…';

  @override
  String get tourReady => 'Uko tayari. Mchezo wako ujao utafunguka wenyewe.';

  @override
  String get tourPlaying => 'Mchezo wako unaendelea sasa.';

  @override
  String get tourOpenGame => 'Fungua mchezo wangu';

  @override
  String get tourBreak => 'Pumzika';

  @override
  String get tourOnBreak => 'Uko mapumzikoni. Hupati mchezo mpya hadi urudi.';

  @override
  String get tourBack => 'Nimerudi, nipe mchezo';

  @override
  String tourPlace(int n) {
    return 'Umemaliza nafasi ya $n';
  }

  @override
  String get tourFinalTable => 'Jedwali la mwisho';

  @override
  String tourWho(int n) {
    return 'Wachezaji walioingia ($n)';
  }

  @override
  String tourRound(int n, int m) {
    return 'Raundi $n kati ya $m';
  }

  @override
  String get tourCancel => 'Futa mashindano';

  @override
  String get tourCancelAsk =>
      'Kila mtu anarudishiwa ada yake na kupata ujumbe. Huwezi kurudisha hatua hii.';

  @override
  String get tourCancelled => 'Mashindano yamefutwa.';

  @override
  String get tourLeft => 'Umetoka kwenye mashindano.';

  @override
  String get tourLeave => 'Toka kwenye mashindano';

  @override
  String get tourNone =>
      'Hakuna mashindano sasa. Unda moja na ushiriki kiungo chake.';

  @override
  String get tourOver => 'Mashindano yaliyoisha';

  @override
  String get tourNoPrize =>
      'Hakuna zawadi ya pesa. Mnacheza kwa nafasi ya kwanza.';

  @override
  String get tourReturn => 'Rudi kwenye mashindano';

  @override
  String get tourShut => 'Huwezi tena kuingia kwenye mashindano haya.';

  @override
  String get voiceHow => 'Unataka kuzungumza vipi?';

  @override
  String get voiceHoldLive => 'Shikilia kuzungumza, moja kwa moja';

  @override
  String voiceHoldLiveSub(String name) {
    return '$name anakusikia papo hapo unaposhikilia kitufe. Achia ili kujinyamazisha. Takriban MB 0.5 kwa kila dakika.';
  }

  @override
  String get voiceRadio => 'Simu ya redio';

  @override
  String voiceRadioSub(String name) {
    return 'Shikilia na uzungumze, hadi sekunde 15. $name anasikia baada ya kuachia. Nzuri kwa mtandao wa polepole. Takriban MB 0.3 kwa kila dakika.';
  }

  @override
  String get voiceOpen => 'Mazungumzo ya wazi';

  @override
  String get voiceOpenSub =>
      'Maikrofoni yako inabaki wazi, kama simu. Gusa kuinyamazisha. Inajizima ukitoka kwenye programu. Takriban MB 0.5 kwa kila dakika unayozungumza.';

  @override
  String get voiceLive => 'Uko hewani. Achia kunyamaza.';

  @override
  String get voiceWait => 'Subiri kidogo…';

  @override
  String get voiceMuted => 'Umenyamazishwa. Gusa kuzungumza';

  @override
  String get voiceMicOn => 'Maikrofoni iko wazi. Gusa kunyamazisha';

  @override
  String voiceHear(String name) {
    return 'Msikie $name';
  }

  @override
  String get voiceHearSub =>
      'Zima ili kumnyamazisha mchezaji mwingine. Bado anaweza kukusikia.';

  @override
  String voiceNoLive(String name) {
    return 'Programu ya $name bado haiwezi kucheza sauti ya moja kwa moja. Tumia simu ya redio.';
  }

  @override
  String get voiceFull =>
      'Watu wengi wanazungumza moja kwa moja sasa. Tumia simu ya redio kwa dakika moja.';

  @override
  String get adPlain => 'Shindano la kawaida';

  @override
  String get adPlainSub => 'Mwonekano wa kawaida wa Licheckers.';

  @override
  String get adWith => 'Shindano lenye tangazo';

  @override
  String adWithSub(String price) {
    return 'Chapa yako kwenye ukurasa wa shindano na katika kila mchezo. Kuanzia $price.';
  }

  @override
  String get adDesign => 'Buni mwonekano';

  @override
  String get adTryFree =>
      'Jaribu kila mwonekano bure. Unalipa tu unapounda shindano.';

  @override
  String get adOne => 'Chapa moja';

  @override
  String get adTwo => 'Chapa mbili';

  @override
  String adTwoSub(String price) {
    return 'Kila chapa inalipa $price na ina upande wake wa kete.';
  }

  @override
  String get adBrand1 => 'Chapa 1 (kete nyeupe)';

  @override
  String get adBrand2 => 'Chapa 2 (kete nyeusi)';

  @override
  String get adBrand => 'Chapa yako';

  @override
  String get adName => 'Jina la chapa';

  @override
  String get adPicture => 'Nembo au picha';

  @override
  String get adPictureSub =>
      'PNG, JPG au WebP, chini ya MB 2. Mtu huikagua kabla wachezaji hawajaiona.';

  @override
  String get adColour => 'Rangi ya shindano';

  @override
  String get adPieces => 'Kwenye kete';

  @override
  String get adNothing => 'Hakuna';

  @override
  String get adWords => 'Maneno';

  @override
  String get adLogo => 'Nembo';

  @override
  String get adWordsOn => 'Maneno kwenye kete';

  @override
  String get adTwoWords => 'Maneno tofauti kwenye kete nyeusi';

  @override
  String get adDarkWords => 'Maneno kwenye kete nyeusi';

  @override
  String get adFits => 'Inatosha vizuri.';

  @override
  String get adSmall =>
      'Inatosha, lakini ni ndogo. Maneno mafupi husomeka kwa urahisi.';

  @override
  String get adTooSmall =>
      'Ni refu mno kusomeka kwenye simu. Tumia herufi chache.';

  @override
  String get adLogoOk =>
      'Nembo yako inachapwa kwa rangi moja, hivyo inaonekana wazi pande zote.';

  @override
  String get adLogoNeeds => 'Kwanza ongeza nembo au picha.';

  @override
  String get adLogoNo =>
      'Picha hii haionekani wazi kwenye kete ndogo, hivyo maneno yako yanatumika. Nembo rahisi kwenye mandhari tupu ni bora zaidi.';

  @override
  String get adPieceColours => 'Rangi za kete';

  @override
  String get adClassic => 'Za kawaida';

  @override
  String get adBrandColours => 'Rangi za chapa';

  @override
  String get adOwn => 'Zangu';

  @override
  String get adLight => 'Upande mweupe';

  @override
  String get adDark => 'Upande mweusi';

  @override
  String get adMoved =>
      'Tunabadilisha rangi kidogo ili mtu asichanganye pande mbili.';

  @override
  String get adWall => 'Picha nyuma ya kurasa';

  @override
  String get adWallSub => 'Laini na tulivu. Haigusi ubao kamwe.';

  @override
  String get adWallOther => 'Tumia picha nyingine';

  @override
  String get adBoard => 'Ubao kwa wote';

  @override
  String get adPage => 'Ukurasa';

  @override
  String get adGame => 'Mchezo';

  @override
  String get adSee => 'Je, watu wanaona mchezo?';

  @override
  String get adcText => 'Maandishi na vitufe';

  @override
  String get adcLight => 'Kete nyeupe kwenye ubao';

  @override
  String get adcDark => 'Kete nyeusi kwenye ubao';

  @override
  String get adcSides => 'Pande mbili zinatofautiana';

  @override
  String get adcCalm => 'Mandhari tulivu';

  @override
  String get adNotReady => 'Tangazo halijakamilika. Lifungue ulirekebishe.';

  @override
  String get adNeedName => 'Andika jina la chapa.';

  @override
  String get adNeedWords => 'Andika maneno ya kete.';

  @override
  String get adUse => 'Tumia mwonekano huu';

  @override
  String adCost(String price) {
    return 'Tangazo: $price';
  }

  @override
  String get adRules =>
      'Mmiliki wa Licheckers hukagua tangazo kabla wachezaji hawajaliona. Likikataliwa, pesa za tangazo hurudi kwenye pochi yako. Shindano likighairiwa baada ya tangazo kukubaliwa, pesa za tangazo hazirudi.';

  @override
  String adInfo(String theme, String pieces, String wall) {
    return 'Tangazo hubadilisha mwonekano wa shindano hili tu. Hakuna madirisha ibukizi, video wala sauti, na hakuna kinachofunika ubao au saa. Nje ya shindano programu ni ya kawaida.\n\nUtepe na rangi: $theme kwa kila chapa.\nManeno, nembo au rangi kwenye kete: $pieces kwa kila chapa.\nPicha nyuma ya kurasa: $wall.\n\nShindano lazima lianze angalau saa 6 kuanzia sasa, ili mtu akague tangazo.';
  }

  @override
  String adAdds(String price) {
    return '+ $price';
  }

  @override
  String get devices => 'Vifaa vyako';

  @override
  String get devicesSub => 'Ona nani ameingia. Ondoa simu uliyopoteza.';

  @override
  String get deviceHere => 'Kifaa hiki';

  @override
  String deviceSeen(String when) {
    return 'Ilitumika mwisho: $when';
  }

  @override
  String get deviceApp => 'Programu ya Licheckers';

  @override
  String get deviceUnknown => 'Kifaa kisichojulikana';

  @override
  String get eventsTitle => 'Kilichobadilika';

  @override
  String get eventPassword => 'Nenosiri limebadilishwa';

  @override
  String get eventPayout => 'Namba ya zawadi imebadilishwa';

  @override
  String get eventsWhy =>
      'Si wewe? Ondoa vifaa vingine na uchague nenosiri jipya.';

  @override
  String get proveTitle => 'Je, ni wewe?';

  @override
  String get proveWhy =>
      'Hili ni muhimu. Thibitisha tena kuwa hii ni akaunti yako.';

  @override
  String get proveBack => 'Asante. Sasa fanya tena.';

  @override
  String proveOther(String email) {
    return 'Hiyo ni akaunti nyingine ya Google. Ingia kwa $email.';
  }

  @override
  String get signInPassword => 'Nina nenosiri';

  @override
  String get newWithGoogle =>
      'Mgeni hapa? Gusa mara moja na Google kupata akaunti.';

  @override
  String get leakedPassword =>
      'Wezi wanajua nenosiri hili: liko kwenye orodha ya wazi. Chagua lingine.';

  @override
  String get samePassword => 'Hili tayari ni nenosiri lako. Chagua jipya.';

  @override
  String get wrongSignIn => 'Barua pepe au nenosiri si sahihi.';

  @override
  String get seatHere => 'Yupo';

  @override
  String get seatNotYet => 'Bado hajafika';

  @override
  String get yourFriend => 'Rafiki yako';

  @override
  String get ownLink =>
      'Umefungua kiungo chako mwenyewe. Rafiki yako ndiye anapaswa kukifungua, kwenye simu yake, kwa akaunti yake au kama mgeni.';
}
