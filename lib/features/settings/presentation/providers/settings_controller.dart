import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/auth/data/auth_providers.dart';
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';
import 'package:sayarti/features/garage/data/garage_providers.dart';
import 'package:sayarti/features/garage/presentation/providers/garage_providers.dart';
import 'package:sayarti/features/maintenance/data/maintenance_providers.dart';
import 'package:sayarti/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:sayarti/features/settings/data/settings_providers.dart';
import 'package:sayarti/features/settings/domain/entities/app_settings.dart';
import 'package:sayarti/features/settings/domain/usecases/delete_account.dart';

/// The user's preferences; the app rebuilds its locale and theme from it.
final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

/// Deleting the account (SET-02); the state shows the progress.
final accountControllerProvider =
    NotifierProvider<AccountController, AsyncValue<void>>(
      AccountController.new,
    );

/// The user's data as indented JSON, for "Export my data" (SET-02).
final exportDataProvider = Provider<String>((ref) {
  final user = ref.watch(sessionProvider);
  final cars = ref.watch(carsProvider).value ?? const [];
  final services = ref.watch(ownerServicesProvider).value ?? const [];
  String day(DateTime d) => d.toIso8601String().substring(0, 10);
  return const JsonEncoder.withIndent('  ').convert({
    'user': {
      'name': user?.name,
      'email': user?.email,
      'role': user?.role?.name,
    },
    'cars': [
      for (final car in cars)
        {
          'make': car.make,
          'model': car.model,
          'year': car.year,
          'plate': car.plate,
          'lastKm': car.lastKm,
          'oilType': car.oilType.name,
          'insuranceExpiry': day(car.insuranceExpiry),
          'registrationExpiry': day(car.registrationExpiry),
        },
    ],
    'services': [
      for (final s in services)
        {
          'carId': s.carId,
          'type': s.type.name,
          'km': s.km,
          'date': day(s.date),
          'cost': s.cost,
          'addedBy': s.addedBy.name,
        },
    ],
  });
});

/// View model of the preferences in Profile (SET-01).
class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(settingsRepositoryProvider).load();

  /// Applies [change] and saves the result.
  Future<void> change(AppSettings Function(AppSettings current) change) async {
    state = change(state);
    await ref.read(settingsRepositoryProvider).save(state);
  }
}

/// View model of "Delete account" (SET-02).
class AccountController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Deletes the account with its cars and services, then signs out.
  Future<Failure?> deleteAccount() async {
    final user = ref.read(sessionProvider);
    if (user == null) return const PermissionFailure();
    state = const AsyncLoading();
    final cars = ref.read(carsProvider).value ?? const [];
    final result = await DeleteAccount(
      auth: ref.read(authRepositoryProvider),
      cars: ref.read(carRepositoryProvider),
      services: ref.read(serviceRepositoryProvider),
    )(user.id, cars);
    state = const AsyncData(null);
    if (result case Err(:final failure)) return failure;
    ref.read(sessionProvider.notifier).markSignedOut();
    return null;
  }
}
