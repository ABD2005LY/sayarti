import 'package:sayarti/features/maintenance/domain/entities/oil_type.dart';

/// How a car is driven: the facts the maintenance rules need about it.
///
/// Kept separate from the garage feature's full car entity so the maintenance
/// domain does not depend on another feature.
class VehicleUsage {
  /// Creates the usage profile of one car.
  const new({
    required this.lastKm,
    required this.lastKmDate,
    required this.avgDailyKm,
    required this.oilType,
  });

  /// The most recent odometer reading entered by the owner or a workshop.
  final int lastKm;

  /// Calendar day of [lastKm].
  final DateTime lastKmDate;

  /// Average distance driven per day, used to estimate between readings.
  final int avgDailyKm;

  /// Oil grade used in this car; decides the oil-change interval.
  final OilType oilType;
}
