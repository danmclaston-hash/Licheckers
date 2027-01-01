// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class LPt extends L {
  LPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Licheckers';

  @override
  String get navPlay => 'Jogar';

  @override
  String get navTournaments => 'Torneios';

  @override
  String get navLearn => 'Aprender';

  @override
  String get navSettings => 'Definições';

  @override
  String get infoTooltip => 'O que é isto?';

  @override
  String get gotIt => 'Entendi';

  @override
  String get cancel => 'Cancelar';

  @override
  String get back => 'Voltar';

  @override
  String get create => 'Criar';

  @override
  String get add => 'Adicionar';

  @override
  String get remove => 'Remover';

  @override
  String get join => 'Entrar';

  @override
  String get white => 'Brancas';

  @override
  String get black => 'Pretas';

  @override
  String get you => 'Você';

  @override
  String get free => 'Grátis';

  @override
  String get none => 'Nenhum';

  @override
  String get all => 'Todos';

  @override
  String get variant_english => 'Inglesas (americanas)';

  @override
  String get variant_international => 'Internacionais';

  @override
  String get variant_brazilian => 'Brasileiras';

  @override
  String get variant_russian => 'Russas';

  @override
  String get variant_italian => 'Italianas';

  @override
  String get variant_spanish => 'Espanholas';

  @override
  String get variant_turkish => 'Turcas (Dama)';

  @override
  String get variant_frisian => 'Frísias';

  @override
  String get variant_canadian => 'Canadenses';

  @override
  String get tagFlyingKings => 'damas voadoras';

  @override
  String get tagShortKings => 'damas curtas';

  @override
  String get tagStraightMoves => 'movimentos em linha reta';

  @override
  String get tagCaptures8 => 'capturas em 8 direções';

  @override
  String get tagMenNoKings => 'pedras não capturam damas';

  @override
  String get tagFreeChoice => 'captura à escolha';

  @override
  String get tagMenForward => 'pedras só capturam para a frente';

  @override
  String get tagMustTakeMost => 'capturar o máximo é obrigatório';

  @override
  String get howToPlay => 'Como jogar';

  @override
  String ruleBoardDiag(int size, int count) {
    return 'Tabuleiro: ${size}x$size. Cada jogador começa com $count pedras nas casas escuras.';
  }

  @override
  String ruleBoardAll(int size, int count) {
    return 'Tabuleiro: ${size}x$size. Cada jogador começa com $count pedras, usando todas as casas.';
  }

  @override
  String get ruleWhiteFirst => 'As brancas começam.';

  @override
  String get ruleBlackFirst => 'As pretas começam.';

  @override
  String get ruleMenMoveDiag =>
      'As pedras andam uma casa na diagonal para a frente.';

  @override
  String get ruleMenMoveStraight =>
      'As pedras andam uma casa em frente ou para o lado.';

  @override
  String get ruleMenCapture8 =>
      'As pedras capturam nas 8 direções: na diagonal e em linha reta.';

  @override
  String get ruleMenCaptureStraight =>
      'As pedras capturam saltando em frente ou para o lado.';

  @override
  String get ruleMenCaptureBoth =>
      'As pedras capturam para a frente e para trás.';

  @override
  String get ruleMenCaptureForward => 'As pedras só capturam para a frente.';

  @override
  String get ruleMenNoKings => 'Uma pedra não pode capturar uma dama.';

  @override
  String get ruleKingsFlyDiag =>
      'As damas voam: deslizam quantas casas vazias quiserem na diagonal e podem capturar de longe.';

  @override
  String get ruleKingsFlyStraight =>
      'As damas voam: deslizam quantas casas vazias quiserem em linha reta e podem capturar de longe.';

  @override
  String get ruleKingsShort => 'As damas andam uma casa em qualquer diagonal.';

  @override
  String get ruleMustCapture =>
      'Se puder capturar, tem de capturar. Uma sequência de capturas tem de ser terminada.';

  @override
  String get rulePriorityNone =>
      'Se houver várias capturas possíveis, você escolhe qual.';

  @override
  String get rulePriorityMax =>
      'Tem de escolher a captura que leva mais peças.';

  @override
  String get rulePrioritySpanish =>
      'Tem de capturar o máximo de peças. Se empatar, a captura com mais damas.';

  @override
  String get rulePriorityItalian =>
      'Tem de capturar o máximo de peças. Se empatar: capturar com a dama, depois levar mais damas, depois a sequência que encontra uma dama primeiro.';

  @override
  String get rulePriorityFrisian =>
      'Tem de capturar o maior valor (uma dama vale um pouco menos que duas pedras). Se empatar, é a dama que captura.';

  @override
  String get ruleRemoveAsJumped =>
      'Uma peça capturada sai do tabuleiro no momento em que é saltada.';

  @override
  String get ruleRemoveAfter =>
      'As peças capturadas saem juntas depois da jogada. Até lá bloqueiam o caminho e não podem ser saltadas duas vezes.';

  @override
  String get ruleNoTurnBack =>
      'Dentro de uma captura não pode voltar para trás 180 graus.';

  @override
  String get rulePromoStop =>
      'Uma pedra que chega à última fila vira dama e a jogada termina.';

  @override
  String get rulePromoAsMan =>
      'Uma pedra só vira dama se a jogada TERMINAR na última fila. Se só passar por lá numa captura, continua pedra.';

  @override
  String get rulePromoAsKing =>
      'Uma pedra que chega à última fila durante uma captura vira dama na hora e continua a capturar como dama.';

  @override
  String ruleKingLimit(int n) {
    return 'A mesma dama só pode fazer $n jogadas sem captura seguidas enquanto você ainda tiver pedras.';
  }

  @override
  String get ruleLose => 'Perde quem fica sem peças ou sem jogadas possíveis.';

  @override
  String ruleDraw(int n) {
    return 'Empate: a mesma posição três vezes, ou $n jogadas de cada um sem captura e sem mover pedra.';
  }

  @override
  String get sectionGame => 'Jogo';

  @override
  String get variantsInfoTitle => 'Variantes';

  @override
  String get variantsInfoText =>
      'As damas jogam-se com regras diferentes pelo mundo. Escolha uma aqui. Abra Aprender para ler as regras de cada jogo.';

  @override
  String get opponent => 'Adversário';

  @override
  String get computer => 'Computador';

  @override
  String get twoPlayers => 'Dois jogadores';

  @override
  String get botLevelsTitle => 'Níveis do computador';

  @override
  String get botLevelsText =>
      'Há 18 jogadores do computador. O nível 1 joga quase ao acaso. Os níveis mais altos veem mais jogadas à frente e erram menos. Os mais altos pensam alguns segundos.';

  @override
  String levelN(int n) {
    return 'Nível $n';
  }

  @override
  String get passDevice => 'Passe o aparelho depois de cada jogada.';

  @override
  String get yourColour => 'A sua cor';

  @override
  String get startGame => 'Começar jogo';

  @override
  String get bot1 => 'Joga quase ao acaso e adora entregar peças.';

  @override
  String get bot2 =>
      'Só está aqui para se divertir. Cai muitas vezes nas suas capturas.';

  @override
  String get bot3 => 'Está a aprender o básico. Sabe que capturar é bom.';

  @override
  String get bot4 => 'O jogador médio da praça. Sólido mas previsível.';

  @override
  String get bot5 =>
      'Começa a procurar capturas duplas e o controle do centro.';

  @override
  String get bot6 => 'Muito cauteloso. Prefere manter as peças na última fila.';

  @override
  String get bot7 => 'Ataca sem parar. Gosta de forçar trocas.';

  @override
  String get bot8 => 'Frequentador do clube de damas do bairro.';

  @override
  String get bot9 => 'Estuda a teoria. Muito eficiente no final.';

  @override
  String get bot10 => 'Campeão regional. Pouquíssimos erros.';

  @override
  String get bot11 =>
      'Visão tática profunda. Vai prender a sua dama com facilidade.';

  @override
  String get bot12 => 'Vê longe. Controla o ritmo do jogo.';

  @override
  String get bot13 => 'Força de nível nacional. Muito difícil de vencer.';

  @override
  String get bot14 =>
      'Posicionamento de nível mundial. Cada jogada tem um propósito.';

  @override
  String get bot15 => 'Reconhece padrões como uma máquina. Implacável.';

  @override
  String get bot16 => 'Uma fera. Castiga a menor imprecisão.';

  @override
  String get bot17 => 'Cálculo de nível de supercomputador.';

  @override
  String get bot18 =>
      'O computador mais forte aqui: pensa tão fundo quanto o tempo deixa.';

  @override
  String get noGame => 'Nenhum jogo';

  @override
  String get moves => 'Jogadas';

  @override
  String get mustCapture => 'Tem de capturar';

  @override
  String isThinking(String name) {
    return '$name está a pensar…';
  }

  @override
  String toMove(String name) {
    return 'Vez de $name';
  }

  @override
  String drawBecause(String reason) {
    return 'Empate · $reason';
  }

  @override
  String wonBecause(String name, String reason) {
    return '$name venceu · $reason';
  }

  @override
  String get reasonResign => 'desistência';

  @override
  String get reasonNoMoves => 'sem jogadas possíveis';

  @override
  String get reasonRepetition => 'mesma posição três vezes';

  @override
  String reasonNoProgress(int n) {
    return '$n jogadas de cada um sem progresso';
  }

  @override
  String get undo => 'Desfazer';

  @override
  String get playAgain => 'Jogar de novo';

  @override
  String get resign => 'Desistir';

  @override
  String get resignQ => 'Desistir deste jogo?';

  @override
  String get resignBody => 'O seu adversário vence.';

  @override
  String get keepPlaying => 'Continuar a jogar';

  @override
  String get noMovesYet => 'Ainda sem jogadas';

  @override
  String get language => 'Idioma';

  @override
  String get languagePhone => 'Idioma do telefone';

  @override
  String get translationNote =>
      'As traduções são novas. Algumas palavras ainda podem precisar de revisão por um falante nativo.';

  @override
  String get display => 'Ecrã';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get textSize => 'Tamanho do texto';

  @override
  String get showInfo => 'Mostrar botões de informação';

  @override
  String get showInfoSub => 'Os pequenos botões (i) que explicam as coisas';

  @override
  String get boardAndPieces => 'Tabuleiro e peças';

  @override
  String get yourLookTitle => 'Só o seu ecrã';

  @override
  String get yourLookText =>
      'Estas escolhas só mudam o seu ecrã. Num jogo online o adversário mantém o seu próprio tabuleiro e peças.';

  @override
  String get board => 'Tabuleiro';

  @override
  String get pieces => 'Peças';

  @override
  String get squareNumbers => 'Números das casas';

  @override
  String get showLegal => 'Mostrar jogadas possíveis';

  @override
  String get showLegalSub =>
      'Pontos onde a peça pode ir, e um anel nas peças que têm de capturar';

  @override
  String get pieceAnimation => 'Animação das peças';

  @override
  String get animOff => 'Desligada';

  @override
  String get animFast => 'Rápida';

  @override
  String get animNormal => 'Normal';

  @override
  String get animSlow => 'Lenta';

  @override
  String get rulesOfVariants => 'Regras de cada variante';

  @override
  String get rulesOfVariantsSub => 'Como se joga cada um dos 9 jogos';

  @override
  String get installApp => 'Instalar app';

  @override
  String get installAppSub =>
      'Ponha o Licheckers no ecrã inicial. Funciona offline.';

  @override
  String get board_walnut => 'Nogueira';

  @override
  String get board_forest => 'Floresta';

  @override
  String get board_ocean => 'Oceano';

  @override
  String get board_midnight => 'Meia-noite';

  @override
  String get board_sunset => 'Pôr do sol';

  @override
  String get board_clear_green => 'Verde nítido';

  @override
  String get board_clear_brown => 'Castanho nítido';

  @override
  String get board_clear_blue => 'Azul nítido';

  @override
  String get board_clear_red => 'Vermelho nítido';

  @override
  String get board_contrast => 'Alto contraste';

  @override
  String get piece_classic => 'Clássicas';

  @override
  String get piece_wood => 'Madeira';

  @override
  String get piece_glass => 'Vidro';

  @override
  String get piece_ruby => 'Marfim e rubi';

  @override
  String get piece_flat => 'Planas';

  @override
  String get installTitle => 'Instalar o Licheckers';

  @override
  String get installBody =>
      'Abre mais depressa, funciona offline, sem loja de apps.';

  @override
  String get installNow => 'Instalar';

  @override
  String get notNow => 'Agora não';

  @override
  String get installIosTitle => 'Adicionar ao ecrã inicial';

  @override
  String get installIosBody =>
      'No Safari, toque no botão Partilhar e depois em “Adicionar ao ecrã principal”.';

  @override
  String get installDone => 'O Licheckers está instalado.';

  @override
  String get clock_bullet => 'Bullet';

  @override
  String get clock_blitz => 'Blitz';

  @override
  String get clock_rapid => 'Rápido';

  @override
  String get clock_classic => 'Clássico';

  @override
  String startsIn(String time) {
    return 'Começa em $time';
  }

  @override
  String liveEndsIn(String time) {
    return 'Ao vivo: termina em $time';
  }

  @override
  String get finished => 'Terminado';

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
    String _temp0 = intl.Intl.selectLogic(n, {'other': '$nº'});
    return '$_temp0';
  }

  @override
  String get arena => 'Arena';

  @override
  String get swiss => 'Suíço';

  @override
  String get createTournament => 'Criar um torneio';

  @override
  String get clockTypesText =>
      'Bullet: 1 a 2 minutos cada, muito rápido.\nBlitz: 3 a 5 minutos cada.\nRápido: 10 a 15 minutos cada.\nClássico: 20 a 30 minutos cada.\n\nUm segundo número como 3+2 quer dizer que se somam 2 segundos depois de cada jogada.';

  @override
  String get yours => 'Seu';

  @override
  String get joinedTag => 'Inscrito';

  @override
  String presentedBy(String names) {
    return 'Apresentado por $names';
  }

  @override
  String hostedBy(String host) {
    return 'Organizado por $host';
  }

  @override
  String get entry => 'Inscrição';

  @override
  String get prizePool => 'Prémios';

  @override
  String get players => 'Jogadores';

  @override
  String get createTitle => 'Criar torneio';

  @override
  String get secAbout => '1. Sobre';

  @override
  String get tournamentName => 'Nome do torneio';

  @override
  String get secFormat => '2. Formato';

  @override
  String get arenaInfo =>
      'Entre quando quiser antes do fim. Jogue o máximo de jogos que puder. Vitória vale 3 pontos, empate 1, derrota 0. Quem tiver mais pontos no fim do relógio vence.\n\nIdeal para muita gente, porque dá para chegar atrasado.';

  @override
  String get swissInfo =>
      'Um número fixo de rondas. Em cada ronda você joga com alguém de pontuação parecida. Todos jogam todas as rondas. Quem tiver mais pontos depois da última ronda vence.\n\nIdeal para eventos menores e sérios (até cerca de 200 jogadores). Só pode entrar antes da ronda 1.';

  @override
  String get notEnoughRounds =>
      'Não há tempo para 3 rondas. Aumente o torneio ou acelere o relógio.';

  @override
  String roundsFit(int n, int max) {
    return 'Rondas: $n (cabem até $max)';
  }

  @override
  String get secClock => '3. Relógio';

  @override
  String get clockTitle => 'Relógio';

  @override
  String get clockInfo =>
      'Todo jogo de torneio tem relógio, para que um jogador lento não pare o evento inteiro. O segundo número são os segundos somados depois de cada jogada.';

  @override
  String minutesPerPlayer(int n) {
    return 'Minutos por jogador: $n';
  }

  @override
  String secondsAdded(int n) {
    return 'Segundos somados a cada jogada: $n';
  }

  @override
  String longGame(String clock, int n) {
    return '$clock. Um jogo longo dura cerca de $n minutos.';
  }

  @override
  String get secWhen => '4. Quando';

  @override
  String get whenTitle => 'Início e duração';

  @override
  String get whenInfo =>
      'Os torneios são curtos de propósito: 30 minutos a 4 horas. Os jogadores veem uma contagem até ao início e depois até ao fim. Não se emparelham jogos novos nos últimos minutos; os que estão a decorrer podem terminar.';

  @override
  String get in1h => 'Daqui a 1 hora';

  @override
  String get in3h => 'Daqui a 3 horas';

  @override
  String get in8h => 'Daqui a 8 horas';

  @override
  String get pickDateTime => 'Escolher data e hora';

  @override
  String startsAt(String time) {
    return 'Começa: $time';
  }

  @override
  String lengthIs(String d) {
    return 'Duração: $d';
  }

  @override
  String endsAt(String time) {
    return 'Termina: $time';
  }

  @override
  String roundsFitIn(int n, String d) {
    return 'Cabem cerca de $n rondas em $d.';
  }

  @override
  String get secMoney => '5. Jogadores e dinheiro';

  @override
  String get moneyTitle => 'Como funciona o dinheiro';

  @override
  String moneyInfo(int pct) {
    return 'Você bloqueia todo o prémio ao criar o torneio. Os jogadores pagam a inscrição para entrar. Os vencedores são pagos com o seu prémio bloqueado. As inscrições são suas. A plataforma fica com $pct% só do seu lucro (inscrições menos prémio). Se as inscrições não cobrirem o prémio, a plataforma não fica com nada.\n\nSe o torneio for cancelado antes de começar, todos são reembolsados. Depois de começar, o dinheiro fica bloqueado.';
  }

  @override
  String get minPlayers => 'Mín. de jogadores';

  @override
  String get maxPlayers => 'Máx. de jogadores';

  @override
  String get entryFee => 'Inscrição';

  @override
  String get winnerSplit => 'Divisão dos prémios';

  @override
  String get winnerSplitInfo =>
      'Como o prémio se divide pelos primeiros lugares. As sobras do arredondamento vão para o primeiro lugar.';

  @override
  String get split_winner => 'O vencedor leva tudo';

  @override
  String get split_top3 => 'Top 3';

  @override
  String get split_top5 => 'Top 5';

  @override
  String get whatIf => 'E se entrarem estes jogadores?';

  @override
  String get whatIfTitle => 'O seu dinheiro, calculado';

  @override
  String get whatIfInfo =>
      'Mova o controlo para ver quanto ganharia. A parte da plataforma sai só do seu lucro.';

  @override
  String get feesCollected => 'Inscrições recebidas';

  @override
  String get poolYouLocked => 'Prémio que bloqueou';

  @override
  String platformShare(int pct) {
    return 'Parte da plataforma ($pct% do lucro)';
  }

  @override
  String get youEndWith => 'Fica com';

  @override
  String breakEven(int n) {
    return 'Empata as contas com $n jogadores. Abaixo disso perde parte do prémio.';
  }

  @override
  String get secSponsor => '6. Publicidade (opcional)';

  @override
  String get upload => 'Carregar';

  @override
  String get fromLink => 'De um link';

  @override
  String get linkTitle => 'Adicionar imagem de um link';

  @override
  String get linkHelp =>
      'Cole o endereço da própria imagem (costuma terminar em .png ou .jpg). Alguns sites impedem outras apps de usar as suas imagens. Se acontecer, descarregue a imagem e use Carregar.';

  @override
  String somethingWrong(String error) {
    return 'Algo correu mal: $error';
  }

  @override
  String get secOptions => '7. Opções';

  @override
  String get allowVoice => 'Permitir conversa por voz nos jogos';

  @override
  String get allowVoiceSub =>
      'Os jogadores continuam a escolher se falam ou não';

  @override
  String get watchDelay => 'Atraso da transmissão';

  @override
  String get watchDelayTitle => 'Atraso da transmissão';

  @override
  String get watchDelayInfo =>
      'Outras pessoas podem ver os melhores jogos ao vivo. Nos torneios pagos veem com alguns segundos de atraso, para ninguém soprar a melhor jogada a um jogador.';

  @override
  String seconds(int n) {
    return '$n s';
  }

  @override
  String moreProblems(String first, int n) {
    return '$first  (+$n outros)';
  }

  @override
  String get youPayNow => 'Paga agora';

  @override
  String get lockAndCreate => 'Bloquear prémio e criar';

  @override
  String get confirmTitle => 'Bloquear o prémio e criar?';

  @override
  String confirmPay(String total) {
    return 'Paga $total agora:';
  }

  @override
  String confirmPool(String amount) {
    return 'Prémio (bloqueado): $amount';
  }

  @override
  String confirmFee(String amount) {
    return 'Taxa de criação: $amount';
  }

  @override
  String get confirmRules =>
      'Se o torneio for cancelado antes de começar, cada jogador recebe a inscrição de volta e o prémio volta para si. Depois de começar, o prémio fica bloqueado até os vencedores serem pagos.';

  @override
  String get p_nameShort => 'Dê um nome ao torneio (3 letras ou mais).';

  @override
  String p_clockRange(String type) {
    return 'O relógio está fora do intervalo $type.';
  }

  @override
  String get p_lengthRange =>
      'A duração tem de ser entre 30 minutos e 4 horas.';

  @override
  String get p_startSoon => 'Comece pelo menos 30 minutos depois de agora.';

  @override
  String get p_sponsoredStartSoon =>
      'Torneios patrocinados têm de começar pelo menos 6 horas depois de agora, para as imagens serem verificadas.';

  @override
  String p_swissFew(int n) {
    return 'Só cabem $n rondas suíças. Aumente a duração ou acelere o relógio.';
  }

  @override
  String p_swissTooMany(int n) {
    return 'Cabem no máximo $n rondas neste tempo.';
  }

  @override
  String get p_arenaTooSlow =>
      'Este relógio é lento demais para esta duração. Aumente o torneio ou acelere o relógio.';

  @override
  String get p_minPlayers => 'São precisos pelo menos 2 jogadores.';

  @override
  String get p_maxBelowMin =>
      'O máximo de jogadores tem de ser pelo menos o mínimo.';

  @override
  String p_poolTooSmall(String amount) {
    return 'O prémio tem de ser de pelo menos $amount.';
  }

  @override
  String p_prizesNeedPlayers(int n) {
    return '$n prémios precisam de pelo menos $n jogadores.';
  }

  @override
  String get e_svg =>
      'Ficheiros SVG serão aceites quando o servidor os puder converter com segurança. Por agora use PNG ou JPG.';

  @override
  String get e_type => 'Use uma imagem PNG, JPG ou WebP.';

  @override
  String get e_big => 'A imagem é grande demais. Mantenha-a abaixo de 2 MB.';

  @override
  String get e_empty => 'O ficheiro está vazio.';

  @override
  String get e_https => 'Use um link completo que comece por https://';

  @override
  String get e_link =>
      'Não foi possível abrir esse link. Alguns sites impedem outras apps de usar as suas imagens. Descarregue a imagem e use Carregar.';

  @override
  String e_http(String code) {
    return 'O site respondeu com um erro ($code).';
  }

  @override
  String get e_webpage =>
      'Esse link é uma página web, não uma imagem. Abra a própria imagem e copie o endereço.';

  @override
  String get e_notPicture =>
      'Este ficheiro não é uma imagem que consigamos ler.';

  @override
  String get joinForFree => 'Entrar grátis';

  @override
  String joinFor(String price) {
    return 'Entrar por $price';
  }

  @override
  String get created =>
      'Torneio criado. Partilhe o link abaixo para as pessoas entrarem.';

  @override
  String fromTo(String start, String end, String d) {
    return '$start até $end  ($d)';
  }

  @override
  String get invitePeople => 'Convidar pessoas';

  @override
  String get shareLinkTitle => 'Link de partilha';

  @override
  String get shareLinkInfo =>
      'Envie este link no WhatsApp ou em qualquer lugar. Ele abre este torneio. Quem é novo cria uma conta primeiro e depois entra.';

  @override
  String get copyLink => 'Copiar link';

  @override
  String get linkCopied => 'Link copiado.';

  @override
  String get prizes => 'Prémios';

  @override
  String joinedCount(int n, int min, int max) {
    return '$n inscritos (mín. $min, máx. $max)';
  }

  @override
  String get howItWorks => 'Como funciona';

  @override
  String get pointsTitle => 'Pontos e desempates';

  @override
  String get pointsInfo =>
      'Vitória 3 pontos, empate 1, derrota 0. Com os mesmos pontos, fica à frente quem tem mais vitórias, depois o confronto direto, depois a força dos adversários, depois menos jogos, depois quem chegou primeiro à pontuação. Por isso há sempre só um primeiro lugar.';

  @override
  String get arenaShort =>
      'Arena: jogue quantas partidas puder. Ganha quem tiver mais pontos quando o tempo acabar.';

  @override
  String swissShort(int n) {
    return 'Suíço: $n rondas. Em cada ronda joga com alguém de pontuação parecida. Entre antes da ronda 1.';
  }

  @override
  String get pointsLine => 'Vitória = 3 pontos · Empate = 1 · Derrota = 0';

  @override
  String get voiceOn =>
      'A conversa por voz é permitida (se os dois aceitarem).';

  @override
  String get voiceOff => 'A conversa por voz está desligada neste torneio.';

  @override
  String get watchNoDelay => 'Ao vivo: sem atraso.';

  @override
  String watchDelayed(int n) {
    return 'A transmissão tem $n segundos de atraso.';
  }

  @override
  String get quickEasy => 'Fácil';

  @override
  String get quickMedium => 'Médio';

  @override
  String get quickHard => 'Difícil';

  @override
  String get twoPlayersSub => 'um aparelho';

  @override
  String get customTile => 'Personalizado';

  @override
  String get customSub => 'as suas escolhas';

  @override
  String get customTitle => 'Jogo personalizado';

  @override
  String get chooseVariant => 'Escolher um jogo';

  @override
  String get nextTournament => 'Próximo torneio';

  @override
  String get noClock => 'Sem relógio';

  @override
  String get reasonTimeout => 'o tempo acabou';

  @override
  String get newGame => 'Novo jogo';

  @override
  String get sounds => 'Sons e vibração';

  @override
  String get soundsSub => 'Jogadas, capturas, damas, pouco tempo e fim do jogo';

  @override
  String get prevMove => 'Jogada anterior';

  @override
  String get nextMove => 'Jogada seguinte';

  @override
  String get backToGame => 'Voltar ao jogo';

  @override
  String get flipBoard => 'Virar o tabuleiro';

  @override
  String get reviewGame => 'Analisar a partida';

  @override
  String get more => 'Mais';

  @override
  String get copyPdn => 'Copiar partida (PDN)';

  @override
  String get pdnCopied => 'Partida copiada. Cole onde quiser para partilhar.';

  @override
  String get qBest => 'Melhor';

  @override
  String get qGood => 'Boa';

  @override
  String get qInaccuracy => 'Imprecisão';

  @override
  String get qMistake => 'Erro';

  @override
  String get qBlunder => 'Erro grave';

  @override
  String accuracy(int pct) {
    return '$pct% de precisão';
  }

  @override
  String reviewing(int done, int steps) {
    return 'A analisar o lance $done de $steps…';
  }

  @override
  String get nextMistake => 'Próximo erro';

  @override
  String get onlyMove => 'O único lance legal.';

  @override
  String bestWas(String move) {
    return 'Melhor era $move.';
  }

  @override
  String get showBest => 'Ver o melhor';

  @override
  String get showPlayed => 'Ver o jogado';

  @override
  String get dailyPuzzle => 'Problema do dia';

  @override
  String get dailySub => 'Um problema novo todos os dias.';

  @override
  String get dailyDone => 'Resolvido hoje. Volte amanhã!';

  @override
  String get puzzles => 'Problemas';

  @override
  String puzzlesSub(String r, int n) {
    return 'Rating $r · $n resolvidos';
  }

  @override
  String get noPuzzles => 'Ainda não há problemas para este jogo.';

  @override
  String findBest(String side) {
    return 'Encontre o melhor lance para as $side.';
  }

  @override
  String get keepGoing => 'Bom! Continue.';

  @override
  String get notBest => 'Esse não é o melhor lance.';

  @override
  String get solved => 'Resolvido!';

  @override
  String get solutionShown => 'Esta é a solução.';

  @override
  String puzzleRating(String r) {
    return 'Rating $r';
  }

  @override
  String streak(int n) {
    return 'Sequência $n';
  }

  @override
  String puzzleLevel(int n) {
    return 'Nível $n';
  }

  @override
  String get hint => 'Dica';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get showSolution => 'Ver solução';

  @override
  String get nextPuzzle => 'Próximo problema';

  @override
  String get lessons => 'Lições';

  @override
  String get rulesTitle => 'Regras de cada jogo';

  @override
  String stepOf(int done, int steps) {
    return 'Passo $done de $steps';
  }

  @override
  String stepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n passos',
      one: '1 passo',
    );
    return '$_temp0';
  }

  @override
  String get lessonWellDone => 'Muito bem!';

  @override
  String get lessonNotQuite => 'Ainda não. Tente de novo.';

  @override
  String get next => 'Seguinte';

  @override
  String get finish => 'Concluir';

  @override
  String get lsMoveTitle => 'Mover as pedras';

  @override
  String get lsMove1 =>
      'As pedras andam uma casa na diagonal para a frente. Toque na sua pedra e depois num ponto.';

  @override
  String get lsMove2 => 'Agora leve a sua pedra à casa marcada.';

  @override
  String get lsCaptureTitle => 'Capturar';

  @override
  String get lsCapture1 =>
      'Salte sobre uma peça adversária para a casa vazia atrás dela. A peça é capturada.';

  @override
  String get lsCapture2 =>
      'Quando pode capturar, tem de capturar. A peça assinalada tem de saltar.';

  @override
  String get lsMultiTitle => 'Capturas múltiplas';

  @override
  String get lsMulti1 =>
      'Depois de um salto, continue a saltar se puder. Capture as duas peças num só lance.';

  @override
  String get lsMulti2 => 'Agora capture três peças num só lance.';

  @override
  String get lsKingTitle => 'Damas';

  @override
  String get lsKing1 => 'Chegue à última fila e a sua pedra torna-se dama.';

  @override
  String get lsKing2 =>
      'As damas andam e capturam também para trás. Capture com a sua dama.';

  @override
  String get lsFlyTitle => 'Damas voadoras';

  @override
  String get lsShotTitle => 'A sua primeira tática: duas por uma';

  @override
  String get lsShot1 =>
      'Dê uma pedra para o adversário ser obrigado a capturá-la. Depois capture duas! Encontre o lance.';

  @override
  String get lsWinTitle => 'Ganhar a partida';

  @override
  String get lsWin1 =>
      'Ganha quando o adversário fica sem peças ou não pode jogar. Capture a última peça.';

  @override
  String get myGames => 'As minhas partidas';

  @override
  String get recentGames => 'Partidas recentes';

  @override
  String get seeAll => 'Ver todas';

  @override
  String get noGamesYet =>
      'As suas partidas terminadas aparecem aqui, prontas a analisar.';

  @override
  String gamesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n partidas',
      one: '1 partida',
    );
    return '$_temp0';
  }

  @override
  String get importPdn => 'Abrir partida PDN';

  @override
  String get pastePdnHint => 'Cole aqui o texto da partida';

  @override
  String get pdnInvalid => 'Este texto não é uma partida legível.';

  @override
  String pdnBadMove(int n) {
    return 'O lance $n não é legal neste jogo.';
  }

  @override
  String get deleteGame => 'Apagar';

  @override
  String get reasonAbandoned => 'o adversário saiu';

  @override
  String get reasonAgreed => 'acordo';

  @override
  String get reasonAborted => 'anulada';

  @override
  String get playOnline => 'Jogar online';

  @override
  String playersOnline(int n) {
    return '$n online';
  }

  @override
  String get offline => 'Offline';

  @override
  String get connecting => 'A ligar…';

  @override
  String get guestCasual =>
      'Está a jogar como convidado: só partidas amigáveis. Entre para partidas com rating.';

  @override
  String get playFriend => 'Jogar com um amigo';

  @override
  String get watchTv => 'Assistir';

  @override
  String get continueGame => 'A sua partida continua: voltar';

  @override
  String get lookingForOpponent => 'À procura de adversário…';

  @override
  String get clockLabel => 'Relógio';

  @override
  String get randomColour => 'Aleatório';

  @override
  String get makeLink => 'Criar link de convite';

  @override
  String get sendThisLink => 'Envie este link ao seu amigo:';

  @override
  String orCode(String code) {
    return 'ou o código $code';
  }

  @override
  String get waitingForFriend => 'À espera que o seu amigo o abra…';

  @override
  String get haveCode => 'Um amigo deu-lhe um código?';

  @override
  String get enterCode => 'Código ou link';

  @override
  String get watching => 'Está a assistir a esta partida.';

  @override
  String get drawOffered => 'O adversário propõe empate.';

  @override
  String get takebackOffered => 'O adversário pede para voltar atrás um lance.';

  @override
  String get rematchOffered => 'O adversário quer a desforra.';

  @override
  String get accept => 'Aceitar';

  @override
  String get decline => 'Não';

  @override
  String get drawDeclined => 'Empate recusado.';

  @override
  String get takebackDeclined => 'Pedido recusado.';

  @override
  String get rematchDeclined => 'Desforra recusada.';

  @override
  String opponentLeftWait(int n) {
    return 'O adversário saiu. Pode reclamar a vitória dentro de $n s.';
  }

  @override
  String get opponentLeft => 'O adversário saiu.';

  @override
  String get claimWin => 'Reclamar a vitória';

  @override
  String ratingChange(String rating, String change) {
    return 'O seu rating: $rating ($change)';
  }

  @override
  String get newOpponent => 'Novo adversário';

  @override
  String get rematch => 'Desforra';

  @override
  String get rematchSent => 'Desforra pedida';

  @override
  String get abort => 'Cancelar partida';

  @override
  String get offerDraw => 'Propor empate';

  @override
  String get drawSent => 'Empate proposto';

  @override
  String get askTakeback => 'Pedir para voltar atrás';

  @override
  String get chat => 'Conversa';

  @override
  String get showChat => 'Mostrar';

  @override
  String get hideChat => 'Ocultar';

  @override
  String get noChat => 'Diga olá!';

  @override
  String get typeMessage => 'Mensagem';

  @override
  String get send => 'Enviar';

  @override
  String get chatHello => 'Olá!';

  @override
  String get chatGoodLuck => 'Boa sorte!';

  @override
  String get chatHaveFun => 'Divirta-se!';

  @override
  String get chatThanks => 'Obrigado!';

  @override
  String get chatWellPlayed => 'Bem jogado!';

  @override
  String get chatOops => 'Ups!';

  @override
  String get chatGoodGame => 'Boa partida!';

  @override
  String get chatRematch => 'Desforra?';

  @override
  String get errGeneric => 'Algo correu mal. Tente de novo.';

  @override
  String get errNoChallenge => 'Esse código não é válido ou expirou.';

  @override
  String get errNeedsAccount => 'Entre na conta para fazer isto.';

  @override
  String get errNeedsEntry => 'Entre no torneio primeiro.';

  @override
  String get errTournamentFull => 'O torneio está cheio.';

  @override
  String get errTournamentClosed => 'O torneio terminou.';

  @override
  String get errTooFast => 'Mais devagar, por favor.';

  @override
  String get account => 'Conta';

  @override
  String get accountsOff => 'As contas online ainda não estão ativas.';

  @override
  String get signIn => 'Entrar';

  @override
  String get signInWhy =>
      'Uma conta guarda o seu rating e dá acesso a torneios pagos e à carteira.';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get username => 'Nome de utilizador';

  @override
  String get usernameRule => '3 a 20 letras, números ou _';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Palavra-passe';

  @override
  String get passwordRule => 'Use pelo menos 8 caracteres.';

  @override
  String get checkEmail =>
      'Veja o seu e-mail para confirmar a conta e depois entre.';

  @override
  String get signInGoogle => 'Entrar com Google';

  @override
  String get haveAccount => 'Já tenho conta';

  @override
  String get noAccount => 'É novo? Crie uma conta';

  @override
  String get forgotPassword => 'Esqueceu a palavra-passe?';

  @override
  String get resetSent =>
      'Enviámos um e-mail para definir uma nova palavra-passe.';

  @override
  String get signOut => 'Sair';

  @override
  String get changeUsername => 'Mudar nome';

  @override
  String get usernameTaken => 'Esse nome já existe.';

  @override
  String get ratings => 'Ratings';

  @override
  String get noRatingsYet => 'Jogue uma partida com rating para ter um rating.';

  @override
  String get wallet => 'Carteira';

  @override
  String get balance => 'Saldo';

  @override
  String get addMoney => 'Adicionar';

  @override
  String get takeOut => 'Levantar';

  @override
  String get payoutDetails => 'Dados de pagamento';

  @override
  String get history => 'Histórico';

  @override
  String get noHistory => 'Ainda nada.';

  @override
  String get walletSafety =>
      'O dinheiro passa só por MTN, Airtel e outras redes de dinheiro móvel. Nunca pedimos o seu PIN.';

  @override
  String get approveOnPhone => 'Aprove o pagamento no telemóvel';

  @override
  String get approveOnPhoneSub =>
      'Introduza o PIN na mensagem que aparece. Este ecrã atualiza-se sozinho.';

  @override
  String get phoneNumber => 'Número de dinheiro móvel';

  @override
  String get amountUgx => 'Valor (UGX)';

  @override
  String get continueText => 'Continuar';

  @override
  String get soon => 'em breve';

  @override
  String get testMoney => 'Dinheiro de teste';

  @override
  String get paymentFailed => 'O pagamento não foi concluído.';

  @override
  String get paymentSlow =>
      'A rede ainda não respondeu. Veja o histórico daqui a alguns minutos.';

  @override
  String get withdrawSent => 'Enviado. O dinheiro chega ao telemóvel em breve.';

  @override
  String sendsTo(String network, String number) {
    return 'Envia para $network $number';
  }

  @override
  String get networkNotConnected => 'Esta rede ainda não está ligada.';

  @override
  String get badAmount => 'Verifique o valor.';

  @override
  String get badNumber => 'Verifique o número.';

  @override
  String get notEnoughMoney => 'Saldo insuficiente.';

  @override
  String get addPayoutFirst => 'Adicione primeiro os dados de pagamento.';

  @override
  String get nameTooShort => 'Escreva o nome completo.';

  @override
  String get payoutWhy =>
      'Prémios e levantamentos vão só para este número. Escreva o nome exatamente como está registado no número, para o dinheiro não ir para outra pessoa. Só você vê estes dados.';

  @override
  String get legalName => 'Nome completo (como no número)';

  @override
  String get save => 'Guardar';

  @override
  String get ledgerDeposit => 'Dinheiro adicionado';

  @override
  String get ledgerWithdrawal => 'Levantamento';

  @override
  String get ledgerWithdrawalBack => 'Levantamento devolvido';

  @override
  String get ledgerEntry => 'Inscrição em torneio';

  @override
  String get ledgerRefund => 'Inscrição devolvida';

  @override
  String get ledgerPrize => 'Prémio';

  @override
  String get ledgerPool => 'Prémios reservados';

  @override
  String get ledgerPoolBack => 'Prémios devolvidos';

  @override
  String get ledgerHost => 'Inscrições (organizador)';

  @override
  String get ledgerCreation => 'Taxa de criação';

  @override
  String get ledgerSponsor => 'Visual do patrocinador';

  @override
  String get signInToEnter => 'Entre para participar';

  @override
  String get enterTournament => 'Participar';

  @override
  String enterPays(String amount) {
    return '$amount serão pagos da carteira. Se sair antes do início, recebe tudo de volta.';
  }

  @override
  String get youAreIn => 'Está inscrito! Volte à hora de início.';

  @override
  String get leaveRefund => 'Sair e receber a inscrição';

  @override
  String get refunded => 'Saiu. A inscrição voltou à carteira.';

  @override
  String get standings => 'Classificação';

  @override
  String get noStandingsYet => 'A tabela aparece quando o torneio começa.';

  @override
  String gamesPlayed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n partidas',
      one: '1 partida',
    );
    return '$_temp0';
  }

  @override
  String points(int n) {
    return '$n pts';
  }

  @override
  String get paidFromWallet => 'Isto é pago agora da sua carteira.';

  @override
  String get premoveTitle => 'Pré-lance';

  @override
  String get premoveSub =>
      'Escolha o próximo lance enquanto o adversário pensa. É jogado assim que for a sua vez, se ainda for permitido.';

  @override
  String get autoCaptureTitle => 'Jogar sozinho a única captura';

  @override
  String get autoCaptureSub =>
      'Quando uma captura é o seu único lance legal, a app joga-a por si.';

  @override
  String get chooseWay =>
      'Dois caminhos acabam aí: toque na casa por onde passar';

  @override
  String get premoveSet =>
      'Pré-lance pronto. Toque no tabuleiro para o cancelar.';

  @override
  String get botFailed => 'O computador não conseguiu jogar.';

  @override
  String get reasonShortEndgame => 'o final não foi ganho a tempo';

  @override
  String get payoutHold =>
      'Os seus dados de pagamento mudaram há menos de 48 horas. Por segurança, os levantamentos reabrem depois disso.';

  @override
  String get payoutHoldNote =>
      'Por segurança: depois de adicionar ou mudar estes dados, os levantamentos esperam 48 horas.';

  @override
  String get appColours => 'Cores da app';

  @override
  String get style_green => 'Verde e dourado';

  @override
  String get style_wood => 'Madeira';

  @override
  String get style_ocean => 'Oceano';

  @override
  String get style_sunset => 'Pôr do sol';

  @override
  String get namesOff => 'Não';

  @override
  String get namesEdges => 'Bordas';

  @override
  String get namesAll => 'Todas';

  @override
  String get solvePuzzle => 'Resolver';

  @override
  String get appearance => 'Aparência';

  @override
  String get groupLook => 'Visual';

  @override
  String get groupPlay => 'Jogo';

  @override
  String get groupYou => 'Você';

  @override
  String get lightOrDark => 'Claro ou escuro';

  @override
  String get playing => 'A jogar';

  @override
  String get playingSub => 'Lances, ajudas, velocidade das peças';

  @override
  String get rulesMenuSub => 'Como funciona cada um dos 9 jogos';

  @override
  String get soundsOnly => 'Sons';

  @override
  String get vibration => 'Vibração';

  @override
  String get vibrationSub =>
      'Uma vibração curta com lances e capturas, no telemóvel';

  @override
  String get on => 'ligado';

  @override
  String get off => 'desligado';

  @override
  String get accessibility => 'Acessibilidade';

  @override
  String get accessibilitySub => 'Tamanho do texto, contraste, movimento';

  @override
  String get highContrast => 'Alto contraste';

  @override
  String get highContrastSub =>
      'Ecrãs a preto e branco e tabuleiro mais nítido';

  @override
  String get contrastWins =>
      'O alto contraste está ligado, por isso o tabuleiro e as peças usam o visual mais nítido. Desligue-o em Acessibilidade para usar a sua escolha.';

  @override
  String get reduceMotion => 'Menos movimento';

  @override
  String get reduceMotionSub => 'As peças e páginas mudam logo, sem deslizar';

  @override
  String get confirmMoveTitle => 'Confirmar cada lance';

  @override
  String get confirmMoveSub =>
      'Pergunta antes de jogar, para um engano não custar nada';

  @override
  String get playThisMove => 'Jogar este lance';

  @override
  String get privacy => 'Privacidade e dados';

  @override
  String get privacySub => 'Chat, os seus dados, apagar conta';

  @override
  String get privacyWho =>
      'Todos podem ver o seu nome de utilizador, ratings e jogos online. Só você vê o seu e-mail, a carteira e o número de pagamento.';

  @override
  String get privacySignIn =>
      'Entre para descarregar os seus dados ou apagar a conta';

  @override
  String get yourData => 'Os seus dados';

  @override
  String get chatOn => 'Chat nos jogos online';

  @override
  String get chatOnSub => 'Desligue para esconder todas as mensagens';

  @override
  String get downloadData => 'Descarregar os meus dados';

  @override
  String get downloadDataSub =>
      'Um ficheiro com o perfil, os jogos e o histórico da carteira';

  @override
  String get deleteAccount => 'Apagar a minha conta';

  @override
  String get deleteAccountSub => 'Tem 10 dias para mudar de ideia';

  @override
  String deleteOn(String date) {
    return 'A sua conta será apagada em $date.';
  }

  @override
  String get deleteStep1 => 'Primeiro, 10 dias de espera';

  @override
  String get deleteStep1Sub =>
      'A sessão termina agora. Entre dentro de 10 dias para manter a conta.';

  @override
  String get deleteStep2 => 'Depois, é apagado';

  @override
  String get deleteStep2Sub =>
      'O nome, e-mail, ratings e número de pagamento são apagados. O seu nome sai dos jogos antigos.';

  @override
  String get deleteStep3 => 'Os registos de dinheiro ficam';

  @override
  String get deleteStep3Sub =>
      'Guardamos os pagamentos para a nossa contabilidade. Já não mostram quem você é.';

  @override
  String deleteTypeName(String name) {
    return 'Para confirmar, escreva o seu nome de utilizador: $name';
  }

  @override
  String get deleteConfirm => 'Apagar a minha conta';

  @override
  String deleteScheduled(String date) {
    return 'Feito. A sua conta será apagada em $date. Entre antes disso para a manter.';
  }

  @override
  String get keepAccount => 'Manter a minha conta';

  @override
  String get accountKept => 'A sua conta está segura. Nada foi apagado.';

  @override
  String get deleteHasMoney =>
      'Ainda há dinheiro na carteira. Levante-o primeiro.';

  @override
  String get deletePending =>
      'Há um pagamento em curso. Tente de novo quando terminar.';

  @override
  String get deleteHosting =>
      'Organiza um torneio que não terminou. Termine-o ou cancele-o primeiro.';

  @override
  String get deleteEntered =>
      'Está inscrito num torneio. Saia primeiro ou espere pelo fim.';

  @override
  String get deleteNotReady =>
      'Apagar contas ainda não está ligado. Tente de novo em breve.';

  @override
  String signOutAsk(String name) {
    return 'Terminar a sessão de $name?';
  }

  @override
  String get signOutKeeps =>
      'As definições e os jogos offline ficam neste aparelho';

  @override
  String get welcomeBack => 'Bem-vindo de volta';

  @override
  String get continueGoogle => 'Continuar com o Google';

  @override
  String get orWithEmail => 'ou com e-mail';

  @override
  String get showPassword => 'Mostrar palavra-passe';

  @override
  String get typeEmailFirst => 'Escreva primeiro o seu e-mail';

  @override
  String get about => 'Sobre';

  @override
  String versionIs(String v) {
    return 'Versão $v';
  }

  @override
  String get aboutBook => 'Livro de aberturas';

  @override
  String get aboutBookSub =>
      'Os robôs de clube e mestres abrem como jogadores reais: os primeiros lances vêm de 22 621 jogos do Open Checkers Archive';

  @override
  String get licences => 'Licenças';

  @override
  String get licencesSub => 'Software livre usado nesta app';

  @override
  String get country => 'País';

  @override
  String get network => 'Rede';

  @override
  String get countryUG => 'Uganda';

  @override
  String get countryKE => 'Quénia';

  @override
  String get countryTZ => 'Tanzânia';

  @override
  String get countryRW => 'Ruanda';

  @override
  String get opensLater => 'abre mais tarde';

  @override
  String get testModeNote =>
      'Modo de teste: isto não é dinheiro real. Nada sai da sua conta de dinheiro móvel.';

  @override
  String get testNumbers =>
      'Para testar: um número que termina em 0 recusa, em 9 nunca responde, em 8 responde devagar. Qualquer outro paga após 5 segundos.';

  @override
  String wrongNetwork(String network) {
    return 'Este número pertence à $network. Escolha essa rede.';
  }

  @override
  String minAmount(String amount) {
    return 'A partir de $amount';
  }

  @override
  String canTakeOut(String amount) {
    return 'Pode levantar $amount agora';
  }

  @override
  String get onItsWay => 'O seu dinheiro está a caminho';

  @override
  String get onItsWaySub =>
      'Estamos à espera da rede. Este ecrã atualiza-se sozinho.';

  @override
  String get prizeHold =>
      'Os novos prémios podem ser levantados após 24 horas. Isto mantém os jogos justos.';

  @override
  String get accountPaused =>
      'A sua conta está em pausa enquanto verificamos algo. Ainda pode jogar por diversão.';

  @override
  String get tooManyTries => 'Demasiadas tentativas. Espere uma hora.';

  @override
  String get networkDown =>
      'A rede não responde agora. Nada foi retirado. Tente mais tarde.';

  @override
  String get chooseName => 'Escolha o seu nome de jogador';

  @override
  String get chooseNameWhy =>
      'Todos veem este nome e os amigos podem encontrá-lo por ele. Dois jogadores nunca têm o mesmo nome.';

  @override
  String get nameFree => 'Este nome está livre';

  @override
  String get nameReserved => 'Este nome está reservado. Escolha outro.';

  @override
  String get nameWait => 'Pode mudar de nome uma vez a cada 30 dias.';

  @override
  String get reportPlayer => 'Denunciar jogador';

  @override
  String get reportAsk => 'O que aconteceu?';

  @override
  String get reportCheating => 'Batota (ajuda de computador)';

  @override
  String get reportAbuse => 'Mensagens ofensivas';

  @override
  String get reportOther => 'Outra coisa';

  @override
  String get reportThanks => 'Obrigado. Uma pessoa vai ver este jogo.';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get privacyPolicySub => 'O que guardamos, porquê, e os seus direitos';

  @override
  String get voiceTalk => 'Falar por voz';

  @override
  String voiceAsks(String name) {
    return '$name quer falar por voz';
  }

  @override
  String voiceWaiting(String name) {
    return 'Esperando $name aceitar a voz';
  }

  @override
  String get voiceHold => 'Segure para falar';

  @override
  String get voiceSpeak => 'Fale. Solte para enviar.';

  @override
  String get voiceStop => 'Desligar a voz';

  @override
  String get voiceNoMic =>
      'O microfone está bloqueado. Permita-o nas configurações do navegador ou do telefone.';

  @override
  String voiceTalking(String name) {
    return '$name está falando';
  }

  @override
  String get voiceSetting => 'Voz com amigos e em torneios';

  @override
  String get voiceSettingSub =>
      'Os dois jogadores precisam aceitar em cada partida. O som nunca é guardado.';

  @override
  String get board_timber => 'Madeira real';

  @override
  String get board_marble => 'Mármore';

  @override
  String get board_barkcloth => 'Tecido de casca';

  @override
  String get piece_marble => 'Mármore';

  @override
  String get piece_beads => 'Miçangas';

  @override
  String get piece_caps => 'Tampinhas';

  @override
  String get boardView => 'Visão do tabuleiro';

  @override
  String get viewFlat => 'De cima';

  @override
  String get view3d => '3D';

  @override
  String get friends => 'Amigos';

  @override
  String get findPlayer => 'Encontrar jogador pelo nome';

  @override
  String get askFriend => 'Pedir amizade';

  @override
  String get wantsFriend => 'Quer ser seu amigo';

  @override
  String get waitingAnswer => 'Esperando resposta';

  @override
  String get noFriends =>
      'Ainda sem amigos. Procure um jogador pelo nome acima.';

  @override
  String get noPlayerFound => 'Nenhum nome começa assim';

  @override
  String get playNow => 'Jogar agora';

  @override
  String get planGame => 'Marcar uma partida';

  @override
  String get unfriend => 'Remover amigo';

  @override
  String get blockPlayer => 'Bloquear';

  @override
  String get blockWhy =>
      'Este jogador não poderá mais pedir nada a você. Ele não é avisado.';

  @override
  String get unblock => 'Desbloquear';

  @override
  String get blockedPlayers => 'Jogadores bloqueados';

  @override
  String get plannedGames => 'Partidas marcadas';

  @override
  String wantsPlayNow(String name) {
    return '$name quer jogar agora';
  }

  @override
  String gameWith(String name) {
    return 'Partida com $name';
  }

  @override
  String get dayAndTime => 'Dia e hora';

  @override
  String localTime(String name) {
    return 'Sua hora local. $name vê na hora local dele.';
  }

  @override
  String get requestSent => 'Enviado. A resposta aparece aqui.';

  @override
  String get goPlay => 'Ir para a partida';

  @override
  String waitingFor(String name) {
    return 'Esperando $name. A partida começa quando os dois estiverem aqui.';
  }

  @override
  String get cancelGame => 'Cancelar esta partida';

  @override
  String get notifyOn => 'Avise-me de pedidos e partidas';

  @override
  String get notifySub =>
      'Uma mensagem 10 minutos antes da partida e no início';

  @override
  String get notifyBlocked =>
      'Notificações bloqueadas. Permita-as para este site nas configurações do navegador.';

  @override
  String get notifyInstall =>
      'Para notificações no iPhone, adicione antes o Licheckers à Tela de Início';

  @override
  String get errTimeWindow => 'Escolha um horário entre 5 minutos e 60 dias';

  @override
  String get errTooManyAsks => 'Você tem pedidos abertos demais';

  @override
  String get ratedGame => 'Partida ranqueada';

  @override
  String get leaderboard => 'Classificação';

  @override
  String get noLeaders =>
      'Ninguém tem ranking definido aqui ainda. Jogue partidas ranqueadas para ser o primeiro.';

  @override
  String get tooEarly => 'Volte 10 minutos antes da hora';

  @override
  String get sponsorLink => 'Site (opcional)';

  @override
  String get sponsorLinkBad =>
      'Escreva o endereço completo. Começa com https://';

  @override
  String get sponsorWaiting =>
      'O patrocinador aguarda aprovação. Os jogadores ainda não o veem.';

  @override
  String sponsorRefused(String why) {
    return 'O patrocinador foi recusado: $why. A taxa voltou para a sua carteira.';
  }

  @override
  String sponsorNumbers(String seen, String tapped) {
    return 'Visto por $seen jogadores, aberto por $tapped';
  }

  @override
  String get lsCapture3 =>
      'Uma pedra anda só para a frente, mas também pode capturar para trás. Capture a peça atrás da sua pedra.';

  @override
  String get lsMoveStraight =>
      'As pedras andam uma casa em linha reta para a frente ou para o lado. Toque na sua pedra e depois num ponto.';

  @override
  String get lsCaptureForward =>
      'Neste jogo uma pedra captura só para a frente. Não pode capturar a peça atrás dela. Capture a peça da frente.';

  @override
  String get lsCaptureSide =>
      'Uma pedra também pode capturar para o lado, mas nunca para trás. Capture a peça ao lado da sua pedra.';

  @override
  String get lsCapture8 =>
      'Neste jogo as pedras também capturam em linha reta: para a frente, para trás e para o lado. Salte em linha reta sobre a peça.';

  @override
  String get lsCaptureNoKing =>
      'Neste jogo uma pedra não pode capturar uma dama. Deixe a dama e capture a pedra.';

  @override
  String get lsChoiceTitle => 'Que captura?';

  @override
  String get lsChoiceFree =>
      'Neste jogo pode escolher qualquer captura, mesmo uma menor. Aqui a maior é melhor: capture duas.';

  @override
  String get lsMostRule =>
      'Neste jogo é obrigatório capturar o maior número de peças. Encontre a captura de duas.';

  @override
  String get lsMostKings =>
      'Se duas capturas levam o mesmo número, é obrigatória a que leva mais damas. Capture a dama.';

  @override
  String get lsKingFirst =>
      'Se duas capturas levam o mesmo número, tem de capturar com a dama, não com uma pedra. Use a sua dama.';

  @override
  String get lsHighestValue =>
      'É obrigatório capturar o maior valor. Uma dama vale um pouco menos que duas pedras. Por isso deixe a dama e capture as duas pedras.';

  @override
  String get lsKingShort =>
      'Neste jogo a dama anda uma casa de cada vez, para a frente ou para trás. Recue a sua dama até à casa marcada.';

  @override
  String get lsFlyRule =>
      'Neste jogo as damas voam: andam várias casas e capturam de longe. Capture!';

  @override
  String get lsPromoStop =>
      'Quando uma pedra chega à última fila torna-se dama e o lance acaba aí. Capture e ganhe a sua dama.';

  @override
  String get lsPromoAsMan =>
      'Uma pedra que só passa pela última fila durante uma captura continua pedra. Capture as duas peças e veja.';

  @override
  String get lsPromoAsKing =>
      'Uma pedra que chega à última fila durante uma captura torna-se dama logo e continua como dama. Capture as duas peças.';

  @override
  String get errInviteTaken => 'Outra pessoa está a usar este link agora.';

  @override
  String get watchNoGame =>
      'Esta partida acabou ou não está aberta a espetadores.';

  @override
  String get watchFull => 'Há demasiadas pessoas a ver esta partida.';

  @override
  String get watchClosed =>
      'Os jogadores fecharam esta partida aos espetadores.';

  @override
  String letWatchAsks(String name) {
    return '$name quer deixar pessoas ver esta partida.';
  }

  @override
  String letWatchWaiting(String name) {
    return 'À espera de que $name aceite.';
  }

  @override
  String get letWatch => 'Deixar pessoas ver esta partida';

  @override
  String get letWatchSub =>
      'Os dois jogadores têm de aceitar, e um só pode parar a qualquer momento. Quem vê não lê o vosso chat nem vos pode escrever.';

  @override
  String get letWatchTour => 'As partidas de torneio estão abertas a todos.';

  @override
  String get nextWhite => 'Na próxima partida joga com as brancas.';

  @override
  String get nextBlack => 'Na próxima partida joga com as pretas.';

  @override
  String get coloursSwap =>
      'Isto é para a primeira partida. Quando jogarem de novo, trocam de cor.';

  @override
  String scoreIs(String points) {
    return 'Pontos $points';
  }

  @override
  String get watchChat => 'Chat de quem está a ver. Os jogadores não o veem.';

  @override
  String get setWatch => 'Deixar pessoas ver as minhas partidas';

  @override
  String get setWatchSub =>
      'Para partidas contra novos adversários. Uma partida com um amigo fica privada até ambos aceitarem. O botão do olho fecha-a a qualquer momento.';

  @override
  String inviteLeft(String name) {
    return '$name abriu o seu link, mas saiu. A partida começa quando estiverem os dois aqui.';
  }

  @override
  String inviteWait(String name) {
    return 'À espera de $name. A partida começa sozinha.';
  }

  @override
  String get inviteStays =>
      'Pode sair desta página ou fechar a app. O link funciona durante 24 horas e mostramos quando o seu amigo chegar.';

  @override
  String get inviteCancel => 'Cancelar este link';

  @override
  String inviteHere(String name) {
    return '$name está aqui. Toque para jogar!';
  }

  @override
  String get inviteYours => 'O seu link de convite está aberto';

  @override
  String get liveTitle => 'Partidas ao vivo';

  @override
  String get livePlaying => 'A decorrer agora';

  @override
  String get liveNone => 'Não há partidas abertas agora';

  @override
  String get liveNoneSub =>
      'Uma partida aparece aqui quando os dois jogadores deixam ver. As de torneio estão sempre aqui.';

  @override
  String watchersN(int n) {
    return '$n a ver';
  }

  @override
  String get watchLink => 'Copiar o link para ver';

  @override
  String get profile => 'Perfil';

  @override
  String get player => 'Jogador';

  @override
  String get myPage => 'A minha página pública';

  @override
  String get myPageSub => 'O que os outros jogadores veem sobre si';

  @override
  String get profilePicture => 'Foto de perfil';

  @override
  String get choosePicture => 'Escolher uma foto';

  @override
  String get removePicture => 'Remover a minha foto';

  @override
  String get pictureRules =>
      'Todos podem ver a sua foto. Sem nudez, sem ódio e sem fotos de outra pessoa.';

  @override
  String get pictureHint => 'Mova a foto. Use dois dedos para ampliar.';

  @override
  String get pictureSaved => 'A sua foto foi guardada.';

  @override
  String get pictureBad =>
      'Não conseguimos ler este ficheiro. Escolha uma imagem JPG ou PNG.';

  @override
  String get pictureWait =>
      'A sua última foto violou as regras e foi removida. Pode adicionar outra após 30 dias.';

  @override
  String get friendsRowSub =>
      'Pedidos, partidas marcadas e jogadores bloqueados';

  @override
  String get security => 'Início de sessão e segurança';

  @override
  String get changeEmail => 'Alterar email';

  @override
  String get changePassword => 'Alterar palavra-passe';

  @override
  String get setPassword => 'Escolher uma palavra-passe';

  @override
  String get signOutOthers => 'Sair em todos os outros dispositivos';

  @override
  String get othersOut => 'Todos os outros dispositivos saíram.';

  @override
  String get currentPassword => 'A sua palavra-passe atual';

  @override
  String get newPassword => 'Nova palavra-passe';

  @override
  String get newPasswordWhy =>
      'Já entrou. Agora escolha uma nova palavra-passe para a próxima vez.';

  @override
  String get passwordChanged =>
      'Palavra-passe guardada. Os outros dispositivos saíram.';

  @override
  String get wrongPassword =>
      'Essa não é a sua palavra-passe atual. Tente de novo.';

  @override
  String get newEmail => 'Novo email';

  @override
  String emailChanged(String address) {
    return 'O seu email agora é $address.';
  }

  @override
  String emailSent(String address) {
    return 'Enviámos um email para $address. Abra o link para terminar. Também pode chegar um link ao seu endereço antigo.';
  }

  @override
  String get leaveTitle => 'Sair';

  @override
  String get switchOff => 'Desativar a minha conta';

  @override
  String get switchOffSub => 'Faça uma pausa. Nada é eliminado.';

  @override
  String get switchOffNow => 'Desativar agora';

  @override
  String get switchedOff =>
      'A sua conta está desativada. Entre quando quiser para voltar.';

  @override
  String get offStep1 => 'Ninguém o pode encontrar';

  @override
  String get offStep1Sub =>
      'A sua página, foto e pontuações ficam ocultas. As partidas marcadas são canceladas.';

  @override
  String get offStep2 => 'Tudo é guardado';

  @override
  String get offStep2Sub =>
      'As suas partidas, amigos, pontuações e dinheiro ficam na conta.';

  @override
  String get offStep3 => 'Volte quando quiser';

  @override
  String get offStep3Sub =>
      'A sessão termina agora. Entre de novo e toque num botão.';

  @override
  String get isOff =>
      'A sua conta está desativada. Ninguém o vê. Quer voltar a jogar?';

  @override
  String get switchOn => 'Ativar a minha conta';

  @override
  String get deleteOwner =>
      'Esta conta gere o Licheckers, por isso não pode ser eliminada.';

  @override
  String get playerGone => 'Este jogador não está aqui agora.';

  @override
  String memberSince(String date) {
    return 'Aqui desde $date';
  }

  @override
  String get gamesWon => 'Ganhas';

  @override
  String get gamesDrawn => 'Empates';

  @override
  String get gamesLost => 'Perdidas';

  @override
  String get isFriend => 'São amigos';

  @override
  String get done => 'Feito.';

  @override
  String get reportPicture => 'Denunciar esta foto';

  @override
  String get reportName => 'Denunciar este nome';

  @override
  String get reportSent => 'Obrigado. Uma pessoa vai verificar.';

  @override
  String get olderGames => 'Partidas mais antigas';

  @override
  String get onlineGamesFailed =>
      'Não foi possível carregar as suas partidas online. Verifique a internet.';

  @override
  String get viewPlaces => 'Lugares';

  @override
  String get choosePlace =>
      'Onde quer jogar? O tabuleiro, as peças, a luz e o som vêm com o lugar.';

  @override
  String get place_bench => 'Banco da aldeia';

  @override
  String get place_stage => 'Paragem de motos';

  @override
  String get place_veranda => 'Varanda à noite';

  @override
  String get place_desk => 'Secretária';

  @override
  String get tourLate => 'Você ainda pode entrar até a metade do tempo.';

  @override
  String get tourGone => 'Este torneio não existe.';

  @override
  String get tourLoadError =>
      'Não foi possível carregar os torneios. Verifique a sua internet.';

  @override
  String get tourCalledOff =>
      'Este torneio não aconteceu. Havia poucos jogadores, ou o organizador o cancelou. Todas as taxas de entrada foram devolvidas.';

  @override
  String get tourInBefore =>
      'Você está dentro. Esteja no app no início: as suas partidas abrem sozinhas.';

  @override
  String get tourStarting => 'Começa em instantes…';

  @override
  String get tourReady =>
      'Você está pronto. A sua próxima partida abre sozinha.';

  @override
  String get tourPlaying => 'A sua partida está em andamento.';

  @override
  String get tourOpenGame => 'Abrir a minha partida';

  @override
  String get tourBreak => 'Fazer uma pausa';

  @override
  String get tourOnBreak =>
      'Você está em pausa. Não recebe nova partida até voltar.';

  @override
  String get tourBack => 'Voltei, quero jogar';

  @override
  String tourPlace(int n) {
    return 'Você terminou em $nº lugar';
  }

  @override
  String get tourFinalTable => 'Tabela final';

  @override
  String tourWho(int n) {
    return 'Jogadores inscritos ($n)';
  }

  @override
  String tourRound(int n, int m) {
    return 'Rodada $n de $m';
  }

  @override
  String get tourCancel => 'Cancelar o torneio';

  @override
  String get tourCancelAsk =>
      'Todos recebem a taxa de volta e uma mensagem. Não dá para desfazer.';

  @override
  String get tourCancelled => 'O torneio foi cancelado.';

  @override
  String get tourLeft => 'Você saiu do torneio.';

  @override
  String get tourLeave => 'Sair do torneio';

  @override
  String get tourNone => 'Nenhum torneio agora. Crie um e compartilhe o link.';

  @override
  String get tourOver => 'Torneios terminados';

  @override
  String get tourNoPrize =>
      'Sem prêmio em dinheiro. Joga-se pelo primeiro lugar.';

  @override
  String get tourReturn => 'Voltar ao torneio';

  @override
  String get tourShut => 'Já não é possível entrar neste torneio.';

  @override
  String get voiceHow => 'Como você quer falar?';

  @override
  String get voiceHoldLive => 'Segurar para falar, ao vivo';

  @override
  String voiceHoldLiveSub(String name) {
    return '$name ouve você na hora enquanto você segura o botão. Solte para silenciar. Cerca de 0,5 MB por minuto.';
  }

  @override
  String get voiceRadio => 'Chamada de rádio';

  @override
  String voiceRadioSub(String name) {
    return 'Segure e fale, até 15 segundos. $name ouve depois que você solta. Melhor para rede lenta. Cerca de 0,3 MB por minuto.';
  }

  @override
  String get voiceOpen => 'Conversa aberta';

  @override
  String get voiceOpenSub =>
      'O seu microfone fica ligado, como numa ligação. Toque para silenciar. Ele desliga sozinho quando você sai do app. Cerca de 0,5 MB por minuto de fala.';

  @override
  String get voiceLive => 'Você está ao vivo. Solte para silenciar.';

  @override
  String get voiceWait => 'Um momento…';

  @override
  String get voiceMuted => 'Você está no mudo. Toque para falar';

  @override
  String get voiceMicOn => 'Microfone ligado. Toque para silenciar';

  @override
  String voiceHear(String name) {
    return 'Ouvir $name';
  }

  @override
  String get voiceHearSub =>
      'Desligue para silenciar o outro jogador. Ele ainda ouve você.';

  @override
  String voiceNoLive(String name) {
    return 'O app de $name ainda não toca som ao vivo. Use a chamada de rádio.';
  }

  @override
  String get voiceFull =>
      'Muita gente fala ao vivo agora. Use a chamada de rádio por um minuto.';

  @override
  String get adPlain => 'Torneio simples';

  @override
  String get adPlainSub => 'O visual normal do Licheckers.';

  @override
  String get adWith => 'Torneio com publicidade';

  @override
  String adWithSub(String price) {
    return 'A sua marca na página do torneio e em cada partida. A partir de $price.';
  }

  @override
  String get adDesign => 'Criar o visual';

  @override
  String get adTryFree =>
      'Experimente todos os visuais de graça. Você paga só ao criar o torneio.';

  @override
  String get adOne => 'Uma marca';

  @override
  String get adTwo => 'Duas marcas';

  @override
  String adTwoSub(String price) {
    return 'Cada marca paga $price e tem o seu lado das peças.';
  }

  @override
  String get adBrand1 => 'Marca 1 (peças claras)';

  @override
  String get adBrand2 => 'Marca 2 (peças escuras)';

  @override
  String get adBrand => 'A sua marca';

  @override
  String get adName => 'Nome da marca';

  @override
  String get adPicture => 'Logo ou imagem';

  @override
  String get adPictureSub =>
      'PNG, JPG ou WebP, até 2 MB. Uma pessoa verifica antes que os jogadores a vejam.';

  @override
  String get adColour => 'Cor do torneio';

  @override
  String get adPieces => 'Nas peças';

  @override
  String get adNothing => 'Nada';

  @override
  String get adWords => 'Palavras';

  @override
  String get adLogo => 'Logo';

  @override
  String get adWordsOn => 'Palavras nas peças';

  @override
  String get adTwoWords => 'Palavras diferentes nas peças escuras';

  @override
  String get adDarkWords => 'Palavras nas peças escuras';

  @override
  String get adFits => 'Cabe bem.';

  @override
  String get adSmall =>
      'Cabe, mas fica pequeno. Palavras curtas são mais fáceis de ler.';

  @override
  String get adTooSmall =>
      'Longo demais para ler no celular. Use menos letras.';

  @override
  String get adLogoOk =>
      'O seu logo é impresso em uma cor, por isso fica nítido nos dois lados.';

  @override
  String get adLogoNeeds => 'Primeiro adicione um logo ou imagem.';

  @override
  String get adLogoNo =>
      'Esta imagem não fica nítida em uma peça pequena, então usamos as suas palavras. Um logo simples em fundo liso funciona melhor.';

  @override
  String get adPieceColours => 'Cores das peças';

  @override
  String get adClassic => 'Clássicas';

  @override
  String get adBrandColours => 'Cores da marca';

  @override
  String get adOwn => 'As minhas';

  @override
  String get adLight => 'Lado claro';

  @override
  String get adDark => 'Lado escuro';

  @override
  String get adMoved =>
      'Ajustamos um pouco as cores para ninguém confundir os dois lados.';

  @override
  String get adWall => 'Imagem atrás das páginas';

  @override
  String get adWallSub => 'Suave e calma. Nunca toca o tabuleiro.';

  @override
  String get adWallOther => 'Usar outra imagem';

  @override
  String get adBoard => 'Tabuleiro para todos';

  @override
  String get adPage => 'Página';

  @override
  String get adGame => 'Partida';

  @override
  String get adSee => 'Dá para ver bem a partida?';

  @override
  String get adcText => 'Textos e botões';

  @override
  String get adcLight => 'Peças claras no tabuleiro';

  @override
  String get adcDark => 'Peças escuras no tabuleiro';

  @override
  String get adcSides => 'Os dois lados são diferentes';

  @override
  String get adcCalm => 'Um fundo calmo';

  @override
  String get adNotReady => 'A publicidade não está completa. Abra e corrija.';

  @override
  String get adNeedName => 'Escreva o nome da marca.';

  @override
  String get adNeedWords => 'Escreva as palavras das peças.';

  @override
  String get adUse => 'Usar este visual';

  @override
  String adCost(String price) {
    return 'Publicidade: $price';
  }

  @override
  String get adRules =>
      'O dono do Licheckers verifica a publicidade antes que os jogadores a vejam. Se for recusada, o dinheiro da publicidade volta para a sua carteira. Se o torneio for cancelado depois da aprovação, esse dinheiro não volta.';

  @override
  String adInfo(String theme, String pieces, String wall) {
    return 'A publicidade muda só o visual deste torneio. Não há pop-ups, vídeos nem sons, e nada cobre o tabuleiro ou os relógios. Fora do torneio o app fica normal.\n\nFaixa e cores: $theme por marca.\nPalavras, logo ou cores nas peças: $pieces por marca.\nImagem atrás das páginas: $wall.\n\nO torneio deve começar pelo menos 6 horas a partir de agora, para que uma pessoa verifique a publicidade.';
  }

  @override
  String adAdds(String price) {
    return '+ $price';
  }

  @override
  String get devices => 'Seus aparelhos';

  @override
  String get devicesSub =>
      'Veja quem está conectado. Desconecte um celular perdido.';

  @override
  String get deviceHere => 'Este aparelho';

  @override
  String deviceSeen(String when) {
    return 'Último uso: $when';
  }

  @override
  String get deviceApp => 'App Licheckers';

  @override
  String get deviceUnknown => 'Aparelho desconhecido';

  @override
  String get eventsTitle => 'O que mudou';

  @override
  String get eventPassword => 'Senha alterada';

  @override
  String get eventPayout => 'Número dos prêmios alterado';

  @override
  String get eventsWhy =>
      'Não foi você? Desconecte os outros aparelhos e escolha uma nova senha.';

  @override
  String get proveTitle => 'É você?';

  @override
  String get proveWhy =>
      'Isto é importante. Confirme mais uma vez que esta conta é sua.';

  @override
  String get proveBack => 'Obrigado. Agora faça de novo.';

  @override
  String proveOther(String email) {
    return 'Essa é outra conta Google. Entre com $email.';
  }

  @override
  String get signInPassword => 'Tenho uma senha';

  @override
  String get newWithGoogle =>
      'Novo aqui? Um toque com o Google cria a sua conta.';

  @override
  String get leakedPassword =>
      'Ladrões conhecem esta senha: ela está em uma lista pública. Escolha outra.';

  @override
  String get samePassword => 'Esta já é a sua senha. Escolha uma nova.';

  @override
  String get wrongSignIn => 'O email ou a senha está incorreto.';

  @override
  String get seatHere => 'Aqui';

  @override
  String get seatNotYet => 'Ainda não chegou';

  @override
  String get yourFriend => 'O seu amigo';

  @override
  String get ownLink =>
      'Você abriu o seu próprio link. O seu amigo é que tem de o abrir, no telefone dele, com a conta dele ou como convidado.';
}
