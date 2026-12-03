import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/garage/domain/entities/car.dart';
import 'package:sayarti/features/garage/domain/entities/car_draft.dart';

/// Reads and writes an owner's cars (CAR-01 to CAR-03).
abstract interface class CarRepository {
  /// The cars of [ownerId], oldest first; emits again after every change.
  Stream<List<Car>> watchCars(String ownerId);

  /// One car, or null once it is deleted; emits again after every change.
  Stream<Car?> watchCar(String carId);

  /// Returns the car with [carId], or null.
  Car? carById(String carId);

  /// Adds a car built from a validated [draft] for [ownerId].
  Future<Result<Car>> addCar(String ownerId, CarDraft draft);

  /// Records a new odometer reading of [km] on [date]; fails with
  /// `OdometerLowerFailure` when it is below the last one (CAR-02).
  Future<Result<Car>> updateOdometer(String carId, int km, DateTime date);

  /// Deletes every car of [ownerId] (SET-02).
  Future<Result<void>> deleteCarsOf(String ownerId);
}
