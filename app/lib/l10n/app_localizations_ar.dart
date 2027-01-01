// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class LAr extends L {
  LAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Licheckers';

  @override
  String get navPlay => 'العب';

  @override
  String get navTournaments => 'البطولات';

  @override
  String get navLearn => 'تعلّم';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get infoTooltip => 'ما هذا؟';

  @override
  String get gotIt => 'فهمت';

  @override
  String get cancel => 'إلغاء';

  @override
  String get back => 'رجوع';

  @override
  String get create => 'إنشاء';

  @override
  String get add => 'إضافة';

  @override
  String get remove => 'إزالة';

  @override
  String get join => 'انضم';

  @override
  String get white => 'الأبيض';

  @override
  String get black => 'الأسود';

  @override
  String get you => 'أنت';

  @override
  String get free => 'مجاني';

  @override
  String get none => 'لا شيء';

  @override
  String get all => 'الكل';

  @override
  String get variant_english => 'الإنجليزية (الأمريكية)';

  @override
  String get variant_international => 'الدولية';

  @override
  String get variant_brazilian => 'البرازيلية';

  @override
  String get variant_russian => 'الروسية';

  @override
  String get variant_italian => 'الإيطالية';

  @override
  String get variant_spanish => 'الإسبانية';

  @override
  String get variant_turkish => 'التركية (داما)';

  @override
  String get variant_frisian => 'الفريزية';

  @override
  String get variant_canadian => 'الكندية';

  @override
  String get tagFlyingKings => 'ملوك طائرة';

  @override
  String get tagShortKings => 'ملوك بخطوة واحدة';

  @override
  String get tagStraightMoves => 'حركات مستقيمة';

  @override
  String get tagCaptures8 => 'أكل في 8 اتجاهات';

  @override
  String get tagMenNoKings => 'الجنود لا يأكلون الملوك';

  @override
  String get tagFreeChoice => 'حرية اختيار الأكل';

  @override
  String get tagMenForward => 'الجنود يأكلون للأمام فقط';

  @override
  String get tagMustTakeMost => 'يجب أكل أكبر عدد';

  @override
  String get howToPlay => 'طريقة اللعب';

  @override
  String ruleBoardDiag(int size, int count) {
    return 'الرقعة: ${size}x$size. يبدأ كل لاعب بـ $count جنديًا على المربعات الداكنة.';
  }

  @override
  String ruleBoardAll(int size, int count) {
    return 'الرقعة: ${size}x$size. يبدأ كل لاعب بـ $count جنديًا، وتُستخدم كل المربعات.';
  }

  @override
  String get ruleWhiteFirst => 'الأبيض يبدأ أولًا.';

  @override
  String get ruleBlackFirst => 'الأسود يبدأ أولًا.';

  @override
  String get ruleMenMoveDiag => 'يتحرك الجندي مربعًا واحدًا قطريًا إلى الأمام.';

  @override
  String get ruleMenMoveStraight =>
      'يتحرك الجندي مربعًا واحدًا مستقيمًا إلى الأمام أو إلى الجانب.';

  @override
  String get ruleMenCapture8 =>
      'يأكل الجنود في الاتجاهات الثمانية كلها: قطريًا وفي خطوط مستقيمة.';

  @override
  String get ruleMenCaptureStraight =>
      'يأكل الجنود بالقفز مستقيمًا إلى الأمام أو إلى الجانب.';

  @override
  String get ruleMenCaptureBoth => 'يأكل الجنود إلى الأمام وإلى الخلف.';

  @override
  String get ruleMenCaptureForward => 'يأكل الجنود إلى الأمام فقط.';

  @override
  String get ruleMenNoKings => 'لا يُسمح للجندي بأكل الملك.';

  @override
  String get ruleKingsFlyDiag =>
      'الملوك تطير: تنزلق أي عدد من المربعات الفارغة قطريًا، ويمكنها الأكل من بعيد.';

  @override
  String get ruleKingsFlyStraight =>
      'الملوك تطير: تنزلق أي عدد من المربعات الفارغة في خط مستقيم، ويمكنها الأكل من بعيد.';

  @override
  String get ruleKingsShort => 'يتحرك الملك مربعًا واحدًا في أي اتجاه قطري.';

  @override
  String get ruleMustCapture =>
      'إذا استطعت الأكل فيجب عليك ذلك. ويجب إكمال سلسلة الأكل.';

  @override
  String get rulePriorityNone => 'إذا كان هناك أكثر من أكل ممكن، فأنت تختار.';

  @override
  String get rulePriorityMax =>
      'يجب أن تختار الأكل الذي يأخذ أكبر عدد من القطع.';

  @override
  String get rulePrioritySpanish =>
      'يجب أن تأكل أكبر عدد من القطع. عند التساوي، الأكل الذي فيه أكبر عدد من الملوك.';

  @override
  String get rulePriorityItalian =>
      'يجب أن تأكل أكبر عدد من القطع. عند التساوي: الأكل بالملك، ثم أكل أكبر عدد من الملوك، ثم السلسلة التي تصادف ملكًا أولًا.';

  @override
  String get rulePriorityFrisian =>
      'يجب أن تأكل أعلى قيمة (الملك يساوي أقل قليلًا من جنديين). عند التساوي، يجب أن يأكل الملك.';

  @override
  String get ruleRemoveAsJumped =>
      'تغادر القطعة المأكولة الرقعة لحظة القفز فوقها.';

  @override
  String get ruleRemoveAfter =>
      'تُرفع القطع المأكولة معًا بعد الحركة. وحتى ذلك الحين تسد الطريق ولا يمكن القفز فوقها مرتين.';

  @override
  String get ruleNoTurnBack =>
      'داخل الأكل الواحد لا يجوز الرجوع للخلف 180 درجة.';

  @override
  String get rulePromoStop =>
      'الجندي الذي يصل إلى الصف الأخير يصبح ملكًا وتنتهي الحركة.';

  @override
  String get rulePromoAsMan =>
      'يصبح الجندي ملكًا فقط إذا انتهت حركته على الصف الأخير. إذا مر به أثناء الأكل يبقى جنديًا.';

  @override
  String get rulePromoAsKing =>
      'الجندي الذي يصل إلى الصف الأخير أثناء الأكل يصبح ملكًا فورًا ويواصل الأكل كملك.';

  @override
  String ruleKingLimit(int n) {
    return 'لا يجوز للملك نفسه أن يقوم بأكثر من $n حركات هادئة متتالية ما دام لديك جنود.';
  }

  @override
  String get ruleLose =>
      'تخسر إذا لم تبقَ لديك قطع أو لم تبقَ لديك حركة مسموحة.';

  @override
  String ruleDraw(int n) {
    return 'التعادل: الوضع نفسه ثلاث مرات، أو $n حركات لكل لاعب دون أكل ودون تحريك جندي.';
  }

  @override
  String get sectionGame => 'اللعبة';

  @override
  String get variantsInfoTitle => 'الأنواع';

  @override
  String get variantsInfoText =>
      'تُلعب الداما بقواعد مختلفة حول العالم. اختر واحدة هنا. افتح «تعلّم» لقراءة قواعد كل لعبة.';

  @override
  String get opponent => 'الخصم';

  @override
  String get computer => 'الحاسوب';

  @override
  String get twoPlayers => 'لاعبان';

  @override
  String get botLevelsTitle => 'مستويات الحاسوب';

  @override
  String get botLevelsText =>
      'هناك 18 لاعبًا آليًا. المستوى 1 يلعب عشوائيًا تقريبًا. المستويات الأعلى ترى حركات أبعد وتخطئ أقل. أعلى المستويات تفكر بضع ثوانٍ.';

  @override
  String levelN(int n) {
    return 'المستوى $n';
  }

  @override
  String get passDevice => 'مرّر الجهاز بعد كل حركة.';

  @override
  String get yourColour => 'لونك';

  @override
  String get startGame => 'ابدأ اللعبة';

  @override
  String get bot1 => 'يتحرك عشوائيًا غالبًا ويحب التخلي عن قطعه.';

  @override
  String get bot2 => 'هنا للتسلية فقط. كثيرًا ما يقع في أكلاتك.';

  @override
  String get bot3 => 'يتعلم الأساسيات. يعرف أن الأكل أمر جيد.';

  @override
  String get bot4 => 'لاعب الحديقة العادي. ثابت لكنه متوقَّع.';

  @override
  String get bot5 => 'يبدأ بالبحث عن الأكل المزدوج والسيطرة على الوسط.';

  @override
  String get bot6 => 'حذر جدًا. يفضّل إبقاء القطع في الصف الخلفي.';

  @override
  String get bot7 => 'هجومي جدًا. يحب فرض التبادلات.';

  @override
  String get bot8 => 'لاعب دائم في نادي الداما المحلي.';

  @override
  String get bot9 => 'يدرس النظريات. فعّال جدًا في نهاية اللعبة.';

  @override
  String get bot10 => 'بطل إقليمي. أخطاؤه قليلة جدًا.';

  @override
  String get bot11 => 'رؤية تكتيكية عميقة. سيحاصر ملكك بسهولة.';

  @override
  String get bot12 => 'يرى بعيدًا. يتحكم في إيقاع اللعبة.';

  @override
  String get bot13 => 'قوة بمستوى وطني. يصعب هزيمته جدًا.';

  @override
  String get bot14 => 'تمركز بمستوى عالمي. لكل حركة هدف.';

  @override
  String get bot15 => 'يتعرف على الأنماط كالآلة. لا يلين.';

  @override
  String get bot16 => 'لاعب شرس. يعاقب أصغر خطأ.';

  @override
  String get bot17 => 'حساب بمستوى الحواسيب الخارقة.';

  @override
  String get bot18 => 'أقوى لاعب آلي هنا: يفكر بأعمق ما يسمح به الوقت.';

  @override
  String get noGame => 'لا توجد لعبة';

  @override
  String get moves => 'الحركات';

  @override
  String get mustCapture => 'يجب أن تأكل';

  @override
  String isThinking(String name) {
    return '$name يفكر…';
  }

  @override
  String toMove(String name) {
    return 'دور $name';
  }

  @override
  String drawBecause(String reason) {
    return 'تعادل · $reason';
  }

  @override
  String wonBecause(String name, String reason) {
    return 'فاز $name · $reason';
  }

  @override
  String get reasonResign => 'الاستسلام';

  @override
  String get reasonNoMoves => 'لا توجد حركة مسموحة';

  @override
  String get reasonRepetition => 'الوضع نفسه ثلاث مرات';

  @override
  String reasonNoProgress(int n) {
    return '$n حركات لكل لاعب دون تقدّم';
  }

  @override
  String get undo => 'تراجع';

  @override
  String get playAgain => 'العب مجددًا';

  @override
  String get resign => 'استسلم';

  @override
  String get resignQ => 'هل تستسلم في هذه اللعبة؟';

  @override
  String get resignBody => 'سيفوز خصمك.';

  @override
  String get keepPlaying => 'واصل اللعب';

  @override
  String get noMovesYet => 'لا حركات بعد';

  @override
  String get language => 'اللغة';

  @override
  String get languagePhone => 'لغة الهاتف';

  @override
  String get translationNote =>
      'الترجمات جديدة. قد تحتاج بعض الكلمات إلى مراجعة من متحدث أصلي.';

  @override
  String get display => 'العرض';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get textSize => 'حجم النص';

  @override
  String get showInfo => 'إظهار أزرار المعلومات';

  @override
  String get showInfoSub => 'أزرار (i) الصغيرة التي تشرح الأشياء';

  @override
  String get boardAndPieces => 'الرقعة والقطع';

  @override
  String get yourLookTitle => 'لشاشتك فقط';

  @override
  String get yourLookText =>
      'هذه الخيارات تغيّر شاشتك فقط. في اللعب عبر الإنترنت يحتفظ خصمك برقعته وقطعه.';

  @override
  String get board => 'الرقعة';

  @override
  String get pieces => 'القطع';

  @override
  String get squareNumbers => 'أرقام المربعات';

  @override
  String get showLegal => 'إظهار الحركات المسموحة';

  @override
  String get showLegalSub =>
      'نقاط حيث يمكن للقطعة أن تذهب، وحلقة على القطع التي يجب أن تأكل';

  @override
  String get pieceAnimation => 'حركة القطع';

  @override
  String get animOff => 'إيقاف';

  @override
  String get animFast => 'سريعة';

  @override
  String get animNormal => 'عادية';

  @override
  String get animSlow => 'بطيئة';

  @override
  String get rulesOfVariants => 'قواعد كل نوع';

  @override
  String get rulesOfVariantsSub => 'كيف تُلعب كل لعبة من الألعاب التسع';

  @override
  String get installApp => 'تثبيت التطبيق';

  @override
  String get installAppSub =>
      'ضع Licheckers على شاشتك الرئيسية. يعمل دون إنترنت.';

  @override
  String get board_walnut => 'الجوز';

  @override
  String get board_forest => 'الغابة';

  @override
  String get board_ocean => 'المحيط';

  @override
  String get board_midnight => 'منتصف الليل';

  @override
  String get board_sunset => 'الغروب';

  @override
  String get board_clear_green => 'أخضر واضح';

  @override
  String get board_clear_brown => 'بني واضح';

  @override
  String get board_clear_blue => 'أزرق واضح';

  @override
  String get board_clear_red => 'أحمر واضح';

  @override
  String get board_contrast => 'تباين عالٍ';

  @override
  String get piece_classic => 'كلاسيكية';

  @override
  String get piece_wood => 'خشبية';

  @override
  String get piece_glass => 'زجاجية';

  @override
  String get piece_ruby => 'عاج وياقوت';

  @override
  String get piece_flat => 'مسطحة';

  @override
  String get installTitle => 'ثبّت Licheckers';

  @override
  String get installBody =>
      'يفتح أسرع، ويعمل دون إنترنت، دون الحاجة إلى متجر تطبيقات.';

  @override
  String get installNow => 'تثبيت';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get installIosTitle => 'أضفه إلى الشاشة الرئيسية';

  @override
  String get installIosBody =>
      'في سفاري، اضغط زر المشاركة ثم «إضافة إلى الشاشة الرئيسية».';

  @override
  String get installDone => 'تم تثبيت Licheckers.';

  @override
  String get clock_bullet => 'رصاصة';

  @override
  String get clock_blitz => 'خاطفة';

  @override
  String get clock_rapid => 'سريعة';

  @override
  String get clock_classic => 'كلاسيكية';

  @override
  String startsIn(String time) {
    return 'تبدأ خلال $time';
  }

  @override
  String liveEndsIn(String time) {
    return 'مباشر: تنتهي خلال $time';
  }

  @override
  String get finished => 'انتهت';

  @override
  String leftHM(int h, int m) {
    return '$h س $m د';
  }

  @override
  String leftMS(int m, int s) {
    return '$m د $s ث';
  }

  @override
  String durM(int m) {
    return '$m دقيقة';
  }

  @override
  String durH(int h) {
    return '$h ساعة';
  }

  @override
  String durHM(int h, int m) {
    return '$h ساعة و$m دقيقة';
  }

  @override
  String place(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'الأول',
      '2': 'الثاني',
      '3': 'الثالث',
      'other': 'المركز $n',
    });
    return '$_temp0';
  }

  @override
  String get arena => 'الحلبة';

  @override
  String get swiss => 'السويسري';

  @override
  String get createTournament => 'أنشئ بطولة';

  @override
  String get clockTypesText =>
      'رصاصة: من 1 إلى 2 دقيقة لكل لاعب، سريعة جدًا.\nخاطفة: من 3 إلى 5 دقائق لكل لاعب.\nسريعة: من 10 إلى 15 دقيقة لكل لاعب.\nكلاسيكية: من 20 إلى 30 دقيقة لكل لاعب.\n\nالرقم الثاني مثل 3+2 يعني إضافة ثانيتين بعد كل حركة.';

  @override
  String get yours => 'لك';

  @override
  String get joinedTag => 'منضم';

  @override
  String presentedBy(String names) {
    return 'برعاية $names';
  }

  @override
  String hostedBy(String host) {
    return 'المنظم: $host';
  }

  @override
  String get entry => 'رسوم الدخول';

  @override
  String get prizePool => 'مجموع الجوائز';

  @override
  String get players => 'اللاعبون';

  @override
  String get createTitle => 'إنشاء بطولة';

  @override
  String get secAbout => '1. نبذة';

  @override
  String get tournamentName => 'اسم البطولة';

  @override
  String get secFormat => '2. النظام';

  @override
  String get arenaInfo =>
      'انضم في أي وقت قبل النهاية. العب أكبر عدد ممكن من المباريات. الفوز 3 نقاط، والتعادل 1، والخسارة 0. صاحب أكثر النقاط عند انتهاء الوقت يفوز.\n\nمناسب للحشود الكبيرة، لأن الناس يمكنهم الوصول متأخرين.';

  @override
  String get swissInfo =>
      'عدد ثابت من الجولات. في كل جولة تواجه لاعبًا نقاطه قريبة من نقاطك. الجميع يلعب كل جولة. صاحب أكثر النقاط بعد الجولة الأخيرة يفوز.\n\nمناسب للبطولات الأصغر والجادة (حتى نحو 200 لاعب). يمكن الانضمام قبل الجولة الأولى فقط.';

  @override
  String get notEnoughRounds =>
      'لا يكفي الوقت لـ 3 جولات. أطِل البطولة أو اجعل الساعة أسرع.';

  @override
  String roundsFit(int n, int max) {
    return 'الجولات: $n (حتى $max ممكنة)';
  }

  @override
  String get secClock => '3. الساعة';

  @override
  String get clockTitle => 'الساعة';

  @override
  String get clockInfo =>
      'لكل مباراة في البطولة ساعة، حتى لا يعطّل لاعب بطيء البطولة كلها. الرقم الثاني هو الثواني المضافة بعد كل حركة.';

  @override
  String minutesPerPlayer(int n) {
    return 'دقائق لكل لاعب: $n';
  }

  @override
  String secondsAdded(int n) {
    return 'ثوانٍ تُضاف بعد كل حركة: $n';
  }

  @override
  String longGame(String clock, int n) {
    return '$clock. المباراة الطويلة تستغرق نحو $n دقيقة.';
  }

  @override
  String get secWhen => '4. الموعد';

  @override
  String get whenTitle => 'البداية والمدة';

  @override
  String get whenInfo =>
      'البطولات قصيرة عن قصد: من 30 دقيقة إلى 4 ساعات. يرى اللاعبون عدًّا تنازليًا حتى البداية ثم حتى النهاية. لا تُبدأ مباريات جديدة في الدقائق الأخيرة، ويمكن للمباريات الجارية أن تنتهي.';

  @override
  String get in1h => 'بعد ساعة';

  @override
  String get in3h => 'بعد 3 ساعات';

  @override
  String get in8h => 'بعد 8 ساعات';

  @override
  String get pickDateTime => 'اختر التاريخ والوقت';

  @override
  String startsAt(String time) {
    return 'تبدأ: $time';
  }

  @override
  String lengthIs(String d) {
    return 'المدة: $d';
  }

  @override
  String endsAt(String time) {
    return 'تنتهي: $time';
  }

  @override
  String roundsFitIn(int n, String d) {
    return 'نحو $n جولات تتسع في $d.';
  }

  @override
  String get secMoney => '5. اللاعبون والمال';

  @override
  String get moneyTitle => 'كيف يعمل المال';

  @override
  String moneyInfo(int pct) {
    return 'تحجز مجموع الجوائز كاملًا عند إنشاء البطولة. يدفع اللاعبون رسوم الدخول للانضمام. يُدفع للفائزين من الجوائز التي حجزتها. رسوم الدخول لك. تأخذ المنصة $pct% من ربحك فقط (رسوم الدخول ناقص الجوائز). إذا لم تغطِّ رسوم الدخول الجوائز فلا تأخذ المنصة شيئًا.\n\nإذا أُلغيت البطولة قبل أن تبدأ يُعاد المال للجميع. وبعد أن تبدأ يصبح المال محجوزًا.';
  }

  @override
  String get minPlayers => 'أقل عدد لاعبين';

  @override
  String get maxPlayers => 'أكبر عدد لاعبين';

  @override
  String get entryFee => 'رسوم الدخول';

  @override
  String get winnerSplit => 'توزيع الجوائز';

  @override
  String get winnerSplitInfo =>
      'كيف تُقسَّم الجوائز بين المراكز الأولى. ما يتبقى من التقريب يذهب للمركز الأول.';

  @override
  String get split_winner => 'الفائز يأخذ الكل';

  @override
  String get split_top3 => 'أفضل 3';

  @override
  String get split_top5 => 'أفضل 5';

  @override
  String get whatIf => 'ماذا لو انضم هذا العدد من اللاعبين؟';

  @override
  String get whatIfTitle => 'أموالك بالحساب';

  @override
  String get whatIfInfo =>
      'حرّك المؤشر لترى ما ستكسبه. حصة المنصة تؤخذ من ربحك فقط.';

  @override
  String get feesCollected => 'رسوم الدخول المجموعة';

  @override
  String get poolYouLocked => 'الجوائز التي حجزتها';

  @override
  String platformShare(int pct) {
    return 'حصة المنصة ($pct% من الربح)';
  }

  @override
  String get youEndWith => 'يتبقى لك';

  @override
  String breakEven(int n) {
    return 'تسترد مالك عند $n لاعبًا. وأقل من ذلك تخسر جزءًا من الجوائز.';
  }

  @override
  String get secSponsor => '6. الإعلان (اختياري)';

  @override
  String get upload => 'رفع';

  @override
  String get fromLink => 'من رابط';

  @override
  String get linkTitle => 'أضف صورة من رابط';

  @override
  String get linkHelp =>
      'الصق عنوان الصورة نفسها (غالبًا ينتهي بـ .png أو .jpg). بعض المواقع تمنع التطبيقات الأخرى من استخدام صورها. إذا حدث ذلك فنزّل الصورة واستخدم «رفع».';

  @override
  String somethingWrong(String error) {
    return 'حدث خطأ: $error';
  }

  @override
  String get secOptions => '7. خيارات';

  @override
  String get allowVoice => 'السماح بالدردشة الصوتية في المباريات';

  @override
  String get allowVoiceSub => 'يبقى للاعبين حق اختيار التحدث أو لا';

  @override
  String get watchDelay => 'تأخير المشاهدة المباشرة';

  @override
  String get watchDelayTitle => 'تأخير المشاهدة';

  @override
  String get watchDelayInfo =>
      'يمكن للآخرين مشاهدة أفضل المباريات مباشرة. في البطولات المدفوعة تتأخر مشاهدتهم بضع ثوانٍ، حتى لا يستطيع أحد تلقين لاعبٍ أفضل حركة.';

  @override
  String seconds(int n) {
    return '$n ث';
  }

  @override
  String moreProblems(String first, int n) {
    return '$first  (+$n أخرى)';
  }

  @override
  String get youPayNow => 'تدفع الآن';

  @override
  String get lockAndCreate => 'احجز الجوائز وأنشئ';

  @override
  String get confirmTitle => 'حجز الجوائز والإنشاء؟';

  @override
  String confirmPay(String total) {
    return 'تدفع $total الآن:';
  }

  @override
  String confirmPool(String amount) {
    return 'الجوائز (محجوزة): $amount';
  }

  @override
  String confirmFee(String amount) {
    return 'رسوم الإنشاء: $amount';
  }

  @override
  String get confirmRules =>
      'إذا أُلغيت البطولة قبل أن تبدأ، يسترد كل لاعب رسوم دخوله وتعود إليك الجوائز. بعد أن تبدأ، تبقى الجوائز محجوزة حتى يُدفع للفائزين.';

  @override
  String get p_nameShort => 'أعطِ البطولة اسمًا (3 أحرف أو أكثر).';

  @override
  String p_clockRange(String type) {
    return 'الساعة خارج نطاق $type.';
  }

  @override
  String get p_lengthRange => 'يجب أن تكون المدة بين 30 دقيقة و4 ساعات.';

  @override
  String get p_startSoon => 'ابدأ بعد 30 دقيقة على الأقل من الآن.';

  @override
  String get p_sponsoredStartSoon =>
      'يجب أن تبدأ البطولات المرعيّة بعد 6 ساعات على الأقل من الآن، حتى تُراجَع الصور.';

  @override
  String p_swissFew(int n) {
    return 'تتسع $n جولات سويسرية فقط. أطِل المدة أو اجعل الساعة أسرع.';
  }

  @override
  String p_swissTooMany(int n) {
    return 'تتسع $n جولات على الأكثر في هذا الوقت.';
  }

  @override
  String get p_arenaTooSlow =>
      'هذه الساعة بطيئة جدًا لهذه المدة. أطِل البطولة أو اجعل الساعة أسرع.';

  @override
  String get p_minPlayers => 'يلزم لاعبان على الأقل.';

  @override
  String get p_maxBelowMin => 'يجب ألا يقل أكبر عدد للاعبين عن أقل عدد.';

  @override
  String p_poolTooSmall(String amount) {
    return 'يجب ألا تقل الجوائز عن $amount.';
  }

  @override
  String p_prizesNeedPlayers(int n) {
    return '$n جوائز تحتاج $n لاعبين على الأقل.';
  }

  @override
  String get e_svg =>
      'ستُقبل ملفات SVG عندما يستطيع الخادم تحويلها بأمان. استخدم PNG أو JPG حاليًا.';

  @override
  String get e_type => 'يرجى استخدام صورة PNG أو JPG أو WebP.';

  @override
  String get e_big => 'الصورة كبيرة جدًا. اجعلها أقل من 2 ميغابايت.';

  @override
  String get e_empty => 'الملف فارغ.';

  @override
  String get e_https => 'استخدم رابطًا كاملًا يبدأ بـ https://';

  @override
  String get e_link =>
      'تعذّر تحميل هذا الرابط. بعض المواقع تمنع التطبيقات الأخرى من استخدام صورها. نزّل الصورة واستخدم «رفع».';

  @override
  String e_http(String code) {
    return 'ردّ الموقع بخطأ ($code).';
  }

  @override
  String get e_webpage =>
      'هذا الرابط صفحة ويب وليس صورة. افتح الصورة نفسها وانسخ عنوانها.';

  @override
  String get e_notPicture => 'هذا الملف ليس صورة يمكننا قراءتها.';

  @override
  String get joinForFree => 'انضم مجانًا';

  @override
  String joinFor(String price) {
    return 'انضم مقابل $price';
  }

  @override
  String get created => 'تم إنشاء البطولة. شارك الرابط أدناه لينضم الناس.';

  @override
  String fromTo(String start, String end, String d) {
    return '$start إلى $end  ($d)';
  }

  @override
  String get invitePeople => 'ادعُ الناس';

  @override
  String get shareLinkTitle => 'رابط المشاركة';

  @override
  String get shareLinkInfo =>
      'أرسل هذا الرابط عبر واتساب أو أي مكان. يفتح هذه البطولة. الأشخاص الجدد ينشئون حسابًا أولًا ثم يدخلون.';

  @override
  String get copyLink => 'انسخ الرابط';

  @override
  String get linkCopied => 'نُسخ الرابط.';

  @override
  String get prizes => 'الجوائز';

  @override
  String joinedCount(int n, int min, int max) {
    return 'انضم $n (الأقل $min، الأكثر $max)';
  }

  @override
  String get howItWorks => 'كيف تعمل';

  @override
  String get pointsTitle => 'النقاط والتعادل';

  @override
  String get pointsInfo =>
      'الفوز 3 نقاط، والتعادل 1، والخسارة 0. إذا تساوى اللاعبون في النقاط يتقدم صاحب الانتصارات الأكثر، ثم نتيجة المواجهة المباشرة، ثم قوة الخصوم، ثم المباريات الأقل، ثم من وصل إلى النتيجة أولًا. لذا يوجد دائمًا مركز أول واحد فقط.';

  @override
  String get arenaShort =>
      'أرينا: العب أكبر عدد ممكن من المباريات. الأكثر نقاطًا عند انتهاء الوقت يفوز.';

  @override
  String swissShort(int n) {
    return 'السويسري: $n جولات. في كل جولة تواجه لاعبًا نقاطه قريبة. انضم قبل الجولة الأولى.';
  }

  @override
  String get pointsLine => 'فوز = 3 نقاط · تعادل = 1 · خسارة = 0';

  @override
  String get voiceOn => 'الدردشة الصوتية مسموحة (بموافقة اللاعبين).';

  @override
  String get voiceOff => 'الدردشة الصوتية مغلقة في هذه البطولة.';

  @override
  String get watchNoDelay => 'المشاهدة المباشرة: بلا تأخير.';

  @override
  String watchDelayed(int n) {
    return 'المشاهدة المباشرة متأخرة $n ثانية.';
  }

  @override
  String get quickEasy => 'سهل';

  @override
  String get quickMedium => 'متوسط';

  @override
  String get quickHard => 'صعب';

  @override
  String get twoPlayersSub => 'جهاز واحد';

  @override
  String get customTile => 'مخصص';

  @override
  String get customSub => 'اختياراتك';

  @override
  String get customTitle => 'لعبة مخصصة';

  @override
  String get chooseVariant => 'اختر لعبة';

  @override
  String get nextTournament => 'البطولة القادمة';

  @override
  String get noClock => 'بلا ساعة';

  @override
  String get reasonTimeout => 'انتهى الوقت';

  @override
  String get newGame => 'لعبة جديدة';

  @override
  String get sounds => 'الأصوات والاهتزاز';

  @override
  String get soundsSub => 'الحركات والأكل والملوك والوقت القليل ونهاية اللعبة';

  @override
  String get prevMove => 'الحركة السابقة';

  @override
  String get nextMove => 'الحركة التالية';

  @override
  String get backToGame => 'العودة إلى اللعبة';

  @override
  String get flipBoard => 'اقلب الرقعة';

  @override
  String get reviewGame => 'حلّل المباراة';

  @override
  String get more => 'المزيد';

  @override
  String get copyPdn => 'انسخ المباراة (PDN)';

  @override
  String get pdnCopied => 'نُسخت المباراة. الصقها في أي مكان لمشاركتها.';

  @override
  String get qBest => 'الأفضل';

  @override
  String get qGood => 'جيدة';

  @override
  String get qInaccuracy => 'غير دقيقة';

  @override
  String get qMistake => 'خطأ';

  @override
  String get qBlunder => 'خطأ فادح';

  @override
  String accuracy(int pct) {
    return 'دقة $pct%';
  }

  @override
  String reviewing(int done, int steps) {
    return 'تحليل النقلة $done من $steps…';
  }

  @override
  String get nextMistake => 'الخطأ التالي';

  @override
  String get onlyMove => 'النقلة القانونية الوحيدة.';

  @override
  String bestWas(String move) {
    return 'الأفضل كان $move.';
  }

  @override
  String get showBest => 'أظهر الأفضل';

  @override
  String get showPlayed => 'أظهر الملعوبة';

  @override
  String get dailyPuzzle => 'لغز اليوم';

  @override
  String get dailySub => 'لغز جديد كل يوم.';

  @override
  String get dailyDone => 'حُلّ اليوم. عُد غدًا!';

  @override
  String get puzzles => 'ألغاز';

  @override
  String puzzlesSub(String r, int n) {
    return 'التصنيف $r · حُلّ $n';
  }

  @override
  String get noPuzzles => 'لا توجد ألغاز لهذه اللعبة بعد.';

  @override
  String findBest(String side) {
    return 'جد أفضل نقلة لـ$side.';
  }

  @override
  String get keepGoing => 'أحسنت! تابع.';

  @override
  String get notBest => 'هذه ليست أفضل نقلة.';

  @override
  String get solved => 'تم الحل!';

  @override
  String get solutionShown => 'هذا هو الحل.';

  @override
  String puzzleRating(String r) {
    return 'التصنيف $r';
  }

  @override
  String streak(int n) {
    return 'سلسلة $n';
  }

  @override
  String puzzleLevel(int n) {
    return 'المستوى $n';
  }

  @override
  String get hint => 'تلميح';

  @override
  String get tryAgain => 'حاول مجددًا';

  @override
  String get showSolution => 'أظهر الحل';

  @override
  String get nextPuzzle => 'اللغز التالي';

  @override
  String get lessons => 'دروس';

  @override
  String get rulesTitle => 'قواعد كل لعبة';

  @override
  String stepOf(int done, int steps) {
    return 'الخطوة $done من $steps';
  }

  @override
  String stepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n خطوة',
      few: '$n خطوات',
      two: 'خطوتان',
      one: 'خطوة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get lessonWellDone => 'أحسنت!';

  @override
  String get lessonNotQuite => 'ليس تمامًا. حاول مجددًا.';

  @override
  String get next => 'التالي';

  @override
  String get finish => 'إنهاء';

  @override
  String get lsMoveTitle => 'تحريك القطع';

  @override
  String get lsMove1 =>
      'تتحرك القطعة مربعًا واحدًا قطريًا إلى الأمام. المس قطعتك ثم المس نقطة.';

  @override
  String get lsMove2 => 'الآن حرّك قطعتك إلى المربع المحدد.';

  @override
  String get lsCaptureTitle => 'الأكل';

  @override
  String get lsCapture1 =>
      'اقفز فوق قطعة الخصم إلى المربع الفارغ خلفها. تُؤكل القطعة.';

  @override
  String get lsCapture2 =>
      'إذا استطعت الأكل فيجب عليك. القطعة المحاطة يجب أن تقفز.';

  @override
  String get lsMultiTitle => 'الأكل المتتالي';

  @override
  String get lsMulti1 =>
      'بعد القفزة تابع القفز إن استطعت. كُل القطعتين في نقلة واحدة.';

  @override
  String get lsMulti2 => 'الآن كُل ثلاث قطع في نقلة واحدة.';

  @override
  String get lsKingTitle => 'الملوك';

  @override
  String get lsKing1 => 'اصل إلى الصف الأخير فتصبح قطعتك ملكًا.';

  @override
  String get lsKing2 => 'الملك يتحرك ويأكل إلى الخلف أيضًا. كُل بملكك.';

  @override
  String get lsFlyTitle => 'الملوك الطائرة';

  @override
  String get lsShotTitle => 'أول خطة لك: اثنتان مقابل واحدة';

  @override
  String get lsShot1 =>
      'ضحِّ بقطعة ليضطر الخصم إلى أكلها، ثم تأكل أنت قطعتين! جد النقلة.';

  @override
  String get lsWinTitle => 'الفوز بالمباراة';

  @override
  String get lsWin1 =>
      'تفوز عندما لا يبقى للخصم قطع أو لا يستطيع الحركة. كُل القطعة الأخيرة.';

  @override
  String get myGames => 'مبارياتي';

  @override
  String get recentGames => 'مباريات حديثة';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get noGamesYet => 'تظهر مبارياتك المنتهية هنا، جاهزة للتحليل.';

  @override
  String gamesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مباراة',
      few: '$n مباريات',
      two: 'مباراتان',
      one: 'مباراة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get importPdn => 'افتح مباراة PDN';

  @override
  String get pastePdnHint => 'الصق نص المباراة هنا';

  @override
  String get pdnInvalid => 'هذا النص ليس مباراة يمكن قراءتها.';

  @override
  String pdnBadMove(int n) {
    return 'النقلة $n غير قانونية في هذه اللعبة.';
  }

  @override
  String get deleteGame => 'احذف';

  @override
  String get reasonAbandoned => 'غادر الخصم';

  @override
  String get reasonAgreed => 'الاتفاق';

  @override
  String get reasonAborted => 'أُلغيت';

  @override
  String get playOnline => 'العب عبر الإنترنت';

  @override
  String playersOnline(int n) {
    return '$n متصل';
  }

  @override
  String get offline => 'غير متصل';

  @override
  String get connecting => 'جارٍ الاتصال…';

  @override
  String get guestCasual =>
      'أنت تلعب كضيف: مباريات ودية فقط. سجّل الدخول للمباريات المصنفة.';

  @override
  String get playFriend => 'العب مع صديق';

  @override
  String get watchTv => 'شاهد';

  @override
  String get continueGame => 'مباراتك ما زالت جارية: تابع';

  @override
  String get lookingForOpponent => 'جارٍ البحث عن خصم…';

  @override
  String get clockLabel => 'الساعة';

  @override
  String get randomColour => 'عشوائي';

  @override
  String get makeLink => 'أنشئ رابط دعوة';

  @override
  String get sendThisLink => 'أرسل هذا الرابط إلى صديقك:';

  @override
  String orCode(String code) {
    return 'أو الرمز $code';
  }

  @override
  String get waitingForFriend => 'بانتظار أن يفتحه صديقك…';

  @override
  String get haveCode => 'هل أعطاك صديق رمزًا؟';

  @override
  String get enterCode => 'الرمز أو الرابط';

  @override
  String get watching => 'أنت تشاهد هذه المباراة.';

  @override
  String get drawOffered => 'خصمك يعرض التعادل.';

  @override
  String get takebackOffered => 'خصمك يطلب التراجع عن نقلة.';

  @override
  String get rematchOffered => 'خصمك يريد مباراة ثأرية.';

  @override
  String get accept => 'قبول';

  @override
  String get decline => 'لا';

  @override
  String get drawDeclined => 'رُفض عرض التعادل.';

  @override
  String get takebackDeclined => 'رُفض التراجع.';

  @override
  String get rematchDeclined => 'رُفضت المباراة الثأرية.';

  @override
  String opponentLeftWait(int n) {
    return 'غادر خصمك. يمكنك المطالبة بالفوز بعد $n ث.';
  }

  @override
  String get opponentLeft => 'غادر خصمك.';

  @override
  String get claimWin => 'طالب بالفوز';

  @override
  String ratingChange(String rating, String change) {
    return 'تصنيفك: $rating ($change)';
  }

  @override
  String get newOpponent => 'خصم جديد';

  @override
  String get rematch => 'مباراة ثأرية';

  @override
  String get rematchSent => 'أُرسل طلب الثأر';

  @override
  String get abort => 'ألغِ المباراة';

  @override
  String get offerDraw => 'اعرض التعادل';

  @override
  String get drawSent => 'عُرض التعادل';

  @override
  String get askTakeback => 'اطلب التراجع';

  @override
  String get chat => 'دردشة';

  @override
  String get showChat => 'أظهر';

  @override
  String get hideChat => 'أخفِ';

  @override
  String get noChat => 'قل مرحبًا!';

  @override
  String get typeMessage => 'رسالة';

  @override
  String get send => 'أرسل';

  @override
  String get chatHello => 'مرحبًا!';

  @override
  String get chatGoodLuck => 'بالتوفيق!';

  @override
  String get chatHaveFun => 'استمتع!';

  @override
  String get chatThanks => 'شكرًا!';

  @override
  String get chatWellPlayed => 'أحسنت اللعب!';

  @override
  String get chatOops => 'أوه!';

  @override
  String get chatGoodGame => 'مباراة جيدة!';

  @override
  String get chatRematch => 'مباراة أخرى؟';

  @override
  String get errGeneric => 'حدث خطأ ما. حاول مجددًا.';

  @override
  String get errNoChallenge => 'هذا الرمز غير صالح أو انتهت صلاحيته.';

  @override
  String get errNeedsAccount => 'سجّل الدخول للقيام بذلك.';

  @override
  String get errNeedsEntry => 'ادخل البطولة أولًا.';

  @override
  String get errTournamentFull => 'البطولة ممتلئة.';

  @override
  String get errTournamentClosed => 'انتهت البطولة.';

  @override
  String get errTooFast => 'تمهّل قليلًا.';

  @override
  String get account => 'الحساب';

  @override
  String get accountsOff => 'الحسابات عبر الإنترنت لم تُفعّل بعد.';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signInWhy =>
      'الحساب يحفظ تصنيفك ويتيح لك البطولات المدفوعة والمحفظة.';

  @override
  String get createAccount => 'أنشئ حسابًا';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get usernameRule => 'من 3 إلى 20 حرفًا أو رقمًا أو _';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordRule => 'استخدم 8 أحرف على الأقل.';

  @override
  String get checkEmail => 'افحص بريدك لتأكيد الحساب ثم سجّل الدخول.';

  @override
  String get signInGoogle => 'الدخول عبر Google';

  @override
  String get haveAccount => 'لدي حساب بالفعل';

  @override
  String get noAccount => 'جديد؟ أنشئ حسابًا';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get resetSent => 'أرسلنا إليك بريدًا لتعيين كلمة مرور جديدة.';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get changeUsername => 'غيّر اسم المستخدم';

  @override
  String get usernameTaken => 'هذا الاسم مأخوذ.';

  @override
  String get ratings => 'التصنيفات';

  @override
  String get noRatingsYet => 'العب مباراة مصنفة لتحصل على تصنيف.';

  @override
  String get wallet => 'المحفظة';

  @override
  String get balance => 'الرصيد';

  @override
  String get addMoney => 'أضف مالًا';

  @override
  String get takeOut => 'اسحب';

  @override
  String get payoutDetails => 'بيانات الدفع';

  @override
  String get history => 'السجل';

  @override
  String get noHistory => 'لا شيء بعد.';

  @override
  String get walletSafety =>
      'يتحرك المال فقط عبر MTN وAirtel وشبكات المال عبر الهاتف الأخرى. لن نطلب رقمك السري أبدًا.';

  @override
  String get approveOnPhone => 'وافق على الدفع من هاتفك';

  @override
  String get approveOnPhoneSub =>
      'أدخل الرقم السري في الرسالة التي ستظهر. تتحدث هذه الشاشة وحدها.';

  @override
  String get phoneNumber => 'رقم المال عبر الهاتف';

  @override
  String get amountUgx => 'المبلغ (UGX)';

  @override
  String get continueText => 'متابعة';

  @override
  String get soon => 'قريبًا';

  @override
  String get testMoney => 'مال تجريبي';

  @override
  String get paymentFailed => 'لم يكتمل الدفع.';

  @override
  String get paymentSlow => 'لا رد من الشبكة بعد. افحص السجل بعد دقائق.';

  @override
  String get withdrawSent => 'أُرسل. سيصل المال إلى هاتفك قريبًا.';

  @override
  String sendsTo(String network, String number) {
    return 'يُرسل إلى $network $number';
  }

  @override
  String get networkNotConnected => 'هذه الشبكة غير متصلة بعد.';

  @override
  String get badAmount => 'تحقق من المبلغ.';

  @override
  String get badNumber => 'تحقق من رقم الهاتف.';

  @override
  String get notEnoughMoney => 'الرصيد غير كافٍ.';

  @override
  String get addPayoutFirst => 'أضف بيانات الدفع أولًا.';

  @override
  String get nameTooShort => 'اكتب اسمك الكامل.';

  @override
  String get payoutWhy =>
      'الجوائز والسحوبات تذهب إلى هذا الرقم فقط. اكتب اسمك كما هو مسجّل على الرقم حتى لا يذهب المال إلى شخص آخر. أنت وحدك ترى هذه البيانات.';

  @override
  String get legalName => 'الاسم الكامل (كما على الرقم)';

  @override
  String get save => 'حفظ';

  @override
  String get ledgerDeposit => 'أُضيف مال';

  @override
  String get ledgerWithdrawal => 'سُحب مال';

  @override
  String get ledgerWithdrawalBack => 'أُعيد السحب';

  @override
  String get ledgerEntry => 'رسوم بطولة';

  @override
  String get ledgerRefund => 'أُعيدت الرسوم';

  @override
  String get ledgerPrize => 'جائزة';

  @override
  String get ledgerPool => 'حُجزت الجوائز';

  @override
  String get ledgerPoolBack => 'أُعيدت الجوائز';

  @override
  String get ledgerHost => 'رسوم اللاعبين (المنظّم)';

  @override
  String get ledgerCreation => 'رسوم الإنشاء';

  @override
  String get ledgerSponsor => 'مظهر الراعي';

  @override
  String get signInToEnter => 'سجّل الدخول للمشاركة';

  @override
  String get enterTournament => 'شارك';

  @override
  String enterPays(String amount) {
    return 'سيُدفع $amount من محفظتك. إذا غادرت قبل البداية يُعاد إليك كاملًا.';
  }

  @override
  String get youAreIn => 'أنت مشارك! عُد عند موعد البداية.';

  @override
  String get leaveRefund => 'غادر واسترجع رسومي';

  @override
  String get refunded => 'غادرت. عادت الرسوم إلى محفظتك.';

  @override
  String get standings => 'الترتيب';

  @override
  String get noStandingsYet => 'يظهر الجدول عند بدء البطولة.';

  @override
  String gamesPlayed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مباراة',
      few: '$n مباريات',
      two: 'مباراتان',
      one: 'مباراة واحدة',
    );
    return '$_temp0';
  }

  @override
  String points(int n) {
    return '$n نقاط';
  }

  @override
  String get paidFromWallet => 'يُدفع هذا الآن من محفظتك.';

  @override
  String get premoveTitle => 'النقلة المسبقة';

  @override
  String get premoveSub =>
      'اختر نقلتك التالية بينما يفكر الخصم. تُلعب فور حلول دورك إن بقيت مسموحة.';

  @override
  String get autoCaptureTitle => 'العب الأكلة الوحيدة تلقائيًا';

  @override
  String get autoCaptureSub =>
      'عندما تكون الأكلة نقلتك القانونية الوحيدة، يلعبها التطبيق عنك.';

  @override
  String get chooseWay => 'طريقان ينتهيان هناك: المس مربع المرور';

  @override
  String get premoveSet => 'النقلة المسبقة جاهزة. المس الرقعة لإلغائها.';

  @override
  String get botFailed => 'لم يتمكن الحاسوب من اللعب.';

  @override
  String get reasonShortEndgame => 'لم تُحسم النهاية في الوقت المحدد';

  @override
  String get payoutHold =>
      'تغيّرت بيانات الدفع قبل أقل من 48 ساعة. حفاظًا على أمانك، يُفتح السحب بعد ذلك.';

  @override
  String get payoutHoldNote =>
      'حفاظًا على أمانك: بعد إضافة هذه البيانات أو تغييرها ينتظر السحب 48 ساعة.';

  @override
  String get appColours => 'ألوان التطبيق';

  @override
  String get style_green => 'أخضر وذهبي';

  @override
  String get style_wood => 'خشب دافئ';

  @override
  String get style_ocean => 'محيط';

  @override
  String get style_sunset => 'غروب';

  @override
  String get namesOff => 'إيقاف';

  @override
  String get namesEdges => 'الحواف';

  @override
  String get namesAll => 'الكل';

  @override
  String get solvePuzzle => 'حُلّها';

  @override
  String get appearance => 'المظهر';

  @override
  String get groupLook => 'الشكل';

  @override
  String get groupPlay => 'اللعب';

  @override
  String get groupYou => 'أنت';

  @override
  String get lightOrDark => 'فاتح أو داكن';

  @override
  String get playing => 'أثناء اللعب';

  @override
  String get playingSub => 'النقلات والتلميحات وسرعة القطع';

  @override
  String get rulesMenuSub => 'طريقة لعب كل من الألعاب التسع';

  @override
  String get soundsOnly => 'الأصوات';

  @override
  String get vibration => 'الاهتزاز';

  @override
  String get vibrationSub => 'اهتزاز قصير مع النقلات والأسر على الهاتف';

  @override
  String get on => 'مفعّل';

  @override
  String get off => 'متوقف';

  @override
  String get accessibility => 'سهولة الاستخدام';

  @override
  String get accessibilitySub => 'حجم النص والتباين والحركة';

  @override
  String get highContrast => 'تباين عالٍ';

  @override
  String get highContrastSub => 'شاشات بالأبيض والأسود ورقعة أوضح';

  @override
  String get contrastWins =>
      'التباين العالي مفعّل، لذلك تظهر الرقعة والقطع بأوضح شكل. أوقفه من سهولة الاستخدام لتعود إلى اختيارك.';

  @override
  String get reduceMotion => 'حركة أقل';

  @override
  String get reduceMotionSub => 'تتغير القطع والصفحات فورًا دون انزلاق';

  @override
  String get confirmMoveTitle => 'تأكيد كل نقلة';

  @override
  String get confirmMoveSub => 'يسأل قبل تنفيذ النقلة حتى لا يكلفك الخطأ شيئًا';

  @override
  String get playThisMove => 'العب هذه النقلة';

  @override
  String get privacy => 'الخصوصية والبيانات';

  @override
  String get privacySub => 'الدردشة وبياناتك وحذف الحساب';

  @override
  String get privacyWho =>
      'يرى الجميع اسم المستخدم وتصنيفاتك ومبارياتك على الإنترنت. أنت وحدك ترى بريدك ومحفظتك ورقم استلام المال.';

  @override
  String get privacySignIn => 'سجّل الدخول لتنزيل بياناتك أو حذف حسابك';

  @override
  String get yourData => 'بياناتك';

  @override
  String get chatOn => 'الدردشة في المباريات';

  @override
  String get chatOnSub => 'أوقفها لإخفاء كل الرسائل';

  @override
  String get downloadData => 'تنزيل بياناتي';

  @override
  String get downloadDataSub => 'ملف فيه ملفك الشخصي ومبارياتك وسجل المحفظة';

  @override
  String get deleteAccount => 'حذف حسابي';

  @override
  String get deleteAccountSub => 'لديك 10 أيام لتغيير رأيك';

  @override
  String deleteOn(String date) {
    return 'سيُحذف حسابك في $date.';
  }

  @override
  String get deleteStep1 => 'أولًا، انتظار 10 أيام';

  @override
  String get deleteStep1Sub =>
      'يتم تسجيل خروجك الآن. سجّل الدخول خلال 10 أيام للاحتفاظ بالحساب.';

  @override
  String get deleteStep2 => 'ثم تُمحى بياناتك';

  @override
  String get deleteStep2Sub =>
      'يُحذف اسمك وبريدك وتصنيفاتك ورقم استلام المال، ويختفي اسمك من المباريات القديمة.';

  @override
  String get deleteStep3 => 'تبقى سجلات المال';

  @override
  String get deleteStep3Sub =>
      'نحتفظ بسجلات الدفع لحساباتنا، لكنها لا تُظهر من أنت.';

  @override
  String deleteTypeName(String name) {
    return 'للتأكيد، اكتب اسم المستخدم: $name';
  }

  @override
  String get deleteConfirm => 'حذف حسابي';

  @override
  String deleteScheduled(String date) {
    return 'تم. سيُحذف حسابك في $date. سجّل الدخول قبل ذلك للاحتفاظ به.';
  }

  @override
  String get keepAccount => 'الاحتفاظ بحسابي';

  @override
  String get accountKept => 'حسابك بأمان. لم يُحذف شيء.';

  @override
  String get deleteHasMoney => 'ما زال في محفظتك مال. اسحبه أولًا.';

  @override
  String get deletePending => 'هناك عملية دفع جارية. حاول مجددًا بعد انتهائها.';

  @override
  String get deleteHosting =>
      'أنت تستضيف بطولة لم تنتهِ. أنهِها أو ألغِها أولًا.';

  @override
  String get deleteEntered =>
      'أنت مشترك في بطولة. غادرها أولًا أو انتظر نهايتها.';

  @override
  String get deleteNotReady => 'حذف الحسابات غير مفعّل بعد. حاول قريبًا.';

  @override
  String signOutAsk(String name) {
    return 'تسجيل الخروج من $name؟';
  }

  @override
  String get signOutKeeps =>
      'تبقى إعداداتك ومبارياتك دون إنترنت على هذا الجهاز';

  @override
  String get welcomeBack => 'أهلًا بعودتك';

  @override
  String get continueGoogle => 'المتابعة باستخدام Google';

  @override
  String get orWithEmail => 'أو بالبريد الإلكتروني';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get typeEmailFirst => 'اكتب بريدك أولًا';

  @override
  String get about => 'حول التطبيق';

  @override
  String versionIs(String v) {
    return 'الإصدار $v';
  }

  @override
  String get aboutBook => 'كتاب الافتتاحيات';

  @override
  String get aboutBookSub =>
      'تفتتح روبوتات النادي والأساتذة مثل اللاعبين الحقيقيين: نقلاتها الأولى من 22,621 مباراة في Open Checkers Archive';

  @override
  String get licences => 'التراخيص';

  @override
  String get licencesSub => 'البرامج الحرة المستخدمة في التطبيق';

  @override
  String get country => 'البلد';

  @override
  String get network => 'الشبكة';

  @override
  String get countryUG => 'أوغندا';

  @override
  String get countryKE => 'كينيا';

  @override
  String get countryTZ => 'تنزانيا';

  @override
  String get countryRW => 'رواندا';

  @override
  String get opensLater => 'يُفتح لاحقًا';

  @override
  String get testModeNote =>
      'وضع التجربة: هذا ليس مالًا حقيقيًا. لا يخرج شيء من حساب المال المحمول.';

  @override
  String get testNumbers =>
      'للتجربة: الرقم المنتهي بـ 0 يرفض، وبـ 9 لا يجيب أبدًا، وبـ 8 يجيب ببطء. أي رقم آخر يدفع بعد 5 ثوانٍ.';

  @override
  String wrongNetwork(String network) {
    return 'هذا الرقم يتبع $network. اختر تلك الشبكة.';
  }

  @override
  String minAmount(String amount) {
    return 'ابتداءً من $amount';
  }

  @override
  String canTakeOut(String amount) {
    return 'يمكنك سحب $amount الآن';
  }

  @override
  String get onItsWay => 'أموالك في الطريق';

  @override
  String get onItsWaySub => 'ننتظر الشبكة. تتحدث هذه الشاشة تلقائيًا.';

  @override
  String get prizeHold =>
      'يمكن سحب الجوائز الجديدة بعد 24 ساعة. هذا يحافظ على عدالة المباريات.';

  @override
  String get accountPaused =>
      'حسابك متوقف مؤقتًا بينما نتحقق من أمر ما. ما زال بإمكانك اللعب للمتعة.';

  @override
  String get tooManyTries => 'محاولات كثيرة. انتظر ساعة من فضلك.';

  @override
  String get networkDown => 'الشبكة لا تجيب الآن. لم يُؤخذ شيء. حاول لاحقًا.';

  @override
  String get chooseName => 'اختر اسم اللاعب';

  @override
  String get chooseNameWhy =>
      'يرى الجميع هذا الاسم ويمكن لأصدقائك العثور عليك به. لا يوجد لاعبان بالاسم نفسه.';

  @override
  String get nameFree => 'هذا الاسم متاح';

  @override
  String get nameReserved => 'هذا الاسم محجوز. اختر اسمًا آخر.';

  @override
  String get nameWait => 'يمكنك تغيير اسمك مرة كل 30 يومًا.';

  @override
  String get reportPlayer => 'الإبلاغ عن اللاعب';

  @override
  String get reportAsk => 'ماذا حدث؟';

  @override
  String get reportCheating => 'غش (مساعدة حاسوب)';

  @override
  String get reportAbuse => 'رسائل مسيئة';

  @override
  String get reportOther => 'شيء آخر';

  @override
  String get reportThanks => 'شكرًا لك. سينظر شخص في هذه المباراة.';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get privacyPolicySub => 'ما نحتفظ به ولماذا، وحقوقك';

  @override
  String get voiceTalk => 'تحدّث بالصوت';

  @override
  String voiceAsks(String name) {
    return '$name يريد التحدث بالصوت';
  }

  @override
  String voiceWaiting(String name) {
    return 'في انتظار موافقة $name على الصوت';
  }

  @override
  String get voiceHold => 'اضغط مطولًا للتحدث';

  @override
  String get voiceSpeak => 'تحدّث. ارفع إصبعك للإرسال.';

  @override
  String get voiceStop => 'إيقاف الصوت';

  @override
  String get voiceNoMic =>
      'الميكروفون محظور. اسمح به في إعدادات المتصفح أو الهاتف.';

  @override
  String voiceTalking(String name) {
    return '$name يتحدث';
  }

  @override
  String get voiceSetting => 'الصوت مع الأصدقاء وفي البطولات';

  @override
  String get voiceSettingSub =>
      'يجب أن يوافق اللاعبان في كل مباراة. لا يُحفظ الصوت أبدًا.';

  @override
  String get board_timber => 'خشب طبيعي';

  @override
  String get board_marble => 'رخام';

  @override
  String get board_barkcloth => 'قماش اللحاء';

  @override
  String get piece_marble => 'رخام';

  @override
  String get piece_beads => 'خرز';

  @override
  String get piece_caps => 'أغطية زجاجات';

  @override
  String get boardView => 'عرض اللوحة';

  @override
  String get viewFlat => 'من الأعلى';

  @override
  String get view3d => 'ثلاثي الأبعاد';

  @override
  String get friends => 'الأصدقاء';

  @override
  String get findPlayer => 'ابحث عن لاعب بالاسم';

  @override
  String get askFriend => 'طلب صداقة';

  @override
  String get wantsFriend => 'يريد أن يكون صديقك';

  @override
  String get waitingAnswer => 'في انتظار الرد';

  @override
  String get noFriends => 'لا أصدقاء بعد. ابحث عن لاعب بالاسم أعلاه.';

  @override
  String get noPlayerFound => 'لا أحد يبدأ اسمه هكذا';

  @override
  String get playNow => 'العب الآن';

  @override
  String get planGame => 'خطط لمباراة';

  @override
  String get unfriend => 'إزالة الصديق';

  @override
  String get blockPlayer => 'حظر';

  @override
  String get blockWhy =>
      'لن يستطيع هذا اللاعب أن يطلب منك شيئًا. ولن يُخبَر بذلك.';

  @override
  String get unblock => 'إلغاء الحظر';

  @override
  String get blockedPlayers => 'اللاعبون المحظورون';

  @override
  String get plannedGames => 'المباريات المخططة';

  @override
  String wantsPlayNow(String name) {
    return '$name يريد اللعب الآن';
  }

  @override
  String gameWith(String name) {
    return 'مباراة مع $name';
  }

  @override
  String get dayAndTime => 'اليوم والوقت';

  @override
  String localTime(String name) {
    return 'توقيتك المحلي. يراه $name بتوقيته المحلي.';
  }

  @override
  String get requestSent => 'أُرسل. سترى الرد هنا.';

  @override
  String get goPlay => 'اذهب إلى المباراة';

  @override
  String waitingFor(String name) {
    return 'في انتظار $name. تبدأ المباراة عندما تكونان هنا معًا.';
  }

  @override
  String get cancelGame => 'إلغاء هذه المباراة';

  @override
  String get notifyOn => 'أخبرني بالطلبات والمباريات';

  @override
  String get notifySub => 'رسالة قبل المباراة بعشر دقائق وعند بدايتها';

  @override
  String get notifyBlocked =>
      'الإشعارات محظورة. اسمح بها لهذا الموقع في إعدادات المتصفح.';

  @override
  String get notifyInstall =>
      'للإشعارات على iPhone أضف Licheckers إلى الشاشة الرئيسية أولًا';

  @override
  String get errTimeWindow => 'اختر وقتًا بين 5 دقائق و60 يومًا من الآن';

  @override
  String get errTooManyAsks => 'لديك طلبات مفتوحة كثيرة';

  @override
  String get ratedGame => 'مباراة مصنفة';

  @override
  String get leaderboard => 'المتصدرون';

  @override
  String get noLeaders =>
      'لا أحد لديه تصنيف ثابت هنا بعد. العب مباريات مصنفة لتكون الأول.';

  @override
  String get tooEarly => 'عُد قبل الموعد بعشر دقائق';

  @override
  String get sponsorLink => 'الموقع (اختياري)';

  @override
  String get sponsorLinkBad => 'اكتب عنوان الموقع كاملًا. يبدأ بـ https://';

  @override
  String get sponsorWaiting =>
      'الراعي في انتظار الموافقة. لا يراه اللاعبون بعد.';

  @override
  String sponsorRefused(String why) {
    return 'رُفض الراعي: $why. عادت الرسوم إلى محفظتك.';
  }

  @override
  String sponsorNumbers(String seen, String tapped) {
    return 'شاهده $seen لاعبًا، وفتحه $tapped';
  }

  @override
  String get lsCapture3 =>
      'القطعة تتحرك إلى الأمام فقط، لكنها تستطيع الأكل إلى الخلف أيضًا. كُل القطعة التي خلف قطعتك.';

  @override
  String get lsMoveStraight =>
      'تتحرك القطعة مربعًا واحدًا مستقيمًا إلى الأمام أو إلى الجانب. المس قطعتك ثم المس نقطة.';

  @override
  String get lsCaptureForward =>
      'في هذه اللعبة تأكل القطعة إلى الأمام فقط. لا تستطيع أكل القطعة التي خلفها. كُل القطعة التي أمامها.';

  @override
  String get lsCaptureSide =>
      'تستطيع القطعة الأكل إلى الجانب أيضًا، لكن ليس إلى الخلف أبدًا. كُل القطعة التي بجانب قطعتك.';

  @override
  String get lsCapture8 =>
      'في هذه اللعبة تأكل القطع أيضًا في خطوط مستقيمة: إلى الأمام والخلف والجانب. اقفز مستقيمًا فوق القطعة.';

  @override
  String get lsCaptureNoKing =>
      'في هذه اللعبة لا يجوز للقطعة العادية أن تأكل ملكًا. اترك الملك وكُل القطعة العادية.';

  @override
  String get lsChoiceTitle => 'أي أكلة؟';

  @override
  String get lsChoiceFree =>
      'في هذه اللعبة تختار أي أكلة تريد، حتى الأصغر. هنا الأكبر أفضل: كُل قطعتين.';

  @override
  String get lsMostRule =>
      'في هذه اللعبة يجب أن تأكل أكبر عدد ممكن من القطع. جد الأكلة التي تأخذ قطعتين.';

  @override
  String get lsMostKings =>
      'إذا تساوت أكلتان في العدد فيجب اختيار التي تأخذ ملوكًا أكثر. كُل الملك.';

  @override
  String get lsKingFirst =>
      'إذا تساوت أكلتان في العدد فيجب أن تأكل بالملك لا بالقطعة العادية. استعمل ملكك.';

  @override
  String get lsHighestValue =>
      'يجب أن تأخذ القيمة الأعلى. الملك أقل قليلًا من قطعتين. لذلك اترك الملك وكُل القطعتين.';

  @override
  String get lsKingShort =>
      'في هذه اللعبة يتحرك الملك مربعًا واحدًا في كل مرة، إلى الأمام أو الخلف. أعد ملكك إلى المربع المحدد.';

  @override
  String get lsFlyRule =>
      'في هذه اللعبة تطير الملوك: تقطع مربعات كثيرة وتأكل من بعيد. كُل!';

  @override
  String get lsPromoStop =>
      'عندما تصل القطعة إلى الصف الأخير تصبح ملكًا وتنتهي النقلة هناك. كُل واحصل على ملكك.';

  @override
  String get lsPromoAsMan =>
      'القطعة التي تمر فقط بالصف الأخير أثناء الأكل تبقى قطعة عادية. كُل القطعتين وانظر.';

  @override
  String get lsPromoAsKing =>
      'القطعة التي تصل إلى الصف الأخير أثناء الأكل تصبح ملكًا فورًا وتكمل كملك. كُل القطعتين.';

  @override
  String get errInviteTaken => 'شخص آخر يستخدم هذا الرابط الآن.';

  @override
  String get watchNoGame => 'انتهت هذه المباراة أو أنها غير مفتوحة للمشاهدة.';

  @override
  String get watchFull => 'عدد كبير جدًا يشاهد هذه المباراة.';

  @override
  String get watchClosed => 'أغلق اللاعبان هذه المباراة أمام المشاهدين.';

  @override
  String letWatchAsks(String name) {
    return '$name يريد السماح للناس بمشاهدة هذه المباراة.';
  }

  @override
  String letWatchWaiting(String name) {
    return 'في انتظار موافقة $name.';
  }

  @override
  String get letWatch => 'السماح للناس بمشاهدة هذه المباراة';

  @override
  String get letWatchSub =>
      'يجب أن يوافق اللاعبان، ويمكن لأحدهما إيقافها في أي وقت. المشاهدون لا يقرؤون محادثتكما ولا يستطيعون الكتابة لكما.';

  @override
  String get letWatchTour => 'مباريات البطولة مفتوحة للجميع للمشاهدة.';

  @override
  String get nextWhite => 'في المباراة التالية تلعب بالأبيض.';

  @override
  String get nextBlack => 'في المباراة التالية تلعب بالأسود.';

  @override
  String get coloursSwap =>
      'هذا للمباراة الأولى. عندما تلعبان مجددًا تتبادلان الألوان.';

  @override
  String scoreIs(String points) {
    return 'النتيجة $points';
  }

  @override
  String get watchChat => 'محادثة المشاهدين. لا يراها اللاعبان.';

  @override
  String get setWatch => 'السماح للناس بمشاهدة مبارياتي';

  @override
  String get setWatchSub =>
      'للمباريات ضد خصوم جدد. المباراة مع صديق تبقى خاصة حتى توافقا معًا. زر العين يغلقها في أي وقت.';

  @override
  String inviteLeft(String name) {
    return '$name فتح رابطك لكنه غير موجود الآن. تبدأ المباراة عندما تكونان هنا معًا.';
  }

  @override
  String inviteWait(String name) {
    return 'في انتظار $name. ستبدأ المباراة تلقائيًا.';
  }

  @override
  String get inviteStays =>
      'يمكنك مغادرة هذه الصفحة أو إغلاق التطبيق. يعمل الرابط 24 ساعة، وسنخبرك عندما يصل صديقك.';

  @override
  String get inviteCancel => 'إلغاء هذا الرابط';

  @override
  String inviteHere(String name) {
    return '$name هنا. المس للعب!';
  }

  @override
  String get inviteYours => 'رابط دعوتك مفتوح';

  @override
  String get liveTitle => 'مباريات مباشرة';

  @override
  String get livePlaying => 'تُلعب الآن';

  @override
  String get liveNone => 'لا توجد مباريات مفتوحة الآن';

  @override
  String get liveNoneSub =>
      'تظهر المباراة هنا عندما يسمح اللاعبان بالمشاهدة. مباريات البطولة هنا دائمًا.';

  @override
  String watchersN(int n) {
    return '$n يشاهدون';
  }

  @override
  String get watchLink => 'نسخ رابط المشاهدة';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get player => 'اللاعب';

  @override
  String get myPage => 'صفحتي العامة';

  @override
  String get myPageSub => 'ما يراه اللاعبون الآخرون عنك';

  @override
  String get profilePicture => 'صورة الملف الشخصي';

  @override
  String get choosePicture => 'اختر صورة';

  @override
  String get removePicture => 'إزالة صورتي';

  @override
  String get pictureRules =>
      'يمكن للجميع رؤية صورتك. لا عري ولا كراهية ولا صورة شخص آخر.';

  @override
  String get pictureHint => 'حرّك الصورة. استخدم إصبعين للتكبير.';

  @override
  String get pictureSaved => 'تم حفظ صورتك.';

  @override
  String get pictureBad => 'لا يمكننا قراءة هذا الملف. اختر صورة JPG أو PNG.';

  @override
  String get pictureWait =>
      'خالفت صورتك الأخيرة القواعد فأُزيلت. يمكنك إضافة صورة جديدة بعد 30 يومًا.';

  @override
  String get friendsRowSub => 'الطلبات والمباريات المخططة واللاعبون المحظورون';

  @override
  String get security => 'تسجيل الدخول والأمان';

  @override
  String get changeEmail => 'تغيير البريد الإلكتروني';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get setPassword => 'اختر كلمة مرور';

  @override
  String get signOutOthers => 'تسجيل الخروج من كل الأجهزة الأخرى';

  @override
  String get othersOut => 'تم تسجيل الخروج من كل الأجهزة الأخرى.';

  @override
  String get currentPassword => 'كلمة مرورك الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get newPasswordWhy =>
      'لقد سجلت الدخول. اختر الآن كلمة مرور جديدة لتتمكن من العودة لاحقًا.';

  @override
  String get passwordChanged =>
      'تم حفظ كلمة المرور. تم تسجيل الخروج من الأجهزة الأخرى.';

  @override
  String get wrongPassword => 'هذه ليست كلمة مرورك الحالية. حاول مرة أخرى.';

  @override
  String get newEmail => 'البريد الإلكتروني الجديد';

  @override
  String emailChanged(String address) {
    return 'بريدك الإلكتروني الآن هو $address.';
  }

  @override
  String emailSent(String address) {
    return 'أرسلنا رسالة إلى $address. افتح الرابط فيها للإكمال. قد يصل رابط أيضًا إلى عنوانك القديم.';
  }

  @override
  String get leaveTitle => 'المغادرة';

  @override
  String get switchOff => 'تعطيل حسابي';

  @override
  String get switchOffSub => 'خذ استراحة. لا يُحذف شيء.';

  @override
  String get switchOffNow => 'عطّل الآن';

  @override
  String get switchedOff => 'تم تعطيل حسابك. سجّل الدخول في أي وقت للعودة.';

  @override
  String get offStep1 => 'لا أحد يستطيع العثور عليك';

  @override
  String get offStep1Sub =>
      'تُخفى صفحتك وصورتك وتصنيفاتك. تُلغى المباريات المخططة.';

  @override
  String get offStep2 => 'كل شيء محفوظ';

  @override
  String get offStep2Sub =>
      'تبقى مبارياتك وأصدقاؤك وتصنيفاتك وأموالك في حسابك.';

  @override
  String get offStep3 => 'عُد في أي وقت';

  @override
  String get offStep3Sub =>
      'سيتم تسجيل خروجك الآن. سجّل الدخول مجددًا والمس زرًا واحدًا.';

  @override
  String get isOff => 'حسابك معطّل. لا أحد يراك. هل تريد اللعب مجددًا؟';

  @override
  String get switchOn => 'تفعيل حسابي';

  @override
  String get deleteOwner => 'هذا الحساب يدير Licheckers، لذلك لا يمكن حذفه.';

  @override
  String get playerGone => 'هذا اللاعب غير موجود الآن.';

  @override
  String memberSince(String date) {
    return 'هنا منذ $date';
  }

  @override
  String get gamesWon => 'فوز';

  @override
  String get gamesDrawn => 'تعادل';

  @override
  String get gamesLost => 'خسارة';

  @override
  String get isFriend => 'أنتما صديقان';

  @override
  String get done => 'تم.';

  @override
  String get reportPicture => 'الإبلاغ عن هذه الصورة';

  @override
  String get reportName => 'الإبلاغ عن هذا الاسم';

  @override
  String get reportSent => 'شكرًا. سينظر شخص في الأمر.';

  @override
  String get olderGames => 'مباريات أقدم';

  @override
  String get onlineGamesFailed =>
      'تعذّر تحميل مبارياتك عبر الإنترنت. تحقق من اتصالك.';

  @override
  String get viewPlaces => 'أماكن';

  @override
  String get choosePlace =>
      'أين تريد أن تلعب؟ اللوح والقطع والضوء والصوت تأتي مع المكان.';

  @override
  String get place_bench => 'مقعد القرية';

  @override
  String get place_stage => 'موقف الدراجات';

  @override
  String get place_veranda => 'الشرفة ليلًا';

  @override
  String get place_desk => 'مكتب الدراسة';

  @override
  String get tourLate => 'لا يزال بإمكانك الدخول حتى ينتهي نصف الوقت.';

  @override
  String get tourGone => 'هذه البطولة غير موجودة.';

  @override
  String get tourLoadError => 'تعذر تحميل البطولات. تحقق من الإنترنت.';

  @override
  String get tourCalledOff =>
      'لم تُقم هذه البطولة. كان عدد اللاعبين قليلًا أو ألغاها المنظم. أُعيدت كل رسوم الدخول.';

  @override
  String get tourInBefore =>
      'أنت مشارك. كن داخل التطبيق عند البداية: مبارياتك تفتح وحدها.';

  @override
  String get tourStarting => 'ستبدأ بعد لحظات…';

  @override
  String get tourReady => 'أنت جاهز. مباراتك التالية تفتح وحدها.';

  @override
  String get tourPlaying => 'مباراتك جارية الآن.';

  @override
  String get tourOpenGame => 'افتح مباراتي';

  @override
  String get tourBreak => 'خذ استراحة';

  @override
  String get tourOnBreak =>
      'أنت في استراحة. لن تحصل على مباراة جديدة حتى تعود.';

  @override
  String get tourBack => 'لقد عدت، أريد مباراة';

  @override
  String tourPlace(int n) {
    return 'أنهيت في المركز $n';
  }

  @override
  String get tourFinalTable => 'الجدول النهائي';

  @override
  String tourWho(int n) {
    return 'اللاعبون المشاركون ($n)';
  }

  @override
  String tourRound(int n, int m) {
    return 'الجولة $n من $m';
  }

  @override
  String get tourCancel => 'إلغاء البطولة';

  @override
  String get tourCancelAsk =>
      'يستعيد الجميع رسوم الدخول ويتلقون رسالة. لا يمكن التراجع.';

  @override
  String get tourCancelled => 'أُلغيت البطولة.';

  @override
  String get tourLeft => 'غادرت البطولة.';

  @override
  String get tourLeave => 'مغادرة البطولة';

  @override
  String get tourNone => 'لا توجد بطولات الآن. أنشئ واحدة وشارك رابطها.';

  @override
  String get tourOver => 'البطولات المنتهية';

  @override
  String get tourNoPrize => 'لا توجد جوائز مالية. تلعبون على المركز الأول.';

  @override
  String get tourReturn => 'العودة إلى البطولة';

  @override
  String get tourShut => 'لم يعد بإمكانك دخول هذه البطولة.';

  @override
  String get voiceHow => 'كيف تريد أن تتحدث؟';

  @override
  String get voiceHoldLive => 'اضغط مع الاستمرار للتحدث مباشرة';

  @override
  String voiceHoldLiveSub(String name) {
    return 'يسمعك $name فورًا ما دمت تضغط على الزر. ارفع إصبعك لكتم صوتك. حوالي 0.5 ميغابايت لكل دقيقة.';
  }

  @override
  String get voiceRadio => 'نداء لاسلكي';

  @override
  String voiceRadioSub(String name) {
    return 'اضغط وتحدث حتى 15 ثانية. يسمعها $name بعد أن ترفع إصبعك. الأفضل للشبكة البطيئة. حوالي 0.3 ميغابايت لكل دقيقة.';
  }

  @override
  String get voiceOpen => 'محادثة مفتوحة';

  @override
  String get voiceOpenSub =>
      'يبقى الميكروفون مفتوحًا مثل المكالمة. المس لكتمه. يُغلق وحده عند مغادرة التطبيق. حوالي 0.5 ميغابايت لكل دقيقة تتحدث فيها.';

  @override
  String get voiceLive => 'صوتك مباشر. ارفع إصبعك للكتم.';

  @override
  String get voiceWait => 'لحظة…';

  @override
  String get voiceMuted => 'صوتك مكتوم. المس للتحدث';

  @override
  String get voiceMicOn => 'الميكروفون مفتوح. المس للكتم';

  @override
  String voiceHear(String name) {
    return 'سماع $name';
  }

  @override
  String get voiceHearSub =>
      'أوقفه لكتم صوت اللاعب الآخر. يظل قادرًا على سماعك.';

  @override
  String voiceNoLive(String name) {
    return 'تطبيق $name لا يدعم الصوت المباشر بعد. استخدم النداء اللاسلكي.';
  }

  @override
  String get voiceFull =>
      'كثيرون يتحدثون مباشرة الآن. استخدم النداء اللاسلكي لدقيقة.';

  @override
  String get adPlain => 'بطولة عادية';

  @override
  String get adPlainSub => 'شكل Licheckers العادي.';

  @override
  String get adWith => 'بطولة مع إعلان';

  @override
  String adWithSub(String price) {
    return 'علامتك على صفحة البطولة وفي كل مباراة. ابتداءً من $price.';
  }

  @override
  String get adDesign => 'صمّم الشكل';

  @override
  String get adTryFree => 'جرّب كل الأشكال مجانًا. تدفع فقط عند إنشاء البطولة.';

  @override
  String get adOne => 'علامة واحدة';

  @override
  String get adTwo => 'علامتان';

  @override
  String adTwoSub(String price) {
    return 'تدفع كل علامة $price ولها جانبها من القطع.';
  }

  @override
  String get adBrand1 => 'العلامة 1 (القطع الفاتحة)';

  @override
  String get adBrand2 => 'العلامة 2 (القطع الداكنة)';

  @override
  String get adBrand => 'علامتك';

  @override
  String get adName => 'اسم العلامة';

  @override
  String get adPicture => 'شعار أو صورة';

  @override
  String get adPictureSub =>
      'PNG أو JPG أو WebP، أقل من 2 ميغابايت. يراجعها شخص قبل أن يراها اللاعبون.';

  @override
  String get adColour => 'لون البطولة';

  @override
  String get adPieces => 'على القطع';

  @override
  String get adNothing => 'لا شيء';

  @override
  String get adWords => 'كلمات';

  @override
  String get adLogo => 'شعار';

  @override
  String get adWordsOn => 'الكلمات على القطع';

  @override
  String get adTwoWords => 'كلمات مختلفة على القطع الداكنة';

  @override
  String get adDarkWords => 'الكلمات على القطع الداكنة';

  @override
  String get adFits => 'مناسب تمامًا.';

  @override
  String get adSmall => 'مناسب لكنه صغير. الكلمات الأقصر أسهل في القراءة.';

  @override
  String get adTooSmall => 'طويل جدًا للقراءة على الهاتف. استخدم حروفًا أقل.';

  @override
  String get adLogoOk => 'يُطبع شعارك بلون واحد ليكون واضحًا على الجانبين.';

  @override
  String get adLogoNeeds => 'أضف شعارًا أو صورة أولًا.';

  @override
  String get adLogoNo =>
      'هذه الصورة غير واضحة على قطعة صغيرة، لذلك تُستخدم كلماتك. الأفضل شعار بسيط على خلفية سادة.';

  @override
  String get adPieceColours => 'ألوان القطع';

  @override
  String get adClassic => 'كلاسيكية';

  @override
  String get adBrandColours => 'ألوان العلامة';

  @override
  String get adOwn => 'ألواني';

  @override
  String get adLight => 'الجانب الفاتح';

  @override
  String get adDark => 'الجانب الداكن';

  @override
  String get adMoved => 'نغيّر الألوان قليلًا حتى لا يخلط أحد بين الجانبين.';

  @override
  String get adWall => 'صورة خلف الصفحات';

  @override
  String get adWallSub => 'ناعمة وهادئة. لا تلمس الرقعة أبدًا.';

  @override
  String get adWallOther => 'استخدم صورة أخرى';

  @override
  String get adBoard => 'الرقعة للجميع';

  @override
  String get adPage => 'الصفحة';

  @override
  String get adGame => 'المباراة';

  @override
  String get adSee => 'هل يرى الناس اللعبة بوضوح؟';

  @override
  String get adcText => 'النصوص والأزرار';

  @override
  String get adcLight => 'القطع الفاتحة على الرقعة';

  @override
  String get adcDark => 'القطع الداكنة على الرقعة';

  @override
  String get adcSides => 'الجانبان مختلفان بوضوح';

  @override
  String get adcCalm => 'خلفية هادئة';

  @override
  String get adNotReady => 'الإعلان غير مكتمل. افتحه وصحّحه.';

  @override
  String get adNeedName => 'اكتب اسم العلامة.';

  @override
  String get adNeedWords => 'اكتب الكلمات للقطع.';

  @override
  String get adUse => 'استخدم هذا الشكل';

  @override
  String adCost(String price) {
    return 'الإعلان: $price';
  }

  @override
  String get adRules =>
      'يراجع مالك Licheckers الإعلان قبل أن يراه اللاعبون. إذا رُفض، يعود مال الإعلان إلى محفظتك. إذا أُلغيت البطولة بعد الموافقة على الإعلان، فلا يعود مال الإعلان.';

  @override
  String adInfo(String theme, String pieces, String wall) {
    return 'يغيّر الإعلان شكل هذه البطولة فقط. لا نوافذ منبثقة ولا فيديو ولا أصوات، ولا شيء يغطي الرقعة أو الساعات. خارج البطولة يبقى التطبيق عاديًا.\n\nالشريط والألوان: $theme لكل علامة.\nكلمات أو شعار أو ألوان على القطع: $pieces لكل علامة.\nصورة خلف الصفحات: $wall.\n\nيجب أن تبدأ البطولة بعد 6 ساعات على الأقل من الآن حتى يراجع شخص الإعلان.';
  }

  @override
  String adAdds(String price) {
    return '+ $price';
  }

  @override
  String get devices => 'أجهزتك';

  @override
  String get devicesSub => 'شاهد من سجّل الدخول. أخرج هاتفًا فقدته.';

  @override
  String get deviceHere => 'هذا الجهاز';

  @override
  String deviceSeen(String when) {
    return 'آخر استخدام: $when';
  }

  @override
  String get deviceApp => 'تطبيق Licheckers';

  @override
  String get deviceUnknown => 'جهاز غير معروف';

  @override
  String get eventsTitle => 'ما الذي تغيّر';

  @override
  String get eventPassword => 'تم تغيير كلمة المرور';

  @override
  String get eventPayout => 'تم تغيير رقم الجوائز';

  @override
  String get eventsWhy =>
      'ألم يكن هذا أنت؟ أخرج الأجهزة الأخرى واختر كلمة مرور جديدة.';

  @override
  String get proveTitle => 'هل هذا أنت؟';

  @override
  String get proveWhy => 'هذا أمر مهم. أثبت مرة أخرى أن هذا حسابك.';

  @override
  String get proveBack => 'شكرًا. أعد المحاولة الآن.';

  @override
  String proveOther(String email) {
    return 'هذا حساب Google آخر. سجّل الدخول بـ $email.';
  }

  @override
  String get signInPassword => 'لدي كلمة مرور';

  @override
  String get newWithGoogle => 'جديد هنا؟ نقرة واحدة مع Google تنشئ حسابك.';

  @override
  String get leakedPassword =>
      'اللصوص يعرفون كلمة المرور هذه: إنها في قائمة علنية. اختر أخرى.';

  @override
  String get samePassword => 'هذه كلمة مرورك الحالية. اختر واحدة جديدة.';

  @override
  String get wrongSignIn => 'البريد أو كلمة المرور غير صحيحة.';

  @override
  String get seatHere => 'موجود';

  @override
  String get seatNotYet => 'لم يصل بعد';

  @override
  String get yourFriend => 'صديقك';

  @override
  String get ownLink =>
      'لقد فتحت رابطك أنت. يجب أن يفتحه صديقك على هاتفه، بحسابه أو كضيف.';
}
