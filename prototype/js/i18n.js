/* Translations (the Flutter app keeps these in ARB files) and the screen guide shown beside the phone. */
window.Sayarti = window.Sayarti || {};
(function (S) {
  'use strict';

  const STR = {
    en: {
      'top.subtitle': 'Interactive prototype', 'top.back': 'Previous', 'top.next': 'Next', 'top.reset': 'Reset data',
      'theme.auto': 'Auto', 'theme.light': 'Light', 'theme.dark': 'Dark',
      'tour.step': 'Screen {n} of {total}', 'toast.reset': 'Demo data restored',
      'toast.as': 'Signed in as {name} (demo)', 'toast.demoGone': 'This demo account was deleted. Use Reset data.',

      'guide.try': 'Try this', 'guide.points': 'On this screen', 'guide.data': 'Data and states', 'guide.maps': 'In the proposal',
      'guide.spots': 'Show numbered markers on the phone', 'guide.all': 'All screens', 'guide.accounts': 'Demo accounts',
      'guide.asOwner': 'Salem · car owner', 'guide.asWorkshop': 'Hamza · workshop',
      'guide.layers': 'Built in the same layers as the app: domain.js holds the rules, data.js the mock API, cache and repository, screens.js the UI.',

      'net.title': 'Network and data',
      'net.intro': 'A light backend runs in this browser: a mock API that saves users, cars and services in localStorage. Every request shows up in the log, so you can watch cache hits, retries and offline queueing.',
      'net.connection': 'Connection', 'net.online': 'Online', 'net.offline': 'Offline',
      'net.fail': 'Fail the next request', 'net.failHint': 'The repository retries automatically with backoff.',
      'net.latency': 'Latency', 'net.queue': 'Waiting to sync: {n}', 'net.log': 'Request log', 'net.clear': 'Clear',
      'net.empty': 'No requests yet. Use the app and they appear here.', 'net.db': 'Inspect the mock database',
      'net.dbCounts': '{u} users · {c} cars · {s} services', 'net.synced': 'Offline changes synced: {n}',
      'net.rejected': 'Offline changes rejected by the server: {n}',
      'log.cache': 'cache', 'log.network': 'network', 'log.queued': 'queued', 'log.sync': 'sync', 'log.retry': 'retry {n}/3 in {ms} ms',

      'app.name': 'Sayarti', 'skip': 'Skip',
      'st.offlineBanner': 'Offline · showing saved data', 'st.pending': 'Waiting to sync', 'st.retry': 'Retry',
      'st.loadMore': 'Load more', 'st.undo': 'Undo', 'st.cancel': 'Cancel', 'st.save': 'Save', 'st.continue': 'Continue',
      'st.back': 'Back', 'st.km': 'km', 'st.lyd': 'LYD', 'st.close': 'Close', 'st.undone': 'Removed',
      'tab.garage': 'Garage', 'tab.reminders': 'Reminders', 'tab.reports': 'Reports', 'tab.profile': 'Profile',

      'err.network': 'You are offline. Check your connection and try again.',
      'err.server': 'The server did not respond. Try again in a moment.',
      'err.auth': 'Wrong email or password.', 'err.exists': 'An account with this email already exists.',
      'err.permission': 'You do not have access to this.', 'err.notFound': 'Not found.',
      'err.expired': 'This code has expired. Ask the customer to show a new one.',
      'err.used': 'This code was already used.', 'err.noToken': 'No active code. Open Show QR on the owner\'s car first.',
      'err.badCode': 'This code is not valid. Check it and try again.',
      'err.kmLower': 'Cannot be lower than the last record ({km} km).', 'err.required': 'Required',
      'err.email': 'Enter a valid email', 'err.password': 'At least 8 characters', 'err.year': 'Between 1980 and {y}',
      'err.future': 'Cannot be in the future', 'err.positive': 'Enter a positive number', 'err.unknown': 'Something went wrong. Try again.',

      'splash.tag': 'Your car\'s service history, always with you',
      'ob.1t': 'Every service in one place', 'ob.1d': 'Log oil changes, filters, tires and brakes with the kilometres, date and cost.',
      'ob.2t': 'Reminders before it is late', 'ob.2d': 'Sayarti estimates the distance you drive and reminds you before the next service, insurance or registration renewal.',
      'ob.3t': 'Your workshop logs it for you', 'ob.3d': 'Show a QR code at the workshop and the mechanic adds the record in seconds.',
      'ob.next': 'Next', 'ob.start': 'Get started',

      'auth.signin': 'Sign in', 'auth.signup': 'Create account', 'auth.welcome': 'Welcome back', 'auth.join': 'Create your account',
      'auth.name': 'Full name', 'auth.email': 'Email', 'auth.password': 'Password', 'auth.forgot': 'Forgot password?',
      'auth.resetSent': 'Reset link sent to {email} (simulated)', 'auth.or': 'or', 'auth.google': 'Continue with Google',
      'auth.demo': 'Demo accounts · password demo1234', 'auth.use': 'Use', 'auth.show': 'Show password',

      'role.title': 'How will you use Sayarti?', 'role.ownerT': 'I own a car', 'role.ownerD': 'Track services, get reminders, see what you spend.',
      'role.wsT': 'I run a workshop', 'role.wsD': 'Scan customers\' codes, add service records, see who is due.',
      'role.note': 'Workshops are verified by the admin before customers can see them.',

      'g.title': 'My Garage', 'g.hello': 'Hello, {name}', 'g.estimated': 'Estimated odometer', 'g.nextOil': 'Next oil change',
      'g.insurance': 'Insurance', 'g.registration': 'Registration', 'g.emptyT': 'No cars yet',
      'g.emptyD': 'Add your car to start tracking its services and reminders.', 'g.addFirst': 'Add your first car', 'g.add': 'Add car',
      'g.noService': 'No oil change recorded yet', 'g.expired': 'expired', 'g.inDays': 'in {n} days',
      'lvl.ok': 'On track', 'lvl.soon': 'Due soon', 'lvl.overdue': 'Overdue',
      'left.both': '{km} km or {d} days left', 'left.kmPast': '{km} km past due', 'left.dayPast': '{d} days past due', 'left.days': '{d} days left',

      'ac.title': 'Add a car', 'ac.make': 'Make', 'ac.model': 'Model', 'ac.year': 'Year', 'ac.plate': 'Plate number',
      'ac.odo': 'Current odometer (km)', 'ac.avg': 'Average km per day', 'ac.avgHint': 'Used to estimate the odometer between updates',
      'ac.oil': 'Oil type', 'oil.mineral': 'Mineral', 'oil.semi': 'Semi-synthetic', 'oil.synthetic': 'Synthetic',
      'ac.ins': 'Insurance expires', 'ac.reg': 'Registration expires', 'ac.saved': 'Car added',
      'ac.queued': 'Saved offline · it will sync when you are back online', 'ac.example': 'Example values, change them freely',
      'make.other': 'Other',

      'cd.update': 'Update', 'cd.newKm': 'New odometer reading (km)', 'cd.lastRecord': 'Last record {km} km · {date}',
      'cd.next': 'Next services', 'cd.addService': 'Add service', 'cd.showQr': 'Show QR', 'cd.history': 'Service history',
      'cd.byYou': 'Added by you', 'cd.byWs': 'Added by {name}', 'cd.histEmpty': 'No services yet. Add the first one.',
      'cd.odoSaved': 'Odometer updated', 'cd.renewed': 'Marked as renewed until {date}',

      'svc.oil': 'Oil change', 'svc.oilFilter': 'Oil filter', 'svc.airFilter': 'Air filter', 'svc.tires': 'Tires',
      'svc.brakes': 'Brakes', 'svc.battery': 'Battery', 'svc.other': 'Other',

      'as.title': 'Add a service', 'as.forCar': 'For your {car}', 'as.wsFor': 'Adding to {owner}\'s {car}',
      'as.type': 'Service type', 'as.km': 'Odometer (km)', 'as.date': 'Date', 'as.cost': 'Cost (LYD)', 'as.notes': 'Notes',
      'as.notesPh': 'e.g. 5W-30, 4 litres', 'as.nextT': 'Next due', 'as.nextBody': 'At {km} km or on {date}, whichever comes first.',
      'as.nextDate': 'On {date}.', 'as.rule': 'Rule: every {kmI} km or {m} months ({oil} oil).',
      'as.ruleGeneric': 'Rule: every {kmI} km or {m} months.', 'as.ruleTime': 'Rule: every {m} months.',
      'as.noRule': 'This type has no fixed interval, so no reminder is set.', 'as.saved': 'Service saved',
      'as.queued': 'Saved offline · it will sync when you are back online',
      'as.wsSaved': 'Record added. {owner} gets a notification.', 'as.seeOwner': 'See it on {owner}\'s phone',

      'qr.title': 'Show to the workshop', 'qr.creating': 'Creating a secure code…',
      'qr.body': 'The mechanic scans this code to add the service to your car. It works once and expires in 10 minutes.',
      'qr.manual': 'Manual code', 'qr.expires': 'Expires in', 'qr.expired': 'This code has expired', 'qr.new': 'Create a new code',
      'qr.continueWs': 'Continue as the workshop', 'qr.proto': 'Prototype image: not a scannable QR',

      'ws.scan': 'Scan customer QR', 'ws.point': 'Point the camera at the customer\'s code', 'ws.todayT': 'Added today',
      'ws.todayEmpty': 'Nothing added yet today.', 'ws.customers': 'Customers', 'ws.custAll': 'All', 'ws.custSoon': 'Due soon',
      'ws.custEmpty': 'No customers in this list.', 'ws.call': 'Call', 'ws.calling': 'Calling {name}… (simulated)',
      'ws.last': 'Last visit {date}', 'ws.scanTitle': 'Scan customer QR', 'ws.simulate': 'Simulate scan',
      'ws.manualPh': 'Or type the code, e.g. K7P-29Q', 'ws.check': 'Check', 'ws.checking': 'Checking the code…',
      'ws.ok': 'Code accepted', 'ws.owner': 'Owner', 'ws.verified': 'Verified workshop',

      'r.title': 'Reminders', 'r.overdue': 'Overdue', 'r.soon': 'Due soon', 'r.upcoming': 'Upcoming', 'r.done': 'Mark done',
      'r.snooze': 'Snooze 7 days', 'r.snoozed': 'Snoozed for 7 days', 'r.preview': 'Preview',
      'r.note': 'Scheduled on this phone, so reminders fire even without internet.', 'r.empty': 'Nothing is due. You are all set.',
      'r.ins': 'Insurance renewal', 'r.reg': 'Registration renewal', 'r.expiresIn': 'expires in {d} days', 'r.expiredAgo': 'expired {d} days ago',
      'push.wsT': 'Service recorded', 'push.wsB': '{type} at {km} km by {ws}', 'push.now': 'now',

      'rp.title': 'Reports', 'rp.all': 'All cars', 'rp.6': '6 months', 'rp.12': '12 months', 'rp.total': 'Total spent',
      'rp.count': 'Services', 'rp.perKm': 'Per km', 'rp.monthly': 'Spending per month (LYD)', 'rp.peak': 'Highest: {month}, {amount}',
      'rp.byCat': 'By category', 'rp.export': 'Export PDF', 'rp.exporting': 'Preparing the PDF…',
      'rp.exported': 'PDF report ready (simulated in the prototype)', 'rp.empty': 'No spending in this period.',

      'pf.title': 'Profile', 'pf.roleOwner': 'Car owner', 'pf.roleWs': 'Workshop', 'pf.prefs': 'Preferences', 'pf.language': 'Language',
      'pf.theme': 'Theme', 'pf.lead': 'Remind me before', 'pf.leadDays': '{n} days', 'pf.notif': 'Notifications',
      'pf.nService': 'Service reminders', 'pf.nIns': 'Insurance', 'pf.nReg': 'Registration', 'pf.nOdo': 'Weekly odometer prompt',
      'pf.privacy': 'Privacy', 'pf.export': 'Export my data', 'pf.delete': 'Delete account',
      'pf.deleteQ': 'Delete your account and all its cars and services? This cannot be undone.', 'pf.deleteYes': 'Delete',
      'pf.deleted': 'Account deleted', 'pf.signout': 'Sign out', 'pf.saved': 'Settings saved', 'pf.exportT': 'Your data (JSON)'
    },

    ar: {
      'top.subtitle': 'نموذج أولي تفاعلي', 'top.back': 'السابق', 'top.next': 'التالي', 'top.reset': 'إعادة البيانات',
      'theme.auto': 'تلقائي', 'theme.light': 'فاتح', 'theme.dark': 'داكن',
      'tour.step': 'الشاشة {n} من {total}', 'toast.reset': 'تمت استعادة بيانات العرض',
      'toast.as': 'تم الدخول باسم {name} (تجريبي)', 'toast.demoGone': 'تم حذف هذا الحساب التجريبي. استخدم «إعادة البيانات».',

      'guide.try': 'جرّب', 'guide.points': 'عناصر الشاشة', 'guide.data': 'البيانات والحالات', 'guide.maps': 'في المقترح',
      'guide.spots': 'إظهار العلامات المرقّمة على الهاتف', 'guide.all': 'كل الشاشات', 'guide.accounts': 'حسابات تجريبية',
      'guide.asOwner': 'سالم · صاحب سيارة', 'guide.asWorkshop': 'حمزة · ورشة',
      'guide.layers': 'مبني بنفس طبقات التطبيق: domain.js للقواعد، وdata.js لواجهة API الوهمية والتخزين المؤقت والمستودع، وscreens.js للواجهة.',

      'net.title': 'الشبكة والبيانات',
      'net.intro': 'يعمل خادم خفيف داخل هذا المتصفح: واجهة API وهمية تحفظ المستخدمين والسيارات والصيانات في localStorage. كل طلب يظهر في السجل، فترى القراءة من الذاكرة المؤقتة وإعادة المحاولة والحفظ دون اتصال.',
      'net.connection': 'الاتصال', 'net.online': 'متصل', 'net.offline': 'غير متصل',
      'net.fail': 'إفشال الطلب التالي', 'net.failHint': 'المستودع يعيد المحاولة تلقائيًا مع تأخير متزايد.',
      'net.latency': 'زمن الاستجابة', 'net.queue': 'بانتظار المزامنة: {n}', 'net.log': 'سجل الطلبات', 'net.clear': 'مسح',
      'net.empty': 'لا توجد طلبات بعد. استخدم التطبيق وستظهر هنا.', 'net.db': 'عرض قاعدة البيانات الوهمية',
      'net.dbCounts': '{u} مستخدمين · {c} سيارات · {s} صيانات', 'net.synced': 'تمت مزامنة التغييرات المحفوظة دون اتصال: {n}',
      'net.rejected': 'تغييرات رفضها الخادم: {n}',
      'log.cache': 'ذاكرة', 'log.network': 'شبكة', 'log.queued': 'انتظار', 'log.sync': 'مزامنة', 'log.retry': 'إعادة {n}/3 بعد {ms} م.ث',

      'app.name': 'سيارتي', 'skip': 'تخطي',
      'st.offlineBanner': 'غير متصل · تُعرض البيانات المحفوظة', 'st.pending': 'بانتظار المزامنة', 'st.retry': 'إعادة المحاولة',
      'st.loadMore': 'تحميل المزيد', 'st.undo': 'تراجع', 'st.cancel': 'إلغاء', 'st.save': 'حفظ', 'st.continue': 'متابعة',
      'st.back': 'رجوع', 'st.km': 'كم', 'st.lyd': 'د.ل', 'st.close': 'إغلاق', 'st.undone': 'تم الحذف',
      'tab.garage': 'الكراج', 'tab.reminders': 'التذكيرات', 'tab.reports': 'التقارير', 'tab.profile': 'الملف',

      'err.network': 'أنت غير متصل. تحقق من الاتصال وحاول مرة أخرى.',
      'err.server': 'الخادم لم يستجب. حاول بعد لحظات.',
      'err.auth': 'البريد الإلكتروني أو كلمة المرور غير صحيحة.', 'err.exists': 'يوجد حساب بهذا البريد الإلكتروني.',
      'err.permission': 'ليست لديك صلاحية للوصول إلى هذا.', 'err.notFound': 'غير موجود.',
      'err.expired': 'انتهت صلاحية هذا الرمز. اطلب من الزبون عرض رمز جديد.',
      'err.used': 'تم استخدام هذا الرمز من قبل.', 'err.noToken': 'لا يوجد رمز فعّال. افتح «عرض QR» في سيارة المالك أولًا.',
      'err.badCode': 'هذا الرمز غير صحيح. تحقق منه وحاول مرة أخرى.',
      'err.kmLower': 'لا يمكن أن تكون أقل من آخر قراءة ({km} كم).', 'err.required': 'مطلوب',
      'err.email': 'أدخل بريدًا إلكترونيًا صحيحًا', 'err.password': '8 أحرف على الأقل', 'err.year': 'بين 1980 و{y}',
      'err.future': 'لا يمكن أن يكون في المستقبل', 'err.positive': 'أدخل رقمًا موجبًا', 'err.unknown': 'حدث خطأ ما. حاول مرة أخرى.',

      'splash.tag': 'سجل صيانة سيارتك، معك دائمًا',
      'ob.1t': 'كل الصيانات في مكان واحد', 'ob.1d': 'سجّل تغيير الزيت والفلاتر والإطارات والفرامل مع قراءة العداد والتاريخ والتكلفة.',
      'ob.2t': 'تذكير قبل فوات الأوان', 'ob.2d': 'يقدّر التطبيق المسافة التي تقطعها ويذكّرك قبل موعد الصيانة أو تجديد التأمين أو الترخيص.',
      'ob.3t': 'الورشة تسجّلها عنك', 'ob.3d': 'اعرض رمز QR في الورشة ويضيف الميكانيكي السجل في ثوانٍ.',
      'ob.next': 'التالي', 'ob.start': 'ابدأ',

      'auth.signin': 'تسجيل الدخول', 'auth.signup': 'إنشاء حساب', 'auth.welcome': 'مرحبًا بعودتك', 'auth.join': 'أنشئ حسابك',
      'auth.name': 'الاسم الكامل', 'auth.email': 'البريد الإلكتروني', 'auth.password': 'كلمة المرور', 'auth.forgot': 'نسيت كلمة المرور؟',
      'auth.resetSent': 'تم إرسال رابط الاستعادة إلى {email} (محاكاة)', 'auth.or': 'أو', 'auth.google': 'المتابعة باستخدام Google',
      'auth.demo': 'حسابات تجريبية · كلمة المرور demo1234', 'auth.use': 'استخدم', 'auth.show': 'إظهار كلمة المرور',

      'role.title': 'كيف ستستخدم سيارتي؟', 'role.ownerT': 'أملك سيارة', 'role.ownerD': 'تابع الصيانة واستلم التذكيرات واعرف مصاريفك.',
      'role.wsT': 'أدير ورشة', 'role.wsD': 'امسح رموز الزبائن وأضف سجلات الصيانة واعرف من اقترب موعده.',
      'role.note': 'يتحقق المشرف من الورش قبل أن تظهر للزبائن.',

      'g.title': 'الكراج', 'g.hello': 'أهلًا، {name}', 'g.estimated': 'العداد التقديري', 'g.nextOil': 'تغيير الزيت القادم',
      'g.insurance': 'التأمين', 'g.registration': 'الترخيص', 'g.emptyT': 'لا توجد سيارات بعد',
      'g.emptyD': 'أضف سيارتك لتبدأ بمتابعة الصيانة والتذكيرات.', 'g.addFirst': 'أضف سيارتك الأولى', 'g.add': 'إضافة سيارة',
      'g.noService': 'لم يُسجَّل تغيير زيت بعد', 'g.expired': 'منتهٍ', 'g.inDays': 'بعد {n} يوم',
      'lvl.ok': 'في الموعد', 'lvl.soon': 'قريبًا', 'lvl.overdue': 'متأخر',
      'left.both': 'متبقٍ {km} كم أو {d} يوم', 'left.kmPast': 'تجاوز الموعد بـ {km} كم', 'left.dayPast': 'متأخر {d} يوم', 'left.days': 'متبقٍ {d} يوم',

      'ac.title': 'إضافة سيارة', 'ac.make': 'الشركة المصنّعة', 'ac.model': 'الطراز', 'ac.year': 'سنة الصنع', 'ac.plate': 'رقم اللوحة',
      'ac.odo': 'قراءة العداد الحالية (كم)', 'ac.avg': 'متوسط الكيلومترات يوميًا', 'ac.avgHint': 'يُستخدم لتقدير العداد بين التحديثات',
      'ac.oil': 'نوع الزيت', 'oil.mineral': 'معدني', 'oil.semi': 'نصف صناعي', 'oil.synthetic': 'صناعي',
      'ac.ins': 'انتهاء التأمين', 'ac.reg': 'انتهاء الترخيص', 'ac.saved': 'تمت إضافة السيارة',
      'ac.queued': 'حُفظت دون اتصال · ستتم المزامنة عند عودة الاتصال', 'ac.example': 'قيم مثال، غيّرها كما تريد',
      'make.other': 'أخرى',

      'cd.update': 'تحديث', 'cd.newKm': 'قراءة العداد الجديدة (كم)', 'cd.lastRecord': 'آخر قراءة {km} كم · {date}',
      'cd.next': 'الصيانات القادمة', 'cd.addService': 'إضافة صيانة', 'cd.showQr': 'عرض QR', 'cd.history': 'سجل الصيانة',
      'cd.byYou': 'أضفتها أنت', 'cd.byWs': 'أضافتها {name}', 'cd.histEmpty': 'لا توجد صيانات بعد. أضف أول صيانة.',
      'cd.odoSaved': 'تم تحديث العداد', 'cd.renewed': 'تم التجديد حتى {date}',

      'svc.oil': 'تغيير الزيت', 'svc.oilFilter': 'فلتر الزيت', 'svc.airFilter': 'فلتر الهواء', 'svc.tires': 'الإطارات',
      'svc.brakes': 'الفرامل', 'svc.battery': 'البطارية', 'svc.other': 'أخرى',

      'as.title': 'إضافة صيانة', 'as.forCar': 'لسيارتك {car}', 'as.wsFor': 'إضافة إلى {car} الخاصة بـ{owner}',
      'as.type': 'نوع الصيانة', 'as.km': 'العداد (كم)', 'as.date': 'التاريخ', 'as.cost': 'التكلفة (د.ل)', 'as.notes': 'ملاحظات',
      'as.notesPh': 'مثال: 5W-30، 4 لترات', 'as.nextT': 'الموعد القادم', 'as.nextBody': 'عند {km} كم أو بتاريخ {date}، أيهما يأتي أولًا.',
      'as.nextDate': 'بتاريخ {date}.', 'as.rule': 'القاعدة: كل {kmI} كم أو {m} أشهر (زيت {oil}).',
      'as.ruleGeneric': 'القاعدة: كل {kmI} كم أو {m} أشهر.', 'as.ruleTime': 'القاعدة: كل {m} شهرًا.',
      'as.noRule': 'هذا النوع ليست له فترة ثابتة، لذلك لا يُضبط تذكير.', 'as.saved': 'تم حفظ الصيانة',
      'as.queued': 'حُفظت دون اتصال · ستتم المزامنة عند عودة الاتصال',
      'as.wsSaved': 'تمت إضافة السجل. سيصل إشعار إلى {owner}.', 'as.seeOwner': 'شاهده في هاتف {owner}',

      'qr.title': 'اعرضه على الورشة', 'qr.creating': 'جارٍ إنشاء رمز آمن…',
      'qr.body': 'يمسح الميكانيكي هذا الرمز لإضافة الصيانة إلى سيارتك. يعمل مرة واحدة وتنتهي صلاحيته خلال 10 دقائق.',
      'qr.manual': 'الرمز اليدوي', 'qr.expires': 'ينتهي خلال', 'qr.expired': 'انتهت صلاحية هذا الرمز', 'qr.new': 'إنشاء رمز جديد',
      'qr.continueWs': 'المتابعة كورشة', 'qr.proto': 'صورة للعرض فقط: ليست رمز QR حقيقيًا',

      'ws.scan': 'مسح رمز الزبون', 'ws.point': 'وجّه الكاميرا نحو رمز الزبون', 'ws.todayT': 'المضافة اليوم',
      'ws.todayEmpty': 'لم يُضف شيء اليوم بعد.', 'ws.customers': 'الزبائن', 'ws.custAll': 'الكل', 'ws.custSoon': 'قريبًا',
      'ws.custEmpty': 'لا يوجد زبائن في هذه القائمة.', 'ws.call': 'اتصال', 'ws.calling': 'جارٍ الاتصال بـ{name}… (محاكاة)',
      'ws.last': 'آخر زيارة {date}', 'ws.scanTitle': 'مسح رمز الزبون', 'ws.simulate': 'محاكاة المسح',
      'ws.manualPh': 'أو اكتب الرمز، مثل K7P-29Q', 'ws.check': 'تحقق', 'ws.checking': 'جارٍ التحقق من الرمز…',
      'ws.ok': 'تم قبول الرمز', 'ws.owner': 'المالك', 'ws.verified': 'ورشة موثّقة',

      'r.title': 'التذكيرات', 'r.overdue': 'متأخرة', 'r.soon': 'قريبة', 'r.upcoming': 'لاحقًا', 'r.done': 'تم',
      'r.snooze': 'تأجيل 7 أيام', 'r.snoozed': 'تم التأجيل 7 أيام', 'r.preview': 'معاينة',
      'r.note': 'مجدولة على الهاتف، لذلك تعمل التذكيرات حتى بدون إنترنت.', 'r.empty': 'لا شيء مستحق. كل شيء على ما يرام.',
      'r.ins': 'تجديد التأمين', 'r.reg': 'تجديد الترخيص', 'r.expiresIn': 'ينتهي بعد {d} يوم', 'r.expiredAgo': 'انتهى منذ {d} يوم',
      'push.wsT': 'تم تسجيل صيانة', 'push.wsB': '{type} عند {km} كم بواسطة {ws}', 'push.now': 'الآن',

      'rp.title': 'التقارير', 'rp.all': 'كل السيارات', 'rp.6': '6 أشهر', 'rp.12': '12 شهرًا', 'rp.total': 'إجمالي المصروف',
      'rp.count': 'الصيانات', 'rp.perKm': 'لكل كم', 'rp.monthly': 'المصروف الشهري (د.ل)', 'rp.peak': 'الأعلى: {month}، {amount}',
      'rp.byCat': 'حسب النوع', 'rp.export': 'تصدير PDF', 'rp.exporting': 'جارٍ تجهيز ملف PDF…',
      'rp.exported': 'تقرير PDF جاهز (محاكاة في النموذج)', 'rp.empty': 'لا توجد مصاريف في هذه الفترة.',

      'pf.title': 'الملف الشخصي', 'pf.roleOwner': 'صاحب سيارة', 'pf.roleWs': 'ورشة', 'pf.prefs': 'التفضيلات', 'pf.language': 'اللغة',
      'pf.theme': 'المظهر', 'pf.lead': 'ذكّرني قبل', 'pf.leadDays': '{n} أيام', 'pf.notif': 'الإشعارات',
      'pf.nService': 'تذكيرات الصيانة', 'pf.nIns': 'التأمين', 'pf.nReg': 'الترخيص', 'pf.nOdo': 'تذكير أسبوعي بتحديث العداد',
      'pf.privacy': 'الخصوصية', 'pf.export': 'تصدير بياناتي', 'pf.delete': 'حذف الحساب',
      'pf.deleteQ': 'حذف حسابك وكل السيارات والصيانات؟ لا يمكن التراجع عن ذلك.', 'pf.deleteYes': 'حذف',
      'pf.deleted': 'تم حذف الحساب', 'pf.signout': 'تسجيل الخروج', 'pf.saved': 'تم حفظ الإعدادات', 'pf.exportT': 'بياناتك (JSON)'
    }
  };

  S.STR = STR;
  S.t = function (key, params) {
    const lang = (S.state && S.state.lang) || 'en';
    let s = (STR[lang] && STR[lang][key]) || STR.en[key] || key;
    if (params) {
      s = s.replace(/\{(\w+)\}/g, (m, k) => {
        const v = params[k];
        if (v == null) return '';
        return typeof v === 'number' ? v.toLocaleString('en-US') : String(v);
      });
    }
    return s;
  };

  /* One entry per screen. `points` are the numbered markers: `sel` is matched inside the phone. */
  S.GUIDE = {
    splash: {
      maps: { en: '§7 Onboarding & Authentication Flow · §5 Non-functional: cold start under 2 s', ar: '§7 مسار البداية وتسجيل الدخول · §5 الأداء: التشغيل أقل من 2 ثانية' },
      en: { title: 'Splash screen', purpose: 'The first frame while Firebase starts and the saved session is checked. It must hand over in under 2 seconds.', tryIt: 'Wait for it to continue on its own, or tap Skip.',
        data: ['Reads the saved session from secure storage (here: localStorage). No network call, so the splash never waits for the internet.'] },
      ar: { title: 'شاشة البداية', purpose: 'أول ما يظهر بينما يبدأ Firebase ويتم التحقق من الجلسة المحفوظة. يجب أن تنتقل خلال أقل من ثانيتين.', tryIt: 'انتظر حتى تنتقل وحدها، أو اضغط «تخطي».',
        data: ['تقرأ الجلسة المحفوظة من التخزين الآمن (هنا: localStorage). لا يوجد طلب شبكة، فلا تنتظر شاشة البداية الإنترنت.'] },
      points: [
        { sel: '.splash-logo', en: ['Brand mark', 'A fuel-gauge needle sweeps once while the app starts. The motion is switched off when the phone asks for reduced motion.'], ar: ['الشعار', 'إبرة عداد تتحرك مرة واحدة أثناء التشغيل، وتتوقف الحركة إذا طلب الهاتف تقليل الحركة.'] },
        { sel: '.splash-skip', en: ['Skip', 'For returning users. In the real app a saved session goes straight to the Garage.'], ar: ['تخطي', 'للمستخدم العائد. في التطبيق الحقيقي تنتقل الجلسة المحفوظة مباشرة إلى الكراج.'] }
      ]
    },
    onboarding: {
      maps: { en: '§7 Onboarding & Authentication Flow', ar: '§7 مسار البداية وتسجيل الدخول' },
      en: { title: 'Onboarding', purpose: 'Three slides explain what the app does before asking for an account, so the sign-up request makes sense.', tryIt: 'Tap Next, tap a dot, or swipe the slide.',
        data: ['Static content, no requests. A "seen onboarding" flag is saved on the device so it shows only once.'] },
      ar: { title: 'التعريف بالتطبيق', purpose: 'ثلاث شرائح تشرح فائدة التطبيق قبل طلب إنشاء حساب، حتى يكون الطلب مفهومًا.', tryIt: 'اضغط «التالي» أو إحدى النقاط، أو اسحب الشريحة.',
        data: ['محتوى ثابت بدون طلبات. تُحفظ علامة «تمت المشاهدة» على الجهاز حتى تظهر مرة واحدة فقط.'] },
      points: [
        { sel: '.ob-art', en: ['Illustration', 'Inline SVG: it loads instantly with no image files and follows the light or dark theme.'], ar: ['الرسم التوضيحي', 'رسم SVG مضمّن: يظهر فورًا بدون ملفات صور ويتبع المظهر الفاتح أو الداكن.'] },
        { sel: '.ob-dots', en: ['Progress dots', 'Show the position; each dot is a real button for keyboard and screen-reader users.'], ar: ['نقاط التقدم', 'تبيّن موضعك، وكل نقطة زر حقيقي لمستخدمي لوحة المفاتيح وقارئ الشاشة.'] },
        { sel: '.ob-next', en: ['Next / Get started', 'On the last slide the label changes to Get started and opens sign-in.'], ar: ['التالي / ابدأ', 'في الشريحة الأخيرة يتغير النص إلى «ابدأ» ويفتح تسجيل الدخول.'] }
      ]
    },
    auth: {
      maps: { en: '§5 Authentication & Profile · High (MVP)', ar: '§5 تسجيل الدخول والملف الشخصي · أولوية عالية' },
      en: { title: 'Sign in / Create account', purpose: 'Email and password, or Google, through Firebase Authentication. Each error appears next to the field that caused it.', tryIt: 'Sign in with the pre-filled demo account, or create your own: it is saved in this browser\'s mock backend.',
        data: ['POST /auth/signin returns the user, or 401 for a wrong email or password.', 'POST /auth/signup returns 201, or 409 if the email is taken.', 'Offline, the request fails fast and the error says so.'] },
      ar: { title: 'تسجيل الدخول / إنشاء حساب', purpose: 'بالبريد وكلمة المرور أو بحساب Google عبر Firebase Authentication. يظهر كل خطأ بجانب الحقل الذي سببه.', tryIt: 'سجّل الدخول بالحساب التجريبي المعبأ مسبقًا، أو أنشئ حسابك: يُحفظ في الخادم الوهمي داخل هذا المتصفح.',
        data: ['POST /auth/signin يعيد المستخدم، أو 401 إذا كان البريد أو كلمة المرور خطأ.', 'POST /auth/signup يعيد 201، أو 409 إذا كان البريد مستخدمًا.', 'دون اتصال يفشل الطلب بسرعة وتوضح الرسالة السبب.'] },
      points: [
        { sel: '.auth-tabs', en: ['Sign in or create account', 'One screen, two modes, so users who picked the wrong one switch in one tap.'], ar: ['دخول أو حساب جديد', 'شاشة واحدة بوضعين، فيبدّل المستخدم بضغطة واحدة.'] },
        { sel: '[data-field="email"]', en: ['Validated input', 'The email format and an 8-character minimum password are checked before any request is sent.'], ar: ['تحقق من المدخلات', 'يتم التحقق من صيغة البريد وطول كلمة المرور (8 أحرف) قبل إرسال أي طلب.'] },
        { sel: '.btn-submit', en: ['Submit with a loading state', 'The button shows a spinner and is disabled while the request runs, so it cannot be sent twice.'], ar: ['زر الإرسال مع حالة التحميل', 'يظهر مؤشر تحميل ويتعطل الزر أثناء الطلب حتى لا يُرسل مرتين.'] },
        { sel: '.btn-google', en: ['Google Sign-In', 'In the app this opens Google\'s own sign-in sheet; here it signs in the demo owner.'], ar: ['الدخول بـ Google', 'في التطبيق تفتح نافذة Google الرسمية؛ هنا يدخل المالك التجريبي.'] },
        { sel: '.demo-box', en: ['Demo accounts', 'Prototype only. Passwords sit in plain text in the mock database; Firebase Auth never exposes them.'], ar: ['حسابات تجريبية', 'للنموذج فقط. كلمات المرور محفوظة كنص في القاعدة الوهمية؛ Firebase Auth لا يكشفها أبدًا.'] }
      ]
    },
    role: {
      maps: { en: '§4 User Segments · §7 One app, two roles', ar: '§4 فئات المستخدمين · §7 تطبيق واحد بدورين' },
      en: { title: 'Choose your role', purpose: 'One app serves car owners and workshops. The role decides which screens load after sign-in.', tryIt: 'Pick a role and tap Continue.',
        data: ['PATCH /users/me with the role. Security Rules let users change only their own profile.'] },
      ar: { title: 'اختيار الدور', purpose: 'تطبيق واحد يخدم أصحاب السيارات والورش، والدور يحدد الشاشات التي تظهر بعد الدخول.', tryIt: 'اختر دورًا واضغط «متابعة».',
        data: ['PATCH /users/me مع الدور. قواعد الأمان تسمح للمستخدم بتعديل ملفه فقط.'] },
      points: [
        { sel: '.role-owner', en: ['Car owner', 'Garage, reminders and reports.'], ar: ['صاحب سيارة', 'الكراج والتذكيرات والتقارير.'] },
        { sel: '.role-workshop', en: ['Workshop', 'Scans customers\' codes and adds records. The admin verifies new workshops first.'], ar: ['ورشة', 'تمسح رموز الزبائن وتضيف السجلات. يتحقق المشرف من الورش الجديدة أولًا.'] },
        { sel: '.role-continue', en: ['Continue', 'Saves the role, then opens that role\'s home screen.'], ar: ['متابعة', 'يحفظ الدور ثم يفتح الشاشة الرئيسية الخاصة به.'] }
      ]
    },
    garage: {
      maps: { en: '§5 Core Dashboard · High (MVP)', ar: '§5 لوحة المعلومات الرئيسية · أولوية عالية' },
      en: { title: 'My Garage', purpose: 'The home screen: one card per car with the estimated odometer, progress to the next oil change and document expiry dates.', tryIt: 'Tap a car to open it. Then turn the connection off in the Network and data panel: the cars still appear from the cache, with an offline banner.',
        data: ['GET /cars, cache first, then network: watch the log for a cache hit followed by the request.', 'Loading shows skeleton cards, Empty shows "Add your first car", Error shows a message with Retry.', 'Turn on "Fail the next request" to see an automatic retry with backoff.'] },
      ar: { title: 'الكراج', purpose: 'الشاشة الرئيسية: بطاقة لكل سيارة فيها العداد التقديري والتقدم نحو تغيير الزيت القادم وتواريخ انتهاء الوثائق.', tryIt: 'اضغط على سيارة لفتحها. ثم افصل الاتصال من لوحة «الشبكة والبيانات»: تبقى السيارات ظاهرة من الذاكرة المؤقتة مع شريط «غير متصل».',
        data: ['GET /cars: من الذاكرة المؤقتة أولًا ثم من الشبكة. راقب السجل.', 'التحميل يعرض بطاقات هيكلية، والقائمة الفارغة تعرض «أضف سيارتك الأولى»، والخطأ يعرض رسالة مع «إعادة المحاولة».', 'فعّل «إفشال الطلب التالي» لترى إعادة المحاولة التلقائية.'] },
      points: [
        { sel: '.garage-head', en: ['Greeting', 'Personal, short, and it leaves room for the cars.'], ar: ['الترحيب', 'شخصي وقصير ويترك المساحة للسيارات.'] },
        { sel: '.car-card', en: ['Car card', 'The status pill shows the most urgent of oil, insurance and registration. "Due soon" means 500 km or 7 days or less are left.'], ar: ['بطاقة السيارة', 'تعرض الشارة الأكثر استعجالًا بين الزيت والتأمين والترخيص. «قريبًا» تعني بقاء 500 كم أو 7 أيام أو أقل.'] },
        { sel: '.car-odo', en: ['Estimated odometer', 'Last recorded km + average daily km × days since. Reminders stay useful even when the owner forgets to update.'], ar: ['العداد التقديري', 'آخر قراءة + متوسط الكيلومترات اليومي × الأيام منذ القراءة. تبقى التذكيرات مفيدة حتى لو نسي المالك التحديث.'] },
        { sel: '.car-progress', en: ['Progress bar', 'Share of the oil interval already used, by km or by time, whichever is higher.'], ar: ['شريط التقدم', 'نسبة ما استُهلك من فترة الزيت، بالكيلومترات أو بالوقت، أيهما أعلى.'] },
        { sel: '.car-docs', en: ['Document chips', 'Insurance and registration expiry. Red once expired.'], ar: ['شارات الوثائق', 'انتهاء التأمين والترخيص، وتصبح حمراء بعد الانتهاء.'] },
        { sel: '.fab', en: ['Add car', 'Floating button for the most frequent action on this screen.'], ar: ['إضافة سيارة', 'زر عائم لأكثر إجراء استخدامًا في هذه الشاشة.'] },
        { sel: '.tabbar', en: ['Bottom navigation', 'Four tabs: Garage, Reminders, Reports, Profile.'], ar: ['شريط التنقل', 'أربعة أقسام: الكراج والتذكيرات والتقارير والملف.'] }
      ]
    },
    addCar: {
      maps: { en: '§5 Primary Workflow Engine: Maintenance Log', ar: '§5 الوظيفة الأساسية: سجل الصيانة' },
      en: { title: 'Add a car', purpose: 'Collects exactly what the reminders need: odometer, daily distance, oil type and document dates.', tryIt: 'Clear the model or type year 2090 and save to see validation. Go offline and save to see the write queued.',
        data: ['POST /cars returns 201.', 'Validation runs in the domain first, and again on the server (Security Rules).', 'Offline, the car appears at once and waits in the sync queue.'] },
      ar: { title: 'إضافة سيارة', purpose: 'يجمع ما تحتاجه التذكيرات فقط: العداد والمسافة اليومية ونوع الزيت وتواريخ الوثائق.', tryIt: 'امسح الطراز أو اكتب سنة 2090 واحفظ لترى التحقق. افصل الاتصال واحفظ لترى الطلب في الانتظار.',
        data: ['POST /cars يعيد 201.', 'التحقق يتم في طبقة القواعد أولًا ثم مرة أخرى في الخادم (قواعد الأمان).', 'دون اتصال تظهر السيارة فورًا وتنتظر في قائمة المزامنة.'] },
      points: [
        { sel: '[data-field="make"]', en: ['Make and model', 'A list for common makes keeps the data clean for reports.'], ar: ['الشركة والطراز', 'قائمة للشركات الشائعة تحافظ على نظافة البيانات للتقارير.'] },
        { sel: '[data-field="odo"]', en: ['Current odometer', 'Whole kilometres; it becomes the first odometer record.'], ar: ['العداد الحالي', 'بالكيلومترات الصحيحة، ويصبح أول قراءة مسجلة.'] },
        { sel: '[data-field="avg"]', en: ['Average km per day', 'Used to estimate the odometer between updates.'], ar: ['متوسط الكيلومترات اليومي', 'يُستخدم لتقدير العداد بين التحديثات.'] },
        { sel: '[data-field="oil"]', en: ['Oil type', 'Sets the interval: mineral 5,000 km / 6 months, semi-synthetic 7,000 / 8, synthetic 10,000 / 12.'], ar: ['نوع الزيت', 'يحدد الفترة: معدني 5,000 كم / 6 أشهر، نصف صناعي 7,000 / 8، صناعي 10,000 / 12.'] },
        { sel: '[data-field="ins"]', en: ['Document dates', 'Insurance and registration each get a reminder 30 days before expiry.'], ar: ['تواريخ الوثائق', 'لكل من التأمين والترخيص تذكير قبل الانتهاء بـ30 يومًا.'] },
        { sel: '.btn-save', en: ['Save', 'Disabled while saving. Offline, the car is shown at once and queued for sync.'], ar: ['حفظ', 'يتعطل أثناء الحفظ. دون اتصال تظهر السيارة فورًا وتنتظر المزامنة.'] }
      ]
    },
    carDetails: {
      maps: { en: '§5 Maintenance Log · §14 Pagination and validation', ar: '§5 سجل الصيانة · §14 التحميل على دفعات والتحقق' },
      en: { title: 'Car details', purpose: 'Everything about one car: estimated odometer, what is due next and the full service history.', tryIt: 'Tap Update and enter a number lower than the last record. Then scroll down and tap Load more.',
        data: ['GET /cars/:id and GET /cars/:id/services?limit=5&after=cursor (20 per page in the app).', 'PATCH /cars/:id with lastKm; the server rejects a value lower than the last record (422).'] },
      ar: { title: 'تفاصيل السيارة', purpose: 'كل ما يخص سيارة واحدة: العداد التقديري والصيانات القادمة وسجل الصيانة الكامل.', tryIt: 'اضغط «تحديث» وأدخل رقمًا أقل من آخر قراءة. ثم انزل واضغط «تحميل المزيد».',
        data: ['GET /cars/:id و GET /cars/:id/services?limit=5&after=cursor (20 في كل دفعة في التطبيق).', 'PATCH /cars/:id مع lastKm؛ يرفض الخادم قيمة أقل من آخر قراءة (422).'] },
      points: [
        { sel: '.odo-card', en: ['Odometer', 'Animated counter. Update rejects a value lower than the last record, in the app and on the server.'], ar: ['العداد', 'عدّاد متحرك. «تحديث» يرفض قيمة أقل من آخر قراءة في التطبيق والخادم.'] },
        { sel: '.detail-actions', en: ['Two ways to log', 'Add the service yourself, or show a QR code so the workshop adds it for you.'], ar: ['طريقتان للتسجيل', 'أضف الصيانة بنفسك، أو اعرض رمز QR لتضيفها الورشة عنك.'] },
        { sel: '.due-list', en: ['Next services', 'One row per service type and document, with km and days left.'], ar: ['الصيانات القادمة', 'سطر لكل نوع صيانة ووثيقة مع الكيلومترات والأيام المتبقية.'] },
        { sel: '.history', en: ['Service history', 'Newest first, loaded page by page with a cursor, so long histories stay fast and cheap.'], ar: ['سجل الصيانة', 'الأحدث أولًا، ويُحمّل على دفعات بمؤشر، فيبقى السجل الطويل سريعًا وقليل التكلفة.'] },
        { sel: '.h-by', en: ['Who added it', 'Records added by a workshop are labelled, which makes the history more credible when the car is sold.'], ar: ['من أضافها', 'السجلات التي تضيفها الورشة موسومة، فيصبح السجل أكثر مصداقية عند بيع السيارة.'] }
      ]
    },
    addService: {
      maps: { en: '§5 Maintenance Log · §11 Use case CalculateNextService · §13 example code', ar: '§5 سجل الصيانة · §11 حالة الاستخدام CalculateNextService · §13 مثال الكود' },
      en: { title: 'Add a service', purpose: 'Logs a service and shows straight away when the next one is due.', tryIt: 'Change the type or the km and watch the Next due card. Enter a km lower than the last record to see the error.',
        data: ['POST /cars/:id/services returns 201. Optimistic: the record appears before the server answers and rolls back if refused.', 'Undo sends DELETE /services/:id.', 'Workshop mode sends the QR token too; the server checks it before accepting.'] },
      ar: { title: 'إضافة صيانة', purpose: 'يسجل الصيانة ويعرض مباشرة موعد الصيانة القادمة.', tryIt: 'غيّر النوع أو العداد وراقب بطاقة «الموعد القادم». أدخل عدادًا أقل من آخر قراءة لترى الخطأ.',
        data: ['POST /cars/:id/services يعيد 201. تحديث متفائل: يظهر السجل قبل رد الخادم ويُلغى إن رُفض.', '«تراجع» يرسل DELETE /services/:id.', 'في وضع الورشة يُرسل رمز QR أيضًا ويتحقق منه الخادم قبل القبول.'] },
      points: [
        { sel: '.type-field', en: ['Service type', 'Each type has its own interval rule.'], ar: ['نوع الصيانة', 'لكل نوع قاعدة فترة خاصة به.'] },
        { sel: '[data-field="km"]', en: ['Odometer', 'Pre-filled with the estimate. It cannot be lower than the last record.'], ar: ['العداد', 'معبأ مسبقًا بالقيمة التقديرية، ولا يمكن أن يكون أقل من آخر قراءة.'] },
        { sel: '[data-field="cost"]', en: ['Cost in LYD', 'Feeds the spending reports.'], ar: ['التكلفة بالدينار', 'تغذي تقارير المصاريف.'] },
        { sel: '.next-due', en: ['Next due preview', 'Calls the same pure function as the app, calculateNextService(): km or date, whichever comes first.'], ar: ['معاينة الموعد القادم', 'تستدعي نفس الدالة النقية في التطبيق calculateNextService(): بالكيلومترات أو بالتاريخ، أيهما أولًا.'] },
        { sel: '.btn-save', en: ['Save', 'Optimistic save with Undo; offline it is queued and synced later.'], ar: ['حفظ', 'حفظ متفائل مع «تراجع»؛ ودون اتصال ينتظر ثم يُزامن لاحقًا.'] }
      ]
    },
    qr: {
      maps: { en: '§5 Workshop Mode (QR) · §6 Data Model: qrTokens', ar: '§5 وضع الورشة (QR) · §6 نموذج البيانات: qrTokens' },
      en: { title: 'Show QR to the workshop', purpose: 'Creates a one-time token valid for 10 minutes. The workshop uses it to add one record to this car, without any access to the owner\'s account.', tryIt: 'Tap "Continue as the workshop" to play the mechanic\'s side.',
        data: ['POST /qr-tokens returns the token and its expiry time.', 'Single use: the server marks the token used when the workshop redeems it.'] },
      ar: { title: 'عرض QR للورشة', purpose: 'ينشئ رمزًا لمرة واحدة صالحًا 10 دقائق. تستخدمه الورشة لإضافة سجل واحد لهذه السيارة دون أي وصول لحساب المالك.', tryIt: 'اضغط «المتابعة كورشة» لتجرب دور الميكانيكي.',
        data: ['POST /qr-tokens يعيد الرمز ووقت انتهائه.', 'استخدام واحد: يعلّم الخادم الرمز كمستخدم عندما تستعمله الورشة.'] },
      points: [
        { sel: '.qr-code', en: ['QR code', 'Encodes only a random token, never the car or user id.'], ar: ['رمز QR', 'يحمل رمزًا عشوائيًا فقط، وليس معرّف السيارة أو المستخدم.'] },
        { sel: '.qr-timer', en: ['Countdown', 'After 10 minutes the server rejects the token (Security Rules check expiresAt).'], ar: ['العد التنازلي', 'بعد 10 دقائق يرفض الخادم الرمز (قواعد الأمان تتحقق من expiresAt).'] },
        { sel: '.qr-manual', en: ['Manual code', 'A fallback when the camera cannot read the code.'], ar: ['الرمز اليدوي', 'بديل عندما لا تستطيع الكاميرا قراءة الرمز.'] },
        { sel: '.qr-switch', en: ['Continue as the workshop', 'Prototype shortcut that signs in the demo workshop with this code ready.'], ar: ['المتابعة كورشة', 'اختصار في النموذج يدخل الورشة التجريبية والرمز جاهز.'] }
      ]
    },
    workshopHome: {
      maps: { en: '§4 Persona 2 (workshop) · §5 Workshop Mode', ar: '§4 الشخصية 2 (الورشة) · §5 وضع الورشة' },
      en: { title: 'Workshop: today', purpose: 'The workshop\'s home: scan a customer\'s code, see today\'s records and which customers are due.', tryIt: 'Tap Scan customer QR. Switch the customers filter between Due soon and All.',
        data: ['GET /workshop/records?date=today', 'GET /workshop/customers: due status is computed with the same domain rules as the owner\'s app.'] },
      ar: { title: 'الورشة: اليوم', purpose: 'الشاشة الرئيسية للورشة: مسح رمز الزبون، وسجلات اليوم، والزبائن الذين اقترب موعدهم.', tryIt: 'اضغط «مسح رمز الزبون». بدّل فلتر الزبائن بين «قريبًا» و«الكل».',
        data: ['GET /workshop/records?date=today', 'GET /workshop/customers: حالة الموعد تُحسب بنفس قواعد تطبيق المالك.'] },
      points: [
        { sel: '.ws-scan', en: ['Scan button', 'The main job of this screen, so it is the largest target.'], ar: ['زر المسح', 'المهمة الأساسية لهذه الشاشة، لذلك هو أكبر زر.'] },
        { sel: '.ws-today', en: ['Today\'s records', 'What the workshop added today, newest first.'], ar: ['سجلات اليوم', 'ما أضافته الورشة اليوم، الأحدث أولًا.'] },
        { sel: '.ws-customers', en: ['Customers due soon', 'The reason a workshop uses the app: it can call customers before they forget.'], ar: ['زبائن اقترب موعدهم', 'سبب استخدام الورشة للتطبيق: تتصل بالزبائن قبل أن ينسوا.'] }
      ]
    },
    workshopScan: {
      maps: { en: '§5 Workshop Mode · §9 Risks: security by design', ar: '§5 وضع الورشة · §9 المخاطر: الأمان في التصميم' },
      en: { title: 'Scan customer QR', purpose: 'Reads the owner\'s code and checks the token with the server before showing the car.', tryIt: 'Tap Simulate scan (it uses the code from the owner\'s Show QR), or type the manual code. Try a made-up code too.',
        data: ['POST /qr-tokens/:code/redeem returns the car, 410 if expired, 409 if already used, 404 if unknown.'] },
      ar: { title: 'مسح رمز الزبون', purpose: 'يقرأ رمز المالك ويتحقق منه عند الخادم قبل عرض السيارة.', tryIt: 'اضغط «محاكاة المسح» (يستخدم الرمز من شاشة «عرض QR»)، أو اكتب الرمز اليدوي. جرّب رمزًا عشوائيًا أيضًا.',
        data: ['POST /qr-tokens/:code/redeem يعيد السيارة، أو 410 إذا انتهى، أو 409 إذا استُخدم، أو 404 إذا كان غير معروف.'] },
      points: [
        { sel: '.viewfinder', en: ['Camera view', 'mobile_scanner in the app. Camera permission is asked only here, the first time it is needed.'], ar: ['عرض الكاميرا', 'حزمة mobile_scanner في التطبيق. يُطلب إذن الكاميرا هنا فقط وعند أول حاجة له.'] },
        { sel: '.scan-sim', en: ['Simulate scan', 'The browser prototype has no camera, so this reads the latest code instead.'], ar: ['محاكاة المسح', 'النموذج في المتصفح بدون كاميرا، لذلك يقرأ آخر رمز تم إنشاؤه.'] },
        { sel: '.scan-manual', en: ['Manual entry', 'Same check as the camera path.'], ar: ['الإدخال اليدوي', 'نفس التحقق الذي يمر به المسح بالكاميرا.'] },
        { sel: '.scan-result', en: ['Result', 'The car appears only after the server accepts the token; expired or used codes show a clear message.'], ar: ['النتيجة', 'لا تظهر السيارة إلا بعد قبول الخادم للرمز؛ والرموز المنتهية أو المستخدمة تظهر لها رسالة واضحة.'] }
      ]
    },
    reminders: {
      maps: { en: '§5 Smart Reminders · High (MVP)', ar: '§5 التذكيرات الذكية · أولوية عالية' },
      en: { title: 'Reminders', purpose: 'Everything that is due, most urgent first: services by km or date, insurance and registration.', tryIt: 'Tap Preview to see a notification, or Mark done on a service.',
        data: ['No request: reminders are computed on the phone from the cached cars, so they work offline.', 'The lead time comes from Profile (500 km / 7 days by default).'] },
      ar: { title: 'التذكيرات', purpose: 'كل ما هو مستحق، الأكثر استعجالًا أولًا: الصيانات بالكيلومترات أو التاريخ، والتأمين والترخيص.', tryIt: 'اضغط «معاينة» لترى إشعارًا، أو «تم» على إحدى الصيانات.',
        data: ['بدون طلب: تُحسب التذكيرات على الهاتف من السيارات المحفوظة، فتعمل دون اتصال.', 'مدة التنبيه المسبق من الملف الشخصي (500 كم / 7 أيام افتراضيًا).'] },
      points: [
        { sel: '.rem-note', en: ['On-device scheduling', 'flutter_local_notifications schedules each reminder on the phone; no server is needed.'], ar: ['جدولة على الجهاز', 'حزمة flutter_local_notifications تجدول كل تذكير على الهاتف بدون خادم.'] },
        { sel: '.rem-group', en: ['Urgency groups', 'Overdue, Due soon, Upcoming.'], ar: ['مجموعات حسب الاستعجال', 'متأخرة، قريبة، لاحقًا.'] },
        { sel: '.rem-actions', en: ['Mark done / Snooze', 'Mark done opens Add service with the type already chosen; for documents it records the renewal.'], ar: ['تم / تأجيل', '«تم» تفتح إضافة صيانة بالنوع محددًا مسبقًا؛ وللوثائق تسجل التجديد.'] }
      ]
    },
    reports: {
      maps: { en: '§5 Data Analytics & Reports · Medium', ar: '§5 التحليلات والتقارير · أولوية متوسطة' },
      en: { title: 'Reports', purpose: 'Where the money goes: spending per month and per category, and the cost per kilometre.', tryIt: 'Switch the car filter and the period, then tap Export PDF.',
        data: ['GET /reports?car=&months= returns monthly totals and categories.', 'The PDF is built with the pdf package in the app; here it is simulated.'] },
      ar: { title: 'التقارير', purpose: 'أين تذهب المصاريف: المصروف الشهري وحسب النوع، وتكلفة الكيلومتر.', tryIt: 'غيّر فلتر السيارة والفترة، ثم اضغط «تصدير PDF».',
        data: ['GET /reports?car=&months= يعيد المجاميع الشهرية والأنواع.', 'يُنشأ ملف PDF بحزمة pdf في التطبيق؛ وهنا محاكاة.'] },
      points: [
        { sel: '.rep-filters', en: ['Filters', 'One car or all, 6 or 12 months.'], ar: ['الفلاتر', 'سيارة واحدة أو الكل، 6 أو 12 شهرًا.'] },
        { sel: '.rep-summary', en: ['Summary', 'Total, number of services and cost per km.'], ar: ['الملخص', 'الإجمالي وعدد الصيانات وتكلفة الكيلومتر.'] },
        { sel: '.rep-chart', en: ['Monthly spending', 'Bars grow from zero; the highest month is highlighted and named.'], ar: ['المصروف الشهري', 'الأعمدة تنمو من الصفر، والشهر الأعلى مميز ومذكور.'] },
        { sel: '.rep-cats', en: ['By category', 'Which kind of service costs the most.'], ar: ['حسب النوع', 'أي نوع صيانة يكلف أكثر.'] },
        { sel: '.rep-export', en: ['Export PDF', 'Useful when selling the car or claiming expenses.'], ar: ['تصدير PDF', 'مفيد عند بيع السيارة أو المطالبة بالمصاريف.'] }
      ]
    },
    profile: {
      maps: { en: '§7 Settings & Preference Management', ar: '§7 الإعدادات والتفضيلات' },
      en: { title: 'Profile and settings', purpose: 'Account details and preferences: language, theme, reminder lead time, notifications and privacy.', tryIt: 'Switch the language to عربي and watch the whole layout flip to right-to-left. Then try the dark theme.',
        data: ['PATCH /users/me saves the settings.', 'Delete account sends DELETE /users/me, which removes the user\'s cars and services.'] },
      ar: { title: 'الملف والإعدادات', purpose: 'بيانات الحساب والتفضيلات: اللغة والمظهر ومدة التنبيه المسبق والإشعارات والخصوصية.', tryIt: 'غيّر اللغة إلى English وراقب الواجهة تنقلب من اليمين لليسار. ثم جرّب المظهر الداكن.',
        data: ['PATCH /users/me يحفظ الإعدادات.', '«حذف الحساب» يرسل DELETE /users/me ويحذف سيارات المستخدم وصياناته.'] },
      points: [
        { sel: '.pf-head', en: ['Account', 'Name, email and role.'], ar: ['الحساب', 'الاسم والبريد والدور.'] },
        { sel: '.pf-lang', en: ['Language', 'Arabic (right-to-left) and English. All text comes from translation files (ARB in Flutter).'], ar: ['اللغة', 'العربية (من اليمين لليسار) والإنجليزية. كل النصوص من ملفات الترجمة (ARB في Flutter).'] },
        { sel: '.pf-theme', en: ['Theme', 'Follows the phone by default; every colour is a theme token, so both themes stay readable.'], ar: ['المظهر', 'يتبع الهاتف افتراضيًا؛ كل لون معرّف كمتغير، فيبقى المظهران واضحين.'] },
        { sel: '.pf-lead', en: ['Reminder lead time', 'How early the reminders fire, by km and by days.'], ar: ['مدة التنبيه المسبق', 'متى تصل التذكيرات مبكرًا، بالكيلومترات وبالأيام.'] },
        { sel: '.pf-notif', en: ['Notification toggles', 'One switch per reminder type.'], ar: ['مفاتيح الإشعارات', 'مفتاح لكل نوع تذكير.'] },
        { sel: '.pf-privacy', en: ['Privacy', 'Export my data and Delete account work inside the app.'], ar: ['الخصوصية', '«تصدير بياناتي» و«حذف الحساب» يعملان داخل التطبيق.'] }
      ]
    }
  };
})(window.Sayarti);
