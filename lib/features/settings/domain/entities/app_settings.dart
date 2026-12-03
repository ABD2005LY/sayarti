import 'package:sayarti/features/maintenance/domain/entities/lead_time.dart';

/// The app language (SET-01).
enum AppLanguage {
  /// Arabic, right to left; the default for the Libyan market.
  arabic('ar'),

  /// English.
  english('en');

  new(this.code);

  /// The language code used by the localisation files.
  final String code;
}

/// Light, dark or follow the phone (SET-01).
enum AppThemeMode {
  /// Follow the phone's setting.
  system,

  /// Always light.
  light,

  /// Always dark.
  dark,
}

/// The user's preferences.
class AppSettings {
  /// Creates settings; the defaults are those of the first launch.
  const new({
    this.language = AppLanguage.arabic,
    this.themeMode = AppThemeMode.system,
    this.leadDays = 7,
    this.notifyService = true,
    this.notifyInsurance = true,
    this.notifyRegistration = true,
    this.notifyOdometer = true,
  });

  /// The lead times offered in Profile, in days.
  static const List<int> leadDayOptions = [3, 7, 14];

  /// The app language.
  final AppLanguage language;

  /// The theme.
  final AppThemeMode themeMode;

  /// How many days before a due date reminders fire (REM-01).
  final int leadDays;

  /// Service reminders on or off.
  final bool notifyService;

  /// Insurance reminders on or off.
  final bool notifyInsurance;

  /// Registration reminders on or off.
  final bool notifyRegistration;

  /// The weekly odometer prompt on or off (REM-03).
  final bool notifyOdometer;

  /// The lead time the due-status rules use.
  LeadTime get leadTime => LeadTime(days: leadDays);

  /// Returns a copy with the given fields replaced.
  AppSettings copyWith({
    AppLanguage? language,
    AppThemeMode? themeMode,
    int? leadDays,
    bool? notifyService,
    bool? notifyInsurance,
    bool? notifyRegistration,
    bool? notifyOdometer,
  }) => AppSettings(
    language: language ?? this.language,
    themeMode: themeMode ?? this.themeMode,
    leadDays: leadDays ?? this.leadDays,
    notifyService: notifyService ?? this.notifyService,
    notifyInsurance: notifyInsurance ?? this.notifyInsurance,
    notifyRegistration: notifyRegistration ?? this.notifyRegistration,
    notifyOdometer: notifyOdometer ?? this.notifyOdometer,
  );
}
