// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ganda Luganda (`lg`).
class LLg extends L {
  LLg([String locale = 'lg']) : super(locale);

  @override
  String get appTitle => 'Licheckers';

  @override
  String get navPlay => 'Zannya';

  @override
  String get navTournaments => 'Empaka';

  @override
  String get navLearn => 'Yiga';

  @override
  String get navSettings => 'Ensengeka';

  @override
  String get infoTooltip => 'Kino kye ki?';

  @override
  String get gotIt => 'Ntegedde';

  @override
  String get cancel => 'Sazaamu';

  @override
  String get back => 'Ddayo';

  @override
  String get create => 'Tondawo';

  @override
  String get add => 'Gattako';

  @override
  String get remove => 'Ggyawo';

  @override
  String get join => 'Weegatte';

  @override
  String get white => 'Ebyeru';

  @override
  String get black => 'Ebiddugavu';

  @override
  String get you => 'Ggwe';

  @override
  String get free => 'Bwereere';

  @override
  String get none => 'Tewali';

  @override
  String get all => 'Byonna';

  @override
  String get variant_english => 'Olungereza (Amerika)';

  @override
  String get variant_international => 'Ensi yonna';

  @override
  String get variant_brazilian => 'Brazil';

  @override
  String get variant_russian => 'Russia';

  @override
  String get variant_italian => 'Italy';

  @override
  String get variant_spanish => 'Spain';

  @override
  String get variant_turkish => 'Turkey (Dama)';

  @override
  String get variant_frisian => 'Frisia';

  @override
  String get variant_canadian => 'Canada';

  @override
  String get tagFlyingKings => 'bakabaka ababuuka';

  @override
  String get tagShortKings => 'bakabaka ab\'ekifo kimu';

  @override
  String get tagStraightMoves => 'okutambula obutereevu';

  @override
  String get tagCaptures8 => 'okulya mu njuyi 8';

  @override
  String get tagMenNoKings => 'obuyinja tebulya bakabaka';

  @override
  String get tagFreeChoice => 'olonda bw\'olya';

  @override
  String get tagMenForward => 'obuyinja bulya mu maaso kyokka';

  @override
  String get tagMustTakeMost => 'olina okulya ebisinga obungi';

  @override
  String get howToPlay => 'Engeri y\'okuzannya';

  @override
  String ruleBoardDiag(int size, int count) {
    return 'Olubaawo: ${size}x$size. Buli muzannyi atandika n\'obuyinja $count ku bifo ebiddugavu.';
  }

  @override
  String ruleBoardAll(int size, int count) {
    return 'Olubaawo: ${size}x$size. Buli muzannyi atandika n\'obuyinja $count, era buli kifo kikozesebwa.';
  }

  @override
  String get ruleWhiteFirst => 'Ebyeru bye bitandika.';

  @override
  String get ruleBlackFirst => 'Ebiddugavu bye bitandika.';

  @override
  String get ruleMenMoveDiag =>
      'Akayinja katambula ekifo kimu mu maaso nga kakyamye.';

  @override
  String get ruleMenMoveStraight =>
      'Akayinja katambula ekifo kimu obutereevu mu maaso oba ku mabbali.';

  @override
  String get ruleMenCapture8 =>
      'Obuyinja bulya mu njuyi zonna 8: nga bukyamye n\'obutereevu.';

  @override
  String get ruleMenCaptureStraight =>
      'Obuyinja bulya nga bubuuka obutereevu mu maaso oba ku mabbali.';

  @override
  String get ruleMenCaptureBoth => 'Obuyinja bulya mu maaso n\'emabega.';

  @override
  String get ruleMenCaptureForward => 'Obuyinja bulya mu maaso kyokka.';

  @override
  String get ruleMenNoKings => 'Akayinja tekakkirizibwa kulya kabaka.';

  @override
  String get ruleKingsFlyDiag =>
      'Bakabaka babuuka: basobola okutambula ebifo ebyereere byonna nga bakyamye, era basobola okulya nga bali wala.';

  @override
  String get ruleKingsFlyStraight =>
      'Bakabaka babuuka: basobola okutambula ebifo ebyereere byonna obutereevu, era basobola okulya nga bali wala.';

  @override
  String get ruleKingsShort => 'Kabaka atambula ekifo kimu mu kukyama kwonna.';

  @override
  String get ruleMustCapture =>
      'Bw\'oba osobola okulya, olina okulya. Okulya okw\'omuddiring\'anwa kulina okuggwa.';

  @override
  String get rulePriorityNone =>
      'Bwe wabaawo engeri nnyingi ez\'okulya, ggwe olonda.';

  @override
  String get rulePriorityMax => 'Olina okulonda engeri erya ebisinga obungi.';

  @override
  String get rulePrioritySpanish =>
      'Olina okulya ebisinga obungi. Bwe byenkana, engeri erimu bakabaka abasinga.';

  @override
  String get rulePriorityItalian =>
      'Olina okulya ebisinga obungi. Bwe byenkana: lya ne kabaka, oluvannyuma lya bakabaka abasinga, oluvannyuma engeri esooka okusanga kabaka.';

  @override
  String get rulePriorityFrisian =>
      'Olina okulya ekisinga omuwendo (kabaka abalibwa katono wansi w\'obuyinja bubiri). Bwe byenkana, kabaka y\'alya.';

  @override
  String get ruleRemoveAsJumped =>
      'Akayinja akaliiddwa kava ku lubaawo amangu ddala nga kabuukiddwa.';

  @override
  String get ruleRemoveAfter =>
      'Obuyinja obuliiddwa buggyibwawo wamu oluvannyuma lw\'okutambula. Okutuusa olwo buziyiza ekkubo era tebuyinza kubuukibwa mirundi ebiri.';

  @override
  String get ruleNoTurnBack =>
      'Mu kulya okumu tosobola kudda mabega diguli 180.';

  @override
  String get rulePromoStop =>
      'Akayinja akatuuka ku lunyiriri olusembayo kafuuka kabaka era okutambula kukoma.';

  @override
  String get rulePromoAsMan =>
      'Akayinja kafuuka kabaka singa okutambula kwako KUKOMA ku lunyiriri olusembayo. Bwe kaluyitamu bw\'oba olya, kasigala kayinja.';

  @override
  String get rulePromoAsKing =>
      'Akayinja akatuuka ku lunyiriri olusembayo ng\'olya kafuuka kabaka amangu ago era ne kagenda mu maaso okulya nga kabaka.';

  @override
  String ruleKingLimit(int n) {
    return 'Kabaka y\'omu asobola okutambula emirundi $n gyokka omuddiring\'anwa nga talya, bw\'oba okyalina obuyinja.';
  }

  @override
  String get ruleLose =>
      'Owangulwa bw\'oba tokyalina buyinja oba tokyalina kutambula kukkirizibwa.';

  @override
  String ruleDraw(int n) {
    return 'Amaliri: embeera y\'emu emirundi esatu, oba okutambula $n buli omu awatali kulya wadde okutambuza akayinja.';
  }

  @override
  String get sectionGame => 'Omuzannyo';

  @override
  String get variantsInfoTitle => 'Ebika';

  @override
  String get variantsInfoText =>
      'Omuzannyo guno guzannyibwa n\'amateeka ag\'enjawulo mu nsi yonna. Londa kimu wano. Ggulawo Yiga osome amateeka ga buli muzannyo.';

  @override
  String get opponent => 'Omuvuganya';

  @override
  String get computer => 'Kompyuta';

  @override
  String get twoPlayers => 'Abazannyi babiri';

  @override
  String get botLevelsTitle => 'Emitendera gya kompyuta';

  @override
  String get botLevelsText =>
      'Waliwo abazannyi ba kompyuta 18. Omutendera 1 guzannya kumpi nga tegulowooza. Emitendera egya waggulu girowooza ennyo mu maaso era gikola ensobi ntono. Egya waggulu ennyo girowooza okumala sekonda ntono.';

  @override
  String levelN(int n) {
    return 'Omutendera $n';
  }

  @override
  String get passDevice => 'Wa munno essimu buli lw\'omala okutambula.';

  @override
  String get yourColour => 'Langi yo';

  @override
  String get startGame => 'Tandika omuzannyo';

  @override
  String get bot1 => 'Atambula nga tategese era ayagala okuwaayo obuyinja.';

  @override
  String get bot2 =>
      'Ali wano kunyumirwa bunyumirwa. Atera okugwa mu mitego gyo.';

  @override
  String get bot3 => 'Ayiga ebisookerwako. Amanyi nti okulya kirungi.';

  @override
  String get bot4 => 'Omuzannyi owa bulijjo. Munywevu naye amanyiddwa.';

  @override
  String get bot5 =>
      'Atandika okunoonya okulya emirundi ebiri n\'okufuga wakati.';

  @override
  String get bot6 => 'Yeegendereza nnyo. Ayagala okukuuma obuyinja emabega.';

  @override
  String get bot7 => 'Alumba nnyo. Ayagala okuwaanyisiganya.';

  @override
  String get bot8 => 'Omuzannyi owa bulijjo mu kiraabu.';

  @override
  String get bot9 => 'Asoma amateeka n\'enkola. Mukugu nnyo ku nkomerero.';

  @override
  String get bot10 => 'Nnantameggwa w\'ekitundu. Akola ensobi ntono nnyo.';

  @override
  String get bot11 => 'Alaba wala mu nkola. Ajja kukwata kabaka wo mangu.';

  @override
  String get bot12 => 'Alaba wala nnyo. Afuga entambula y\'omuzannyo.';

  @override
  String get bot13 => 'Amaanyi ag\'eggwanga lyonna. Kizibu nnyo okumuwangula.';

  @override
  String get bot14 =>
      'Ateeka obuyinja ng\'omukugu w\'ensi yonna. Buli kutambula kulina ekigendererwa.';

  @override
  String get bot15 => 'Ategeera enkola ng\'ekyuma. Takyuka.';

  @override
  String get bot16 => 'Wa maanyi nnyo. Abonereza ensobi entono ennyo.';

  @override
  String get bot17 => 'Abala nga kompyuta ennene ennyo.';

  @override
  String get bot18 =>
      'Kompyuta esinga amaanyi wano: erowooza nga bwe kisoboka mu budde.';

  @override
  String get noGame => 'Tewali muzannyo';

  @override
  String get moves => 'Entambula';

  @override
  String get mustCapture => 'Olina okulya';

  @override
  String isThinking(String name) {
    return '$name alowooza…';
  }

  @override
  String toMove(String name) {
    return 'Kati $name';
  }

  @override
  String drawBecause(String reason) {
    return 'Amaliri · $reason';
  }

  @override
  String wonBecause(String name, String reason) {
    return '$name awangudde · $reason';
  }

  @override
  String get reasonResign => 'okwewaayo';

  @override
  String get reasonNoMoves => 'tewali kutambula kukkirizibwa';

  @override
  String get reasonRepetition => 'embeera y\'emu emirundi esatu';

  @override
  String reasonNoProgress(int n) {
    return 'okutambula $n buli omu awatali nkulaakulana';
  }

  @override
  String get undo => 'Ddamu emabega';

  @override
  String get playAgain => 'Zannya nate';

  @override
  String get resign => 'Weewaayo';

  @override
  String get resignQ => 'Weewaayo mu muzannyo guno?';

  @override
  String get resignBody => 'Omuvuganya wo ajja kuwangula.';

  @override
  String get keepPlaying => 'Weeyongere okuzannya';

  @override
  String get noMovesYet => 'Tewannabaawo kutambula';

  @override
  String get language => 'Olulimi';

  @override
  String get languagePhone => 'Olulimi lw\'essimu';

  @override
  String get translationNote =>
      'Okuvvuunula kuno kupya. Ebigambo ebimu byetaaga okukeberebwa omuntu ayogera olulimi luno.';

  @override
  String get display => 'Endabika';

  @override
  String get themeSystem => 'Nga essimu';

  @override
  String get themeLight => 'Ekitangaala';

  @override
  String get themeDark => 'Ekizikiza';

  @override
  String get textSize => 'Obunene bw\'ebigambo';

  @override
  String get showInfo => 'Laga obutambi bw\'okunnyonnyola';

  @override
  String get showInfoSub => 'Obutambi obutono (i) obunnyonnyola ebintu';

  @override
  String get boardAndPieces => 'Olubaawo n\'obuyinja';

  @override
  String get yourLookTitle => 'Ku ssirini yo yokka';

  @override
  String get yourLookText =>
      'By\'olonda bikyusa ssirini yo yokka. Mu muzannyo ku mukutu, omuvuganya wo asigala n\'olubaawo lwe n\'obuyinja bwe.';

  @override
  String get board => 'Olubaawo';

  @override
  String get pieces => 'Obuyinja';

  @override
  String get squareNumbers => 'Ennamba z\'ebifo';

  @override
  String get showLegal => 'Laga entambula ezikkirizibwa';

  @override
  String get showLegalSub =>
      'Obutonnyeze awali akayinja we kasobola okugenda, n\'enkulungo ku buyinja obulina okulya';

  @override
  String get pieceAnimation => 'Entambula y\'obuyinja';

  @override
  String get animOff => 'Ggyako';

  @override
  String get animFast => 'Mangu';

  @override
  String get animNormal => 'Bulijjo';

  @override
  String get animSlow => 'Mpola';

  @override
  String get rulesOfVariants => 'Amateeka ga buli kika';

  @override
  String get rulesOfVariantsSub =>
      'Engeri buli muzannyo ku 9 gye guzannyibwamu';

  @override
  String get installApp => 'Teeka app';

  @override
  String get installAppSub =>
      'Teeka Licheckers ku ssirini y\'awaka. Ekola nga tewali mukutu.';

  @override
  String get board_walnut => 'Omuti';

  @override
  String get board_forest => 'Ekibira';

  @override
  String get board_ocean => 'Ennyanja';

  @override
  String get board_midnight => 'Ttumbi';

  @override
  String get board_sunset => 'Akawungeezi';

  @override
  String get board_clear_green => 'Kiragala ekitangaavu';

  @override
  String get board_clear_brown => 'Kitaka ekitangaavu';

  @override
  String get board_clear_blue => 'Bbululu ekitangaavu';

  @override
  String get board_clear_red => 'Myufu ekitangaavu';

  @override
  String get board_contrast => 'Enjawulo ennene';

  @override
  String get piece_classic => 'Ez\'edda';

  @override
  String get piece_wood => 'Emiti';

  @override
  String get piece_glass => 'Endabirwamu';

  @override
  String get piece_ruby => 'Amasanga ne rubi';

  @override
  String get piece_flat => 'Ezibeeseteevu';

  @override
  String get installTitle => 'Teeka Licheckers';

  @override
  String get installBody =>
      'Eggulawo mangu, ekola nga tewali mukutu, tekyetaagisa dduuka lya apps.';

  @override
  String get installNow => 'Teeka';

  @override
  String get notNow => 'Si kati';

  @override
  String get installIosTitle => 'Gattako ku ssirini y\'awaka';

  @override
  String get installIosBody =>
      'Mu Safari, nyiga ku kaama ka Share, oluvannyuma “Add to Home Screen”.';

  @override
  String get installDone => 'Licheckers eteekeddwako.';

  @override
  String get clock_bullet => 'Bullet';

  @override
  String get clock_blitz => 'Blitz';

  @override
  String get clock_rapid => 'Mangu';

  @override
  String get clock_classic => 'Bulijjo';

  @override
  String startsIn(String time) {
    return 'Etandika mu $time';
  }

  @override
  String liveEndsIn(String time) {
    return 'Kaakati: eggwaako mu $time';
  }

  @override
  String get finished => 'Ewedde';

  @override
  String leftHM(int h, int m) {
    return 'ssaawa $h ddak $m';
  }

  @override
  String leftMS(int m, int s) {
    return 'ddak $m sek $s';
  }

  @override
  String durM(int m) {
    return 'eddakiika $m';
  }

  @override
  String durH(int h) {
    return 'essaawa $h';
  }

  @override
  String durHM(int h, int m) {
    return 'essaawa $h eddakiika $m';
  }

  @override
  String place(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {'other': 'ow\'$n'});
    return '$_temp0';
  }

  @override
  String get arena => 'Arena';

  @override
  String get swiss => 'Swiss';

  @override
  String get createTournament => 'Tondawo empaka';

  @override
  String get clockTypesText =>
      'Bullet: eddakiika 1 okutuuka 2 buli omu, mangu nnyo.\nBlitz: eddakiika 3 okutuuka 5 buli omu.\nMangu: eddakiika 10 okutuuka 15 buli omu.\nBulijjo: eddakiika 20 okutuuka 30 buli omu.\n\nEnnamba ey\'okubiri nga 3+2 kitegeeza nti sekonda 2 zeyongerwako buli lw\'otambula.';

  @override
  String get yours => 'Zizo';

  @override
  String get joinedTag => 'Weegasse';

  @override
  String presentedBy(String names) {
    return 'Ziretebwa $names';
  }

  @override
  String hostedBy(String host) {
    return 'Omutegesi: $host';
  }

  @override
  String get entry => 'Okuyingira';

  @override
  String get prizePool => 'Ebirabo byonna';

  @override
  String get players => 'Abazannyi';

  @override
  String get createTitle => 'Tondawo empaka';

  @override
  String get secAbout => '1. Ebikwata ku mpaka';

  @override
  String get tournamentName => 'Erinnya ly\'empaka';

  @override
  String get secFormat => '2. Enkola';

  @override
  String get arenaInfo =>
      'Weegatte essaawa yonna nga tezinnaggwa. Zannya emizannyo mingi nga bw\'osobola. Okuwangula kuwa obubonero 3, amaliri 1, okuwangulwa 0. Alina obubonero obusinga ng\'essaawa eweddeko y\'awangula.\n\nKirungi ku bantu abangi, kubanga abantu basobola okujja nga bakeerewa.';

  @override
  String get swissInfo =>
      'Emirundi egimanyiddwa. Buli mulundi ozannya n\'omuntu alina obubonero obuliraanye obubwo. Buli muntu azannya buli mulundi. Alina obubonero obusinga ku nkomerero y\'awangula.\n\nKirungi ku mpaka entono enkulu (abazannyi nga 200). Oyinza okwegatta nga omulundi ogusooka tegunnatandika kyokka.';

  @override
  String get notEnoughRounds =>
      'Obudde tebumala mirundi 3. Wangaaza empaka oba essaawa yanguye.';

  @override
  String roundsFit(int n, int max) {
    return 'Emirundi: $n (okutuuka ku $max gisoboka)';
  }

  @override
  String get secClock => '3. Essaawa';

  @override
  String get clockTitle => 'Essaawa';

  @override
  String get clockInfo =>
      'Buli muzannyo gw\'empaka gulina essaawa, omuzannyi omugayaavu aleme okulwisa empaka zonna. Ennamba ey\'okubiri ze sekonda ezeyongerwako buli lw\'otambula.';

  @override
  String minutesPerPlayer(int n) {
    return 'Eddakiika buli muzannyi: $n';
  }

  @override
  String secondsAdded(int n) {
    return 'Sekonda ezeyongerwako buli kutambula: $n';
  }

  @override
  String longGame(String clock, int n) {
    return '$clock. Omuzannyo omuwanvu gutwala eddakiika nga $n.';
  }

  @override
  String get secWhen => '4. Ddi';

  @override
  String get whenTitle => 'Okutandika n\'obuwanvu';

  @override
  String get whenInfo =>
      'Empaka nnyimpi mu bugenderevu: eddakiika 30 okutuuka ku ssaawa 4. Abazannyi balaba essaawa ebala okutuuka ku kutandika, oluvannyuma okutuuka ku nkomerero. Tewaba mizannyo mipya mu ddakiika ezisembayo; egiriko gisobola okuggwa.';

  @override
  String get in1h => 'Mu ssaawa 1';

  @override
  String get in3h => 'Mu ssaawa 3';

  @override
  String get in8h => 'Mu ssaawa 8';

  @override
  String get pickDateTime => 'Londa olunaku n\'essaawa';

  @override
  String startsAt(String time) {
    return 'Etandika: $time';
  }

  @override
  String lengthIs(String d) {
    return 'Obuwanvu: $d';
  }

  @override
  String endsAt(String time) {
    return 'Eggwaako: $time';
  }

  @override
  String roundsFitIn(int n, String d) {
    return 'Emirundi nga $n gisoboka mu $d.';
  }

  @override
  String get secMoney => '5. Abazannyi ne ssente';

  @override
  String get moneyTitle => 'Engeri ssente gye zikolamu';

  @override
  String moneyInfo(int pct) {
    return 'Osiba ebirabo byonna ng\'otondawo empaka. Abazannyi basasula ssente z\'okuyingira. Abawanguzi basasulwa okuva mu birabo by\'osibye. Ssente z\'okuyingira zizo. Omukutu gutwala $pct% ku magoba go gokka (ssente z\'okuyingira ng\'oggyeeko ebirabo). Ssente z\'okuyingira bwe zitamala birabo, omukutu tegutwala kintu.\n\nEmpaka bwe zisazibwamu nga tezinnatandika, buli muntu addizibwa ssente ze. Bwe zimala okutandika, ssente ziba nsibe.';
  }

  @override
  String get minPlayers => 'Abazannyi abatono';

  @override
  String get maxPlayers => 'Abazannyi abangi';

  @override
  String get entryFee => 'Ssente z\'okuyingira';

  @override
  String get winnerSplit => 'Okugabana ebirabo';

  @override
  String get winnerSplitInfo =>
      'Engeri ebirabo gye bigabanyizibwamu mu bifo eby\'oku ntikko. Ebisigalawo biweebwa ow\'olubereberye.';

  @override
  String get split_winner => 'Omuwanguzi atwala byonna';

  @override
  String get split_top3 => 'Abasatu abasooka';

  @override
  String get split_top5 => 'Abataano abasooka';

  @override
  String get whatIf => 'Singa abazannyi bano beegatta?';

  @override
  String get whatIfTitle => 'Ssente zo, nga zibaliddwa';

  @override
  String get whatIfInfo =>
      'Seetula akasitudde olabe ky\'onoofuna. Omugabo gw\'omukutu guggyibwa ku magoba go gokka.';

  @override
  String get feesCollected => 'Ssente z\'okuyingira ezikungaanyiziddwa';

  @override
  String get poolYouLocked => 'Ebirabo by\'osibye';

  @override
  String platformShare(int pct) {
    return 'Omugabo gw\'omukutu ($pct% ku magoba)';
  }

  @override
  String get youEndWith => 'Osigaza';

  @override
  String breakEven(int n) {
    return 'Ssente zo zikomawo ng\'abazannyi $n. Wansi wa ekyo ofiirwa ekitundu ku birabo.';
  }

  @override
  String get secSponsor => '6. Obulango (si kya buwaze)';

  @override
  String get upload => 'Teekako';

  @override
  String get fromLink => 'Okuva ku link';

  @override
  String get linkTitle => 'Gattako ekifaananyi okuva ku link';

  @override
  String get linkHelp =>
      'Teeka endagiriro y\'ekifaananyi kyennyini (etera okukoma ku .png oba .jpg). Emikutu egimu giziyiza apps endala okukozesa ebifaananyi byabwe. Bwe kiba bwe kityo, wanula ekifaananyi okozese Teekako.';

  @override
  String somethingWrong(String error) {
    return 'Waliwo ekitagenze bulungi: $error';
  }

  @override
  String get secOptions => '7. Eby\'okulonda';

  @override
  String get allowVoice => 'Kkiriza okwogera n\'eddoboozi mu mizannyo';

  @override
  String get allowVoiceSub =>
      'Abazannyi basigala nga balonda okwogera oba nedda';

  @override
  String get watchDelay => 'Okulwisa okulaba kaakati';

  @override
  String get watchDelayTitle => 'Okulwisa okulaba';

  @override
  String get watchDelayInfo =>
      'Abantu abalala basobola okulaba emizannyo egy\'oku ntikko kaakati. Mu mpaka ez\'okusasulira balaba nga bali emabega sekonda ntono, waleme kubaawo abuulira muzannyi kutambula okusinga.';

  @override
  String seconds(int n) {
    return 'sek $n';
  }

  @override
  String moreProblems(String first, int n) {
    return '$first  (+$n endala)';
  }

  @override
  String get youPayNow => 'Osasula kati';

  @override
  String get lockAndCreate => 'Siba ebirabo otondewo';

  @override
  String get confirmTitle => 'Osibe ebirabo otondewo?';

  @override
  String confirmPay(String total) {
    return 'Osasula $total kati:';
  }

  @override
  String confirmPool(String amount) {
    return 'Ebirabo (bisibe): $amount';
  }

  @override
  String confirmFee(String amount) {
    return 'Ssente z\'okutondawo: $amount';
  }

  @override
  String get confirmRules =>
      'Empaka bwe zisazibwamu nga tezinnatandika, buli muzannyi addizibwa ssente z\'okuyingira era ebirabo byo bikudda. Bwe zimala okutandika, ebirabo bisigala nga bisibe okutuusa abawanguzi lwe basasulwa.';

  @override
  String get p_nameShort => 'Empaka ziwe erinnya (ennukuta 3 oba okusingawo).';

  @override
  String p_clockRange(String type) {
    return 'Essaawa eri bweru wa $type.';
  }

  @override
  String get p_lengthRange =>
      'Obuwanvu bulina okuba wakati w\'eddakiika 30 ne ssaawa 4.';

  @override
  String get p_startSoon => 'Tandika oluvannyuma lw\'eddakiika 30 okuva kati.';

  @override
  String get p_sponsoredStartSoon =>
      'Empaka ezivujjirirwa zirina okutandika oluvannyuma lwa ssaawa 6 okuva kati, ebifaananyi bisobole okukeberebwa.';

  @override
  String p_swissFew(int n) {
    return 'Emirundi $n gyokka egya Swiss gye gisoboka. Wangaaza oba essaawa yanguye.';
  }

  @override
  String p_swissTooMany(int n) {
    return 'Emirundi egitasukka $n gye gisoboka mu budde buno.';
  }

  @override
  String get p_arenaTooSlow =>
      'Essaawa eno egayaala nnyo ku budde buno. Wangaaza empaka oba essaawa yanguye.';

  @override
  String get p_minPlayers => 'Weetaagibwa abazannyi waakiri 2.';

  @override
  String get p_maxBelowMin =>
      'Abazannyi abangi tebalina kuba wansi w\'abatono.';

  @override
  String p_poolTooSmall(String amount) {
    return 'Ebirabo birina okuba waakiri $amount.';
  }

  @override
  String p_prizesNeedPlayers(int n) {
    return 'Ebirabo $n byetaaga abazannyi waakiri $n.';
  }

  @override
  String get e_svg =>
      'Fayiro za SVG zijja kukkirizibwa seeva bw\'eneesobola okuzikyusa mu ngeri ey\'obukuumi. Kati kozesa PNG oba JPG.';

  @override
  String get e_type => 'Kozesa ekifaananyi kya PNG, JPG oba WebP.';

  @override
  String get e_big => 'Ekifaananyi kinene nnyo. Kibeere wansi wa MB 2.';

  @override
  String get e_empty => 'Fayiro njereere.';

  @override
  String get e_https => 'Kozesa link enzijuvu etandika ne https://';

  @override
  String get e_link =>
      'Link eyo tesobodde kuggulibwa. Emikutu egimu giziyiza apps endala okukozesa ebifaananyi byabwe. Wanula ekifaananyi okozese Teekako.';

  @override
  String e_http(String code) {
    return 'Omukutu guddizza ensobi ($code).';
  }

  @override
  String get e_webpage =>
      'Link eyo lupapula lw\'omukutu, si kifaananyi. Ggulawo ekifaananyi kyennyini okoppe endagiriro yaakyo.';

  @override
  String get e_notPicture => 'Fayiro eno si kifaananyi kye tusobola okusoma.';

  @override
  String get joinForFree => 'Weegatte bwereere';

  @override
  String joinFor(String price) {
    return 'Weegatte ku $price';
  }

  @override
  String get created =>
      'Empaka zitondeddwawo. Gabana link wansi abantu beegatte.';

  @override
  String fromTo(String start, String end, String d) {
    return '$start okutuuka $end  ($d)';
  }

  @override
  String get invitePeople => 'Yita abantu';

  @override
  String get shareLinkTitle => 'Link ey\'okugabana';

  @override
  String get shareLinkInfo =>
      'Weereza linki eno ku WhatsApp oba awalala wonna. Eggulawo empaka zino. Abapya basooka okukola akawunti, olwo ne bayingira.';

  @override
  String get copyLink => 'Koppa link';

  @override
  String get linkCopied => 'Link ekoppeddwa.';

  @override
  String get prizes => 'Ebirabo';

  @override
  String joinedCount(int n, int min, int max) {
    return '$n beegasse (abatono $min, abangi $max)';
  }

  @override
  String get howItWorks => 'Engeri gye zikolamu';

  @override
  String get pointsTitle => 'Obubonero n\'okwenkana';

  @override
  String get pointsInfo =>
      'Okuwangula obubonero 3, amaliri 1, okuwangulwa 0. Abazannyi bwe benkana obubonero, alina obuwanguzi obusinga y\'asooka, oluvannyuma ebyava mu muzannyo gwabwe bombi, oluvannyuma amaanyi g\'abavuganya, oluvannyuma emizannyo emitono, oluvannyuma eyasooka okutuuka ku bubonero obwo. Kale bulijjo wabaawo ow\'olubereberye omu yekka.';

  @override
  String get arenaShort =>
      'Arena: zannya emizannyo mingi nga bw\'osobola. Asinga obubonero ng\'ekiseera kiweddeko y\'awangula.';

  @override
  String swissShort(int n) {
    return 'Swiss: emirundi $n. Buli mulundi ozannya n\'omuntu alina obubonero obuliraanye obubwo. Weegatte nga omulundi ogusooka tegunnatandika.';
  }

  @override
  String get pointsLine =>
      'Okuwangula = obubonero 3 · Amaliri = 1 · Okuwangulwa = 0';

  @override
  String get voiceOn =>
      'Okwogera n\'eddoboozi kukkirizibwa (abazannyi bombi bwe bakkiriza).';

  @override
  String get voiceOff => 'Okwogera n\'eddoboozi kuggyiddwako mu mpaka zino.';

  @override
  String get watchNoDelay => 'Okulaba kaakati: tekulwawo.';

  @override
  String watchDelayed(int n) {
    return 'Okulaba kaakati kulwawo sekonda $n.';
  }

  @override
  String get quickEasy => 'Kyangu';

  @override
  String get quickMedium => 'Wakati';

  @override
  String get quickHard => 'Kizibu';

  @override
  String get twoPlayersSub => 'essimu emu';

  @override
  String get customTile => 'Londa wekka';

  @override
  String get customSub => 'by\'olonze';

  @override
  String get customTitle => 'Omuzannyo gw\'olonze';

  @override
  String get chooseVariant => 'Londa omuzannyo';

  @override
  String get nextTournament => 'Empaka eziddako';

  @override
  String get noClock => 'Tewali ssaawa';

  @override
  String get reasonTimeout => 'obudde buweddeko';

  @override
  String get newGame => 'Omuzannyo omupya';

  @override
  String get sounds => 'Amaloboozi n\'okukankana';

  @override
  String get soundsSub =>
      'Okutambula, okulya, bakabaka, obudde obutono n\'enkomerero';

  @override
  String get prevMove => 'Okutambula okwasooka';

  @override
  String get nextMove => 'Okutambula okuddako';

  @override
  String get backToGame => 'Ddayo ku muzannyo';

  @override
  String get flipBoard => 'Kyusa olubaawo';

  @override
  String get reviewGame => 'Kebera omuzannyo';

  @override
  String get more => 'Ebirala';

  @override
  String get copyPdn => 'Koppa omuzannyo (PDN)';

  @override
  String get pdnCopied => 'Omuzannyo gukoppeddwa. Gukwase wonna okugugabana.';

  @override
  String get qBest => 'Ekisinga';

  @override
  String get qGood => 'Kirungi';

  @override
  String get qInaccuracy => 'Kiwaza';

  @override
  String get qMistake => 'Nsobi';

  @override
  String get qBlunder => 'Nsobi ennene';

  @override
  String accuracy(int pct) {
    return 'Obutuufu $pct%';
  }

  @override
  String reviewing(int done, int steps) {
    return 'Kekebera omutendera $done ku $steps…';
  }

  @override
  String get nextMistake => 'Ensobi eddako';

  @override
  String get onlyMove => 'Omutendera gwokka ogukkirizibwa.';

  @override
  String bestWas(String move) {
    return 'Ekyali kisinga: $move.';
  }

  @override
  String get showBest => 'Laga ekisinga';

  @override
  String get showPlayed => 'Laga ekyazannyiddwa';

  @override
  String get dailyPuzzle => 'Ekikokko kya leero';

  @override
  String get dailySub => 'Ekikokko ekipya buli lunaku.';

  @override
  String get dailyDone => 'Okimazizza leero. Komawo enkya!';

  @override
  String get puzzles => 'Ebikokko';

  @override
  String puzzlesSub(String r, int n) {
    return 'Omutindo $r · $n bimaliriziddwa';
  }

  @override
  String get noPuzzles => 'Tewannabaawo bikokko bya muzannyo guno.';

  @override
  String findBest(String side) {
    return 'Noonya omutendera ogusinga eri $side.';
  }

  @override
  String get keepGoing => 'Kirungi! Weeyongereyo.';

  @override
  String get notBest => 'Ogwo si gwe mutendera ogusinga.';

  @override
  String get solved => 'Okimazizza!';

  @override
  String get solutionShown => 'Kino kye kiddibwamu.';

  @override
  String puzzleRating(String r) {
    return 'Omutindo $r';
  }

  @override
  String streak(int n) {
    return 'Omuddiringanwa $n';
  }

  @override
  String puzzleLevel(int n) {
    return 'Eddaala $n';
  }

  @override
  String get hint => 'Akabonero';

  @override
  String get tryAgain => 'Ddamu ogezeeko';

  @override
  String get showSolution => 'Laga eky\'okuddamu';

  @override
  String get nextPuzzle => 'Ekikokko ekiddako';

  @override
  String get lessons => 'Amasomo';

  @override
  String get rulesTitle => 'Amateeka ga buli muzannyo';

  @override
  String stepOf(int done, int steps) {
    return 'Omutendera $done ku $steps';
  }

  @override
  String stepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Emitendera $n',
      one: 'Omutendera 1',
    );
    return '$_temp0';
  }

  @override
  String get lessonWellDone => 'Weebale nnyo!';

  @override
  String get lessonNotQuite => 'Tekinnaba. Ddamu ogezeeko.';

  @override
  String get next => 'Ekiddako';

  @override
  String get finish => 'Maliriza';

  @override
  String get lsMoveTitle => 'Okutambuza obubaale';

  @override
  String get lsMove1 =>
      'Akabaale katambula akasenge kamu mu kkona nga kagenda mu maaso. Kwata akabaale ko, oluvannyuma kwata akatonnyeze.';

  @override
  String get lsMove2 =>
      'Kaakano tambuza akabaale ko okutuuka ku kasenge akalambiddwa.';

  @override
  String get lsCaptureTitle => 'Okulya';

  @override
  String get lsCapture1 =>
      'Buuka ku kabaale k\'omulabe ogwe ku kasenge akali ebweru emabega waako. Kaliiriddwa.';

  @override
  String get lsCapture2 =>
      'Bw\'oba osobola okulya, olina okulya. Akabaale akeetooloddwa kalina okubuuka.';

  @override
  String get lsMultiTitle => 'Okulya emirundi egiddiringana';

  @override
  String get lsMulti1 =>
      'Bw\'omala okubuuka, weeyongere okubuuka bw\'oba osobola. Lya obubaale bubiri mu mutendera gumu.';

  @override
  String get lsMulti2 => 'Kaakano lya obubaale busatu mu mutendera gumu.';

  @override
  String get lsKingTitle => 'Bakabaka';

  @override
  String get lsKing1 =>
      'Tuuka ku lunyiriri olusembayo, akabaale ko kafuuke kabaka.';

  @override
  String get lsKing2 =>
      'Bakabaka batambula era balya ne bwe badda emabega. Lya ne kabaka wo.';

  @override
  String get lsFlyTitle => 'Bakabaka ababuuka';

  @override
  String get lsShotTitle => 'Akakodyo ko akasooka: bubiri ku kamu';

  @override
  String get lsShot1 =>
      'Waayo akabaale kamu omulabe akalye. Oluvannyuma ggwe olya bubiri! Noonya omutendera.';

  @override
  String get lsWinTitle => 'Okuwangula omuzannyo';

  @override
  String get lsWin1 =>
      'Owangula omulabe bw\'aba takyalina bubaale oba nga tasobola kutambula. Lya akabaale akasembayo.';

  @override
  String get myGames => 'Emizannyo gyange';

  @override
  String get recentGames => 'Emizannyo egy\'akaakano';

  @override
  String get seeAll => 'Laba gyonna';

  @override
  String get noGamesYet =>
      'Emizannyo gy\'omalirizza gijja kulabikira wano, nga gyetegefu okukeberwa.';

  @override
  String gamesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Emizannyo $n',
      one: 'Omuzannyo 1',
    );
    return '$_temp0';
  }

  @override
  String get importPdn => 'Ggulawo omuzannyo gwa PDN';

  @override
  String get pastePdnHint => 'Kwasa wano ebiwandiiko by\'omuzannyo';

  @override
  String get pdnInvalid => 'Ebiwandiiko bino si muzannyo ogusomekeka.';

  @override
  String pdnBadMove(int n) {
    return 'Omutendera $n tegukkirizibwa mu muzannyo guno.';
  }

  @override
  String get deleteGame => 'Sangula';

  @override
  String get reasonAbandoned => 'omulabe yagenze';

  @override
  String get reasonAgreed => 'okukkaanya';

  @override
  String get reasonAborted => 'gusaziddwamu';

  @override
  String get playOnline => 'Zannya ku mutimbagano';

  @override
  String playersOnline(int n) {
    return '$n bali ku mutimbagano';
  }

  @override
  String get offline => 'Toli ku mutimbagano';

  @override
  String get connecting => 'Kyeyunga…';

  @override
  String get guestCasual =>
      'Ozannya ng\'omugenyi: emizannyo egy\'omukwano gyokka. Yingira olw\'emizannyo egy\'omutindo.';

  @override
  String get playFriend => 'Zannya ne mukwano gwo';

  @override
  String get watchTv => 'Laba';

  @override
  String get continueGame => 'Omuzannyo gwo gukyagenda: genda mu maaso';

  @override
  String get lookingForOpponent => 'Kinoonya omulabe…';

  @override
  String get clockLabel => 'Essaawa';

  @override
  String get randomColour => 'Kyonna';

  @override
  String get makeLink => 'Kola link y\'okuyita';

  @override
  String get sendThisLink => 'Weereza mukwano gwo link eno:';

  @override
  String orCode(String code) {
    return 'oba namba $code';
  }

  @override
  String get waitingForFriend => 'Kirindiridde mukwano gwo agiggulewo…';

  @override
  String get haveCode => 'Mukwano gwo akuwadde namba?';

  @override
  String get enterCode => 'Namba oba link';

  @override
  String get watching => 'Olaba omuzannyo guno.';

  @override
  String get drawOffered => 'Omulabe wo asaba mwenkanyankanye.';

  @override
  String get takebackOffered => 'Omulabe wo asaba okuzzaayo omutendera.';

  @override
  String get rematchOffered => 'Omulabe wo ayagala okuddamu okuzannya.';

  @override
  String get accept => 'Kkiriza';

  @override
  String get decline => 'Nedda';

  @override
  String get drawDeclined => 'Okwenkanyankana kugaaniddwa.';

  @override
  String get takebackDeclined => 'Okuzzaayo kugaaniddwa.';

  @override
  String get rematchDeclined => 'Okuddamu kugaaniddwa.';

  @override
  String opponentLeftWait(int n) {
    return 'Omulabe wo agenze. Oyinza okwesabira obuwanguzi mu sikonda $n.';
  }

  @override
  String get opponentLeft => 'Omulabe wo agenze.';

  @override
  String get claimWin => 'Weesabire obuwanguzi';

  @override
  String ratingChange(String rating, String change) {
    return 'Omutindo gwo: $rating ($change)';
  }

  @override
  String get newOpponent => 'Omulabe omuggya';

  @override
  String get rematch => 'Ddamu ozannye';

  @override
  String get rematchSent => 'Okuddamu kusabiddwa';

  @override
  String get abort => 'Sazaamu omuzannyo';

  @override
  String get offerDraw => 'Saba okwenkanyankana';

  @override
  String get drawSent => 'Okwenkanyankana kusabiddwa';

  @override
  String get askTakeback => 'Saba okuzzaayo';

  @override
  String get chat => 'Emboozi';

  @override
  String get showChat => 'Laga';

  @override
  String get hideChat => 'Kweka';

  @override
  String get noChat => 'Baako ky\'oyogera!';

  @override
  String get typeMessage => 'Obubaka';

  @override
  String get send => 'Weereza';

  @override
  String get chatHello => 'Oli otya!';

  @override
  String get chatGoodLuck => 'Kikumenye!';

  @override
  String get chatHaveFun => 'Nyumirwa!';

  @override
  String get chatThanks => 'Webale!';

  @override
  String get chatWellPlayed => 'Ozannye bulungi!';

  @override
  String get chatOops => 'Woowe!';

  @override
  String get chatGoodGame => 'Omuzannyo mulungi!';

  @override
  String get chatRematch => 'Tuddemu?';

  @override
  String get errGeneric => 'Waliwo ekisobye. Ddamu ogezeeko.';

  @override
  String get errNoChallenge => 'Namba eyo si ntuufu oba eyiseeko.';

  @override
  String get errNeedsAccount => 'Yingira okusobola okukola kino.';

  @override
  String get errNeedsEntry => 'Sooka oyingire mu mpaka.';

  @override
  String get errTournamentFull => 'Empaka zijjudde.';

  @override
  String get errTournamentClosed => 'Empaka ziweddeko.';

  @override
  String get errTooFast => 'Kendeeza ku sipiidi katono.';

  @override
  String get account => 'Akawunti';

  @override
  String get accountsOff =>
      'Akawunti z\'oku mutimbagano tezinnaba kutandikibwa.';

  @override
  String get signIn => 'Yingira';

  @override
  String get signInWhy =>
      'Akawunti ekuuma omutindo gwo, ekusobozesa okuyingira empaka ez\'okusasulira n\'okukozesa wallet.';

  @override
  String get createAccount => 'Kola akawunti';

  @override
  String get username => 'Erinnya ly\'omukozesa';

  @override
  String get usernameRule => 'Ennukuta, ennamba oba _ 3 okutuuka ku 20';

  @override
  String get email => 'Email';

  @override
  String get password => 'Ekigambo ky\'ekyama';

  @override
  String get passwordRule => 'Kozesa ennukuta ezitakka wansi wa 8.';

  @override
  String get checkEmail =>
      'Kebera email yo okukakasa akawunti, oluvannyuma oyingire.';

  @override
  String get signInGoogle => 'Yingira ne Google';

  @override
  String get haveAccount => 'Nnina dda akawunti';

  @override
  String get noAccount => 'Oli muggya? Kola akawunti';

  @override
  String get forgotPassword => 'Weerabidde ekigambo ky\'ekyama?';

  @override
  String get resetSent =>
      'Tukuweerezza email okuteekawo ekigambo ky\'ekyama ekipya.';

  @override
  String get signOut => 'Fuluma';

  @override
  String get changeUsername => 'Kyusa erinnya';

  @override
  String get usernameTaken => 'Erinnya eryo lyatwalibwa dda.';

  @override
  String get ratings => 'Emitindo';

  @override
  String get noRatingsYet => 'Zannya omuzannyo ogw\'omutindo ofune omutindo.';

  @override
  String get wallet => 'Wallet';

  @override
  String get balance => 'Ssente ezisigaddeyo';

  @override
  String get addMoney => 'Yongerako ssente';

  @override
  String get takeOut => 'Ggyayo ssente';

  @override
  String get payoutDetails => 'Ebikwata ku kusasulwa';

  @override
  String get history => 'Ebyayita';

  @override
  String get noHistory => 'Tewannabaawo kintu.';

  @override
  String get walletSafety =>
      'Ssente zitambula mu MTN, Airtel n\'emikutu emirala egya mobile money mwokka. Tetujja kukusaba PIN yo n\'akatono.';

  @override
  String get approveOnPhone => 'Kkiriza okusasula ku ssimu yo';

  @override
  String get approveOnPhoneSub =>
      'Yingiza PIN ya mobile money mu bubaka obunaavaayo. Olupapula luno lujja kwekyusa lwokka.';

  @override
  String get phoneNumber => 'Ennamba ya mobile money';

  @override
  String get amountUgx => 'Omuwendo (UGX)';

  @override
  String get continueText => 'Genda mu maaso';

  @override
  String get soon => 'mangu';

  @override
  String get testMoney => 'Ssente z\'okugezesa';

  @override
  String get paymentFailed => 'Okusasula tekwagenze bulungi.';

  @override
  String get paymentSlow =>
      'Omukutu tegunnaddamu. Kebera ebyayita oluvannyuma lw\'eddakiika ntono.';

  @override
  String get withdrawSent =>
      'Ziweerezeddwa. Ssente zijja kutuuka ku ssimu yo mangu.';

  @override
  String sendsTo(String network, String number) {
    return 'Zigenda ku $network $number';
  }

  @override
  String get networkNotConnected => 'Omukutu guno tegunnayungibwa.';

  @override
  String get badAmount => 'Kebera omuwendo.';

  @override
  String get badNumber => 'Kebera ennamba y\'essimu.';

  @override
  String get notEnoughMoney => 'Ssente mu wallet yo tezimala.';

  @override
  String get addPayoutFirst => 'Sooka oteekemu ebikwata ku kusasulwa.';

  @override
  String get nameTooShort => 'Wandiika erinnya lyo lyonna.';

  @override
  String get payoutWhy =>
      'Ebirabo ne ssente z\'ogyayo bigenda ku nnamba eno yokka. Wandiika erinnya lyo nga bwe liwandiisiddwa ku nnamba, ssente zireme kugenda eri omulala. Ggwe wekka alaba bino.';

  @override
  String get legalName => 'Erinnya lyonna (nga bwe liri ku nnamba)';

  @override
  String get save => 'Tereka';

  @override
  String get ledgerDeposit => 'Ssente zongeddwako';

  @override
  String get ledgerWithdrawal => 'Ssente ziggyiddwayo';

  @override
  String get ledgerWithdrawalBack => 'Okuggyayo kuzzeeyo';

  @override
  String get ledgerEntry => 'Ssente z\'okuyingira empaka';

  @override
  String get ledgerRefund => 'Ssente z\'okuyingira ziddiziddwa';

  @override
  String get ledgerPrize => 'Ekirabo';

  @override
  String get ledgerPool => 'Ssente z\'ebirabo zisibiddwa';

  @override
  String get ledgerPoolBack => 'Ssente z\'ebirabo ziddiziddwa';

  @override
  String get ledgerHost => 'Ssente z\'abazannyi (omutegesi)';

  @override
  String get ledgerCreation => 'Ssente z\'okukola';

  @override
  String get ledgerSponsor => 'Endabika ya sponsa';

  @override
  String get signInToEnter => 'Yingira okwetaba';

  @override
  String get enterTournament => 'Yingira';

  @override
  String enterPays(String amount) {
    return '$amount zijja kusasulwa okuva mu wallet yo. Bw\'ova mu mpaka nga tezinnatandika, zonna zikuddizibwa.';
  }

  @override
  String get youAreIn => 'Oyingidde! Komawo ku ssaawa ey\'okutandika.';

  @override
  String get leaveRefund => 'Fuluma onzizeeyo ssente zange';

  @override
  String get refunded =>
      'Ofulumye. Ssente z\'okuyingira zizzeeyo mu wallet yo.';

  @override
  String get standings => 'Ensengeka';

  @override
  String get noStandingsYet =>
      'Etterekero lijja kulabika empaka bwe zinaatandika.';

  @override
  String gamesPlayed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Emizannyo $n',
      one: 'Omuzannyo 1',
    );
    return '$_temp0';
  }

  @override
  String points(int n) {
    return 'Obubonero $n';
  }

  @override
  String get paidFromWallet => 'Kino kisasulwa kaakano okuva mu wallet yo.';

  @override
  String get premoveTitle => 'Omutendera ogw\'omu maaso';

  @override
  String get premoveSub =>
      'Londa omutendera gwo oguddako ng\'omulabe akyalowooza. Gujja kuzannyibwa amangu ddala ng\'omukisa gwo gutuuse, bwe guba nga gukyakkirizibwa.';

  @override
  String get autoCaptureTitle => 'Zannya okulya okumu kwokka ku bwakyo';

  @override
  String get autoCaptureSub =>
      'Okulya bwe kuba nga gwe mutendera gwo gwokka ogukkirizibwa, app egukuzannyira.';

  @override
  String get chooseWay =>
      'Amakubo abiri gatuuka awo: kwata akasenge k\'oyitamu';

  @override
  String get premoveSet =>
      'Omutendera ogw\'omu maaso gwetegefu. Kwata olubaawo okugusazaamu.';

  @override
  String get botFailed => 'Kompyuta eremeddwa okuzannya.';

  @override
  String get reasonShortEndgame =>
      'enkomerero y\'omuzannyo teyawangulwa mu budde';

  @override
  String get payoutHold =>
      'Ebikwata ku kusasulwa kwo bikyusiddwa mu ssaawa 48 eziyise. Olw\'obukuumi bwo, okuggyayo ssente kujja kuddamu oluvannyuma lwa kino.';

  @override
  String get payoutHoldNote =>
      'Olw\'obukuumi bwo: bw\'oteekamu oba bw\'okyusa bino, okuggyayo ssente kulinda essaawa 48.';

  @override
  String get appColours => 'Langi za app';

  @override
  String get style_green => 'Kiragala ne zaabu';

  @override
  String get style_wood => 'Omuti';

  @override
  String get style_ocean => 'Ennyanja';

  @override
  String get style_sunset => 'Enjuba ng\'egwa';

  @override
  String get namesOff => 'Ggyako';

  @override
  String get namesEdges => 'Ku mabbali';

  @override
  String get namesAll => 'Byonna';

  @override
  String get solvePuzzle => 'Gonjoola';

  @override
  String get appearance => 'Langi n\'endabika';

  @override
  String get groupLook => 'Endabika';

  @override
  String get groupPlay => 'Omuzannyo';

  @override
  String get groupYou => 'Ggwe';

  @override
  String get lightOrDark => 'Ekitangaala oba ekizikiza';

  @override
  String get playing => 'Okuzannya';

  @override
  String get playingSub => 'Entambula, obuyambi, sipiidi y\'empiki';

  @override
  String get rulesMenuSub => 'Engeri buli muzannyo ku 9 gye guzannyibwamu';

  @override
  String get soundsOnly => 'Amaloboozi';

  @override
  String get vibration => 'Okukankana';

  @override
  String get vibrationSub =>
      'Okukankana okutono ng\'otambuza oba ng\'olya, ku ssimu';

  @override
  String get on => 'ku';

  @override
  String get off => 'ggyako';

  @override
  String get accessibility => 'Okuyambibwako';

  @override
  String get accessibilitySub => 'Obunene bw\'ebigambo, enjawulo, entambula';

  @override
  String get highContrast => 'Enjawulo ey\'amaanyi';

  @override
  String get highContrastSub =>
      'Ebifaananyi ebiddugavu n\'ebyeru n\'olubaawo olulabika obulungi';

  @override
  String get contrastWins =>
      'Enjawulo ey\'amaanyi eri ku, olubaawo n\'empiki bikozesa endabika esinga okutegeerekeka. Gigyeko mu Kuyambibwako okozese gye walonda.';

  @override
  String get reduceMotion => 'Entambula ntono';

  @override
  String get reduceMotionSub =>
      'Empiki n\'empapula bikyuka mangu awatali kuseeseetuka';

  @override
  String get confirmMoveTitle => 'Kakasa buli ntambula';

  @override
  String get confirmMoveSub =>
      'Ebuuza nga tennazannyibwa, ensobi ereme kukufiiriza';

  @override
  String get playThisMove => 'Zannya entambula eno';

  @override
  String get privacy => 'Ebyama n\'ebikukwatako';

  @override
  String get privacySub => 'Emboozi, ebikukwatako, okusazaamu akawunti';

  @override
  String get privacyWho =>
      'Buli muntu alaba erinnya lyo, obubonero bwo n\'emizannyo gyo egy\'oku mutimbagano. Ggwe wekka alaba email yo, ensawo yo n\'ennamba yo ey\'okusasulirwako.';

  @override
  String get privacySignIn =>
      'Yingira okuwanula ebikukwatako oba okusazaamu akawunti';

  @override
  String get yourData => 'Ebikukwatako';

  @override
  String get chatOn => 'Emboozi mu mizannyo gy\'oku mutimbagano';

  @override
  String get chatOnSub => 'Gigyeko okukweka obubaka bwonna';

  @override
  String get downloadData => 'Wanula ebinkwatako';

  @override
  String get downloadDataSub =>
      'Fayiro erimu ebikukwatako, emizannyo n\'ebyafaayo by\'ensawo';

  @override
  String get deleteAccount => 'Sazaamu akawunti yange';

  @override
  String get deleteAccountSub => 'Olina ennaku 10 okukyusa endowooza';

  @override
  String deleteOn(String date) {
    return 'Akawunti yo ejja kusazibwamu nga $date.';
  }

  @override
  String get deleteStep1 => 'Okusooka, ennaku 10 ez\'okulinda';

  @override
  String get deleteStep1Sub =>
      'Oggyibwamu kati. Yingira mu nnaku 10 okusigaza akawunti.';

  @override
  String get deleteStep2 => 'Oluvannyuma, osangulwa';

  @override
  String get deleteStep2Sub =>
      'Erinnya, email, obubonero n\'ennamba y\'okusasulirwako bisangulwa. Erinnya lyo liva ku mizannyo emikadde.';

  @override
  String get deleteStep3 => 'Ebiwandiiko bya ssente bisigala';

  @override
  String get deleteStep3Sub =>
      'Tukuuma ebiwandiiko by\'okusasula olw\'ebitabo byaffe. Tebikyalaga gw\'oli.';

  @override
  String deleteTypeName(String name) {
    return 'Okukakasa, wandiika erinnya lyo: $name';
  }

  @override
  String get deleteConfirm => 'Sazaamu akawunti yange';

  @override
  String deleteScheduled(String date) {
    return 'Kiwedde. Akawunti yo ejja kusazibwamu nga $date. Yingira ng\'olunaku terunnatuuka okugisigaza.';
  }

  @override
  String get keepAccount => 'Sigaza akawunti yange';

  @override
  String get accountKept => 'Akawunti yo eri bulungi. Tewali kisangudwa.';

  @override
  String get deleteHasMoney => 'Wakyaliwo ssente mu nsawo yo. Sooka ozigyeyo.';

  @override
  String get deletePending =>
      'Okusasula kukyagenda mu maaso. Gezaako nate nga kuwedde.';

  @override
  String get deleteHosting =>
      'Olina empaka z\'otegese ezitannaggwa. Sooka ozimalirize oba ozisazeemu.';

  @override
  String get deleteEntered =>
      'Wayingira empaka. Sooka ozivveemu, oba linda ziggwe.';

  @override
  String get deleteNotReady =>
      'Okusazaamu akawunti tekunnatandika. Gezaako nate mu bbanga ttono.';

  @override
  String signOutAsk(String name) {
    return 'Okufuluma mu $name?';
  }

  @override
  String get signOutKeeps =>
      'Enteekateeka n\'emizannyo egitali gya mutimbagano bisigala ku kyuma kino';

  @override
  String get welcomeBack => 'Tukusanyukidde nate';

  @override
  String get continueGoogle => 'Genda mu maaso ne Google';

  @override
  String get orWithEmail => 'oba ne email';

  @override
  String get showPassword => 'Laga ekigambo ky\'okuyingira';

  @override
  String get typeEmailFirst => 'Sooka owandiike email yo';

  @override
  String get about => 'Ebikwata ku app';

  @override
  String versionIs(String v) {
    return 'Olufulumya $v';
  }

  @override
  String get aboutBook => 'Ekitabo ky\'entandikwa';

  @override
  String get aboutBookSub =>
      'Bbotti za kiraabu n\'eza bamasita zitandika ng\'abazannyi bennyini: entambula zaazo ezisooka ziva mu mizannyo 22,621 egya Open Checkers Archive';

  @override
  String get licences => 'Layisinsi';

  @override
  String get licencesSub =>
      'Pulogulaamu ez\'obwereere ezikozeseddwa mu app eno';

  @override
  String get country => 'Eggwanga';

  @override
  String get network => 'Omukutu';

  @override
  String get countryUG => 'Uganda';

  @override
  String get countryKE => 'Kenya';

  @override
  String get countryTZ => 'Tanzania';

  @override
  String get countryRW => 'Rwanda';

  @override
  String get opensLater => 'lijja kuggulwa oluvannyuma';

  @override
  String get testModeNote =>
      'Okugezesa: zino si ssente za ddala. Tewali kiva ku akawunti yo eya mobile money.';

  @override
  String get testNumbers =>
      'Okugezesa: ennamba ekoma ku 0 egaana, ku 9 teddamu, ku 8 eddamu mpola. Endala yonna esasula oluvannyuma lwa sekonda 5.';

  @override
  String wrongNetwork(String network) {
    return 'Ennamba eno ya $network. Londa omukutu ogwo.';
  }

  @override
  String minAmount(String amount) {
    return 'Okuva ku $amount';
  }

  @override
  String canTakeOut(String amount) {
    return 'Osobola okuggyayo $amount kati';
  }

  @override
  String get onItsWay => 'Ssente zo ziri mu kkubo';

  @override
  String get onItsWaySub => 'Tulinda omukutu. Essirini eno yeekyusa yokka.';

  @override
  String get prizeHold =>
      'Ebirabo ebipya biggyibwayo oluvannyuma lw\'essaawa 24. Kino kikuuma emizannyo nga gya bwenkanya.';

  @override
  String get accountPaused =>
      'Akawunti yo eyimiriziddwa nga tukebera ekintu. Okyasobola okuzannya olw\'essanyu.';

  @override
  String get tooManyTries => 'Ogezezzaako emirundi mingi. Linda essaawa emu.';

  @override
  String get networkDown =>
      'Omukutu teguddamu kati. Tewali kitwaliddwa. Gezaako oluvannyuma.';

  @override
  String get chooseName => 'Londa erinnya lyo ery\'omuzannyi';

  @override
  String get chooseNameWhy =>
      'Buli muntu alaba erinnya lino, era mikwano gyo basobola okukuzuula nalyo. Tewali bazannyi babiri balina erinnya limu.';

  @override
  String get nameFree => 'Erinnya lino lya ddembe';

  @override
  String get nameReserved => 'Erinnya lino lyaterekebwa. Londa eddala.';

  @override
  String get nameWait =>
      'Osobola okukyusa erinnya omulundi gumu buli nnaku 30.';

  @override
  String get reportPlayer => 'Loopa omuzannyi';

  @override
  String get reportAsk => 'Kiki ekibaddewo?';

  @override
  String get reportCheating => 'Okubba (obuyambi bwa kompyuta)';

  @override
  String get reportAbuse => 'Ebigambo eby\'obuvumi';

  @override
  String get reportOther => 'Ekirala';

  @override
  String get reportThanks => 'Webale. Omuntu ajja kutunuulira omuzannyo guno.';

  @override
  String get privacyPolicy => 'Enkola y\'ebyama';

  @override
  String get privacyPolicySub => 'Bye tutereka, lwaki, n\'eddembe lyo';

  @override
  String get voiceTalk => 'Yogera n\'eddoboozi';

  @override
  String voiceAsks(String name) {
    return '$name ayagala kwogera n\'eddoboozi';
  }

  @override
  String voiceWaiting(String name) {
    return 'Tulinda $name okukkiriza eddoboozi';
  }

  @override
  String get voiceHold => 'Nyigirira oyogere';

  @override
  String get voiceSpeak => 'Yogera. Ta okuweereza.';

  @override
  String get voiceStop => 'Ggyako eddoboozi';

  @override
  String get voiceNoMic =>
      'Maikolofoni eggaliddwa. Gikkirize mu nteekateeka za browser oba essimu.';

  @override
  String voiceTalking(String name) {
    return '$name ayogera';
  }

  @override
  String get voiceSetting => 'Eddoboozi n\'emikwano ne mu mpaka';

  @override
  String get voiceSettingSub =>
      'Abazannyi bombi balina okukkiriza mu buli muzannyo. Eddoboozi terikuumibwa.';

  @override
  String get board_timber => 'Omuti gwennyini';

  @override
  String get board_marble => 'Mabbo';

  @override
  String get board_barkcloth => 'Olubugo';

  @override
  String get piece_marble => 'Mabbo';

  @override
  String get piece_beads => 'Obutiiti';

  @override
  String get piece_caps => 'Ebisaanikizo by\'eccupa';

  @override
  String get boardView => 'Endabika y\'olubaawo';

  @override
  String get viewFlat => 'Okuva waggulu';

  @override
  String get view3d => '3D';

  @override
  String get friends => 'Emikwano';

  @override
  String get findPlayer => 'Noonya omuzannyi n\'erinnya';

  @override
  String get askFriend => 'Saba omukwano';

  @override
  String get wantsFriend => 'Ayagala kubeera mukwano gwo';

  @override
  String get waitingAnswer => 'Kulinda okuddamu';

  @override
  String get noFriends =>
      'Tonnafuna mikwano. Noonya omuzannyi n\'erinnya waggulu.';

  @override
  String get noPlayerFound => 'Tewali linnya litandika bwe lityo';

  @override
  String get playNow => 'Zannya kati';

  @override
  String get planGame => 'Tegeka omuzannyo';

  @override
  String get unfriend => 'Ggyawo mukwano';

  @override
  String get blockPlayer => 'Ziyiza';

  @override
  String get blockWhy =>
      'Omuzannyi ono takyasobola kukusaba kintu. Tabuulirwa.';

  @override
  String get unblock => 'Ggyako okuziyiza';

  @override
  String get blockedPlayers => 'Abazannyi abaziyiziddwa';

  @override
  String get plannedGames => 'Emizannyo egitegekeddwa';

  @override
  String wantsPlayNow(String name) {
    return '$name ayagala kuzannya kati';
  }

  @override
  String gameWith(String name) {
    return 'Omuzannyo ne $name';
  }

  @override
  String get dayAndTime => 'Olunaku n\'essaawa';

  @override
  String localTime(String name) {
    return 'Essaawa y\'ewuwo. $name agiraba mu ssaawa y\'ewuwe.';
  }

  @override
  String get requestSent => 'Kiweerezeddwa. Ojja kulaba okuddamu wano.';

  @override
  String get goPlay => 'Genda ku muzannyo';

  @override
  String waitingFor(String name) {
    return 'Tulinda $name. Omuzannyo gutandika nga mwembi muli wano.';
  }

  @override
  String get cancelGame => 'Sazaamu omuzannyo guno';

  @override
  String get notifyOn => 'Ntegeeza ku kusaba n\'emizannyo';

  @override
  String get notifySub => 'Obubaka ng\'ebula eddakiika 10, ne nga gutandika';

  @override
  String get notifyBlocked =>
      'Obubaka buziyiziddwa. Bukkirize ku mukutu guno mu nteekateeka za browser.';

  @override
  String get notifyInstall =>
      'Okufuna obubaka ku iPhone, sooka oteeke Licheckers ku Home Screen';

  @override
  String get errTimeWindow =>
      'Londa essaawa wakati w\'eddakiika 5 n\'ennaku 60';

  @override
  String get errTooManyAsks => 'Olina okusaba kungi okutannaddibwamu';

  @override
  String get ratedGame => 'Omuzannyo gwa bubonero';

  @override
  String get leaderboard => 'Abasinga';

  @override
  String get noLeaders =>
      'Tewali alina bubonero bunywevu wano. Zannya emizannyo gya bubonero obeere asooka.';

  @override
  String get tooEarly => 'Komawo ng\'ebula eddakiika 10';

  @override
  String get sponsorLink => 'Omukutu (si kya buwaze)';

  @override
  String get sponsorLinkBad =>
      'Wandiika endagiriro yonna. Etandika ne https://';

  @override
  String get sponsorWaiting =>
      'Omuvujjirizi alinda okukkirizibwa. Abazannyi tebannamulaba.';

  @override
  String sponsorRefused(String why) {
    return 'Omuvujjirizi agaaniddwa: $why. Ssente zikomyewo mu nsawo yo.';
  }

  @override
  String sponsorNumbers(String seen, String tapped) {
    return 'Alabiddwa abazannyi $seen, agguddwawo $tapped';
  }

  @override
  String get lsCapture3 =>
      'Akabaale katambula mu maaso gokka, naye kasobola okulya n\'emabega. Lya akali emabega w\'akabaale ko.';

  @override
  String get lsMoveStraight =>
      'Akabaale katambula akasenge kamu butereevu mu maaso oba ku bbali. Kwata akabaale ko, oluvannyuma kwata akatonnyeze.';

  @override
  String get lsCaptureForward =>
      'Mu muzannyo guno akabaale kalya mu maaso gokka. Tekasobola kulya kali emabega waako. Lya akali mu maaso.';

  @override
  String get lsCaptureSide =>
      'Akabaale kasobola n\'okulya ku bbali, naye si mabega. Lya akali ku bbali w\'akabaale ko.';

  @override
  String get lsCapture8 =>
      'Mu muzannyo guno obubaale era bulya butereevu: mu maaso, emabega ne ku bbali. Buuka butereevu ku kabaale.';

  @override
  String get lsCaptureNoKing =>
      'Mu muzannyo guno akabaale tekakkirizibwa kulya kabaka. Leka kabaka, olye akabaale.';

  @override
  String get lsChoiceTitle => 'Okulya kuluwa?';

  @override
  String get lsChoiceFree =>
      'Mu muzannyo guno olonda okulya kwonna, ne bwe kuba kutono. Wano okusinga obunene kwe kusinga: lya bubiri.';

  @override
  String get lsMostRule =>
      'Mu muzannyo guno olina okulya obubaale obusinga obungi. Noonya okulya okutwala bubiri.';

  @override
  String get lsMostKings =>
      'Okulya kubiri bwe kwenkana omuwendo, olina okulonda okutwala bakabaka abasinga obungi. Lya kabaka.';

  @override
  String get lsKingFirst =>
      'Okulya kubiri bwe kwenkana omuwendo, olina okulya ne kabaka, si na kabaale. Kozesa kabaka wo.';

  @override
  String get lsHighestValue =>
      'Olina okutwala ebisinga omuwendo. Kabaka abalirirwa wansi katono w\'obubaale bubiri. Kale leka kabaka, olye obubaale bubiri.';

  @override
  String get lsKingShort =>
      'Mu muzannyo guno kabaka atambula akasenge kamu kamu, mu maaso oba emabega. Zzaayo kabaka wo ku kasenge akalambiddwa.';

  @override
  String get lsFlyRule =>
      'Mu muzannyo guno bakabaka babuuka: batambula obusenge bungi era balya nga bali wala. Lya!';

  @override
  String get lsPromoStop =>
      'Akabaale bwe katuuka ku lunyiriri olusembayo kafuuka kabaka, omutendera ne gukoma awo. Lya ofune kabaka wo.';

  @override
  String get lsPromoAsMan =>
      'Akabaale akayita obuyisi ku lunyiriri olusembayo nga kalya kasigala kabaale. Lya bwombi olabe.';

  @override
  String get lsPromoAsKing =>
      'Akabaale bwe katuuka ku lunyiriri olusembayo nga kalya kafuukirawo kabaka, ne kagenda mu maaso nga kabaka. Lya bwombi.';

  @override
  String get errInviteTaken => 'Omuntu omulala ali ku linki eno kati.';

  @override
  String get watchNoGame => 'Omuzannyo guno guwedde, oba tegukkiriza balabi.';

  @override
  String get watchFull => 'Abalaba omuzannyo guno bangi nnyo.';

  @override
  String get watchClosed => 'Abazannyi baggaddewo omuzannyo guno eri abalabi.';

  @override
  String letWatchAsks(String name) {
    return '$name ayagala okukkiriza abantu okulaba omuzannyo guno.';
  }

  @override
  String letWatchWaiting(String name) {
    return 'Tulinda $name akkirize.';
  }

  @override
  String get letWatch => 'Kkiriza abantu okulaba omuzannyo guno';

  @override
  String get letWatchSub =>
      'Abazannyi bombi balina okukkiriza, era omu asobola okukiyimiriza ekiseera kyonna. Abalabi tebasoma mboozi zammwe era tebasobola kubawandiikira.';

  @override
  String get letWatchTour =>
      'Emizannyo gy\'empaka giggule eri buli muntu okulaba.';

  @override
  String get nextWhite => 'Omuzannyo oguddako ojja kuzannya enjeru.';

  @override
  String get nextBlack => 'Omuzannyo oguddako ojja kuzannya enzirugavu.';

  @override
  String get coloursSwap =>
      'Kino kya muzannyo gusooka. Bwe muddamu okuzannya, muwaanyisa langi.';

  @override
  String scoreIs(String points) {
    return 'Obubonero $points';
  }

  @override
  String get watchChat => 'Emboozi z\'abalabi. Abazannyi tebaziraba.';

  @override
  String get setWatch => 'Kkiriza abantu okulaba emizannyo gyange';

  @override
  String get setWatchSub =>
      'Kya mizannyo n\'abavuganya abapya. Omuzannyo ne mukwano gwo gusigala gwa kyama okutuusa nga mwembi mukkirizza. Akabonero k\'eriiso kaguggalawo ekiseera kyonna.';

  @override
  String inviteLeft(String name) {
    return '$name yaggulawo linki yo, naye kati taliiwo. Omuzannyo gutandika nga mwembi muli wano.';
  }

  @override
  String inviteWait(String name) {
    return 'Tulinda $name. Omuzannyo gujja kwetandika.';
  }

  @override
  String get inviteStays =>
      'Osobola okuva ku lupapula luno oba okuggalawo app. Linki ekola essaawa 24, era tujja kukulaga nga mukwano gwo azze.';

  @override
  String get inviteCancel => 'Sazaamu linki eno';

  @override
  String inviteHere(String name) {
    return '$name ali wano. Nyiga ozannye!';
  }

  @override
  String get inviteYours => 'Linki yo ey\'okuyita eggule';

  @override
  String get liveTitle => 'Emizannyo egigenda mu maaso';

  @override
  String get livePlaying => 'Egizannyibwa kati';

  @override
  String get liveNone => 'Tewali mizannyo giggule kati';

  @override
  String get liveNoneSub =>
      'Omuzannyo gulabikira wano ng\'abazannyi bombi bakkirizza abalabi. Emizannyo gy\'empaka gibeera wano bulijjo.';

  @override
  String watchersN(int n) {
    return '$n balaba';
  }

  @override
  String get watchLink => 'Koppa linki ey\'okulaba';

  @override
  String get profile => 'Ebikukwatako';

  @override
  String get player => 'Omuzannyi';

  @override
  String get myPage => 'Olupapula lwange olw\'olukale';

  @override
  String get myPageSub => 'Abazannyi abalala bye balaba ku ggwe';

  @override
  String get profilePicture => 'Ekifaananyi kyo';

  @override
  String get choosePicture => 'Londa ekifaananyi';

  @override
  String get removePicture => 'Ggyawo ekifaananyi kyange';

  @override
  String get pictureRules =>
      'Buli muntu asobola okulaba ekifaananyi kyo. Tewali bwereere, bukyayi, wadde ekifaananyi ky\'omuntu omulala.';

  @override
  String get pictureHint =>
      'Tambuza ekifaananyi. Kozesa engalo bbiri okukigaziya.';

  @override
  String get pictureSaved => 'Ekifaananyi kyo kiterekeddwa.';

  @override
  String get pictureBad =>
      'Tetusobola kusoma fayiro eno. Londa ekifaananyi kya JPG oba PNG.';

  @override
  String get pictureWait =>
      'Ekifaananyi kyo ekyasembayo kyamenya amateeka ne kiggyibwawo. Osobola okuteekawo ekipya oluvannyuma lw\'ennaku 30.';

  @override
  String get friendsRowSub =>
      'Okusaba, emizannyo egitegekeddwa n\'abaziyiziddwa';

  @override
  String get security => 'Okuyingira n\'obukuumi';

  @override
  String get changeEmail => 'Kyusa email';

  @override
  String get changePassword => 'Kyusa password';

  @override
  String get setPassword => 'Londa password';

  @override
  String get signOutOthers => 'Fuluma ku byuma ebirala byonna';

  @override
  String get othersOut => 'Ebyuma ebirala byonna bifulumiziddwa.';

  @override
  String get currentPassword => 'Password yo eya kati';

  @override
  String get newPassword => 'Password empya';

  @override
  String get newPasswordWhy =>
      'Oyingidde. Kati londa password empya osobole okukomawo omulundi omulala.';

  @override
  String get passwordChanged =>
      'Password yo eterekeddwa. Ebyuma ebirala bifulumiziddwa.';

  @override
  String get wrongPassword => 'Eyo si ye password yo eya kati. Gezaako nate.';

  @override
  String get newEmail => 'Email empya';

  @override
  String emailChanged(String address) {
    return 'Email yo kati ye $address.';
  }

  @override
  String emailSent(String address) {
    return 'Tusindise email ku $address. Ggulawo linki erimu okumaliriza. Linki eyinza n\'okujja ku email yo enkadde.';
  }

  @override
  String get leaveTitle => 'Okuvaawo';

  @override
  String get switchOff => 'Yimiriza akawunti yange';

  @override
  String get switchOffSub => 'Wummulamu. Tewali kisangulwa.';

  @override
  String get switchOffNow => 'Yimiriza kati';

  @override
  String get switchedOff =>
      'Akawunti yo eyimiriziddwa. Yingira ekiseera kyonna okukomawo.';

  @override
  String get offStep1 => 'Tewali asobola kukuzuula';

  @override
  String get offStep1Sub =>
      'Olupapula, ekifaananyi n\'obubonero bikwekebwa. Emizannyo egitegekeddwa gisazibwamu.';

  @override
  String get offStep2 => 'Byonna bikuumibwa';

  @override
  String get offStep2Sub =>
      'Emizannyo, mikwano, obubonero ne ssente zo bisigala mu akawunti yo.';

  @override
  String get offStep3 => 'Komawo ekiseera kyonna';

  @override
  String get offStep3Sub =>
      'Ojja kufulumizibwa kati. Yingira nate onyige eppeesa limu.';

  @override
  String get isOff =>
      'Akawunti yo eyimiriziddwa. Tewali akulaba. Oyagala okuzannya nate?';

  @override
  String get switchOn => 'Ggulawo akawunti yange';

  @override
  String get deleteOwner =>
      'Akawunti eno y\'eddukanya Licheckers, kale tesobola kusangulwa.';

  @override
  String get playerGone => 'Omuzannyi ono taliiwo kati.';

  @override
  String memberSince(String date) {
    return 'Ali wano okuva $date';
  }

  @override
  String get gamesWon => 'Awangudde';

  @override
  String get gamesDrawn => 'Amaliri';

  @override
  String get gamesLost => 'Awanguddwa';

  @override
  String get isFriend => 'Muli ba mukwano';

  @override
  String get done => 'Kiwedde.';

  @override
  String get reportPicture => 'Loopa ekifaananyi kino';

  @override
  String get reportName => 'Loopa erinnya lino';

  @override
  String get reportSent => 'Weebale. Omuntu ajja kukitunuulira.';

  @override
  String get olderGames => 'Emizannyo egy\'edda';

  @override
  String get onlineGamesFailed =>
      'Tetusobodde kuleeta emizannyo gyo egy\'oku yintaneeti. Kebera yintaneeti yo.';

  @override
  String get viewPlaces => 'Ebifo';

  @override
  String get choosePlace =>
      'Oyagala kuzannyira wa? Olubaawo, empiki, ekitangaala n\'eddoboozi bijja n\'ekifo.';

  @override
  String get place_bench => 'Entebe y\'omu kyalo';

  @override
  String get place_stage => 'Siteegi ya boda';

  @override
  String get place_veranda => 'Ku lubalaza ekiro';

  @override
  String get place_desk => 'Emmeeza y\'okusomerako';

  @override
  String get tourLate =>
      'Okyayinza okuyingira okutuusa ng\'ekitundu ky\'ekiseera kiweddeko.';

  @override
  String get tourGone => 'Empaka zino teziriiwo.';

  @override
  String get tourLoadError =>
      'Tetusobodde kuleeta mpaka. Kebera yintaneeti yo.';

  @override
  String get tourCalledOff =>
      'Empaka zino tezaabaawo. Abazannyi baali batono, oba eyaziteekawo yazisazaamu. Ssente zonna ez\'okuyingira zaddizibwa.';

  @override
  String get tourInBefore =>
      'Oyingidde. Beera mu app ng\'etandika: emizannyo gyo gyeggulawo gyokka.';

  @override
  String get tourStarting => 'Zinaatera okutandika…';

  @override
  String get tourReady =>
      'Oli mwetegefu. Omuzannyo gwo oguddako gujja kweggulawo gwokka.';

  @override
  String get tourPlaying => 'Omuzannyo gwo gugenda mu maaso kati.';

  @override
  String get tourOpenGame => 'Ggulawo omuzannyo gwange';

  @override
  String get tourBreak => 'Wummulamu';

  @override
  String get tourOnBreak =>
      'Oli mu kuwummulamu. Tofuna muzannyo mupya okutuusa ng\'okomyewo.';

  @override
  String get tourBack => 'Nkomyewo, mpa omuzannyo';

  @override
  String tourPlace(int n) {
    return 'Omalidde mu kifo $n';
  }

  @override
  String get tourFinalTable => 'Olukalala olusembayo';

  @override
  String tourWho(int n) {
    return 'Abazannyi abayingidde ($n)';
  }

  @override
  String tourRound(int n, int m) {
    return 'Omutendera $n ku $m';
  }

  @override
  String get tourCancel => 'Sazaamu empaka';

  @override
  String get tourCancelAsk =>
      'Buli muntu addizibwa ssente ze n\'afuna obubaka. Kino tosobola kukiddamu.';

  @override
  String get tourCancelled => 'Empaka zisaziddwamu.';

  @override
  String get tourLeft => 'Ovudde mu mpaka.';

  @override
  String get tourLeave => 'Va mu mpaka';

  @override
  String get tourNone =>
      'Tewali mpaka kati. Teekawo ezizo ogabane linki yaazo.';

  @override
  String get tourOver => 'Empaka eziwedde';

  @override
  String get tourNoPrize =>
      'Tewali kirabo kya ssente. Muzannyira ekifo ekisooka.';

  @override
  String get tourReturn => 'Ddayo mu mpaka';

  @override
  String get tourShut => 'Tokyayinza kuyingira mpaka zino.';

  @override
  String get voiceHow => 'Oyagala kwogera otya?';

  @override
  String get voiceHoldLive => 'Nyigirira okwogera, butereevu';

  @override
  String voiceHoldLiveSub(String name) {
    return '$name akuwulira mangu ago ng\'onyigiridde eppeesa. Lita olwo oleme kuwulirwa. MB nga 0.5 buli ddakiika.';
  }

  @override
  String get voiceRadio => 'Okuyita kwa leediyo';

  @override
  String voiceRadioSub(String name) {
    return 'Nyigirira oyogere, okutuuka ku sikonda 15. $name akiwulira ng\'omaze okuta. Kirungi ku mutimbagano ogugenda mpola. MB nga 0.3 buli ddakiika.';
  }

  @override
  String get voiceOpen => 'Emboozi enzigule';

  @override
  String get voiceOpenSub =>
      'Akazindaalo ko kasigala kaggule, ng\'essimu. Nyiga okukazikiza. Keggalawo kokka ng\'ovudde mu app. MB nga 0.5 buli ddakiika gy\'oyogera.';

  @override
  String get voiceLive => 'Owulirwa kati. Lita okusirika.';

  @override
  String get voiceWait => 'Linda katono…';

  @override
  String get voiceMuted => 'Towulirwa. Nyiga oyogere';

  @override
  String get voiceMicOn => 'Akazindaalo kaggule. Nyiga okukazikiza';

  @override
  String voiceHear(String name) {
    return 'Wulira $name';
  }

  @override
  String get voiceHearSub =>
      'Kiggyeko oleme kuwulira munno. Ye asigala akuwulira.';

  @override
  String voiceNoLive(String name) {
    return 'App ya $name tennasobola ddoboozi lya butereevu. Kozesa okuyita kwa leediyo.';
  }

  @override
  String get voiceFull =>
      'Abantu bangi boogera butereevu kati. Kozesa okuyita kwa leediyo okumala eddakiika.';

  @override
  String get adPlain => 'Empaka eza bulijjo';

  @override
  String get adPlainSub => 'Endabika ya Licheckers eya bulijjo.';

  @override
  String get adWith => 'Empaka eziriko obulango';

  @override
  String adWithSub(String price) {
    return 'Kkampuni yo ku lupapula lw\'empaka ne mu buli muzannyo. Okuva ku $price.';
  }

  @override
  String get adDesign => 'Kola endabika';

  @override
  String get adTryFree =>
      'Gezaako buli ndabika ku bwereere. Osasula ng\'otonda empaka zokka.';

  @override
  String get adOne => 'Kkampuni emu';

  @override
  String get adTwo => 'Kkampuni bbiri';

  @override
  String adTwoSub(String price) {
    return 'Buli kkampuni esasula $price era erina oludda lwayo olw\'empiki.';
  }

  @override
  String get adBrand1 => 'Kkampuni 1 (empiki enjeru)';

  @override
  String get adBrand2 => 'Kkampuni 2 (empiki enzirugavu)';

  @override
  String get adBrand => 'Kkampuni yo';

  @override
  String get adName => 'Erinnya lya kkampuni';

  @override
  String get adPicture => 'Akabonero oba ekifaananyi';

  @override
  String get adPictureSub =>
      'PNG, JPG oba WebP, wansi wa MB 2. Omuntu akikebera ng\'abazannyi tebannakiraba.';

  @override
  String get adColour => 'Langi y\'empaka';

  @override
  String get adPieces => 'Ku mpiki';

  @override
  String get adNothing => 'Tewali';

  @override
  String get adWords => 'Ebigambo';

  @override
  String get adLogo => 'Akabonero';

  @override
  String get adWordsOn => 'Ebigambo ku mpiki';

  @override
  String get adTwoWords => 'Ebigambo eby\'enjawulo ku mpiki enzirugavu';

  @override
  String get adDarkWords => 'Ebigambo ku mpiki enzirugavu';

  @override
  String get adFits => 'Bituukirawo bulungi.';

  @override
  String get adSmall =>
      'Bituukirawo, naye bitono. Ebigambo ebimpi byangu okusoma.';

  @override
  String get adTooSmall =>
      'Biwanvu nnyo okusomebwa ku ssimu. Kozesa ennukuta ntono.';

  @override
  String get adLogoOk =>
      'Akabonero ko kakubibwa mu langi emu, kyekava kalabika bulungi ku njuuyi zombi.';

  @override
  String get adLogoNeeds => 'Sooka oteekeko akabonero oba ekifaananyi.';

  @override
  String get adLogoNo =>
      'Ekifaananyi kino tekirabika bulungi ku mpiki entono, kale ebigambo byo bye bikozesebwa. Akabonero akangu ku langi emu ke kasinga.';

  @override
  String get adPieceColours => 'Langi z\'empiki';

  @override
  String get adClassic => 'Eza bulijjo';

  @override
  String get adBrandColours => 'Langi za kkampuni';

  @override
  String get adOwn => 'Ezange';

  @override
  String get adLight => 'Oludda olweru';

  @override
  String get adDark => 'Oludda oluddugavu';

  @override
  String get adMoved =>
      'Tukyusa langi katono, waleme kubaawo atabula enjuuyi ebbiri.';

  @override
  String get adWall => 'Ekifaananyi emabega w\'empapula';

  @override
  String get adWallSub => 'Kitangaala mpola. Tekikwata ku lubaawo.';

  @override
  String get adWallOther => 'Kozesa ekifaananyi ekirala';

  @override
  String get adBoard => 'Olubaawo lwa bonna';

  @override
  String get adPage => 'Olupapula';

  @override
  String get adGame => 'Omuzannyo';

  @override
  String get adSee => 'Abantu balaba omuzannyo?';

  @override
  String get adcText => 'Ebigambo n\'amapeesa';

  @override
  String get adcLight => 'Empiki enjeru ku lubaawo';

  @override
  String get adcDark => 'Empiki enzirugavu ku lubaawo';

  @override
  String get adcSides => 'Enjuuyi ebbiri zaawukana';

  @override
  String get adcCalm => 'Emabega wateefu';

  @override
  String get adNotReady => 'Obulango tebunnaggwa. Bugguleewo obutereeze.';

  @override
  String get adNeedName => 'Wandiika erinnya lya kkampuni.';

  @override
  String get adNeedWords => 'Wandiika ebigambo by\'empiki.';

  @override
  String get adUse => 'Kozesa endabika eno';

  @override
  String adCost(String price) {
    return 'Obulango: $price';
  }

  @override
  String get adRules =>
      'Nnannyini Licheckers akebera obulango ng\'abazannyi tebannabulaba. Bwe bugaanibwa, ssente z\'obulango zidda mu nsawo yo. Empaka bwe zisazibwamu ng\'obulango bumaze okukkirizibwa, ssente z\'obulango tezidda.';

  @override
  String adInfo(String theme, String pieces, String wall) {
    return 'Obulango bukyusa endabika y\'empaka zino zokka. Tewali bubaka bubuukirawo, vidiyo wadde amaloboozi, era tewali kibikka lubaawo oba ssaawa. Ebweru w\'empaka app eba ya bulijjo.\n\nAkasiba ne langi: $theme ku buli kkampuni.\nEbigambo, akabonero oba langi ku mpiki: $pieces ku buli kkampuni.\nEkifaananyi emabega w\'empapula: $wall.\n\nEmpaka zirina okutandika oluvannyuma lw\'essaawa 6 oba okusingawo, omuntu akebere obulango.';
  }

  @override
  String adAdds(String price) {
    return '+ $price';
  }

  @override
  String get devices => 'Ebyuma byo';

  @override
  String get devicesSub => 'Laba ani ali munda. Ggyamu essimu gy\'obuze.';

  @override
  String get deviceHere => 'Ekyuma kino';

  @override
  String deviceSeen(String when) {
    return 'Kyasembayo okukozesebwa: $when';
  }

  @override
  String get deviceApp => 'App ya Licheckers';

  @override
  String get deviceUnknown => 'Ekyuma ekitamanyiddwa';

  @override
  String get eventsTitle => 'Ebyakyuse';

  @override
  String get eventPassword => 'Ekigambo ky\'okuyingira kyakyusibwa';

  @override
  String get eventPayout => 'Ennamba y\'ebirabo yakyusibwa';

  @override
  String get eventsWhy =>
      'Si ggwe? Ggyamu ebyuma ebirala olonde ekigambo ekipya.';

  @override
  String get proveTitle => 'Ggwe wuuyo?';

  @override
  String get proveWhy => 'Kino kikulu. Kakasa nate nti akawunti eno yiyo.';

  @override
  String get proveBack => 'Weebale. Kati kikole nate.';

  @override
  String proveOther(String email) {
    return 'Eyo akawunti ya Google endala. Yingira ne $email.';
  }

  @override
  String get signInPassword => 'Nnina ekigambo ky\'okuyingira';

  @override
  String get newWithGoogle =>
      'Oli mupya? Nyiga Google omulundi gumu ofune akawunti.';

  @override
  String get leakedPassword =>
      'Ababbi bamanyi ekigambo kino: kiri ku lukalala olw\'olwatu. Londa ekirala.';

  @override
  String get samePassword => 'Kino kye kigambo kyo. Londa ekipya.';

  @override
  String get wrongSignIn => 'Email oba ekigambo ky\'okuyingira si kituufu.';

  @override
  String get seatHere => 'Ali wano';

  @override
  String get seatNotYet => 'Tannatuuka';

  @override
  String get yourFriend => 'Mukwano gwo';

  @override
  String get ownLink =>
      'Oggudde linki yo ggwe kennyini. Mukwano gwo y\'alina okugiggulawo, ku ssimu ye, n\'akawunti ye oba ng\'omugenyi.';
}
