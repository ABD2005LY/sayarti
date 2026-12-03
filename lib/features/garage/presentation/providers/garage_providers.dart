import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';
import 'package:sayarti/features/garage/data/garage_providers.dart';
import 'package:sayarti/features/garage/domain/entities/car.dart';
import 'package:sayarti/features/garage/domain/entities/car_draft.dart';

/// The signed-in owner's cars, live (CAR-03).
final carsProvider = StreamProvider<List<Car>>((ref) {
  final user = ref.watch(sessionProvider);
  if (user == null) return Stream.value(const []);
  return ref.watch(carRepositoryProvider).watchCars(user.id);
});

/// One car by id, live; null once deleted.
final StreamProviderFamily<Car?, String> carProvider =
    StreamProvider.family<Car?, String>(
      (ref, carId) => ref.watch(carRepositoryProvider).watchCar(carId),
    );

/// Saving the add-car form (CAR-01); the state shows the progress.
final NotifierProvider<AddCarController, AsyncValue<void>>
addCarControllerProvider =
    NotifierProvider.autoDispose<AddCarController, AsyncValue<void>>(
      AddCarController.new,
    );

/// Saving a new odometer reading (CAR-02); the state shows the progress.
final NotifierProvider<OdometerController, AsyncValue<void>>
odometerControllerProvider =
    NotifierProvider.autoDispose<OdometerController, AsyncValue<void>>(
      OdometerController.new,
    );

/// View model of the add-car screen.
class AddCarController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Saves a draft that already passed `ValidateCar`.
  Future<Result<Car>> submit(CarDraft draft) async {
    final user = ref.read(sessionProvider);
    if (user == null) return const Err(PermissionFailure());
    state = const AsyncLoading();
    final result = await ref.read(carRepositoryProvider).addCar(user.id, draft);
    if (ref.mounted) state = const AsyncData(null);
    return result;
  }
}

/// View model of the odometer update on the car details screen.
class OdometerController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Saves [km] as today's reading of [carId].
  Future<Result<Car>> update(String carId, int km) async {
    state = const AsyncLoading();
    final result = await ref
        .read(carRepositoryProvider)
        .updateOdometer(carId, km, DateTime.now());
    if (ref.mounted) state = const AsyncData(null);
    return result;
  }
}
