import 'package:sayarti/features/maintenance/domain/entities/oil_type.dart';
import 'package:sayarti/features/maintenance/domain/entities/vehicle_usage.dart';

/// One car in an owner's garage (CAR-01).
class Car {
  /// Creates a car.
  const new({
    required this.id,
    required this.ownerId,
    required this.make,
    required this.model,
    required this.year,
    required this.plate,
    required this.lastKm,
    required this.lastKmDate,
    required this.avgDailyKm,
    required this.oilType,
    required this.insuranceExpiry,
    required this.registrationExpiry,
  });

  /// The document id.
  final String id;

  /// The uid of the owner; only this user may read the car (NFR-SEC-01).
  final String ownerId;

  /// The manufacturer, such as Hyundai.
  final String make;

  /// The model, such as Elantra.
  final String model;

  /// The model year.
  final int year;

  /// The licence plate as written on the car.
  final String plate;

  /// The latest real odometer reading.
  final int lastKm;

  /// The calendar day of [lastKm].
  final DateTime lastKmDate;

  /// Average kilometres per day, used to estimate the odometer (MAINT-04).
  final int avgDailyKm;

  /// The oil grade, which sets the oil-change interval (MAINT-03).
  final OilType oilType;

  /// The day the insurance expires (REM-02).
  final DateTime insuranceExpiry;

  /// The day the registration expires (REM-02).
  final DateTime registrationExpiry;

  /// The make and model, as shown on cards: `Hyundai Elantra`.
  String get name => '$make $model';

  /// The facts the maintenance rules need about this car.
  VehicleUsage get usage => VehicleUsage(
    lastKm: lastKm,
    lastKmDate: lastKmDate,
    avgDailyKm: avgDailyKm,
    oilType: oilType,
  );

  /// Returns a copy with a new odometer reading or expiry dates.
  Car copyWith({
    int? lastKm,
    DateTime? lastKmDate,
    DateTime? insuranceExpiry,
    DateTime? registrationExpiry,
  }) => Car(
    id: id,
    ownerId: ownerId,
    make: make,
    model: model,
    year: year,
    plate: plate,
    lastKm: lastKm ?? this.lastKm,
    lastKmDate: lastKmDate ?? this.lastKmDate,
    avgDailyKm: avgDailyKm,
    oilType: oilType,
    insuranceExpiry: insuranceExpiry ?? this.insuranceExpiry,
    registrationExpiry: registrationExpiry ?? this.registrationExpiry,
  );
}
