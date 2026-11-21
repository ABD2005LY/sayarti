import 'dart:math' as math;

import 'package:sayarti/core/time/calendar.dart';
import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';
import 'package:sayarti/features/maintenance/domain/entities/lead_time.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_record.dart';
import 'package:sayarti/features/maintenance/domain/entities/vehicle_usage.dart';
import 'package:sayarti/features/maintenance/domain/usecases/calculate_next_service.dart';
import 'package:sayarti/features/maintenance/domain/usecases/estimate_odometer.dart';

/// Decides how urgent the next service is today.
///
/// Combines the next due point (MAINT-03) with the estimated odometer
/// (MAINT-04). "Overdue" wins over "due soon": once either the distance or the
/// date has passed, the owner must act. See spec MAINT-03.
class EvaluateDueStatus {
  /// Creates the use case from its two building blocks.
  const new({
    this._calculateNext = const CalculateNextService(),
    this._estimateOdometer = const EstimateOdometer(),
  });

  final CalculateNextService _calculateNext;
  final EstimateOdometer _estimateOdometer;

  /// Returns the status of the service after [last] for [car] on [today], or
  /// null when that service type has no schedule.
  DueStatus? call(
    ServiceRecord last,
    VehicleUsage car,
    DateTime today, {
    LeadTime lead = const LeadTime(),
  }) {
    final next = _calculateNext(last, car.oilType);
    if (next == null) return null;

    final estimatedKm = _estimateOdometer(car, today);
    final dueKm = next.dueKm;
    final kmLeft = dueKm == null ? null : dueKm - estimatedKm;
    final daysLeft = daysBetween(today, next.dueDate);

    final kmInterval = next.interval.km;
    final kmUsed = kmInterval == null
        ? 0.0
        : (estimatedKm - last.km) / kmInterval;
    final totalDays = daysBetween(last.date, next.dueDate);
    final timeUsed = daysBetween(last.date, today) / totalDays;
    // Whichever limit is closer decides how full the progress bar is.
    final progress = math.max(kmUsed, timeUsed).clamp(0.0, 1.0);

    final overdue = (kmLeft != null && kmLeft < 0) || daysLeft < 0;
    final soon = (kmLeft != null && kmLeft <= lead.km) || daysLeft <= lead.days;

    return DueStatus(
      next: next,
      estimatedKm: estimatedKm,
      kmLeft: kmLeft,
      daysLeft: daysLeft,
      progress: progress,
      level: overdue
          ? DueLevel.overdue
          : soon
          ? DueLevel.dueSoon
          : DueLevel.onTrack,
    );
  }
}
