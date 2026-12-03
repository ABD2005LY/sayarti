import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:sayarti/core/time/today_provider.dart';
import 'package:sayarti/features/garage/presentation/providers/garage_providers.dart';
import 'package:sayarti/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:sayarti/features/reminders/domain/entities/reminder.dart';
import 'package:sayarti/features/reminders/domain/usecases/build_reminders.dart';
import 'package:sayarti/features/settings/presentation/providers/settings_controller.dart';

/// Snoozed reminder ids and the day they come back.
final snoozeProvider =
    NotifierProvider<SnoozeController, Map<String, DateTime>>(
      SnoozeController.new,
    );

/// Every reminder of the owner's cars, most urgent first (REM-01, REM-02).
final remindersProvider = Provider<AsyncValue<List<Reminder>>>((ref) {
  final cars = ref.watch(carsProvider);
  final services = ref.watch(ownerServicesProvider);
  if (cars.hasError) return AsyncError(cars.error!, cars.stackTrace!);
  if (services.hasError) {
    return AsyncError(services.error!, services.stackTrace!);
  }
  if (!cars.hasValue || !services.hasValue) return const AsyncLoading();
  return AsyncData(
    const BuildReminders()(
      cars: cars.requireValue,
      services: services.requireValue,
      today: ref.watch(todayProvider),
      lead: ref.watch(settingsProvider).leadTime,
      snoozedUntil: ref.watch(snoozeProvider),
    ),
  );
});

/// The next services and documents of one car, for car details.
final ProviderFamily<AsyncValue<List<Reminder>>, String> carRemindersProvider =
    Provider.family<AsyncValue<List<Reminder>>, String>((ref, carId) {
      final car = ref.watch(carProvider(carId));
      final services = ref.watch(carServicesProvider(carId));
      if (car.hasError) return AsyncError(car.error!, car.stackTrace!);
      if (!car.hasValue || !services.hasValue) return const AsyncLoading();
      final value = car.requireValue;
      if (value == null) return const AsyncData([]);
      return AsyncData(
        const BuildReminders()(
          cars: [value],
          services: services.requireValue,
          today: ref.watch(todayProvider),
          lead: ref.watch(settingsProvider).leadTime,
        ),
      );
    });

/// View model of the snooze action on the reminders screen.
class SnoozeController extends Notifier<Map<String, DateTime>> {
  /// How long a snooze lasts.
  static const int snoozeDays = 7;

  @override
  Map<String, DateTime> build() => const {};

  /// Hides [reminderId] for [snoozeDays] days from [today].
  void snooze(String reminderId, DateTime today) => state = {
    ...state,
    reminderId: DateTime(today.year, today.month, today.day + snoozeDays),
  };

  /// Shows [reminderId] again, for the undo action.
  void cancel(String reminderId) => state = {...state}..remove(reminderId);
}
