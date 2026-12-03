import 'dart:math' as math;

import 'package:sayarti/features/garage/domain/entities/car.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_entry.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/maintenance/domain/usecases/estimate_odometer.dart';
import 'package:sayarti/features/reports/domain/entities/spending_summary.dart';

/// Totals what the owner spent over the last months (REP-01).
class SummarizeSpending {
  /// Creates the use case.
  const new({this._estimate = const EstimateOdometer()});

  final EstimateOdometer _estimate;

  /// Summarises [services] of [cars] over the [months] calendar months that
  /// end with the month of [today] (6 or 12 in the app).
  ///
  /// Cost per km divides the total by the distance driven in the period: for
  /// each car, today's estimated odometer minus its lowest reading in the
  /// period.
  SpendingSummary call({
    required List<ServiceEntry> services,
    required List<Car> cars,
    required int months,
    required DateTime today,
  }) {
    final start = DateTime(today.year, today.month - months + 1);
    final inPeriod = services
        .where((s) => !s.date.isBefore(start) && !s.date.isAfter(today))
        .toList();

    final monthly = <MonthTotal>[];
    for (var i = 0; i < months; i++) {
      final month = DateTime(start.year, start.month + i);
      final total = inPeriod
          .where(
            (s) => s.date.year == month.year && s.date.month == month.month,
          )
          .fold<double>(0, (sum, s) => sum + s.cost);
      monthly.add(MonthTotal(month: month, total: total));
    }

    final perType = <ServiceType, double>{};
    for (final s in inPeriod) {
      perType[s.type] = (perType[s.type] ?? 0) + s.cost;
    }
    final byType = [
      for (final MapEntry(:key, :value) in perType.entries)
        if (value > 0) TypeTotal(type: key, total: value),
    ]..sort((a, b) => b.total.compareTo(a.total));

    final total = inPeriod.fold<double>(0, (sum, s) => sum + s.cost);
    var distance = 0;
    for (final car in cars) {
      final readings = inPeriod
          .where((s) => s.carId == car.id)
          .map((s) => s.km);
      if (readings.isEmpty) continue;
      final lowest = readings.reduce(math.min);
      distance += math.max(0, _estimate(car.usage, today) - lowest);
    }

    return SpendingSummary(
      total: total,
      count: inPeriod.length,
      perKm: distance > 0 ? total / distance : null,
      monthly: monthly,
      byType: byType,
    );
  }
}
