import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayarti/features/settings/data/in_memory_settings_repository.dart';
import 'package:sayarti/features/settings/domain/repositories/settings_repository.dart';

/// The [SettingsRepository] the app uses: in memory until T-012.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => InMemorySettingsRepository(),
);
