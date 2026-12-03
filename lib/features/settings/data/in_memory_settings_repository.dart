import 'package:sayarti/features/settings/domain/entities/app_settings.dart';
import 'package:sayarti/features/settings/domain/repositories/settings_repository.dart';

/// Keeps settings for the running session only.
///
/// Enough for the Milestone 2 demo; T-012 persists them with
/// shared_preferences behind the same interface.
class InMemorySettingsRepository implements SettingsRepository {
  /// Creates the repository with the given starting settings.
  new([this._settings = const AppSettings()]);

  AppSettings _settings;

  @override
  AppSettings load() => _settings;

  @override
  Future<void> save(AppSettings settings) async => _settings = settings;
}
