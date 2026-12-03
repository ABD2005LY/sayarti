import 'package:sayarti/features/maintenance/domain/entities/oil_type.dart';

/// The fields of the add-car form, before they are validated (CAR-01).
///
/// Every field is nullable or free text because the form may still be
/// incomplete; `ValidateCar` decides whether it can be saved.
class CarDraft {
  /// Creates a draft.
  const new({
    this.make = '',
    this.model = '',
    this.year,
    this.plate = '',
    this.odometer,
    this.avgDailyKm,
    this.oilType = OilType.semiSynthetic,
    this.insuranceExpiry,
    this.registrationExpiry,
  });

  /// The manufacturer.
  final String make;

  /// The model.
  final String model;

  /// The model year.
  final int? year;

  /// The licence plate.
  final String plate;

  /// The current odometer reading in kilometres.
  final int? odometer;

  /// Average kilometres driven per day.
  final int? avgDailyKm;

  /// The oil grade.
  final OilType oilType;

  /// The insurance expiry day.
  final DateTime? insuranceExpiry;

  /// The registration expiry day.
  final DateTime? registrationExpiry;
}
