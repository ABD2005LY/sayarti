import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/features/maintenance/domain/entities/oil_type.dart';
import 'package:sayarti/features/maintenance/domain/entities/vehicle_usage.dart';
import 'package:sayarti/features/maintenance/domain/usecases/estimate_odometer.dart';

void main() {
  const estimate = EstimateOdometer();
  final today = DateTime(2026, 11, 20);

  VehicleUsage usage({required DateTime lastKmDate, int avgDailyKm = 60}) =>
      VehicleUsage(
        lastKm: 145200,
        lastKmDate: lastKmDate,
        avgDailyKm: avgDailyKm,
        oilType: OilType.semiSynthetic,
      );

  group('EstimateOdometer (spec MAINT-04)', () {
    test('AC4: last reading + daily km x days since the reading', () {
      final car = usage(lastKmDate: today.subtract(const Duration(days: 20)));

      expect(estimate(car, today), 146400);
    });

    test('returns the last reading on the day it was taken', () {
      expect(estimate(usage(lastKmDate: today), today), 145200);
    });

    test('AC5: a future reading date never lowers the estimate', () {
      final car = usage(lastKmDate: today.add(const Duration(days: 3)));

      expect(estimate(car, today), 145200);
    });

    test('a car that is not driven stays at its last reading', () {
      final car = usage(
        lastKmDate: today.subtract(const Duration(days: 90)),
        avgDailyKm: 0,
      );

      expect(estimate(car, today), 145200);
    });
  });
}
