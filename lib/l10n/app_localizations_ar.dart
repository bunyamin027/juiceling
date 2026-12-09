// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Juiceling';

  @override
  String get worldsTitle => 'العوالم';

  @override
  String worldsCount(int count) {
    return '$count عالمًا';
  }

  @override
  String get charge => 'الشحن';

  @override
  String unlocksOn(String date) {
    return 'يُفتح في $date';
  }

  @override
  String get tiltHint => 'أمِل هاتفك أو اسحب بإصبعك';

  @override
  String get collection_calm => 'هدوء';

  @override
  String get collection_cosmos => 'كون';

  @override
  String get collection_retro => 'ريترو';

  @override
  String get collection_ocean => 'محيط';

  @override
  String get collection_forest => 'غابة';

  @override
  String get collection_neon => 'نيون';

  @override
  String get collection_sunset => 'غروب';

  @override
  String get collection_crystal => 'كريستال';

  @override
  String get collection_mech => 'ميكانيكا';

  @override
  String get collection_candy => 'حلوى';

  @override
  String get collection_mono => 'أحادي';

  @override
  String get all => 'الكل';

  @override
  String get charging => 'جارٍ الشحن';

  @override
  String get notCharging => 'لا يتم الشحن';

  @override
  String get fullyCharged => 'مشحون بالكامل';

  @override
  String fullIn(String time) {
    return 'يكتمل خلال $time';
  }

  @override
  String durHm(int h, int m) {
    return '$h س $m د';
  }

  @override
  String durM(int m) {
    return '$m د';
  }

  @override
  String get useForCharging => 'استخدمه عند الشحن';

  @override
  String get inUse => 'قيد الاستخدام';

  @override
  String get settings => 'الإعدادات';

  @override
  String get autoOpen => 'افتح عند توصيل الشاحن';

  @override
  String get autoOpenHint => 'تعمل خدمة صغيرة في الخلفية مع إشعار.';

  @override
  String get overlayPermission => 'العرض فوق التطبيقات الأخرى';

  @override
  String get overlayHint => 'بدونه، يفتح إشعار العرض.';

  @override
  String get granted => 'مسموح';

  @override
  String get allow => 'السماح';

  @override
  String get iosAutomationTitle => 'أتمتة الاختصارات';

  @override
  String get openShortcuts => 'افتح الاختصارات';

  @override
  String get nightDim => 'يخفت الشاشة بعد';

  @override
  String get nextWorld => 'العالم التالي';

  @override
  String get liveActivity => 'بطاقة شاشة القفل';

  @override
  String get liveActivityHint =>
      'يعرض مستوى الشحن على شاشة القفل وفي Dynamic Island أثناء الشحن.';

  @override
  String get iosStep1 => 'افتح تطبيق الاختصارات واضغط على الأتمتة.';

  @override
  String get iosStep2 => 'اضغط + واختر الشاحن.';

  @override
  String get iosStep3 => 'اختر متصل وتشغيل فوراً. أوقف الإشعار عند التشغيل.';

  @override
  String get iosStep4 =>
      'اضغط التالي، ابحث عن Juiceling واختر Charging World (⚡).';

  @override
  String get iosStep5 => 'تم. وصّل هاتفك بالشاحن للتجربة.';

  @override
  String get setLiveWallpaper => 'تعيين كخلفية حية';

  @override
  String get rewardsTitle => 'شحن صحي';

  @override
  String get healthyUnplugsTitle => 'افصل عند 80–90٪';

  @override
  String get healthyUnplugsHint =>
      'افصل الشاحن بين 80٪ و90٪ ثلاث مرات متتالية لفتح عالم جديد.';

  @override
  String progressOf(int done, int total) {
    return '$done من $total';
  }

  @override
  String get nightsTitle => 'ليالٍ بلا شاحن';

  @override
  String get nightsHint =>
      'لا تترك هاتفك موصولاً طوال الليل. كل 7 ليالٍ متتالية تفتح عالماً.';

  @override
  String nightsCount(int n) {
    return '$n ليالٍ';
  }

  @override
  String bestStreak(int n) {
    return 'الأفضل: $n';
  }

  @override
  String get unlockedEarly => 'فُتحت مبكراً';

  @override
  String get noRewardsYet => 'مكافأتك الأولى في الطريق.';

  @override
  String get newWorldUnlocked => 'تم فتح عالم جديد!';

  @override
  String get newWorldBody => 'بفضل سلسلة الشحن الصحي.';

  @override
  String get alert80Toggle => 'أعلمني عند 80٪';

  @override
  String get alert80Title => 'وصلت إلى 80٪';

  @override
  String get alert80Body => 'افصل الآن للحفاظ على سلسلتك.';

  @override
  String get weeklyToggle => 'الملخص الأسبوعي';

  @override
  String get weeklyTitle => 'أسبوع الشحن';

  @override
  String weeklyBody(int healthy, int nights) {
    return 'هذا الأسبوع: $healthy مرة فصل صحي و$nights ليالٍ بلا شاحن.';
  }

  @override
  String get thisWeek => 'هذا الأسبوع';

  @override
  String get sessionsLabel => 'مرات الشحن';

  @override
  String get healthyLabel => 'صحية';

  @override
  String get nightsLabel => 'ليالٍ جيدة';

  @override
  String get openWorld => 'افتح';

  @override
  String get simulate => 'محاكاة 3 شحنات صحية';

  @override
  String get ob1Title => 'وصّل الشاحن';

  @override
  String get ob1Sub => 'الشحن يغذّي عالمك. شاهده يمتلئ.';

  @override
  String get ob1Drag => 'لا يوجد شاحن؟ اسحب للملء.';

  @override
  String get ob2Title => 'أمِل هاتفك';

  @override
  String get ob2Sub => 'كل عالم يتبع يدك.';

  @override
  String get ob3Title => 'اختر أسلوبك';

  @override
  String get ob3Sub => 'يمكنك تغييره في أي وقت.';

  @override
  String get ob4Title => 'هل تشحن هاتفك طوال الليل؟';

  @override
  String get ob4Sub =>
      'افصل عند 80–90٪ وتجنّب الشحن طوال الليل لتفتح عوالم جديدة مجاناً.';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get ob5Title => 'ابقَ على اطلاع';

  @override
  String get ob5Sub => 'تنبيه عند 80٪ وملخص أسبوعي للشحن. بلا إزعاج.';

  @override
  String get allowNotifications => 'السماح بالإشعارات';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get continueBtn => 'متابعة';

  @override
  String get setupTitle => 'اجعله تلقائياً';

  @override
  String get setupSubIos =>
      'أنشئ أتمتة اختصارات مرة واحدة، وسيفتح Juiceling كلما وصلت الشاحن.';

  @override
  String get setupSubAndroid =>
      'امنح Juiceling هذه الأذونات ليفتح عند توصيل الشاحن.';

  @override
  String get iosS1 => 'افتح تطبيق الاختصارات، وليس الإعدادات.';

  @override
  String get iosS2 => 'اضغط الأتمتة في الأسفل.';

  @override
  String get iosS3 => 'اضغط + واختر الشاحن.';

  @override
  String get iosS4 => 'اختر متصل وتشغيل فوراً.';

  @override
  String get iosS5 =>
      'أضف إجراء Juiceling المسمّى Charging World ⚡ ثم اضغط تم.';

  @override
  String get mockAutomation => 'الأتمتة';

  @override
  String get mockCharger => 'الشاحن';

  @override
  String get mockConnected => 'متصل';

  @override
  String get mockRunNow => 'تشغيل فوراً';

  @override
  String get notificationsLabel => 'الإشعارات';

  @override
  String get testIt => 'جرّب';

  @override
  String get testTitle => 'افصل ثم وصّل';

  @override
  String get testSubIos =>
      'انتقل إلى الشاشة الرئيسية، افصل الشاحن ثم وصّله. يجب أن يفتح Juiceling تلقائياً.';

  @override
  String get testSubAndroid =>
      'افصل الشاحن ثم وصّله. يجب أن يفتح Juiceling تلقائياً.';

  @override
  String get waiting => 'بانتظار الشاحن…';

  @override
  String get successTitle => 'إنه يعمل!';

  @override
  String get successSub => 'سيرحّب بك Juiceling الآن في كل مرة تشحن فيها.';

  @override
  String get done => 'تم';

  @override
  String get didntOpen => 'لم يُفتح';

  @override
  String get troubleTitle => 'لنصلح ذلك';

  @override
  String get troubleIos1 =>
      'تأكد أنك عدّلت الأتمتة في تطبيق الاختصارات وليس في الإعدادات.';

  @override
  String get troubleIos2 =>
      'افتح الأتمتة: يجب ألا تكون معطّلة، ويجب اختيار تشغيل فوراً.';

  @override
  String get troubleIos3 =>
      'يجب أن يكون الإجراء Juiceling ← Charging World. أعد تشغيل الهاتف إن لم يعمل.';

  @override
  String get troubleAndroid1 => 'فعّل افتح عند توصيل الشاحن.';

  @override
  String get troubleAndroid2 =>
      'اسمح بالعرض فوق التطبيقات الأخرى أو اضغط الإشعار.';

  @override
  String get troubleAndroid3 =>
      'إذا كان هاتفك يغلق التطبيقات في الخلفية، فأوقف تحسين البطارية لـ Juiceling.';

  @override
  String get tryAgain => 'حاول مجدداً';

  @override
  String get skip => 'تخطَّ';

  @override
  String get setupAgain => 'تشغيل معالج الإعداد مجدداً';

  @override
  String get openShortcutsApp => 'افتح الاختصارات';

  @override
  String get paywallTitle => 'افتح كل العوالم';

  @override
  String get feat1 => '110 عالماً حياً يتفاعل مع الشحن';

  @override
  String get feat2 => 'يفتح تلقائياً عند توصيل الشاحن';

  @override
  String get feat3 => 'عوالم جديدة كل أسبوع';

  @override
  String get planYearly => 'سنوي';

  @override
  String get planMonthly => 'شهري';

  @override
  String get planLifetime => 'مدى الحياة';

  @override
  String get mostPopular => 'الأكثر شيوعاً';

  @override
  String freeTrialDays(int days) {
    return '$days أيام مجاناً';
  }

  @override
  String perMonth(String price) {
    return '$price/شهر';
  }

  @override
  String get oneTimePayment => 'دفعة واحدة';

  @override
  String get startTrial => 'ابدأ التجربة المجانية';

  @override
  String legalTrial(int days, String price) {
    return '$days أيام مجاناً، ثم $price سنوياً. يتجدد تلقائياً ما لم يُلغَ قبل 24 ساعة على الأقل من نهاية الفترة. يمكنك الإدارة أو الإلغاء من إعدادات حسابك.';
  }

  @override
  String legalYearly(String price) {
    return '$price سنوياً. يتجدد تلقائياً ما لم يُلغَ قبل 24 ساعة على الأقل من نهاية الفترة. يمكنك الإدارة أو الإلغاء من إعدادات حسابك.';
  }

  @override
  String legalMonthly(String price) {
    return '$price شهرياً. يتجدد تلقائياً ما لم يُلغَ قبل 24 ساعة على الأقل من نهاية الفترة. يمكنك الإدارة أو الإلغاء من إعدادات حسابك.';
  }

  @override
  String legalLifetime(String price) {
    return 'دفعة واحدة بقيمة $price. بلا اشتراك.';
  }

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get termsOfUse => 'شروط الاستخدام (EULA)';

  @override
  String get restorePurchases => 'استعادة المشتريات';

  @override
  String get restoreDone => 'تمت استعادة مشترياتك.';

  @override
  String get restoreNone => 'لم يتم العثور على مشتريات سابقة.';

  @override
  String get storeUnavailable => 'المتجر غير متاح حالياً. حاول لاحقاً.';

  @override
  String get purchaseFailed => 'لم تكتمل عملية الشراء. لم يتم خصم أي مبلغ.';

  @override
  String get debugContinue => 'متابعة (تصحيح)';

  @override
  String get proBadge => 'PRO';

  @override
  String get language => 'اللغة';

  @override
  String get systemDefault => 'لغة النظام';

  @override
  String get sectionGeneral => 'عام';

  @override
  String get sectionPurchases => 'المشتريات';

  @override
  String get sectionAbout => 'حول';

  @override
  String get manageSubscription => 'إدارة الاشتراك';

  @override
  String get supportFeedback => 'الدعم والملاحظات';

  @override
  String get developer => 'المطوّر';

  @override
  String get appVersion => 'الإصدار';

  @override
  String get automationSetup => 'الأتمتة وشاشة القفل';

  @override
  String get proActive => 'Juiceling Pro مفعّل';

  @override
  String get getPro => 'احصل على Juiceling Pro';

  @override
  String get watchAdTry => 'شاهد إعلانًا وجرّبه 24 ساعة';

  @override
  String get adNotReady => 'لا يوجد إعلان الآن. حاول مرة أخرى بعد قليل.';

  @override
  String get notifChannel => 'شحن صحي';

  @override
  String get haveCode => 'هل لديك رمز؟';

  @override
  String get enterCode => 'أدخل الرمز';

  @override
  String get redeemCode => 'استخدام';

  @override
  String get codeInvalid => 'هذا الرمز غير صالح.';
}
