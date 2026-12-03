import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Sayarti'**
  String get appName;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @actionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// No description provided for @actionGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get actionGetStarted;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get actionLoadMore;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @kmValue.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String kmValue(String km);

  /// No description provided for @moneyValue.
  ///
  /// In en, this message translates to:
  /// **'{amount} LYD'**
  String moneyValue(String amount);

  /// No description provided for @removed.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get removed;

  /// No description provided for @demoNotice.
  ///
  /// In en, this message translates to:
  /// **'Demo data: nothing is sent to the server yet.'**
  String get demoNotice;

  /// No description provided for @tabGarage.
  ///
  /// In en, this message translates to:
  /// **'Garage'**
  String get tabGarage;

  /// No description provided for @tabReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get tabReminders;

  /// No description provided for @tabReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get tabReports;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server did not respond. Try again in a moment.'**
  String get errorServer;

  /// No description provided for @errorAuth.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get errorAuth;

  /// No description provided for @errorExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get errorExists;

  /// No description provided for @errorPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this.'**
  String get errorPermission;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get errorNotFound;

  /// No description provided for @errorExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Ask the customer to show a new one.'**
  String get errorExpired;

  /// No description provided for @errorUsed.
  ///
  /// In en, this message translates to:
  /// **'This code was already used.'**
  String get errorUsed;

  /// No description provided for @errorNoToken.
  ///
  /// In en, this message translates to:
  /// **'No active code. Open Show QR on the owner\'s car first.'**
  String get errorNoToken;

  /// No description provided for @errorBadCode.
  ///
  /// In en, this message translates to:
  /// **'This code is not valid. Check it and try again.'**
  String get errorBadCode;

  /// No description provided for @errorKmLower.
  ///
  /// In en, this message translates to:
  /// **'Cannot be lower than the last record ({km} km).'**
  String errorKmLower(String km);

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get errorRequired;

  /// No description provided for @errorEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get errorEmail;

  /// No description provided for @errorPassword.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get errorPassword;

  /// No description provided for @errorYear.
  ///
  /// In en, this message translates to:
  /// **'Between 1980 and {year}'**
  String errorYear(String year);

  /// No description provided for @errorFuture.
  ///
  /// In en, this message translates to:
  /// **'Cannot be in the future'**
  String get errorFuture;

  /// No description provided for @errorPositive.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive number'**
  String get errorPositive;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnknown;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Your car\'s service history, always with you'**
  String get splashTagline;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Every service in one place'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Log oil changes, filters, tires and brakes with the kilometres, date and cost.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Reminders before it is late'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Sayarti estimates the distance you drive and reminds you before the next service, insurance or registration renewal.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Your workshop logs it for you'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Show a QR code at the workshop and the mechanic adds the record in seconds.'**
  String get onboarding3Body;

  /// No description provided for @onboardingPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String onboardingPage(String page, String total);

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authSignUp;

  /// No description provided for @authWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcome;

  /// No description provided for @authJoin.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authJoin;

  /// No description provided for @authName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authName;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgot;

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, a reset link is on its way.'**
  String authResetSent(String email);

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authGoogle;

  /// No description provided for @authDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo accounts · password demo1234'**
  String get authDemoTitle;

  /// No description provided for @authUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get authUse;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'New to Sayarti? Create an account'**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authHaveAccount;

  /// No description provided for @roleTitle.
  ///
  /// In en, this message translates to:
  /// **'How will you use Sayarti?'**
  String get roleTitle;

  /// No description provided for @roleOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'I own a car'**
  String get roleOwnerTitle;

  /// No description provided for @roleOwnerBody.
  ///
  /// In en, this message translates to:
  /// **'Track services, get reminders, see what you spend.'**
  String get roleOwnerBody;

  /// No description provided for @roleWorkshopTitle.
  ///
  /// In en, this message translates to:
  /// **'I run a workshop'**
  String get roleWorkshopTitle;

  /// No description provided for @roleWorkshopBody.
  ///
  /// In en, this message translates to:
  /// **'Scan customers\' codes, add service records, see who is due.'**
  String get roleWorkshopBody;

  /// No description provided for @roleNote.
  ///
  /// In en, this message translates to:
  /// **'Workshops are verified by the admin before customers can see them.'**
  String get roleNote;

  /// No description provided for @garageTitle.
  ///
  /// In en, this message translates to:
  /// **'My Garage'**
  String get garageTitle;

  /// No description provided for @garageHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String garageHello(String name);

  /// No description provided for @garageEstimated.
  ///
  /// In en, this message translates to:
  /// **'Estimated odometer'**
  String get garageEstimated;

  /// No description provided for @garageNextOil.
  ///
  /// In en, this message translates to:
  /// **'Next oil change'**
  String get garageNextOil;

  /// No description provided for @garageInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get garageInsurance;

  /// No description provided for @garageRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get garageRegistration;

  /// No description provided for @garageEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No cars yet'**
  String get garageEmptyTitle;

  /// No description provided for @garageEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your car to start tracking its services and reminders.'**
  String get garageEmptyBody;

  /// No description provided for @garageAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add your first car'**
  String get garageAddFirst;

  /// No description provided for @garageAddCar.
  ///
  /// In en, this message translates to:
  /// **'Add car'**
  String get garageAddCar;

  /// No description provided for @garageNoOil.
  ///
  /// In en, this message translates to:
  /// **'No oil change recorded yet'**
  String get garageNoOil;

  /// No description provided for @docExpired.
  ///
  /// In en, this message translates to:
  /// **'expired'**
  String get docExpired;

  /// No description provided for @docInDays.
  ///
  /// In en, this message translates to:
  /// **'in {days} days'**
  String docInDays(String days);

  /// No description provided for @levelOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get levelOnTrack;

  /// No description provided for @levelDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get levelDueSoon;

  /// No description provided for @levelOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get levelOverdue;

  /// No description provided for @leftBoth.
  ///
  /// In en, this message translates to:
  /// **'{km} km or {days} days left'**
  String leftBoth(String km, String days);

  /// No description provided for @leftKmPast.
  ///
  /// In en, this message translates to:
  /// **'{km} km past due'**
  String leftKmPast(String km);

  /// No description provided for @leftDaysPast.
  ///
  /// In en, this message translates to:
  /// **'{days} days past due'**
  String leftDaysPast(String days);

  /// No description provided for @leftDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String leftDays(String days);

  /// No description provided for @addCarTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a car'**
  String get addCarTitle;

  /// No description provided for @carMake.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get carMake;

  /// No description provided for @carModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get carModel;

  /// No description provided for @carYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get carYear;

  /// No description provided for @carPlate.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get carPlate;

  /// No description provided for @carOdometer.
  ///
  /// In en, this message translates to:
  /// **'Current odometer (km)'**
  String get carOdometer;

  /// No description provided for @carAvgKm.
  ///
  /// In en, this message translates to:
  /// **'Average km per day'**
  String get carAvgKm;

  /// No description provided for @carAvgHint.
  ///
  /// In en, this message translates to:
  /// **'Used to estimate the odometer between updates'**
  String get carAvgHint;

  /// No description provided for @carOilType.
  ///
  /// In en, this message translates to:
  /// **'Oil type'**
  String get carOilType;

  /// No description provided for @oilMineral.
  ///
  /// In en, this message translates to:
  /// **'Mineral'**
  String get oilMineral;

  /// No description provided for @oilSemiSynthetic.
  ///
  /// In en, this message translates to:
  /// **'Semi-synthetic'**
  String get oilSemiSynthetic;

  /// No description provided for @oilSynthetic.
  ///
  /// In en, this message translates to:
  /// **'Synthetic'**
  String get oilSynthetic;

  /// No description provided for @carInsuranceExpiry.
  ///
  /// In en, this message translates to:
  /// **'Insurance expires'**
  String get carInsuranceExpiry;

  /// No description provided for @carRegistrationExpiry.
  ///
  /// In en, this message translates to:
  /// **'Registration expires'**
  String get carRegistrationExpiry;

  /// No description provided for @carSaved.
  ///
  /// In en, this message translates to:
  /// **'Car added'**
  String get carSaved;

  /// No description provided for @carExample.
  ///
  /// In en, this message translates to:
  /// **'Example values, change them freely'**
  String get carExample;

  /// No description provided for @makeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get makeOther;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get pickDate;

  /// No description provided for @carUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get carUpdate;

  /// No description provided for @carUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update the odometer'**
  String get carUpdateTitle;

  /// No description provided for @carNewKm.
  ///
  /// In en, this message translates to:
  /// **'New odometer reading (km)'**
  String get carNewKm;

  /// No description provided for @carLastRecord.
  ///
  /// In en, this message translates to:
  /// **'Last record {km} km · {date}'**
  String carLastRecord(String km, String date);

  /// No description provided for @carNextServices.
  ///
  /// In en, this message translates to:
  /// **'Next services'**
  String get carNextServices;

  /// No description provided for @carAddService.
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get carAddService;

  /// No description provided for @carShowQr.
  ///
  /// In en, this message translates to:
  /// **'Show QR'**
  String get carShowQr;

  /// No description provided for @carHistory.
  ///
  /// In en, this message translates to:
  /// **'Service history'**
  String get carHistory;

  /// No description provided for @carByYou.
  ///
  /// In en, this message translates to:
  /// **'Added by you'**
  String get carByYou;

  /// No description provided for @carByWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String carByWorkshop(String name);

  /// No description provided for @carHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No services yet. Add the first one.'**
  String get carHistoryEmpty;

  /// No description provided for @carOdometerSaved.
  ///
  /// In en, this message translates to:
  /// **'Odometer updated'**
  String get carOdometerSaved;

  /// No description provided for @carExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'expires in {days} days'**
  String carExpiresIn(String days);

  /// No description provided for @carExpiredAgo.
  ///
  /// In en, this message translates to:
  /// **'expired {days} days ago'**
  String carExpiredAgo(String days);

  /// No description provided for @carNotFound.
  ///
  /// In en, this message translates to:
  /// **'This car no longer exists.'**
  String get carNotFound;

  /// No description provided for @serviceOil.
  ///
  /// In en, this message translates to:
  /// **'Oil change'**
  String get serviceOil;

  /// No description provided for @serviceOilFilter.
  ///
  /// In en, this message translates to:
  /// **'Oil filter'**
  String get serviceOilFilter;

  /// No description provided for @serviceAirFilter.
  ///
  /// In en, this message translates to:
  /// **'Air filter'**
  String get serviceAirFilter;

  /// No description provided for @serviceTires.
  ///
  /// In en, this message translates to:
  /// **'Tires'**
  String get serviceTires;

  /// No description provided for @serviceBrakes.
  ///
  /// In en, this message translates to:
  /// **'Brakes'**
  String get serviceBrakes;

  /// No description provided for @serviceBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get serviceBattery;

  /// No description provided for @serviceOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get serviceOther;

  /// No description provided for @addServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a service'**
  String get addServiceTitle;

  /// No description provided for @addServiceForCar.
  ///
  /// In en, this message translates to:
  /// **'For your {car}'**
  String addServiceForCar(String car);

  /// No description provided for @addServiceWorkshopFor.
  ///
  /// In en, this message translates to:
  /// **'Adding to {owner}\'s {car}'**
  String addServiceWorkshopFor(String owner, String car);

  /// No description provided for @serviceType.
  ///
  /// In en, this message translates to:
  /// **'Service type'**
  String get serviceType;

  /// No description provided for @serviceKm.
  ///
  /// In en, this message translates to:
  /// **'Odometer (km)'**
  String get serviceKm;

  /// No description provided for @serviceDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get serviceDate;

  /// No description provided for @serviceCost.
  ///
  /// In en, this message translates to:
  /// **'Cost (LYD)'**
  String get serviceCost;

  /// No description provided for @serviceNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get serviceNotes;

  /// No description provided for @serviceNotesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 5W-30, 4 litres'**
  String get serviceNotesHint;

  /// No description provided for @nextDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get nextDueTitle;

  /// No description provided for @nextDueBoth.
  ///
  /// In en, this message translates to:
  /// **'At {km} km or on {date}, whichever comes first.'**
  String nextDueBoth(String km, String date);

  /// No description provided for @nextDueDate.
  ///
  /// In en, this message translates to:
  /// **'On {date}.'**
  String nextDueDate(String date);

  /// No description provided for @ruleOil.
  ///
  /// In en, this message translates to:
  /// **'Rule: every {km} km or {months} months ({oil} oil).'**
  String ruleOil(String km, String months, String oil);

  /// No description provided for @ruleGeneric.
  ///
  /// In en, this message translates to:
  /// **'Rule: every {km} km or {months} months.'**
  String ruleGeneric(String km, String months);

  /// No description provided for @ruleTime.
  ///
  /// In en, this message translates to:
  /// **'Rule: every {months} months.'**
  String ruleTime(String months);

  /// No description provided for @ruleNone.
  ///
  /// In en, this message translates to:
  /// **'This type has no fixed interval, so no reminder is set.'**
  String get ruleNone;

  /// No description provided for @serviceSaved.
  ///
  /// In en, this message translates to:
  /// **'Service saved'**
  String get serviceSaved;

  /// No description provided for @workshopSaved.
  ///
  /// In en, this message translates to:
  /// **'Record added. {owner} gets a notification.'**
  String workshopSaved(String owner);

  /// No description provided for @workshopSeeOwner.
  ///
  /// In en, this message translates to:
  /// **'See it as {owner}'**
  String workshopSeeOwner(String owner);

  /// No description provided for @qrTitle.
  ///
  /// In en, this message translates to:
  /// **'Show to the workshop'**
  String get qrTitle;

  /// No description provided for @qrCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating a secure code…'**
  String get qrCreating;

  /// No description provided for @qrBody.
  ///
  /// In en, this message translates to:
  /// **'The mechanic scans this code to add the service to your car. It works once and expires in 10 minutes.'**
  String get qrBody;

  /// No description provided for @qrManual.
  ///
  /// In en, this message translates to:
  /// **'Manual code'**
  String get qrManual;

  /// No description provided for @qrExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in'**
  String get qrExpiresIn;

  /// No description provided for @qrExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired'**
  String get qrExpired;

  /// No description provided for @qrNew.
  ///
  /// In en, this message translates to:
  /// **'Create a new code'**
  String get qrNew;

  /// No description provided for @qrContinueWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Continue as the workshop (demo)'**
  String get qrContinueWorkshop;

  /// No description provided for @workshopScan.
  ///
  /// In en, this message translates to:
  /// **'Scan customer QR'**
  String get workshopScan;

  /// No description provided for @workshopPoint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the customer\'s code'**
  String get workshopPoint;

  /// No description provided for @workshopToday.
  ///
  /// In en, this message translates to:
  /// **'Added today'**
  String get workshopToday;

  /// No description provided for @workshopTodayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing added yet today.'**
  String get workshopTodayEmpty;

  /// No description provided for @workshopCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get workshopCustomers;

  /// No description provided for @workshopFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get workshopFilterAll;

  /// No description provided for @workshopFilterSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get workshopFilterSoon;

  /// No description provided for @workshopCustomersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No customers in this list.'**
  String get workshopCustomersEmpty;

  /// No description provided for @workshopCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get workshopCall;

  /// No description provided for @workshopCalling.
  ///
  /// In en, this message translates to:
  /// **'Calling {name}… (demo)'**
  String workshopCalling(String name);

  /// No description provided for @workshopLastVisit.
  ///
  /// In en, this message translates to:
  /// **'Last visit {date}'**
  String workshopLastVisit(String date);

  /// No description provided for @workshopSimulate.
  ///
  /// In en, this message translates to:
  /// **'Simulate scan'**
  String get workshopSimulate;

  /// No description provided for @workshopManualHint.
  ///
  /// In en, this message translates to:
  /// **'Or type the code, e.g. K7P-29Q'**
  String get workshopManualHint;

  /// No description provided for @workshopCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get workshopCheck;

  /// No description provided for @workshopChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the code…'**
  String get workshopChecking;

  /// No description provided for @workshopCodeOk.
  ///
  /// In en, this message translates to:
  /// **'Code accepted'**
  String get workshopCodeOk;

  /// No description provided for @workshopOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get workshopOwner;

  /// No description provided for @workshopVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified workshop'**
  String get workshopVerified;

  /// No description provided for @workshopUnverified.
  ///
  /// In en, this message translates to:
  /// **'Waiting for verification'**
  String get workshopUnverified;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get remindersOverdue;

  /// No description provided for @remindersSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get remindersSoon;

  /// No description provided for @remindersUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get remindersUpcoming;

  /// No description provided for @remindersDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get remindersDone;

  /// No description provided for @remindersSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze 7 days'**
  String get remindersSnooze;

  /// No description provided for @remindersSnoozed.
  ///
  /// In en, this message translates to:
  /// **'Snoozed for 7 days'**
  String get remindersSnoozed;

  /// No description provided for @remindersNote.
  ///
  /// In en, this message translates to:
  /// **'Scheduled on this phone, so reminders fire even without internet.'**
  String get remindersNote;

  /// No description provided for @remindersEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due. You are all set.'**
  String get remindersEmpty;

  /// No description provided for @reminderInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance renewal'**
  String get reminderInsurance;

  /// No description provided for @reminderRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration renewal'**
  String get reminderRegistration;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @reportsAllCars.
  ///
  /// In en, this message translates to:
  /// **'All cars'**
  String get reportsAllCars;

  /// No description provided for @reportsSixMonths.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get reportsSixMonths;

  /// No description provided for @reportsTwelveMonths.
  ///
  /// In en, this message translates to:
  /// **'12 months'**
  String get reportsTwelveMonths;

  /// No description provided for @reportsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total spent'**
  String get reportsTotal;

  /// No description provided for @reportsCount.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get reportsCount;

  /// No description provided for @reportsPerKm.
  ///
  /// In en, this message translates to:
  /// **'Per km'**
  String get reportsPerKm;

  /// No description provided for @reportsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Spending per month (LYD)'**
  String get reportsMonthly;

  /// No description provided for @reportsPeak.
  ///
  /// In en, this message translates to:
  /// **'Highest: {month}, {amount}'**
  String reportsPeak(String month, String amount);

  /// No description provided for @reportsByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get reportsByCategory;

  /// No description provided for @reportsExport.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get reportsExport;

  /// No description provided for @reportsExporting.
  ///
  /// In en, this message translates to:
  /// **'Preparing the PDF…'**
  String get reportsExporting;

  /// No description provided for @reportsExported.
  ///
  /// In en, this message translates to:
  /// **'PDF report ready (demo)'**
  String get reportsExported;

  /// No description provided for @reportsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No spending in this period.'**
  String get reportsEmpty;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Car owner'**
  String get profileRoleOwner;

  /// No description provided for @profileRoleWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get profileRoleWorkshop;

  /// No description provided for @profilePrefs.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profilePrefs;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get profileTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @profileLead.
  ///
  /// In en, this message translates to:
  /// **'Remind me before'**
  String get profileLead;

  /// No description provided for @profileLeadDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String profileLeadDays(String days);

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotifications;

  /// No description provided for @notifyService.
  ///
  /// In en, this message translates to:
  /// **'Service reminders'**
  String get notifyService;

  /// No description provided for @notifyInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get notifyInsurance;

  /// No description provided for @notifyRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get notifyRegistration;

  /// No description provided for @notifyOdometer.
  ///
  /// In en, this message translates to:
  /// **'Weekly odometer prompt'**
  String get notifyOdometer;

  /// No description provided for @profilePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get profilePrivacy;

  /// No description provided for @profileExport.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get profileExport;

  /// No description provided for @profileExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data (JSON)'**
  String get profileExportTitle;

  /// No description provided for @profileDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profileDelete;

  /// No description provided for @profileDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete your account and all its cars and services? This cannot be undone.'**
  String get profileDeleteQuestion;

  /// No description provided for @profileDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get profileDeleted;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOut;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get profileSaved;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
