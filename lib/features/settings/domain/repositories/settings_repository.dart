import 'package:sayarti/features/settings/domain/entities/app_settings.dart';

/// Keeps the user's preferences (SET-01).
abstract interface class SettingsRepository {
  /// The saved settings, or the defaults on first launch.
  AppSettings load();

  /// Saves [settings].
  Future<void> save(AppSettings settings);
}
