import 'dart:math' as math;

import 'package:sayarti/core/time/calendar.dart';
import 'package:sayarti/features/maintenance/domain/entities/vehicle_usage.dart';

/// Estimates today's odometer reading between the owner's updates.
///
/// Owners forget to update the odometer, so distance-based reminders would
/// drift without an estimate: last reading + average daily km x days since.
/// The estimate never goes below the last real reading. See spec MAINT-04.
class EstimateOdometer {
  /// Creates the use case; it holds no state.
  const new();

  /// Returns the estimated reading of [car] on [today], in whole kilometres.
  ///
  /// [today] is passed in rather than read from the clock so the rule can be
  /// tested for any date.
  int call(VehicleUsage car, DateTime today) {
    final days = math.max(0, daysBetween(car.lastKmDate, today));
    return car.lastKm + car.avgDailyKm * days;
  }
}
