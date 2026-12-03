// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Sayarti';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionNext => 'Next';

  @override
  String get actionGetStarted => 'Get started';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionBack => 'Back';

  @override
  String get actionClose => 'Close';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionLoadMore => 'Load more';

  @override
  String get actionDelete => 'Delete';

  @override
  String kmValue(String km) {
    return '$km km';
  }

  @override
  String moneyValue(String amount) {
    return '$amount LYD';
  }

  @override
  String get removed => 'Removed';

  @override
  String get demoNotice => 'Demo data: nothing is sent to the server yet.';

  @override
  String get tabGarage => 'Garage';

  @override
  String get tabReminders => 'Reminders';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabProfile => 'Profile';

  @override
  String get errorNetwork =>
      'You are offline. Check your connection and try again.';

  @override
  String get errorServer =>
      'The server did not respond. Try again in a moment.';

  @override
  String get errorAuth => 'Wrong email or password.';

  @override
  String get errorExists => 'An account with this email already exists.';

  @override
  String get errorPermission => 'You do not have access to this.';

  @override
  String get errorNotFound => 'Not found.';

  @override
  String get errorExpired =>
      'This code has expired. Ask the customer to show a new one.';

  @override
  String get errorUsed => 'This code was already used.';

  @override
  String get errorNoToken =>
      'No active code. Open Show QR on the owner\'s car first.';

  @override
  String get errorBadCode => 'This code is not valid. Check it and try again.';

  @override
  String errorKmLower(String km) {
    return 'Cannot be lower than the last record ($km km).';
  }

  @override
  String get errorRequired => 'Required';

  @override
  String get errorEmail => 'Enter a valid email';

  @override
  String get errorPassword => 'At least 8 characters';

  @override
  String errorYear(String year) {
    return 'Between 1980 and $year';
  }

  @override
  String get errorFuture => 'Cannot be in the future';

  @override
  String get errorPositive => 'Enter a positive number';

  @override
  String get errorUnknown => 'Something went wrong. Try again.';

  @override
  String get splashTagline => 'Your car\'s service history, always with you';

  @override
  String get onboarding1Title => 'Every service in one place';

  @override
  String get onboarding1Body =>
      'Log oil changes, filters, tires and brakes with the kilometres, date and cost.';

  @override
  String get onboarding2Title => 'Reminders before it is late';

  @override
  String get onboarding2Body =>
      'Sayarti estimates the distance you drive and reminds you before the next service, insurance or registration renewal.';

  @override
  String get onboarding3Title => 'Your workshop logs it for you';

  @override
  String get onboarding3Body =>
      'Show a QR code at the workshop and the mechanic adds the record in seconds.';

  @override
  String onboardingPage(String page, String total) {
    return 'Page $page of $total';
  }

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSignUp => 'Create account';

  @override
  String get authWelcome => 'Welcome back';

  @override
  String get authJoin => 'Create your account';

  @override
  String get authName => 'Full name';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authForgot => 'Forgot password?';

  @override
  String authResetSent(String email) {
    return 'If an account exists for $email, a reset link is on its way.';
  }

  @override
  String get authOr => 'or';

  @override
  String get authGoogle => 'Continue with Google';

  @override
  String get authDemoTitle => 'Demo accounts · password demo1234';

  @override
  String get authUse => 'Use';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authNoAccount => 'New to Sayarti? Create an account';

  @override
  String get authHaveAccount => 'Already have an account? Sign in';

  @override
  String get roleTitle => 'How will you use Sayarti?';

  @override
  String get roleOwnerTitle => 'I own a car';

  @override
  String get roleOwnerBody =>
      'Track services, get reminders, see what you spend.';

  @override
  String get roleWorkshopTitle => 'I run a workshop';

  @override
  String get roleWorkshopBody =>
      'Scan customers\' codes, add service records, see who is due.';

  @override
  String get roleNote =>
      'Workshops are verified by the admin before customers can see them.';

  @override
  String get garageTitle => 'My Garage';

  @override
  String garageHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get garageEstimated => 'Estimated odometer';

  @override
  String get garageNextOil => 'Next oil change';

  @override
  String get garageInsurance => 'Insurance';

  @override
  String get garageRegistration => 'Registration';

  @override
  String get garageEmptyTitle => 'No cars yet';

  @override
  String get garageEmptyBody =>
      'Add your car to start tracking its services and reminders.';

  @override
  String get garageAddFirst => 'Add your first car';

  @override
  String get garageAddCar => 'Add car';

  @override
  String get garageNoOil => 'No oil change recorded yet';

  @override
  String get docExpired => 'expired';

  @override
  String docInDays(String days) {
    return 'in $days days';
  }

  @override
  String get levelOnTrack => 'On track';

  @override
  String get levelDueSoon => 'Due soon';

  @override
  String get levelOverdue => 'Overdue';

  @override
  String leftBoth(String km, String days) {
    return '$km km or $days days left';
  }

  @override
  String leftKmPast(String km) {
    return '$km km past due';
  }

  @override
  String leftDaysPast(String days) {
    return '$days days past due';
  }

  @override
  String leftDays(String days) {
    return '$days days left';
  }

  @override
  String get addCarTitle => 'Add a car';

  @override
  String get carMake => 'Make';

  @override
  String get carModel => 'Model';

  @override
  String get carYear => 'Year';

  @override
  String get carPlate => 'Plate number';

  @override
  String get carOdometer => 'Current odometer (km)';

  @override
  String get carAvgKm => 'Average km per day';

  @override
  String get carAvgHint => 'Used to estimate the odometer between updates';

  @override
  String get carOilType => 'Oil type';

  @override
  String get oilMineral => 'Mineral';

  @override
  String get oilSemiSynthetic => 'Semi-synthetic';

  @override
  String get oilSynthetic => 'Synthetic';

  @override
  String get carInsuranceExpiry => 'Insurance expires';

  @override
  String get carRegistrationExpiry => 'Registration expires';

  @override
  String get carSaved => 'Car added';

  @override
  String get carExample => 'Example values, change them freely';

  @override
  String get makeOther => 'Other';

  @override
  String get pickDate => 'Choose a date';

  @override
  String get carUpdate => 'Update';

  @override
  String get carUpdateTitle => 'Update the odometer';

  @override
  String get carNewKm => 'New odometer reading (km)';

  @override
  String carLastRecord(String km, String date) {
    return 'Last record $km km · $date';
  }

  @override
  String get carNextServices => 'Next services';

  @override
  String get carAddService => 'Add service';

  @override
  String get carShowQr => 'Show QR';

  @override
  String get carHistory => 'Service history';

  @override
  String get carByYou => 'Added by you';

  @override
  String carByWorkshop(String name) {
    return 'Added by $name';
  }

  @override
  String get carHistoryEmpty => 'No services yet. Add the first one.';

  @override
  String get carOdometerSaved => 'Odometer updated';

  @override
  String carExpiresIn(String days) {
    return 'expires in $days days';
  }

  @override
  String carExpiredAgo(String days) {
    return 'expired $days days ago';
  }

  @override
  String get carNotFound => 'This car no longer exists.';

  @override
  String get serviceOil => 'Oil change';

  @override
  String get serviceOilFilter => 'Oil filter';

  @override
  String get serviceAirFilter => 'Air filter';

  @override
  String get serviceTires => 'Tires';

  @override
  String get serviceBrakes => 'Brakes';

  @override
  String get serviceBattery => 'Battery';

  @override
  String get serviceOther => 'Other';

  @override
  String get addServiceTitle => 'Add a service';

  @override
  String addServiceForCar(String car) {
    return 'For your $car';
  }

  @override
  String addServiceWorkshopFor(String owner, String car) {
    return 'Adding to $owner\'s $car';
  }

  @override
  String get serviceType => 'Service type';

  @override
  String get serviceKm => 'Odometer (km)';

  @override
  String get serviceDate => 'Date';

  @override
  String get serviceCost => 'Cost (LYD)';

  @override
  String get serviceNotes => 'Notes';

  @override
  String get serviceNotesHint => 'e.g. 5W-30, 4 litres';

  @override
  String get nextDueTitle => 'Next due';

  @override
  String nextDueBoth(String km, String date) {
    return 'At $km km or on $date, whichever comes first.';
  }

  @override
  String nextDueDate(String date) {
    return 'On $date.';
  }

  @override
  String ruleOil(String km, String months, String oil) {
    return 'Rule: every $km km or $months months ($oil oil).';
  }

  @override
  String ruleGeneric(String km, String months) {
    return 'Rule: every $km km or $months months.';
  }

  @override
  String ruleTime(String months) {
    return 'Rule: every $months months.';
  }

  @override
  String get ruleNone =>
      'This type has no fixed interval, so no reminder is set.';

  @override
  String get serviceSaved => 'Service saved';

  @override
  String workshopSaved(String owner) {
    return 'Record added. $owner gets a notification.';
  }

  @override
  String workshopSeeOwner(String owner) {
    return 'See it as $owner';
  }

  @override
  String get qrTitle => 'Show to the workshop';

  @override
  String get qrCreating => 'Creating a secure code…';

  @override
  String get qrBody =>
      'The mechanic scans this code to add the service to your car. It works once and expires in 10 minutes.';

  @override
  String get qrManual => 'Manual code';

  @override
  String get qrExpiresIn => 'Expires in';

  @override
  String get qrExpired => 'This code has expired';

  @override
  String get qrNew => 'Create a new code';

  @override
  String get qrContinueWorkshop => 'Continue as the workshop (demo)';

  @override
  String get workshopScan => 'Scan customer QR';

  @override
  String get workshopPoint => 'Point the camera at the customer\'s code';

  @override
  String get workshopToday => 'Added today';

  @override
  String get workshopTodayEmpty => 'Nothing added yet today.';

  @override
  String get workshopCustomers => 'Customers';

  @override
  String get workshopFilterAll => 'All';

  @override
  String get workshopFilterSoon => 'Due soon';

  @override
  String get workshopCustomersEmpty => 'No customers in this list.';

  @override
  String get workshopCall => 'Call';

  @override
  String workshopCalling(String name) {
    return 'Calling $name… (demo)';
  }

  @override
  String workshopLastVisit(String date) {
    return 'Last visit $date';
  }

  @override
  String get workshopSimulate => 'Simulate scan';

  @override
  String get workshopManualHint => 'Or type the code, e.g. K7P-29Q';

  @override
  String get workshopCheck => 'Check';

  @override
  String get workshopChecking => 'Checking the code…';

  @override
  String get workshopCodeOk => 'Code accepted';

  @override
  String get workshopOwner => 'Owner';

  @override
  String get workshopVerified => 'Verified workshop';

  @override
  String get workshopUnverified => 'Waiting for verification';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersOverdue => 'Overdue';

  @override
  String get remindersSoon => 'Due soon';

  @override
  String get remindersUpcoming => 'Upcoming';

  @override
  String get remindersDone => 'Mark done';

  @override
  String get remindersSnooze => 'Snooze 7 days';

  @override
  String get remindersSnoozed => 'Snoozed for 7 days';

  @override
  String get remindersNote =>
      'Scheduled on this phone, so reminders fire even without internet.';

  @override
  String get remindersEmpty => 'Nothing is due. You are all set.';

  @override
  String get reminderInsurance => 'Insurance renewal';

  @override
  String get reminderRegistration => 'Registration renewal';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get reportsAllCars => 'All cars';

  @override
  String get reportsSixMonths => '6 months';

  @override
  String get reportsTwelveMonths => '12 months';

  @override
  String get reportsTotal => 'Total spent';

  @override
  String get reportsCount => 'Services';

  @override
  String get reportsPerKm => 'Per km';

  @override
  String get reportsMonthly => 'Spending per month (LYD)';

  @override
  String reportsPeak(String month, String amount) {
    return 'Highest: $month, $amount';
  }

  @override
  String get reportsByCategory => 'By category';

  @override
  String get reportsExport => 'Export PDF';

  @override
  String get reportsExporting => 'Preparing the PDF…';

  @override
  String get reportsExported => 'PDF report ready (demo)';

  @override
  String get reportsEmpty => 'No spending in this period.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileRoleOwner => 'Car owner';

  @override
  String get profileRoleWorkshop => 'Workshop';

  @override
  String get profilePrefs => 'Preferences';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get profileLead => 'Remind me before';

  @override
  String profileLeadDays(String days) {
    return '$days days';
  }

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get notifyService => 'Service reminders';

  @override
  String get notifyInsurance => 'Insurance';

  @override
  String get notifyRegistration => 'Registration';

  @override
  String get notifyOdometer => 'Weekly odometer prompt';

  @override
  String get profilePrivacy => 'Privacy';

  @override
  String get profileExport => 'Export my data';

  @override
  String get profileExportTitle => 'Your data (JSON)';

  @override
  String get profileDelete => 'Delete account';

  @override
  String get profileDeleteQuestion =>
      'Delete your account and all its cars and services? This cannot be undone.';

  @override
  String get profileDeleted => 'Account deleted';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileSaved => 'Settings saved';
}
