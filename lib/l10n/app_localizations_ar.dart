// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'سيارتي';

  @override
  String get actionSkip => 'تخطي';

  @override
  String get actionNext => 'التالي';

  @override
  String get actionGetStarted => 'ابدأ';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionContinue => 'متابعة';

  @override
  String get actionBack => 'رجوع';

  @override
  String get actionClose => 'إغلاق';

  @override
  String get actionUndo => 'تراجع';

  @override
  String get actionLoadMore => 'تحميل المزيد';

  @override
  String get actionDelete => 'حذف';

  @override
  String kmValue(String km) {
    return '$km كم';
  }

  @override
  String moneyValue(String amount) {
    return '$amount د.ل';
  }

  @override
  String get removed => 'تم الحذف';

  @override
  String get demoNotice => 'بيانات تجريبية: لا يُرسل شيء إلى الخادم بعد.';

  @override
  String get tabGarage => 'الكراج';

  @override
  String get tabReminders => 'التذكيرات';

  @override
  String get tabReports => 'التقارير';

  @override
  String get tabProfile => 'الملف';

  @override
  String get errorNetwork => 'أنت غير متصل. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get errorServer => 'الخادم لم يستجب. حاول بعد لحظات.';

  @override
  String get errorAuth => 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errorExists => 'يوجد حساب بهذا البريد الإلكتروني.';

  @override
  String get errorPermission => 'ليست لديك صلاحية للوصول إلى هذا.';

  @override
  String get errorNotFound => 'غير موجود.';

  @override
  String get errorExpired =>
      'انتهت صلاحية هذا الرمز. اطلب من الزبون عرض رمز جديد.';

  @override
  String get errorUsed => 'تم استخدام هذا الرمز من قبل.';

  @override
  String get errorNoToken =>
      'لا يوجد رمز فعّال. افتح «عرض QR» في سيارة المالك أولًا.';

  @override
  String get errorBadCode => 'هذا الرمز غير صحيح. تحقق منه وحاول مرة أخرى.';

  @override
  String errorKmLower(String km) {
    return 'لا يمكن أن تكون أقل من آخر قراءة ($km كم).';
  }

  @override
  String get errorRequired => 'مطلوب';

  @override
  String get errorEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get errorPassword => '8 أحرف على الأقل';

  @override
  String errorYear(String year) {
    return 'بين 1980 و$year';
  }

  @override
  String get errorFuture => 'لا يمكن أن يكون في المستقبل';

  @override
  String get errorPositive => 'أدخل رقمًا موجبًا';

  @override
  String get errorUnknown => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get splashTagline => 'سجل صيانة سيارتك، معك دائمًا';

  @override
  String get onboarding1Title => 'كل الصيانات في مكان واحد';

  @override
  String get onboarding1Body =>
      'سجّل تغيير الزيت والفلاتر والإطارات والفرامل مع قراءة العداد والتاريخ والتكلفة.';

  @override
  String get onboarding2Title => 'تذكير قبل فوات الأوان';

  @override
  String get onboarding2Body =>
      'يقدّر التطبيق المسافة التي تقطعها ويذكّرك قبل موعد الصيانة أو تجديد التأمين أو الترخيص.';

  @override
  String get onboarding3Title => 'الورشة تسجّلها عنك';

  @override
  String get onboarding3Body =>
      'اعرض رمز QR في الورشة ويضيف الميكانيكي السجل في ثوانٍ.';

  @override
  String onboardingPage(String page, String total) {
    return 'الصفحة $page من $total';
  }

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authSignUp => 'إنشاء حساب';

  @override
  String get authWelcome => 'مرحبًا بعودتك';

  @override
  String get authJoin => 'أنشئ حسابك';

  @override
  String get authName => 'الاسم الكامل';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authForgot => 'نسيت كلمة المرور؟';

  @override
  String authResetSent(String email) {
    return 'إذا كان هناك حساب للبريد $email فسيصله رابط الاستعادة.';
  }

  @override
  String get authOr => 'أو';

  @override
  String get authGoogle => 'المتابعة باستخدام Google';

  @override
  String get authDemoTitle => 'حسابات تجريبية · كلمة المرور demo1234';

  @override
  String get authUse => 'استخدم';

  @override
  String get authShowPassword => 'إظهار كلمة المرور';

  @override
  String get authHidePassword => 'إخفاء كلمة المرور';

  @override
  String get authNoAccount => 'جديد في سيارتي؟ أنشئ حسابًا';

  @override
  String get authHaveAccount => 'لديك حساب؟ سجّل الدخول';

  @override
  String get roleTitle => 'كيف ستستخدم سيارتي؟';

  @override
  String get roleOwnerTitle => 'أملك سيارة';

  @override
  String get roleOwnerBody => 'تابع الصيانة واستلم التذكيرات واعرف مصاريفك.';

  @override
  String get roleWorkshopTitle => 'أدير ورشة';

  @override
  String get roleWorkshopBody =>
      'امسح رموز الزبائن وأضف سجلات الصيانة واعرف من اقترب موعده.';

  @override
  String get roleNote => 'يتحقق المشرف من الورش قبل أن تظهر للزبائن.';

  @override
  String get garageTitle => 'الكراج';

  @override
  String garageHello(String name) {
    return 'أهلًا، $name';
  }

  @override
  String get garageEstimated => 'العداد التقديري';

  @override
  String get garageNextOil => 'تغيير الزيت القادم';

  @override
  String get garageInsurance => 'التأمين';

  @override
  String get garageRegistration => 'الترخيص';

  @override
  String get garageEmptyTitle => 'لا توجد سيارات بعد';

  @override
  String get garageEmptyBody => 'أضف سيارتك لتبدأ بمتابعة الصيانة والتذكيرات.';

  @override
  String get garageAddFirst => 'أضف سيارتك الأولى';

  @override
  String get garageAddCar => 'إضافة سيارة';

  @override
  String get garageNoOil => 'لم يُسجَّل تغيير زيت بعد';

  @override
  String get docExpired => 'منتهٍ';

  @override
  String docInDays(String days) {
    return 'بعد $days يوم';
  }

  @override
  String get levelOnTrack => 'في الموعد';

  @override
  String get levelDueSoon => 'قريبًا';

  @override
  String get levelOverdue => 'متأخر';

  @override
  String leftBoth(String km, String days) {
    return 'متبقٍ $km كم أو $days يوم';
  }

  @override
  String leftKmPast(String km) {
    return 'تجاوز الموعد بـ $km كم';
  }

  @override
  String leftDaysPast(String days) {
    return 'متأخر $days يوم';
  }

  @override
  String leftDays(String days) {
    return 'متبقٍ $days يوم';
  }

  @override
  String get addCarTitle => 'إضافة سيارة';

  @override
  String get carMake => 'الشركة المصنّعة';

  @override
  String get carModel => 'الطراز';

  @override
  String get carYear => 'سنة الصنع';

  @override
  String get carPlate => 'رقم اللوحة';

  @override
  String get carOdometer => 'قراءة العداد الحالية (كم)';

  @override
  String get carAvgKm => 'متوسط الكيلومترات يوميًا';

  @override
  String get carAvgHint => 'يُستخدم لتقدير العداد بين التحديثات';

  @override
  String get carOilType => 'نوع الزيت';

  @override
  String get oilMineral => 'معدني';

  @override
  String get oilSemiSynthetic => 'نصف صناعي';

  @override
  String get oilSynthetic => 'صناعي';

  @override
  String get carInsuranceExpiry => 'انتهاء التأمين';

  @override
  String get carRegistrationExpiry => 'انتهاء الترخيص';

  @override
  String get carSaved => 'تمت إضافة السيارة';

  @override
  String get carExample => 'قيم مثال، غيّرها كما تريد';

  @override
  String get makeOther => 'أخرى';

  @override
  String get pickDate => 'اختر تاريخًا';

  @override
  String get carUpdate => 'تحديث';

  @override
  String get carUpdateTitle => 'تحديث العداد';

  @override
  String get carNewKm => 'قراءة العداد الجديدة (كم)';

  @override
  String carLastRecord(String km, String date) {
    return 'آخر قراءة $km كم · $date';
  }

  @override
  String get carNextServices => 'الصيانات القادمة';

  @override
  String get carAddService => 'إضافة صيانة';

  @override
  String get carShowQr => 'عرض QR';

  @override
  String get carHistory => 'سجل الصيانة';

  @override
  String get carByYou => 'أضفتها أنت';

  @override
  String carByWorkshop(String name) {
    return 'أضافتها $name';
  }

  @override
  String get carHistoryEmpty => 'لا توجد صيانات بعد. أضف أول صيانة.';

  @override
  String get carOdometerSaved => 'تم تحديث العداد';

  @override
  String carExpiresIn(String days) {
    return 'ينتهي بعد $days يوم';
  }

  @override
  String carExpiredAgo(String days) {
    return 'انتهى منذ $days يوم';
  }

  @override
  String get carNotFound => 'هذه السيارة لم تعد موجودة.';

  @override
  String get serviceOil => 'تغيير الزيت';

  @override
  String get serviceOilFilter => 'فلتر الزيت';

  @override
  String get serviceAirFilter => 'فلتر الهواء';

  @override
  String get serviceTires => 'الإطارات';

  @override
  String get serviceBrakes => 'الفرامل';

  @override
  String get serviceBattery => 'البطارية';

  @override
  String get serviceOther => 'أخرى';

  @override
  String get addServiceTitle => 'إضافة صيانة';

  @override
  String addServiceForCar(String car) {
    return 'لسيارتك $car';
  }

  @override
  String addServiceWorkshopFor(String owner, String car) {
    return 'إضافة إلى $car الخاصة بـ$owner';
  }

  @override
  String get serviceType => 'نوع الصيانة';

  @override
  String get serviceKm => 'العداد (كم)';

  @override
  String get serviceDate => 'التاريخ';

  @override
  String get serviceCost => 'التكلفة (د.ل)';

  @override
  String get serviceNotes => 'ملاحظات';

  @override
  String get serviceNotesHint => 'مثال: 5W-30، 4 لترات';

  @override
  String get nextDueTitle => 'الموعد القادم';

  @override
  String nextDueBoth(String km, String date) {
    return 'عند $km كم أو بتاريخ $date، أيهما يأتي أولًا.';
  }

  @override
  String nextDueDate(String date) {
    return 'بتاريخ $date.';
  }

  @override
  String ruleOil(String km, String months, String oil) {
    return 'القاعدة: كل $km كم أو $months أشهر (زيت $oil).';
  }

  @override
  String ruleGeneric(String km, String months) {
    return 'القاعدة: كل $km كم أو $months أشهر.';
  }

  @override
  String ruleTime(String months) {
    return 'القاعدة: كل $months شهرًا.';
  }

  @override
  String get ruleNone => 'هذا النوع ليست له فترة ثابتة، لذلك لا يُضبط تذكير.';

  @override
  String get serviceSaved => 'تم حفظ الصيانة';

  @override
  String workshopSaved(String owner) {
    return 'تمت إضافة السجل. سيصل إشعار إلى $owner.';
  }

  @override
  String workshopSeeOwner(String owner) {
    return 'شاهده كـ$owner';
  }

  @override
  String get qrTitle => 'اعرضه على الورشة';

  @override
  String get qrCreating => 'جارٍ إنشاء رمز آمن…';

  @override
  String get qrBody =>
      'يمسح الميكانيكي هذا الرمز لإضافة الصيانة إلى سيارتك. يعمل مرة واحدة وتنتهي صلاحيته خلال 10 دقائق.';

  @override
  String get qrManual => 'الرمز اليدوي';

  @override
  String get qrExpiresIn => 'ينتهي خلال';

  @override
  String get qrExpired => 'انتهت صلاحية هذا الرمز';

  @override
  String get qrNew => 'إنشاء رمز جديد';

  @override
  String get qrContinueWorkshop => 'المتابعة كورشة (تجريبي)';

  @override
  String get workshopScan => 'مسح رمز الزبون';

  @override
  String get workshopPoint => 'وجّه الكاميرا نحو رمز الزبون';

  @override
  String get workshopToday => 'المضافة اليوم';

  @override
  String get workshopTodayEmpty => 'لم يُضف شيء اليوم بعد.';

  @override
  String get workshopCustomers => 'الزبائن';

  @override
  String get workshopFilterAll => 'الكل';

  @override
  String get workshopFilterSoon => 'قريبًا';

  @override
  String get workshopCustomersEmpty => 'لا يوجد زبائن في هذه القائمة.';

  @override
  String get workshopCall => 'اتصال';

  @override
  String workshopCalling(String name) {
    return 'جارٍ الاتصال بـ$name… (تجريبي)';
  }

  @override
  String workshopLastVisit(String date) {
    return 'آخر زيارة $date';
  }

  @override
  String get workshopSimulate => 'محاكاة المسح';

  @override
  String get workshopManualHint => 'أو اكتب الرمز، مثل K7P-29Q';

  @override
  String get workshopCheck => 'تحقق';

  @override
  String get workshopChecking => 'جارٍ التحقق من الرمز…';

  @override
  String get workshopCodeOk => 'تم قبول الرمز';

  @override
  String get workshopOwner => 'المالك';

  @override
  String get workshopVerified => 'ورشة موثّقة';

  @override
  String get workshopUnverified => 'بانتظار التوثيق';

  @override
  String get remindersTitle => 'التذكيرات';

  @override
  String get remindersOverdue => 'متأخرة';

  @override
  String get remindersSoon => 'قريبة';

  @override
  String get remindersUpcoming => 'لاحقًا';

  @override
  String get remindersDone => 'تم';

  @override
  String get remindersSnooze => 'تأجيل 7 أيام';

  @override
  String get remindersSnoozed => 'تم التأجيل 7 أيام';

  @override
  String get remindersNote =>
      'مجدولة على الهاتف، لذلك تعمل التذكيرات حتى بدون إنترنت.';

  @override
  String get remindersEmpty => 'لا شيء مستحق. كل شيء على ما يرام.';

  @override
  String get reminderInsurance => 'تجديد التأمين';

  @override
  String get reminderRegistration => 'تجديد الترخيص';

  @override
  String get reportsTitle => 'التقارير';

  @override
  String get reportsAllCars => 'كل السيارات';

  @override
  String get reportsSixMonths => '6 أشهر';

  @override
  String get reportsTwelveMonths => '12 شهرًا';

  @override
  String get reportsTotal => 'إجمالي المصروف';

  @override
  String get reportsCount => 'الصيانات';

  @override
  String get reportsPerKm => 'لكل كم';

  @override
  String get reportsMonthly => 'المصروف الشهري (د.ل)';

  @override
  String reportsPeak(String month, String amount) {
    return 'الأعلى: $month، $amount';
  }

  @override
  String get reportsByCategory => 'حسب النوع';

  @override
  String get reportsExport => 'تصدير PDF';

  @override
  String get reportsExporting => 'جارٍ تجهيز ملف PDF…';

  @override
  String get reportsExported => 'تقرير PDF جاهز (تجريبي)';

  @override
  String get reportsEmpty => 'لا توجد مصاريف في هذه الفترة.';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get profileRoleOwner => 'صاحب سيارة';

  @override
  String get profileRoleWorkshop => 'ورشة';

  @override
  String get profilePrefs => 'التفضيلات';

  @override
  String get profileLanguage => 'اللغة';

  @override
  String get profileTheme => 'المظهر';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get profileLead => 'ذكّرني قبل';

  @override
  String profileLeadDays(String days) {
    return '$days أيام';
  }

  @override
  String get profileNotifications => 'الإشعارات';

  @override
  String get notifyService => 'تذكيرات الصيانة';

  @override
  String get notifyInsurance => 'التأمين';

  @override
  String get notifyRegistration => 'الترخيص';

  @override
  String get notifyOdometer => 'تذكير أسبوعي بتحديث العداد';

  @override
  String get profilePrivacy => 'الخصوصية';

  @override
  String get profileExport => 'تصدير بياناتي';

  @override
  String get profileExportTitle => 'بياناتك (JSON)';

  @override
  String get profileDelete => 'حذف الحساب';

  @override
  String get profileDeleteQuestion =>
      'حذف حسابك وكل السيارات والصيانات؟ لا يمكن التراجع عن ذلك.';

  @override
  String get profileDeleted => 'تم حذف الحساب';

  @override
  String get profileSignOut => 'تسجيل الخروج';

  @override
  String get profileSaved => 'تم حفظ الإعدادات';
}
