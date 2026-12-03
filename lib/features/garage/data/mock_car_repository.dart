import 'dart:async';

import 'package:sayarti/core/data/watch_value.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/core/time/calendar.dart';
import 'package:sayarti/features/garage/data/demo_cars.dart';
import 'package:sayarti/features/garage/domain/entities/car.dart';
import 'package:sayarti/features/garage/domain/entities/car_draft.dart';
import 'package:sayarti/features/garage/domain/repositories/car_repository.dart';

/// An in-memory [CarRepository] seeded with the demo cars.
class MockCarRepository implements CarRepository {
  /// Creates the repository with [cars] (the demo cars by default).
  new({List<Car>? cars, this.latency = const Duration(milliseconds: 300)}) {
    for (final car in cars ?? demoCars(calendarDay(DateTime.now()))) {
      _cars[car.id] = car;
    }
  }

  /// How long each write waits, so saving states are visible in the demo.
  final Duration latency;

  final Map<String, Car> _cars = {};
  final StreamController<void> _changes = StreamController.broadcast();
  int _sequence = 0;

  /// Fires after every write; other mock repositories listen to it.
  Stream<void> get changes => _changes.stream;

  @override
  Stream<List<Car>> watchCars(String ownerId) => watchValue(
    [changes],
    () => [
      for (final car in _cars.values)
        if (car.ownerId == ownerId) car,
    ],
  );

  @override
  Stream<Car?> watchCar(String carId) =>
      watchValue([changes], () => _cars[carId]);

  @override
  Car? carById(String carId) => _cars[carId];

  @override
  Future<Result<Car>> addCar(String ownerId, CarDraft draft) async {
    await Future<void>.delayed(latency);
    final car = Car(
      id: 'c-new-${++_sequence}',
      ownerId: ownerId,
      make: draft.make.trim(),
      model: draft.model.trim(),
      year: draft.year ?? 0,
      plate: draft.plate.trim(),
      lastKm: draft.odometer ?? 0,
      lastKmDate: calendarDay(DateTime.now()),
      avgDailyKm: draft.avgDailyKm ?? 0,
      oilType: draft.oilType,
      insuranceExpiry: draft.insuranceExpiry ?? DateTime.now(),
      registrationExpiry: draft.registrationExpiry ?? DateTime.now(),
    );
    _cars[car.id] = car;
    _changes.add(null);
    return Ok(car);
  }

  @override
  Future<Result<Car>> updateOdometer(
    String carId,
    int km,
    DateTime date,
  ) async {
    await Future<void>.delayed(latency);
    final car = _cars[carId];
    if (car == null) return const Err(NotFoundFailure());
    // The Security Rules reject a lower value too (CAR-02); the mock keeps
    // the same contract so the screen's error path is exercised.
    if (km < car.lastKm) return Err(OdometerLowerFailure(car.lastKm));
    final updated = car.copyWith(lastKm: km, lastKmDate: calendarDay(date));
    _cars[carId] = updated;
    _changes.add(null);
    return Ok(updated);
  }

  @override
  Future<Result<void>> deleteCarsOf(String ownerId) async {
    _cars.removeWhere((_, car) => car.ownerId == ownerId);
    _changes.add(null);
    return const Ok(null);
  }
}
