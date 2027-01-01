// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class LEs extends L {
  LEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Licheckers';

  @override
  String get navPlay => 'Jugar';

  @override
  String get navTournaments => 'Torneos';

  @override
  String get navLearn => 'Aprender';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get infoTooltip => '¿Qué es esto?';

  @override
  String get gotIt => 'Entendido';

  @override
  String get cancel => 'Cancelar';

  @override
  String get back => 'Volver';

  @override
  String get create => 'Crear';

  @override
  String get add => 'Añadir';

  @override
  String get remove => 'Quitar';

  @override
  String get join => 'Unirse';

  @override
  String get white => 'Blancas';

  @override
  String get black => 'Negras';

  @override
  String get you => 'Tú';

  @override
  String get free => 'Gratis';

  @override
  String get none => 'Ninguno';

  @override
  String get all => 'Todos';

  @override
  String get variant_english => 'Inglesas (americanas)';

  @override
  String get variant_international => 'Internacionales';

  @override
  String get variant_brazilian => 'Brasileñas';

  @override
  String get variant_russian => 'Rusas';

  @override
  String get variant_italian => 'Italianas';

  @override
  String get variant_spanish => 'Españolas';

  @override
  String get variant_turkish => 'Turcas (Dama)';

  @override
  String get variant_frisian => 'Frisias';

  @override
  String get variant_canadian => 'Canadienses';

  @override
  String get tagFlyingKings => 'damas voladoras';

  @override
  String get tagShortKings => 'damas cortas';

  @override
  String get tagStraightMoves => 'movimientos en línea recta';

  @override
  String get tagCaptures8 => 'capturas en 8 direcciones';

  @override
  String get tagMenNoKings => 'los peones no capturan damas';

  @override
  String get tagFreeChoice => 'captura a elección';

  @override
  String get tagMenForward => 'los peones solo capturan hacia delante';

  @override
  String get tagMustTakeMost => 'hay que capturar el máximo';

  @override
  String get howToPlay => 'Cómo se juega';

  @override
  String ruleBoardDiag(int size, int count) {
    return 'Tablero: ${size}x$size. Cada jugador empieza con $count peones en las casillas oscuras.';
  }

  @override
  String ruleBoardAll(int size, int count) {
    return 'Tablero: ${size}x$size. Cada jugador empieza con $count peones, usando todas las casillas.';
  }

  @override
  String get ruleWhiteFirst => 'Empiezan las blancas.';

  @override
  String get ruleBlackFirst => 'Empiezan las negras.';

  @override
  String get ruleMenMoveDiag => 'Los peones avanzan una casilla en diagonal.';

  @override
  String get ruleMenMoveStraight =>
      'Los peones avanzan una casilla recto hacia delante o hacia el lado.';

  @override
  String get ruleMenCapture8 =>
      'Los peones capturan en las 8 direcciones: en diagonal y en línea recta.';

  @override
  String get ruleMenCaptureStraight =>
      'Los peones capturan saltando recto hacia delante o hacia el lado.';

  @override
  String get ruleMenCaptureBoth =>
      'Los peones capturan hacia delante y hacia atrás.';

  @override
  String get ruleMenCaptureForward => 'Los peones solo capturan hacia delante.';

  @override
  String get ruleMenNoKings => 'Un peón no puede capturar una dama.';

  @override
  String get ruleKingsFlyDiag =>
      'Las damas vuelan: se deslizan cualquier número de casillas vacías en diagonal y pueden capturar de lejos.';

  @override
  String get ruleKingsFlyStraight =>
      'Las damas vuelan: se deslizan cualquier número de casillas vacías en línea recta y pueden capturar de lejos.';

  @override
  String get ruleKingsShort =>
      'Las damas se mueven una casilla en cualquier diagonal.';

  @override
  String get ruleMustCapture =>
      'Si puedes capturar, debes hacerlo. Una cadena de capturas debe terminarse.';

  @override
  String get rulePriorityNone =>
      'Si hay varias capturas posibles, tú eliges cuál.';

  @override
  String get rulePriorityMax =>
      'Debes elegir la captura que se lleva más piezas.';

  @override
  String get rulePrioritySpanish =>
      'Debes capturar el máximo de piezas. Si hay empate, la captura con más damas.';

  @override
  String get rulePriorityItalian =>
      'Debes capturar el máximo de piezas. Si hay empate: capturar con dama, luego llevarse más damas, luego la cadena que encuentra antes una dama.';

  @override
  String get rulePriorityFrisian =>
      'Debes capturar el mayor valor (una dama vale algo menos que dos peones). Si hay empate, debe capturar una dama.';

  @override
  String get ruleRemoveAsJumped =>
      'Una pieza capturada sale del tablero en cuanto se salta.';

  @override
  String get ruleRemoveAfter =>
      'Las piezas capturadas se retiran juntas tras la jugada. Hasta entonces bloquean el paso y no pueden saltarse dos veces.';

  @override
  String get ruleNoTurnBack =>
      'Dentro de una captura no puedes volver atrás 180 grados.';

  @override
  String get rulePromoStop =>
      'Un peón que llega a la última fila se convierte en dama y la jugada termina.';

  @override
  String get rulePromoAsMan =>
      'Un peón solo se convierte en dama si su jugada TERMINA en la última fila. Si solo pasa por ella durante una captura, sigue siendo peón.';

  @override
  String get rulePromoAsKing =>
      'Un peón que llega a la última fila durante una captura se convierte en dama al instante y sigue capturando como dama.';

  @override
  String ruleKingLimit(int n) {
    return 'La misma dama solo puede hacer $n jugadas sin captura seguidas mientras tengas peones.';
  }

  @override
  String get ruleLose =>
      'Pierdes si te quedas sin piezas o sin jugadas legales.';

  @override
  String ruleDraw(int n) {
    return 'Tablas: la misma posición tres veces, o $n jugadas cada uno sin captura ni movimiento de peón.';
  }

  @override
  String get sectionGame => 'Partida';

  @override
  String get variantsInfoTitle => 'Variantes';

  @override
  String get variantsInfoText =>
      'Las damas se juegan con reglas distintas en el mundo. Elige una aquí. Abre Aprender para leer las reglas de cada juego.';

  @override
  String get opponent => 'Rival';

  @override
  String get computer => 'Ordenador';

  @override
  String get twoPlayers => 'Dos jugadores';

  @override
  String get botLevelsTitle => 'Niveles del ordenador';

  @override
  String get botLevelsText =>
      'Hay 18 jugadores del ordenador. El nivel 1 juega casi al azar. Los niveles altos ven más jugadas por delante y fallan menos. Los más altos piensan unos segundos.';

  @override
  String levelN(int n) {
    return 'Nivel $n';
  }

  @override
  String get passDevice => 'Pasa el dispositivo tras cada jugada.';

  @override
  String get yourColour => 'Tu color';

  @override
  String get startGame => 'Empezar partida';

  @override
  String get bot1 => 'Juega casi al azar y le encanta regalar piezas.';

  @override
  String get bot2 => 'Solo viene a pasarlo bien. Cae a menudo en tus capturas.';

  @override
  String get bot3 => 'Aprende lo básico. Sabe que capturar es bueno.';

  @override
  String get bot4 => 'El jugador medio del parque. Sólido pero previsible.';

  @override
  String get bot5 =>
      'Empieza a buscar capturas dobles y el control del centro.';

  @override
  String get bot6 =>
      'Muy prudente. Prefiere mantener las piezas en la última fila.';

  @override
  String get bot7 => 'Ataca sin parar. Le gusta forzar cambios.';

  @override
  String get bot8 => 'Un habitual del club de damas del barrio.';

  @override
  String get bot9 => 'Estudia la teoría. Muy eficaz en el final.';

  @override
  String get bot10 => 'Campeón regional. Muy pocos errores.';

  @override
  String get bot11 =>
      'Visión táctica profunda. Atrapará tu dama con facilidad.';

  @override
  String get bot12 => 'Ve lejos. Controla el ritmo de la partida.';

  @override
  String get bot13 =>
      'Fuerza de nivel nacional. Increíblemente difícil de ganar.';

  @override
  String get bot14 =>
      'Posicionamiento de nivel mundial. Cada jugada tiene un propósito.';

  @override
  String get bot15 => 'Reconoce patrones como una máquina. Implacable.';

  @override
  String get bot16 => 'Una fiera. Castiga la más mínima imprecisión.';

  @override
  String get bot17 => 'Cálculo de nivel de superordenador.';

  @override
  String get bot18 =>
      'El ordenador más fuerte: piensa tan hondo como el tiempo permite.';

  @override
  String get noGame => 'No hay partida';

  @override
  String get moves => 'Jugadas';

  @override
  String get mustCapture => 'Debes capturar';

  @override
  String isThinking(String name) {
    return '$name está pensando…';
  }

  @override
  String toMove(String name) {
    return 'Turno de $name';
  }

  @override
  String drawBecause(String reason) {
    return 'Tablas · $reason';
  }

  @override
  String wonBecause(String name, String reason) {
    return '$name gana · $reason';
  }

  @override
  String get reasonResign => 'abandono';

  @override
  String get reasonNoMoves => 'sin jugadas legales';

  @override
  String get reasonRepetition => 'misma posición tres veces';

  @override
  String reasonNoProgress(int n) {
    return '$n jugadas cada uno sin progreso';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String get playAgain => 'Jugar otra vez';

  @override
  String get resign => 'Abandonar';

  @override
  String get resignQ => '¿Abandonar esta partida?';

  @override
  String get resignBody => 'Tu rival gana.';

  @override
  String get keepPlaying => 'Seguir jugando';

  @override
  String get noMovesYet => 'Aún no hay jugadas';

  @override
  String get language => 'Idioma';

  @override
  String get languagePhone => 'Idioma del teléfono';

  @override
  String get translationNote =>
      'Las traducciones son nuevas. Algunas palabras aún pueden necesitar revisión de un hablante nativo.';

  @override
  String get display => 'Pantalla';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get textSize => 'Tamaño del texto';

  @override
  String get showInfo => 'Mostrar botones de información';

  @override
  String get showInfoSub => 'Los pequeños botones (i) que explican las cosas';

  @override
  String get boardAndPieces => 'Tablero y piezas';

  @override
  String get yourLookTitle => 'Solo tu pantalla';

  @override
  String get yourLookText =>
      'Estas opciones solo cambian tu pantalla. En una partida en línea tu rival conserva su propio tablero y piezas.';

  @override
  String get board => 'Tablero';

  @override
  String get pieces => 'Piezas';

  @override
  String get squareNumbers => 'Números de casillas';

  @override
  String get showLegal => 'Mostrar jugadas legales';

  @override
  String get showLegalSub =>
      'Puntos donde puede ir una pieza y un anillo en las piezas que deben capturar';

  @override
  String get pieceAnimation => 'Animación de piezas';

  @override
  String get animOff => 'No';

  @override
  String get animFast => 'Rápida';

  @override
  String get animNormal => 'Normal';

  @override
  String get animSlow => 'Lenta';

  @override
  String get rulesOfVariants => 'Reglas de cada variante';

  @override
  String get rulesOfVariantsSub => 'Cómo se juega cada uno de los 9 juegos';

  @override
  String get installApp => 'Instalar app';

  @override
  String get installAppSub =>
      'Pon Licheckers en tu pantalla de inicio. Funciona sin conexión.';

  @override
  String get board_walnut => 'Nogal';

  @override
  String get board_forest => 'Bosque';

  @override
  String get board_ocean => 'Océano';

  @override
  String get board_midnight => 'Medianoche';

  @override
  String get board_sunset => 'Atardecer';

  @override
  String get board_clear_green => 'Verde nítido';

  @override
  String get board_clear_brown => 'Marrón nítido';

  @override
  String get board_clear_blue => 'Azul nítido';

  @override
  String get board_clear_red => 'Rojo nítido';

  @override
  String get board_contrast => 'Alto contraste';

  @override
  String get piece_classic => 'Clásicas';

  @override
  String get piece_wood => 'Madera';

  @override
  String get piece_glass => 'Cristal';

  @override
  String get piece_ruby => 'Marfil y rubí';

  @override
  String get piece_flat => 'Planas';

  @override
  String get installTitle => 'Instalar Licheckers';

  @override
  String get installBody =>
      'Abre más rápido, funciona sin conexión y no necesita tienda de apps.';

  @override
  String get installNow => 'Instalar';

  @override
  String get notNow => 'Ahora no';

  @override
  String get installIosTitle => 'Añadir a la pantalla de inicio';

  @override
  String get installIosBody =>
      'En Safari, toca el botón Compartir y luego “Añadir a pantalla de inicio”.';

  @override
  String get installDone => 'Licheckers está instalado.';

  @override
  String get clock_bullet => 'Bala';

  @override
  String get clock_blitz => 'Blitz';

  @override
  String get clock_rapid => 'Rápido';

  @override
  String get clock_classic => 'Clásico';

  @override
  String startsIn(String time) {
    return 'Empieza en $time';
  }

  @override
  String liveEndsIn(String time) {
    return 'En directo: termina en $time';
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
    String _temp0 = intl.Intl.selectLogic(n, {'other': '$n.º'});
    return '$_temp0';
  }

  @override
  String get arena => 'Arena';

  @override
  String get swiss => 'Suizo';

  @override
  String get createTournament => 'Crear un torneo';

  @override
  String get clockTypesText =>
      'Bala: 1 a 2 minutos cada uno, muy rápido.\nBlitz: 3 a 5 minutos cada uno.\nRápido: 10 a 15 minutos cada uno.\nClásico: 20 a 30 minutos cada uno.\n\nUn segundo número como 3+2 significa que se suman 2 segundos tras cada jugada.';

  @override
  String get yours => 'Tuyo';

  @override
  String get joinedTag => 'Inscrito';

  @override
  String presentedBy(String names) {
    return 'Presentado por $names';
  }

  @override
  String hostedBy(String host) {
    return 'Organiza $host';
  }

  @override
  String get entry => 'Inscripción';

  @override
  String get prizePool => 'Bolsa de premios';

  @override
  String get players => 'Jugadores';

  @override
  String get createTitle => 'Crear torneo';

  @override
  String get secAbout => '1. Datos';

  @override
  String get tournamentName => 'Nombre del torneo';

  @override
  String get secFormat => '2. Formato';

  @override
  String get arenaInfo =>
      'Únete cuando quieras antes del final. Juega tantas partidas como puedas. Ganar da 3 puntos, tablas 1, perder 0. Quien tenga más puntos al acabar el reloj gana.\n\nIdeal para mucha gente, porque se puede llegar tarde.';

  @override
  String get swissInfo =>
      'Un número fijo de rondas. En cada ronda juegas con alguien de puntuación parecida. Todos juegan todas las rondas. Quien tenga más puntos tras la última ronda gana.\n\nIdeal para eventos pequeños y serios (hasta unos 200 jugadores). Solo puedes unirte antes de la ronda 1.';

  @override
  String get notEnoughRounds =>
      'No hay tiempo para 3 rondas. Alarga el torneo o acelera el reloj.';

  @override
  String roundsFit(int n, int max) {
    return 'Rondas: $n (caben hasta $max)';
  }

  @override
  String get secClock => '3. Reloj';

  @override
  String get clockTitle => 'Reloj';

  @override
  String get clockInfo =>
      'Cada partida del torneo tiene reloj, para que un jugador lento no frene todo el evento. El segundo número son los segundos que se suman tras cada jugada.';

  @override
  String minutesPerPlayer(int n) {
    return 'Minutos por jugador: $n';
  }

  @override
  String secondsAdded(int n) {
    return 'Segundos sumados por jugada: $n';
  }

  @override
  String longGame(String clock, int n) {
    return '$clock. Una partida larga dura unos $n minutos.';
  }

  @override
  String get secWhen => '4. Cuándo';

  @override
  String get whenTitle => 'Inicio y duración';

  @override
  String get whenInfo =>
      'Los torneos son cortos a propósito: de 30 minutos a 4 horas. Los jugadores ven una cuenta atrás hasta el inicio y luego hasta el final. En los últimos minutos no se emparejan partidas nuevas; las que están en juego pueden terminar.';

  @override
  String get in1h => 'En 1 hora';

  @override
  String get in3h => 'En 3 horas';

  @override
  String get in8h => 'En 8 horas';

  @override
  String get pickDateTime => 'Elegir fecha y hora';

  @override
  String startsAt(String time) {
    return 'Empieza: $time';
  }

  @override
  String lengthIs(String d) {
    return 'Duración: $d';
  }

  @override
  String endsAt(String time) {
    return 'Termina: $time';
  }

  @override
  String roundsFitIn(int n, String d) {
    return 'Caben unas $n rondas en $d.';
  }

  @override
  String get secMoney => '5. Jugadores y dinero';

  @override
  String get moneyTitle => 'Cómo funciona el dinero';

  @override
  String moneyInfo(int pct) {
    return 'Al crear el torneo bloqueas toda la bolsa de premios. Los jugadores pagan la inscripción para entrar. A los ganadores se les paga con tu bolsa bloqueada. Las inscripciones son tuyas. La plataforma se queda el $pct% solo de tu beneficio (inscripciones menos premios). Si las inscripciones no cubren la bolsa, la plataforma no se lleva nada.\n\nSi el torneo se cancela antes de empezar, se devuelve el dinero a todos. Una vez empezado, el dinero queda bloqueado.';
  }

  @override
  String get minPlayers => 'Mín. de jugadores';

  @override
  String get maxPlayers => 'Máx. de jugadores';

  @override
  String get entryFee => 'Inscripción';

  @override
  String get winnerSplit => 'Reparto de premios';

  @override
  String get winnerSplitInfo =>
      'Cómo se reparte la bolsa entre los primeros puestos. Lo que sobre del redondeo va al primer puesto.';

  @override
  String get split_winner => 'El ganador se lo lleva todo';

  @override
  String get split_top3 => 'Top 3';

  @override
  String get split_top5 => 'Top 5';

  @override
  String get whatIf => '¿Y si se unen tantos jugadores?';

  @override
  String get whatIfTitle => 'Tu dinero, calculado';

  @override
  String get whatIfInfo =>
      'Mueve el control para ver cuánto ganarías. La parte de la plataforma sale solo de tu beneficio.';

  @override
  String get feesCollected => 'Inscripciones cobradas';

  @override
  String get poolYouLocked => 'Bolsa que bloqueaste';

  @override
  String platformShare(int pct) {
    return 'Parte de la plataforma ($pct% del beneficio)';
  }

  @override
  String get youEndWith => 'Te quedas con';

  @override
  String breakEven(int n) {
    return 'Recuperas tu dinero con $n jugadores. Por debajo pierdes parte de la bolsa.';
  }

  @override
  String get secSponsor => '6. Publicidad (opcional)';

  @override
  String get upload => 'Subir';

  @override
  String get fromLink => 'Desde un enlace';

  @override
  String get linkTitle => 'Añadir una imagen desde un enlace';

  @override
  String get linkHelp =>
      'Pega la dirección de la propia imagen (suele terminar en .png o .jpg). Algunos sitios impiden que otras apps usen sus imágenes. Si pasa, descarga la imagen y usa Subir.';

  @override
  String somethingWrong(String error) {
    return 'Algo salió mal: $error';
  }

  @override
  String get secOptions => '7. Opciones';

  @override
  String get allowVoice => 'Permitir chat de voz en las partidas';

  @override
  String get allowVoiceSub => 'Los jugadores siguen eligiendo si hablan o no';

  @override
  String get watchDelay => 'Retraso de la emisión';

  @override
  String get watchDelayTitle => 'Retraso de la emisión';

  @override
  String get watchDelayInfo =>
      'Otras personas pueden ver en directo las mejores partidas. En los torneos de pago lo ven con unos segundos de retraso, para que nadie le sople la mejor jugada a un jugador.';

  @override
  String seconds(int n) {
    return '$n s';
  }

  @override
  String moreProblems(String first, int n) {
    return '$first  (+$n más)';
  }

  @override
  String get youPayNow => 'Pagas ahora';

  @override
  String get lockAndCreate => 'Bloquear premios y crear';

  @override
  String get confirmTitle => '¿Bloquear los premios y crear?';

  @override
  String confirmPay(String total) {
    return 'Pagas $total ahora:';
  }

  @override
  String confirmPool(String amount) {
    return 'Premios (bloqueados): $amount';
  }

  @override
  String confirmFee(String amount) {
    return 'Tarifa de creación: $amount';
  }

  @override
  String get confirmRules =>
      'Si el torneo se cancela antes de empezar, cada jugador recupera su inscripción y la bolsa vuelve a ti. Una vez empezado, la bolsa queda bloqueada hasta que se paga a los ganadores.';

  @override
  String get p_nameShort => 'Ponle nombre al torneo (3 letras o más).';

  @override
  String p_clockRange(String type) {
    return 'El reloj está fuera del rango $type.';
  }

  @override
  String get p_lengthRange =>
      'La duración debe estar entre 30 minutos y 4 horas.';

  @override
  String get p_startSoon => 'Empieza al menos 30 minutos después de ahora.';

  @override
  String get p_sponsoredStartSoon =>
      'Los torneos patrocinados deben empezar al menos 6 horas después de ahora, para revisar las imágenes.';

  @override
  String p_swissFew(int n) {
    return 'Solo caben $n rondas suizas. Alárgalo o acelera el reloj.';
  }

  @override
  String p_swissTooMany(int n) {
    return 'Caben como mucho $n rondas en este tiempo.';
  }

  @override
  String get p_arenaTooSlow =>
      'Este reloj es demasiado lento para esta duración. Alarga el torneo o acelera el reloj.';

  @override
  String get p_minPlayers => 'Hacen falta al menos 2 jugadores.';

  @override
  String get p_maxBelowMin =>
      'El máximo de jugadores debe ser al menos el mínimo.';

  @override
  String p_poolTooSmall(String amount) {
    return 'La bolsa de premios debe ser de al menos $amount.';
  }

  @override
  String p_prizesNeedPlayers(int n) {
    return '$n premios necesitan al menos $n jugadores.';
  }

  @override
  String get e_svg =>
      'Los archivos SVG se aceptarán cuando el servidor pueda convertirlos con seguridad. Por ahora usa PNG o JPG.';

  @override
  String get e_type => 'Usa una imagen PNG, JPG o WebP.';

  @override
  String get e_big => 'La imagen es demasiado grande. Que pese menos de 2 MB.';

  @override
  String get e_empty => 'El archivo está vacío.';

  @override
  String get e_https => 'Usa un enlace completo que empiece por https://';

  @override
  String get e_link =>
      'No se pudo cargar ese enlace. Algunos sitios impiden que otras apps usen sus imágenes. Descarga la imagen y usa Subir.';

  @override
  String e_http(String code) {
    return 'El sitio respondió con un error ($code).';
  }

  @override
  String get e_webpage =>
      'Ese enlace es una página web, no una imagen. Abre la propia imagen y copia su dirección.';

  @override
  String get e_notPicture => 'Este archivo no es una imagen que podamos leer.';

  @override
  String get joinForFree => 'Unirse gratis';

  @override
  String joinFor(String price) {
    return 'Unirse por $price';
  }

  @override
  String get created =>
      'Torneo creado. Comparte el enlace de abajo para que la gente se una.';

  @override
  String fromTo(String start, String end, String d) {
    return '$start a $end  ($d)';
  }

  @override
  String get invitePeople => 'Invitar a gente';

  @override
  String get shareLinkTitle => 'Enlace para compartir';

  @override
  String get shareLinkInfo =>
      'Envía este enlace por WhatsApp o donde quieras. Abre este torneo. Los nuevos crean una cuenta primero y luego entran.';

  @override
  String get copyLink => 'Copiar enlace';

  @override
  String get linkCopied => 'Enlace copiado.';

  @override
  String get prizes => 'Premios';

  @override
  String joinedCount(int n, int min, int max) {
    return '$n inscritos (mín. $min, máx. $max)';
  }

  @override
  String get howItWorks => 'Cómo funciona';

  @override
  String get pointsTitle => 'Puntos y desempates';

  @override
  String get pointsInfo =>
      'Ganar 3 puntos, tablas 1, perder 0. Con los mismos puntos, va delante quien tiene más victorias, luego el enfrentamiento directo, luego la fuerza de los rivales, luego menos partidas, luego quien llegó antes a esa puntuación. Así siempre hay un solo primer puesto.';

  @override
  String get arenaShort =>
      'Arena: juega tantas partidas como puedas. Gana quien tenga más puntos cuando acabe el tiempo.';

  @override
  String swissShort(int n) {
    return 'Suizo: $n rondas. En cada ronda juegas con alguien de puntuación parecida. Únete antes de la ronda 1.';
  }

  @override
  String get pointsLine => 'Ganar = 3 puntos · Tablas = 1 · Perder = 0';

  @override
  String get voiceOn =>
      'El chat de voz está permitido (si ambos jugadores aceptan).';

  @override
  String get voiceOff => 'El chat de voz está desactivado en este torneo.';

  @override
  String get watchNoDelay => 'En directo: sin retraso.';

  @override
  String watchDelayed(int n) {
    return 'La emisión va $n segundos retrasada.';
  }

  @override
  String get quickEasy => 'Fácil';

  @override
  String get quickMedium => 'Medio';

  @override
  String get quickHard => 'Difícil';

  @override
  String get twoPlayersSub => 'un dispositivo';

  @override
  String get customTile => 'Personalizada';

  @override
  String get customSub => 'tus opciones';

  @override
  String get customTitle => 'Partida personalizada';

  @override
  String get chooseVariant => 'Elegir un juego';

  @override
  String get nextTournament => 'Próximo torneo';

  @override
  String get noClock => 'Sin reloj';

  @override
  String get reasonTimeout => 'se acabó el tiempo';

  @override
  String get newGame => 'Nueva partida';

  @override
  String get sounds => 'Sonidos y vibración';

  @override
  String get soundsSub =>
      'Jugadas, capturas, damas, poco tiempo y fin de partida';

  @override
  String get prevMove => 'Jugada anterior';

  @override
  String get nextMove => 'Jugada siguiente';

  @override
  String get backToGame => 'Volver a la partida';

  @override
  String get flipBoard => 'Girar el tablero';

  @override
  String get reviewGame => 'Analizar la partida';

  @override
  String get more => 'Más';

  @override
  String get copyPdn => 'Copiar partida (PDN)';

  @override
  String get pdnCopied =>
      'Partida copiada. Pégala donde quieras para compartirla.';

  @override
  String get qBest => 'Mejor';

  @override
  String get qGood => 'Buena';

  @override
  String get qInaccuracy => 'Imprecisión';

  @override
  String get qMistake => 'Error';

  @override
  String get qBlunder => 'Error grave';

  @override
  String accuracy(int pct) {
    return '$pct % de precisión';
  }

  @override
  String reviewing(int done, int steps) {
    return 'Analizando la jugada $done de $steps…';
  }

  @override
  String get nextMistake => 'Siguiente error';

  @override
  String get onlyMove => 'La única jugada legal.';

  @override
  String bestWas(String move) {
    return 'Mejor era $move.';
  }

  @override
  String get showBest => 'Ver la mejor';

  @override
  String get showPlayed => 'Ver la jugada';

  @override
  String get dailyPuzzle => 'Problema del día';

  @override
  String get dailySub => 'Un problema nuevo cada día.';

  @override
  String get dailyDone => 'Resuelto hoy. ¡Vuelve mañana!';

  @override
  String get puzzles => 'Problemas';

  @override
  String puzzlesSub(String r, int n) {
    return 'Puntuación $r · $n resueltos';
  }

  @override
  String get noPuzzles => 'Todavía no hay problemas para este juego.';

  @override
  String findBest(String side) {
    return 'Encuentra la mejor jugada para las $side.';
  }

  @override
  String get keepGoing => '¡Bien! Sigue.';

  @override
  String get notBest => 'Esa no es la mejor jugada.';

  @override
  String get solved => '¡Resuelto!';

  @override
  String get solutionShown => 'Esta es la solución.';

  @override
  String puzzleRating(String r) {
    return 'Puntuación $r';
  }

  @override
  String streak(int n) {
    return 'Racha $n';
  }

  @override
  String puzzleLevel(int n) {
    return 'Nivel $n';
  }

  @override
  String get hint => 'Pista';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get showSolution => 'Ver solución';

  @override
  String get nextPuzzle => 'Siguiente problema';

  @override
  String get lessons => 'Lecciones';

  @override
  String get rulesTitle => 'Reglas de cada juego';

  @override
  String stepOf(int done, int steps) {
    return 'Paso $done de $steps';
  }

  @override
  String stepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pasos',
      one: '1 paso',
    );
    return '$_temp0';
  }

  @override
  String get lessonWellDone => '¡Muy bien!';

  @override
  String get lessonNotQuite => 'Casi. Inténtalo de nuevo.';

  @override
  String get next => 'Siguiente';

  @override
  String get finish => 'Terminar';

  @override
  String get lsMoveTitle => 'Mover tus fichas';

  @override
  String get lsMove1 =>
      'Las fichas avanzan una casilla en diagonal. Toca tu ficha y luego un punto.';

  @override
  String get lsMove2 => 'Ahora lleva tu ficha a la casilla marcada.';

  @override
  String get lsCaptureTitle => 'Capturar';

  @override
  String get lsCapture1 =>
      'Salta sobre una pieza rival a la casilla vacía de detrás. La pieza queda capturada.';

  @override
  String get lsCapture2 =>
      'Si puedes capturar, debes hacerlo. La pieza marcada tiene que saltar.';

  @override
  String get lsMultiTitle => 'Capturas múltiples';

  @override
  String get lsMulti1 =>
      'Después de un salto, sigue saltando si puedes. Captura las dos piezas en una jugada.';

  @override
  String get lsMulti2 => 'Ahora captura tres piezas en una jugada.';

  @override
  String get lsKingTitle => 'Damas';

  @override
  String get lsKing1 =>
      'Llega a la última fila y tu ficha se convierte en dama.';

  @override
  String get lsKing2 =>
      'Las damas también se mueven y capturan hacia atrás. Captura con tu dama.';

  @override
  String get lsFlyTitle => 'Damas voladoras';

  @override
  String get lsShotTitle => 'Tu primera táctica: dos por una';

  @override
  String get lsShot1 =>
      'Entrega una ficha para que el rival tenga que capturarla. ¡Luego tú capturas dos! Encuentra la jugada.';

  @override
  String get lsWinTitle => 'Ganar la partida';

  @override
  String get lsWin1 =>
      'Ganas cuando el rival no tiene piezas o no puede mover. Captura la última pieza.';

  @override
  String get myGames => 'Mis partidas';

  @override
  String get recentGames => 'Partidas recientes';

  @override
  String get seeAll => 'Ver todas';

  @override
  String get noGamesYet =>
      'Tus partidas terminadas aparecen aquí, listas para analizar.';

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
  String get pastePdnHint => 'Pega aquí el texto de la partida';

  @override
  String get pdnInvalid => 'Este texto no es una partida legible.';

  @override
  String pdnBadMove(int n) {
    return 'La jugada $n no es legal en este juego.';
  }

  @override
  String get deleteGame => 'Eliminar';

  @override
  String get reasonAbandoned => 'el rival se fue';

  @override
  String get reasonAgreed => 'acuerdo';

  @override
  String get reasonAborted => 'anulada';

  @override
  String get playOnline => 'Jugar en línea';

  @override
  String playersOnline(int n) {
    return '$n en línea';
  }

  @override
  String get offline => 'Sin conexión';

  @override
  String get connecting => 'Conectando…';

  @override
  String get guestCasual =>
      'Juegas como invitado: solo partidas amistosas. Inicia sesión para partidas con puntuación.';

  @override
  String get playFriend => 'Jugar con un amigo';

  @override
  String get watchTv => 'Ver';

  @override
  String get continueGame => 'Tu partida sigue: continuar';

  @override
  String get lookingForOpponent => 'Buscando rival…';

  @override
  String get clockLabel => 'Reloj';

  @override
  String get randomColour => 'Al azar';

  @override
  String get makeLink => 'Crear enlace de invitación';

  @override
  String get sendThisLink => 'Envía este enlace a tu amigo:';

  @override
  String orCode(String code) {
    return 'o el código $code';
  }

  @override
  String get waitingForFriend => 'Esperando a que tu amigo lo abra…';

  @override
  String get haveCode => '¿Un amigo te dio un código?';

  @override
  String get enterCode => 'Código o enlace';

  @override
  String get watching => 'Estás viendo esta partida.';

  @override
  String get drawOffered => 'Tu rival ofrece tablas.';

  @override
  String get takebackOffered => 'Tu rival pide deshacer una jugada.';

  @override
  String get rematchOffered => 'Tu rival quiere la revancha.';

  @override
  String get accept => 'Aceptar';

  @override
  String get decline => 'No';

  @override
  String get drawDeclined => 'Tablas rechazadas.';

  @override
  String get takebackDeclined => 'Petición rechazada.';

  @override
  String get rematchDeclined => 'Revancha rechazada.';

  @override
  String opponentLeftWait(int n) {
    return 'Tu rival se fue. Podrás reclamar la victoria en $n s.';
  }

  @override
  String get opponentLeft => 'Tu rival se fue.';

  @override
  String get claimWin => 'Reclamar la victoria';

  @override
  String ratingChange(String rating, String change) {
    return 'Tu puntuación: $rating ($change)';
  }

  @override
  String get newOpponent => 'Nuevo rival';

  @override
  String get rematch => 'Revancha';

  @override
  String get rematchSent => 'Revancha pedida';

  @override
  String get abort => 'Cancelar partida';

  @override
  String get offerDraw => 'Ofrecer tablas';

  @override
  String get drawSent => 'Tablas ofrecidas';

  @override
  String get askTakeback => 'Pedir deshacer';

  @override
  String get chat => 'Chat';

  @override
  String get showChat => 'Mostrar';

  @override
  String get hideChat => 'Ocultar';

  @override
  String get noChat => '¡Saluda!';

  @override
  String get typeMessage => 'Mensaje';

  @override
  String get send => 'Enviar';

  @override
  String get chatHello => '¡Hola!';

  @override
  String get chatGoodLuck => '¡Buena suerte!';

  @override
  String get chatHaveFun => '¡Diviértete!';

  @override
  String get chatThanks => '¡Gracias!';

  @override
  String get chatWellPlayed => '¡Bien jugado!';

  @override
  String get chatOops => '¡Uy!';

  @override
  String get chatGoodGame => '¡Buena partida!';

  @override
  String get chatRematch => '¿Revancha?';

  @override
  String get errGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get errNoChallenge => 'Ese código no es válido o ha caducado.';

  @override
  String get errNeedsAccount => 'Inicia sesión para hacer esto.';

  @override
  String get errNeedsEntry => 'Entra primero en el torneo.';

  @override
  String get errTournamentFull => 'El torneo está lleno.';

  @override
  String get errTournamentClosed => 'El torneo ha terminado.';

  @override
  String get errTooFast => 'Más despacio, por favor.';

  @override
  String get account => 'Cuenta';

  @override
  String get accountsOff => 'Las cuentas en línea aún no están activadas.';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get signInWhy =>
      'Una cuenta guarda tu puntuación y te da acceso a torneos de pago y a la cartera.';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get username => 'Nombre de usuario';

  @override
  String get usernameRule => 'De 3 a 20 letras, números o _';

  @override
  String get email => 'Correo';

  @override
  String get password => 'Contraseña';

  @override
  String get passwordRule => 'Usa al menos 8 caracteres.';

  @override
  String get checkEmail =>
      'Revisa tu correo para confirmar la cuenta y luego inicia sesión.';

  @override
  String get signInGoogle => 'Entrar con Google';

  @override
  String get haveAccount => 'Ya tengo cuenta';

  @override
  String get noAccount => '¿Eres nuevo? Crea una cuenta';

  @override
  String get forgotPassword => '¿Olvidaste la contraseña?';

  @override
  String get resetSent =>
      'Te enviamos un correo para crear una nueva contraseña.';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get changeUsername => 'Cambiar nombre';

  @override
  String get usernameTaken => 'Ese nombre ya existe.';

  @override
  String get ratings => 'Puntuaciones';

  @override
  String get noRatingsYet => 'Juega una partida con puntuación para tener una.';

  @override
  String get wallet => 'Cartera';

  @override
  String get balance => 'Saldo';

  @override
  String get addMoney => 'Añadir';

  @override
  String get takeOut => 'Retirar';

  @override
  String get payoutDetails => 'Datos de cobro';

  @override
  String get history => 'Historial';

  @override
  String get noHistory => 'Nada todavía.';

  @override
  String get walletSafety =>
      'El dinero se mueve solo por MTN, Airtel y otras redes de dinero móvil. Nunca te pedimos el PIN.';

  @override
  String get approveOnPhone => 'Aprueba el pago en tu teléfono';

  @override
  String get approveOnPhoneSub =>
      'Escribe tu PIN en el mensaje que aparece. Esta pantalla se actualiza sola.';

  @override
  String get phoneNumber => 'Número de dinero móvil';

  @override
  String get amountUgx => 'Importe (UGX)';

  @override
  String get continueText => 'Continuar';

  @override
  String get soon => 'pronto';

  @override
  String get testMoney => 'Dinero de prueba';

  @override
  String get paymentFailed => 'El pago no se completó.';

  @override
  String get paymentSlow =>
      'La red aún no responde. Mira el historial en unos minutos.';

  @override
  String get withdrawSent => 'Enviado. El dinero llegará pronto a tu teléfono.';

  @override
  String sendsTo(String network, String number) {
    return 'Se envía a $network $number';
  }

  @override
  String get networkNotConnected => 'Esta red aún no está conectada.';

  @override
  String get badAmount => 'Revisa el importe.';

  @override
  String get badNumber => 'Revisa el número.';

  @override
  String get notEnoughMoney => 'Saldo insuficiente.';

  @override
  String get addPayoutFirst => 'Añade primero tus datos de cobro.';

  @override
  String get nameTooShort => 'Escribe tu nombre completo.';

  @override
  String get payoutWhy =>
      'Los premios y retiros van solo a este número. Escribe tu nombre tal como está registrado en el número, para que el dinero no vaya a otra persona. Solo tú ves estos datos.';

  @override
  String get legalName => 'Nombre completo (como en el número)';

  @override
  String get save => 'Guardar';

  @override
  String get ledgerDeposit => 'Dinero añadido';

  @override
  String get ledgerWithdrawal => 'Retiro';

  @override
  String get ledgerWithdrawalBack => 'Retiro devuelto';

  @override
  String get ledgerEntry => 'Inscripción a torneo';

  @override
  String get ledgerRefund => 'Inscripción devuelta';

  @override
  String get ledgerPrize => 'Premio';

  @override
  String get ledgerPool => 'Premios reservados';

  @override
  String get ledgerPoolBack => 'Premios devueltos';

  @override
  String get ledgerHost => 'Inscripciones (organizador)';

  @override
  String get ledgerCreation => 'Tarifa de creación';

  @override
  String get ledgerSponsor => 'Aspecto del patrocinador';

  @override
  String get signInToEnter => 'Inicia sesión para participar';

  @override
  String get enterTournament => 'Participar';

  @override
  String enterPays(String amount) {
    return 'Se pagarán $amount de tu cartera. Si te vas antes del inicio, te lo devolvemos todo.';
  }

  @override
  String get youAreIn => '¡Estás dentro! Vuelve a la hora de inicio.';

  @override
  String get leaveRefund => 'Salir y recuperar la inscripción';

  @override
  String get refunded => 'Saliste. La inscripción volvió a tu cartera.';

  @override
  String get standings => 'Clasificación';

  @override
  String get noStandingsYet => 'La tabla aparece cuando empieza el torneo.';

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
  String get paidFromWallet => 'Esto se paga ahora con tu cartera.';

  @override
  String get premoveTitle => 'Premovimiento';

  @override
  String get premoveSub =>
      'Elige tu próxima jugada mientras el rival piensa. Se juega en cuanto sea tu turno, si sigue permitida.';

  @override
  String get autoCaptureTitle => 'Jugar sola la única captura';

  @override
  String get autoCaptureSub =>
      'Cuando una captura es tu única jugada legal, la app la juega por ti.';

  @override
  String get chooseWay =>
      'Dos caminos acaban ahí: toca la casilla por donde pasar';

  @override
  String get premoveSet =>
      'Premovimiento listo. Toca el tablero para cancelarlo.';

  @override
  String get botFailed => 'El ordenador no pudo jugar.';

  @override
  String get reasonShortEndgame => 'el final no se ganó a tiempo';

  @override
  String get payoutHold =>
      'Tus datos de cobro cambiaron hace menos de 48 horas. Por tu seguridad, los retiros se abren de nuevo después.';

  @override
  String get payoutHoldNote =>
      'Por tu seguridad: tras añadir o cambiar estos datos, los retiros esperan 48 horas.';

  @override
  String get appColours => 'Colores de la app';

  @override
  String get style_green => 'Verde y oro';

  @override
  String get style_wood => 'Madera cálida';

  @override
  String get style_ocean => 'Océano';

  @override
  String get style_sunset => 'Atardecer';

  @override
  String get namesOff => 'No';

  @override
  String get namesEdges => 'Bordes';

  @override
  String get namesAll => 'Todas';

  @override
  String get solvePuzzle => 'Resolver';

  @override
  String get appearance => 'Apariencia';

  @override
  String get groupLook => 'Aspecto';

  @override
  String get groupPlay => 'Juego';

  @override
  String get groupYou => 'Tú';

  @override
  String get lightOrDark => 'Claro u oscuro';

  @override
  String get playing => 'Al jugar';

  @override
  String get playingSub => 'Jugadas, ayudas, velocidad de las piezas';

  @override
  String get rulesMenuSub => 'Cómo funciona cada uno de los 9 juegos';

  @override
  String get soundsOnly => 'Sonidos';

  @override
  String get vibration => 'Vibración';

  @override
  String get vibrationSub =>
      'Una vibración corta con jugadas y capturas, en el móvil';

  @override
  String get on => 'sí';

  @override
  String get off => 'no';

  @override
  String get accessibility => 'Accesibilidad';

  @override
  String get accessibilitySub => 'Tamaño del texto, contraste, movimiento';

  @override
  String get highContrast => 'Alto contraste';

  @override
  String get highContrastSub =>
      'Pantallas en blanco y negro y un tablero más claro';

  @override
  String get contrastWins =>
      'El alto contraste está activado, así que el tablero y las piezas usan el aspecto más claro. Desactívalo en Accesibilidad para usar tu elección.';

  @override
  String get reduceMotion => 'Menos movimiento';

  @override
  String get reduceMotionSub =>
      'Las piezas y páginas cambian al instante, sin deslizarse';

  @override
  String get confirmMoveTitle => 'Confirmar cada jugada';

  @override
  String get confirmMoveSub =>
      'Pregunta antes de jugar, para que un error no cueste nada';

  @override
  String get playThisMove => 'Jugar esta jugada';

  @override
  String get privacy => 'Privacidad y datos';

  @override
  String get privacySub => 'Chat, tus datos, borrar cuenta';

  @override
  String get privacyWho =>
      'Todos pueden ver tu nombre de usuario, tus puntuaciones y tus partidas en línea. Solo tú ves tu correo, tu cartera y tu número de cobro.';

  @override
  String get privacySignIn =>
      'Inicia sesión para descargar tus datos o borrar tu cuenta';

  @override
  String get yourData => 'Tus datos';

  @override
  String get chatOn => 'Chat en partidas en línea';

  @override
  String get chatOnSub => 'Desactívalo para ocultar todos los mensajes';

  @override
  String get downloadData => 'Descargar mis datos';

  @override
  String get downloadDataSub =>
      'Un archivo con tu perfil, partidas e historial de la cartera';

  @override
  String get deleteAccount => 'Borrar mi cuenta';

  @override
  String get deleteAccountSub => 'Tienes 10 días para cambiar de idea';

  @override
  String deleteOn(String date) {
    return 'Tu cuenta se borrará el $date.';
  }

  @override
  String get deleteStep1 => 'Primero, 10 días de espera';

  @override
  String get deleteStep1Sub =>
      'Se cierra tu sesión ahora. Entra antes de 10 días para conservar la cuenta.';

  @override
  String get deleteStep2 => 'Después, se te borra';

  @override
  String get deleteStep2Sub =>
      'Se borran tu nombre, correo, puntuaciones y número de cobro. Tu nombre desaparece de las partidas antiguas.';

  @override
  String get deleteStep3 => 'Los registros de dinero quedan';

  @override
  String get deleteStep3Sub =>
      'Guardamos los pagos para nuestra contabilidad. Ya no muestran quién eres.';

  @override
  String deleteTypeName(String name) {
    return 'Para confirmar, escribe tu nombre de usuario: $name';
  }

  @override
  String get deleteConfirm => 'Borrar mi cuenta';

  @override
  String deleteScheduled(String date) {
    return 'Hecho. Tu cuenta se borrará el $date. Entra antes para conservarla.';
  }

  @override
  String get keepAccount => 'Conservar mi cuenta';

  @override
  String get accountKept => 'Tu cuenta está a salvo. No se borró nada.';

  @override
  String get deleteHasMoney =>
      'Todavía hay dinero en tu cartera. Retíralo primero.';

  @override
  String get deletePending => 'Hay un pago en curso. Inténtalo cuando termine.';

  @override
  String get deleteHosting =>
      'Organizas un torneo que no ha terminado. Termínalo o cancélalo primero.';

  @override
  String get deleteEntered =>
      'Estás inscrito en un torneo. Sal primero o espera a que termine.';

  @override
  String get deleteNotReady =>
      'Borrar cuentas aún no está activado. Inténtalo pronto.';

  @override
  String signOutAsk(String name) {
    return '¿Cerrar la sesión de $name?';
  }

  @override
  String get signOutKeeps =>
      'Tus ajustes y partidas sin conexión se quedan en este dispositivo';

  @override
  String get welcomeBack => 'Hola de nuevo';

  @override
  String get continueGoogle => 'Continuar con Google';

  @override
  String get orWithEmail => 'o con correo';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get typeEmailFirst => 'Escribe primero tu correo';

  @override
  String get about => 'Acerca de';

  @override
  String versionIs(String v) {
    return 'Versión $v';
  }

  @override
  String get aboutBook => 'Libro de aperturas';

  @override
  String get aboutBookSub =>
      'Los robots de club y maestros abren como jugadores reales: sus primeras jugadas vienen de 22 621 partidas del Open Checkers Archive';

  @override
  String get licences => 'Licencias';

  @override
  String get licencesSub => 'Software libre usado en esta app';

  @override
  String get country => 'País';

  @override
  String get network => 'Red';

  @override
  String get countryUG => 'Uganda';

  @override
  String get countryKE => 'Kenia';

  @override
  String get countryTZ => 'Tanzania';

  @override
  String get countryRW => 'Ruanda';

  @override
  String get opensLater => 'abre más adelante';

  @override
  String get testModeNote =>
      'Modo de prueba: no es dinero real. Nada sale de tu cuenta de dinero móvil.';

  @override
  String get testNumbers =>
      'Para probar: un número que termina en 0 rechaza, en 9 nunca responde, en 8 responde despacio. Cualquier otro paga a los 5 segundos.';

  @override
  String wrongNetwork(String network) {
    return 'Este número es de $network. Elige esa red.';
  }

  @override
  String minAmount(String amount) {
    return 'Desde $amount';
  }

  @override
  String canTakeOut(String amount) {
    return 'Puedes retirar $amount ahora';
  }

  @override
  String get onItsWay => 'Tu dinero está en camino';

  @override
  String get onItsWaySub =>
      'Esperamos a la red. Esta pantalla se actualiza sola.';

  @override
  String get prizeHold =>
      'Los premios nuevos se pueden retirar después de 24 horas. Así las partidas son justas.';

  @override
  String get accountPaused =>
      'Tu cuenta está en pausa mientras comprobamos algo. Aún puedes jugar por diversión.';

  @override
  String get tooManyTries => 'Demasiados intentos. Espera una hora.';

  @override
  String get networkDown =>
      'La red no responde ahora. No se ha cobrado nada. Inténtalo más tarde.';

  @override
  String get chooseName => 'Elige tu nombre de jugador';

  @override
  String get chooseNameWhy =>
      'Todos ven este nombre y tus amigos pueden encontrarte con él. No hay dos jugadores con el mismo nombre.';

  @override
  String get nameFree => 'Este nombre está libre';

  @override
  String get nameReserved => 'Este nombre está reservado. Elige otro.';

  @override
  String get nameWait => 'Puedes cambiar tu nombre una vez cada 30 días.';

  @override
  String get reportPlayer => 'Denunciar jugador';

  @override
  String get reportAsk => '¿Qué pasó?';

  @override
  String get reportCheating => 'Trampas (ayuda de ordenador)';

  @override
  String get reportAbuse => 'Mensajes groseros';

  @override
  String get reportOther => 'Otra cosa';

  @override
  String get reportThanks => 'Gracias. Una persona revisará esta partida.';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get privacyPolicySub => 'Qué guardamos, por qué y tus derechos';

  @override
  String get voiceTalk => 'Hablar por voz';

  @override
  String voiceAsks(String name) {
    return '$name quiere hablar por voz';
  }

  @override
  String voiceWaiting(String name) {
    return 'Esperando a que $name acepte la voz';
  }

  @override
  String get voiceHold => 'Mantén para hablar';

  @override
  String get voiceSpeak => 'Habla. Suelta para enviar.';

  @override
  String get voiceStop => 'Quitar la voz';

  @override
  String get voiceNoMic =>
      'El micrófono está bloqueado. Permítelo en los ajustes del navegador o del teléfono.';

  @override
  String voiceTalking(String name) {
    return '$name está hablando';
  }

  @override
  String get voiceSetting => 'Voz con amigos y en torneos';

  @override
  String get voiceSettingSub =>
      'Los dos jugadores deben aceptar en cada partida. El sonido nunca se guarda.';

  @override
  String get board_timber => 'Madera real';

  @override
  String get board_marble => 'Mármol';

  @override
  String get board_barkcloth => 'Tela de corteza';

  @override
  String get piece_marble => 'Mármol';

  @override
  String get piece_beads => 'Cuentas';

  @override
  String get piece_caps => 'Chapas';

  @override
  String get boardView => 'Vista del tablero';

  @override
  String get viewFlat => 'Desde arriba';

  @override
  String get view3d => '3D';

  @override
  String get friends => 'Amigos';

  @override
  String get findPlayer => 'Buscar jugador por nombre';

  @override
  String get askFriend => 'Pedir amistad';

  @override
  String get wantsFriend => 'Quiere ser tu amigo';

  @override
  String get waitingAnswer => 'Esperando respuesta';

  @override
  String get noFriends =>
      'Aún no tienes amigos. Busca un jugador por su nombre arriba.';

  @override
  String get noPlayerFound => 'Ningún nombre empieza así';

  @override
  String get playNow => 'Jugar ahora';

  @override
  String get planGame => 'Planear una partida';

  @override
  String get unfriend => 'Quitar amigo';

  @override
  String get blockPlayer => 'Bloquear';

  @override
  String get blockWhy =>
      'Este jugador ya no podrá pedirte nada. No se le avisa.';

  @override
  String get unblock => 'Desbloquear';

  @override
  String get blockedPlayers => 'Jugadores bloqueados';

  @override
  String get plannedGames => 'Partidas planeadas';

  @override
  String wantsPlayNow(String name) {
    return '$name quiere jugar ahora';
  }

  @override
  String gameWith(String name) {
    return 'Partida con $name';
  }

  @override
  String get dayAndTime => 'Día y hora';

  @override
  String localTime(String name) {
    return 'Tu hora local. $name la ve en su hora local.';
  }

  @override
  String get requestSent => 'Enviado. Verás la respuesta aquí.';

  @override
  String get goPlay => 'Ir a la partida';

  @override
  String waitingFor(String name) {
    return 'Esperando a $name. La partida empieza en cuanto estéis los dos.';
  }

  @override
  String get cancelGame => 'Cancelar esta partida';

  @override
  String get notifyOn => 'Avísame de solicitudes y partidas';

  @override
  String get notifySub =>
      'Un mensaje 10 minutos antes de la partida y al empezar';

  @override
  String get notifyBlocked =>
      'Notificaciones bloqueadas. Permítelas para este sitio en los ajustes del navegador.';

  @override
  String get notifyInstall =>
      'Para notificaciones en iPhone, añade antes Licheckers a la pantalla de inicio';

  @override
  String get errTimeWindow => 'Elige una hora entre 5 minutos y 60 días';

  @override
  String get errTooManyAsks => 'Tienes demasiadas solicitudes abiertas';

  @override
  String get ratedGame => 'Partida puntuada';

  @override
  String get leaderboard => 'Clasificación';

  @override
  String get noLeaders =>
      'Nadie tiene aún una puntuación estable aquí. Juega partidas puntuadas para ser el primero.';

  @override
  String get tooEarly => 'Vuelve 10 minutos antes de la hora';

  @override
  String get sponsorLink => 'Sitio web (opcional)';

  @override
  String get sponsorLinkBad =>
      'Escribe la dirección completa. Empieza por https://';

  @override
  String get sponsorWaiting =>
      'El patrocinador espera aprobación. Los jugadores aún no lo ven.';

  @override
  String sponsorRefused(String why) {
    return 'El patrocinador fue rechazado: $why. La tarifa volvió a tu cartera.';
  }

  @override
  String sponsorNumbers(String seen, String tapped) {
    return 'Visto por $seen jugadores, abierto por $tapped';
  }

  @override
  String get lsCapture3 =>
      'Una ficha solo avanza hacia delante, pero también puede capturar hacia atrás. Captura la pieza que está detrás de tu ficha.';

  @override
  String get lsMoveStraight =>
      'Las fichas se mueven una casilla en línea recta hacia delante o hacia un lado. Toca tu ficha y luego un punto.';

  @override
  String get lsCaptureForward =>
      'En este juego una ficha captura solo hacia delante. No puede capturar la pieza de detrás. Captura la pieza de delante.';

  @override
  String get lsCaptureSide =>
      'Una ficha también puede capturar hacia un lado, pero nunca hacia atrás. Captura la pieza que está al lado de tu ficha.';

  @override
  String get lsCapture8 =>
      'En este juego las fichas también capturan en línea recta: hacia delante, hacia atrás y hacia un lado. Salta en línea recta sobre la pieza.';

  @override
  String get lsCaptureNoKing =>
      'En este juego una ficha no puede capturar una dama. Deja la dama y captura la ficha.';

  @override
  String get lsChoiceTitle => '¿Qué captura?';

  @override
  String get lsChoiceFree =>
      'En este juego puedes elegir cualquier captura, incluso una menor. Aquí la mayor es mejor: captura dos.';

  @override
  String get lsMostRule =>
      'En este juego hay que capturar el mayor número de piezas. Encuentra la captura de dos.';

  @override
  String get lsMostKings =>
      'Si dos capturas toman el mismo número, es obligatoria la que toma más damas. Captura la dama.';

  @override
  String get lsKingFirst =>
      'Si dos capturas toman el mismo número, debes capturar con la dama, no con una ficha. Usa tu dama.';

  @override
  String get lsHighestValue =>
      'Hay que capturar el mayor valor. Una dama vale un poco menos que dos fichas. Por eso deja la dama y captura las dos fichas.';

  @override
  String get lsKingShort =>
      'En este juego la dama se mueve una casilla cada vez, hacia delante o hacia atrás. Lleva tu dama hacia atrás a la casilla marcada.';

  @override
  String get lsFlyRule =>
      'En este juego las damas vuelan: recorren varias casillas y capturan de lejos. ¡Captura!';

  @override
  String get lsPromoStop =>
      'Cuando una ficha llega a la última fila se convierte en dama y la jugada termina ahí. Captura y consigue tu dama.';

  @override
  String get lsPromoAsMan =>
      'Una ficha que solo pasa por la última fila durante una captura sigue siendo ficha. Captura las dos piezas y mira.';

  @override
  String get lsPromoAsKing =>
      'Una ficha que llega a la última fila durante una captura se convierte en dama al momento y sigue como dama. Captura las dos piezas.';

  @override
  String get errInviteTaken => 'Otra persona está usando este enlace ahora.';

  @override
  String get watchNoGame =>
      'Esta partida ha terminado o no está abierta al público.';

  @override
  String get watchFull => 'Hay demasiada gente viendo esta partida.';

  @override
  String get watchClosed => 'Los jugadores cerraron esta partida al público.';

  @override
  String letWatchAsks(String name) {
    return '$name quiere dejar que la gente vea esta partida.';
  }

  @override
  String letWatchWaiting(String name) {
    return 'Esperando a que $name acepte.';
  }

  @override
  String get letWatch => 'Dejar que la gente vea esta partida';

  @override
  String get letWatchSub =>
      'Los dos jugadores deben aceptar, y uno solo puede pararlo en cualquier momento. Quien mira no lee vuestro chat ni os puede escribir.';

  @override
  String get letWatchTour => 'Las partidas de torneo están abiertas a todos.';

  @override
  String get nextWhite => 'En la próxima partida juegas con blancas.';

  @override
  String get nextBlack => 'En la próxima partida juegas con negras.';

  @override
  String get coloursSwap =>
      'Esto es para la primera partida. Al jugar otra vez, cambiáis de color.';

  @override
  String scoreIs(String points) {
    return 'Puntos $points';
  }

  @override
  String get watchChat => 'Chat de los que miran. Los jugadores no lo ven.';

  @override
  String get setWatch => 'Dejar que la gente vea mis partidas';

  @override
  String get setWatchSub =>
      'Para partidas contra rivales nuevos. Una partida con un amigo es privada hasta que los dos aceptéis. El botón del ojo la cierra en cualquier momento.';

  @override
  String inviteLeft(String name) {
    return '$name abrió tu enlace, pero ahora no está. La partida empieza cuando estéis los dos aquí.';
  }

  @override
  String inviteWait(String name) {
    return 'Esperando a $name. La partida empieza sola.';
  }

  @override
  String get inviteStays =>
      'Puedes salir de esta página o cerrar la app. El enlace vale 24 horas y te mostramos cuando llegue tu amigo.';

  @override
  String get inviteCancel => 'Cancelar este enlace';

  @override
  String inviteHere(String name) {
    return '$name está aquí. ¡Toca para jugar!';
  }

  @override
  String get inviteYours => 'Tu enlace de invitación está abierto';

  @override
  String get liveTitle => 'Partidas en directo';

  @override
  String get livePlaying => 'Se juegan ahora';

  @override
  String get liveNone => 'No hay partidas abiertas ahora';

  @override
  String get liveNoneSub =>
      'Una partida aparece aquí cuando los dos jugadores dejan mirar. Las de torneo están siempre aquí.';

  @override
  String watchersN(int n) {
    return '$n mirando';
  }

  @override
  String get watchLink => 'Copiar el enlace para ver';

  @override
  String get profile => 'Perfil';

  @override
  String get player => 'Jugador';

  @override
  String get myPage => 'Mi página pública';

  @override
  String get myPageSub => 'Lo que otros jugadores ven de ti';

  @override
  String get profilePicture => 'Foto de perfil';

  @override
  String get choosePicture => 'Elegir una foto';

  @override
  String get removePicture => 'Quitar mi foto';

  @override
  String get pictureRules =>
      'Todos pueden ver tu foto. Sin desnudos, sin odio y sin fotos de otra persona.';

  @override
  String get pictureHint => 'Mueve la foto. Usa dos dedos para ampliar.';

  @override
  String get pictureSaved => 'Tu foto está guardada.';

  @override
  String get pictureBad =>
      'No podemos leer este archivo. Elige una imagen JPG o PNG.';

  @override
  String get pictureWait =>
      'Tu última foto incumplió las reglas y se quitó. Puedes añadir otra después de 30 días.';

  @override
  String get friendsRowSub =>
      'Solicitudes, partidas planeadas y jugadores bloqueados';

  @override
  String get security => 'Inicio de sesión y seguridad';

  @override
  String get changeEmail => 'Cambiar correo';

  @override
  String get changePassword => 'Cambiar contraseña';

  @override
  String get setPassword => 'Elegir una contraseña';

  @override
  String get signOutOthers => 'Cerrar sesión en los demás dispositivos';

  @override
  String get othersOut => 'Los demás dispositivos han cerrado sesión.';

  @override
  String get currentPassword => 'Tu contraseña actual';

  @override
  String get newPassword => 'Contraseña nueva';

  @override
  String get newPasswordWhy =>
      'Has entrado. Ahora elige una contraseña nueva para la próxima vez.';

  @override
  String get passwordChanged =>
      'Contraseña guardada. Los demás dispositivos han cerrado sesión.';

  @override
  String get wrongPassword =>
      'Esa no es tu contraseña actual. Inténtalo de nuevo.';

  @override
  String get newEmail => 'Correo nuevo';

  @override
  String emailChanged(String address) {
    return 'Tu correo ahora es $address.';
  }

  @override
  String emailSent(String address) {
    return 'Enviamos un correo a $address. Abre el enlace para terminar. También puede llegar un enlace a tu dirección anterior.';
  }

  @override
  String get leaveTitle => 'Irse';

  @override
  String get switchOff => 'Desactivar mi cuenta';

  @override
  String get switchOffSub => 'Tómate un descanso. No se borra nada.';

  @override
  String get switchOffNow => 'Desactivar ahora';

  @override
  String get switchedOff =>
      'Tu cuenta está desactivada. Entra cuando quieras para volver.';

  @override
  String get offStep1 => 'Nadie puede encontrarte';

  @override
  String get offStep1Sub =>
      'Tu página, foto y puntuaciones se ocultan. Las partidas planeadas se cancelan.';

  @override
  String get offStep2 => 'Todo se guarda';

  @override
  String get offStep2Sub =>
      'Tus partidas, amigos, puntuaciones y dinero siguen en tu cuenta.';

  @override
  String get offStep3 => 'Vuelve cuando quieras';

  @override
  String get offStep3Sub =>
      'Ahora se cierra la sesión. Entra otra vez y toca un botón.';

  @override
  String get isOff =>
      'Tu cuenta está desactivada. Nadie te ve. ¿Quieres volver a jugar?';

  @override
  String get switchOn => 'Activar mi cuenta';

  @override
  String get deleteOwner =>
      'Esta cuenta administra Licheckers, así que no se puede borrar.';

  @override
  String get playerGone => 'Este jugador no está aquí ahora.';

  @override
  String memberSince(String date) {
    return 'Aquí desde $date';
  }

  @override
  String get gamesWon => 'Ganadas';

  @override
  String get gamesDrawn => 'Tablas';

  @override
  String get gamesLost => 'Perdidas';

  @override
  String get isFriend => 'Sois amigos';

  @override
  String get done => 'Hecho.';

  @override
  String get reportPicture => 'Denunciar esta foto';

  @override
  String get reportName => 'Denunciar este nombre';

  @override
  String get reportSent => 'Gracias. Una persona lo revisará.';

  @override
  String get olderGames => 'Partidas más antiguas';

  @override
  String get onlineGamesFailed =>
      'No pudimos cargar tus partidas en línea. Revisa tu conexión.';

  @override
  String get viewPlaces => 'Lugares';

  @override
  String get choosePlace =>
      '¿Dónde quieres jugar? El tablero, las piezas, la luz y el sonido vienen con el lugar.';

  @override
  String get place_bench => 'Banco del pueblo';

  @override
  String get place_stage => 'Parada de motos';

  @override
  String get place_veranda => 'Porche de noche';

  @override
  String get place_desk => 'Escritorio';

  @override
  String get tourLate => 'Todavía puedes entrar hasta la mitad del tiempo.';

  @override
  String get tourGone => 'Este torneo no existe.';

  @override
  String get tourLoadError =>
      'No pudimos cargar los torneos. Revisa tu internet.';

  @override
  String get tourCalledOff =>
      'Este torneo no se celebró. Había pocos jugadores, o el organizador lo canceló. Se devolvieron todas las cuotas.';

  @override
  String get tourInBefore =>
      'Estás dentro. Ten la app abierta al inicio: tus partidas se abren solas.';

  @override
  String get tourStarting => 'Empieza en un momento…';

  @override
  String get tourReady => 'Estás listo. Tu próxima partida se abre sola.';

  @override
  String get tourPlaying => 'Tu partida se está jugando ahora.';

  @override
  String get tourOpenGame => 'Abrir mi partida';

  @override
  String get tourBreak => 'Tomar un descanso';

  @override
  String get tourOnBreak =>
      'Estás en un descanso. No recibes otra partida hasta que vuelvas.';

  @override
  String get tourBack => 'Ya volví, quiero jugar';

  @override
  String tourPlace(int n) {
    return 'Terminaste en el puesto $n';
  }

  @override
  String get tourFinalTable => 'Tabla final';

  @override
  String tourWho(int n) {
    return 'Jugadores inscritos ($n)';
  }

  @override
  String tourRound(int n, int m) {
    return 'Ronda $n de $m';
  }

  @override
  String get tourCancel => 'Cancelar el torneo';

  @override
  String get tourCancelAsk =>
      'Todos recuperan su cuota y reciben un mensaje. No se puede deshacer.';

  @override
  String get tourCancelled => 'El torneo está cancelado.';

  @override
  String get tourLeft => 'Saliste del torneo.';

  @override
  String get tourLeave => 'Salir del torneo';

  @override
  String get tourNone => 'No hay torneos ahora. Crea uno y comparte su enlace.';

  @override
  String get tourOver => 'Torneos terminados';

  @override
  String get tourNoPrize =>
      'Sin premio en dinero. Se juega por el primer puesto.';

  @override
  String get tourReturn => 'Volver al torneo';

  @override
  String get tourShut => 'Ya no puedes entrar en este torneo.';

  @override
  String get voiceHow => '¿Cómo quieres hablar?';

  @override
  String get voiceHoldLive => 'Mantener para hablar, en vivo';

  @override
  String voiceHoldLiveSub(String name) {
    return '$name te oye al instante mientras mantienes el botón. Suelta para silenciarte. Unos 0,5 MB por minuto.';
  }

  @override
  String get voiceRadio => 'Llamada de radio';

  @override
  String voiceRadioSub(String name) {
    return 'Mantén y habla, hasta 15 segundos. $name lo oye después de que sueltas. Mejor para una red lenta. Unos 0,3 MB por minuto.';
  }

  @override
  String get voiceOpen => 'Conversación abierta';

  @override
  String get voiceOpenSub =>
      'Tu micrófono queda abierto, como en una llamada. Toca para silenciarlo. Se apaga solo cuando sales de la app. Unos 0,5 MB por minuto que hablas.';

  @override
  String get voiceLive => 'Estás en vivo. Suelta para silenciar.';

  @override
  String get voiceWait => 'Un momento…';

  @override
  String get voiceMuted => 'Estás en silencio. Toca para hablar';

  @override
  String get voiceMicOn => 'Micrófono abierto. Toca para silenciar';

  @override
  String voiceHear(String name) {
    return 'Oír a $name';
  }

  @override
  String get voiceHearSub =>
      'Desactívalo para silenciar al otro jugador. Él aún te oye.';

  @override
  String voiceNoLive(String name) {
    return 'La app de $name aún no reproduce sonido en vivo. Usa la llamada de radio.';
  }

  @override
  String get voiceFull =>
      'Mucha gente habla en vivo ahora. Usa la llamada de radio un minuto.';

  @override
  String get adPlain => 'Torneo normal';

  @override
  String get adPlainSub => 'El aspecto normal de Licheckers.';

  @override
  String get adWith => 'Torneo con publicidad';

  @override
  String adWithSub(String price) {
    return 'Tu marca en la página del torneo y en cada partida. Desde $price.';
  }

  @override
  String get adDesign => 'Diseñar el aspecto';

  @override
  String get adTryFree =>
      'Prueba todos los aspectos gratis. Pagas solo al crear el torneo.';

  @override
  String get adOne => 'Una marca';

  @override
  String get adTwo => 'Dos marcas';

  @override
  String adTwoSub(String price) {
    return 'Cada marca paga $price y tiene su propio lado de las fichas.';
  }

  @override
  String get adBrand1 => 'Marca 1 (fichas claras)';

  @override
  String get adBrand2 => 'Marca 2 (fichas oscuras)';

  @override
  String get adBrand => 'Tu marca';

  @override
  String get adName => 'Nombre de la marca';

  @override
  String get adPicture => 'Logo o imagen';

  @override
  String get adPictureSub =>
      'PNG, JPG o WebP, menos de 2 MB. Una persona la revisa antes de que la vean los jugadores.';

  @override
  String get adColour => 'Color del torneo';

  @override
  String get adPieces => 'En las fichas';

  @override
  String get adNothing => 'Nada';

  @override
  String get adWords => 'Palabras';

  @override
  String get adLogo => 'Logo';

  @override
  String get adWordsOn => 'Palabras en las fichas';

  @override
  String get adTwoWords => 'Otras palabras en las fichas oscuras';

  @override
  String get adDarkWords => 'Palabras en las fichas oscuras';

  @override
  String get adFits => 'Cabe bien.';

  @override
  String get adSmall =>
      'Cabe, pero es pequeño. Las palabras cortas se leen mejor.';

  @override
  String get adTooSmall =>
      'Demasiado largo para leer en un teléfono. Usa menos letras.';

  @override
  String get adLogoOk =>
      'Tu logo se imprime en un color, así se ve claro en los dos lados.';

  @override
  String get adLogoNeeds => 'Primero añade un logo o una imagen.';

  @override
  String get adLogoNo =>
      'Esta imagen no se ve clara en una ficha pequeña, así que se usan tus palabras. Lo mejor es un logo simple sobre fondo liso.';

  @override
  String get adPieceColours => 'Colores de las fichas';

  @override
  String get adClassic => 'Clásicas';

  @override
  String get adBrandColours => 'Colores de la marca';

  @override
  String get adOwn => 'Los míos';

  @override
  String get adLight => 'Lado claro';

  @override
  String get adDark => 'Lado oscuro';

  @override
  String get adMoved =>
      'Ajustamos un poco los colores para que nadie confunda los dos lados.';

  @override
  String get adWall => 'Imagen detrás de las páginas';

  @override
  String get adWallSub => 'Suave y tranquila. Nunca toca el tablero.';

  @override
  String get adWallOther => 'Usar otra imagen';

  @override
  String get adBoard => 'Tablero para todos';

  @override
  String get adPage => 'Página';

  @override
  String get adGame => 'Partida';

  @override
  String get adSee => '¿Se ve bien la partida?';

  @override
  String get adcText => 'Textos y botones';

  @override
  String get adcLight => 'Fichas claras en el tablero';

  @override
  String get adcDark => 'Fichas oscuras en el tablero';

  @override
  String get adcSides => 'Los dos lados se distinguen';

  @override
  String get adcCalm => 'Un fondo tranquilo';

  @override
  String get adNotReady =>
      'La publicidad no está completa. Ábrela y corrígela.';

  @override
  String get adNeedName => 'Escribe el nombre de la marca.';

  @override
  String get adNeedWords => 'Escribe las palabras de las fichas.';

  @override
  String get adUse => 'Usar este aspecto';

  @override
  String adCost(String price) {
    return 'Publicidad: $price';
  }

  @override
  String get adRules =>
      'El dueño de Licheckers revisa la publicidad antes de que la vean los jugadores. Si se rechaza, el dinero de la publicidad vuelve a tu cartera. Si el torneo se cancela después de aprobarla, ese dinero no vuelve.';

  @override
  String adInfo(String theme, String pieces, String wall) {
    return 'La publicidad cambia solo el aspecto de este torneo. No hay ventanas emergentes, vídeos ni sonidos, y nada tapa el tablero ni los relojes. Fuera del torneo la app se ve normal.\n\nFranja y colores: $theme por marca.\nPalabras, logo o colores en las fichas: $pieces por marca.\nImagen detrás de las páginas: $wall.\n\nEl torneo debe empezar al menos 6 horas después de ahora, para que una persona revise la publicidad.';
  }

  @override
  String adAdds(String price) {
    return '+ $price';
  }

  @override
  String get devices => 'Tus dispositivos';

  @override
  String get devicesSub =>
      'Mira quién tiene la sesión abierta. Cierra la de un teléfono perdido.';

  @override
  String get deviceHere => 'Este dispositivo';

  @override
  String deviceSeen(String when) {
    return 'Último uso: $when';
  }

  @override
  String get deviceApp => 'App Licheckers';

  @override
  String get deviceUnknown => 'Dispositivo desconocido';

  @override
  String get eventsTitle => 'Qué ha cambiado';

  @override
  String get eventPassword => 'Contraseña cambiada';

  @override
  String get eventPayout => 'Número de premios cambiado';

  @override
  String get eventsWhy =>
      '¿No fuiste tú? Cierra la sesión en los otros dispositivos y elige otra contraseña.';

  @override
  String get proveTitle => '¿Eres tú?';

  @override
  String get proveWhy =>
      'Esto es importante. Confirma otra vez que esta cuenta es tuya.';

  @override
  String get proveBack => 'Gracias. Ahora hazlo otra vez.';

  @override
  String proveOther(String email) {
    return 'Esa es otra cuenta de Google. Entra con $email.';
  }

  @override
  String get signInPassword => 'Tengo una contraseña';

  @override
  String get newWithGoogle =>
      '¿Nuevo aquí? Un toque con Google crea tu cuenta.';

  @override
  String get leakedPassword =>
      'Los ladrones conocen esta contraseña: está en una lista pública. Elige otra.';

  @override
  String get samePassword => 'Esta ya es tu contraseña. Elige una nueva.';

  @override
  String get wrongSignIn => 'El correo o la contraseña no es correcto.';

  @override
  String get seatHere => 'Aquí';

  @override
  String get seatNotYet => 'Aún no ha llegado';

  @override
  String get yourFriend => 'Tu amigo';

  @override
  String get ownLink =>
      'Has abierto tu propio enlace. Tu amigo tiene que abrirlo en su teléfono, con su cuenta o como invitado.';
}
