import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';
import 'package:sayarti/features/maintenance/domain/entities/lead_time.dart';
import 'package:sayarti/features/maintenance/domain/entities/oil_type.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_record.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/maintenance/domain/entities/vehicle_usage.dart';
import 'package:sayarti/features/maintenance/domain/usecases/evaluate_due_status.dart';

void main() {
  const evaluate = EvaluateDueStatus();
  final today = DateTime(2026, 11, 20);

  /// A car driven 60 km/day whose odometer was read today, so the estimate
  /// equals [km] and each test controls the distance left exactly.
  VehicleUsage carAt(int km) => VehicleUsage(
    lastKm: km,
    lastKmDate: today,
    avgDailyKm: 60,
    oilType: OilType.semiSynthetic,
  );

  /// Semi-synthetic oil changed at 140,000 km: due at 147,000 km.
  ServiceRecord oilChange({DateTime? on}) => ServiceRecord(
    type: ServiceType.oil,
    km: 140000,
    date: on ?? today.subtract(const Duration(days: 30)),
  );

  group('EvaluateDueStatus (spec MAINT-03, AC6 and AC7)', () {
    test('400 km left with the default lead time is "due soon"', () {
      final status = evaluate(oilChange(), carAt(146600), today)!;

      expect(status.kmLeft, 400);
      expect(status.level, DueLevel.dueSoon);
    });

    test('-1 km left is "overdue"', () {
      final status = evaluate(oilChange(), carAt(147001), today)!;

      expect(status.kmLeft, -1);
      expect(status.level, DueLevel.overdue);
    });

    test('3,000 km and about 200 days left is "on track"', () {
      final status = evaluate(oilChange(), carAt(144000), today)!;

      expect(status.kmLeft, 3000);
      expect(status.daysLeft, greaterThan(180));
      expect(status.level, DueLevel.onTrack);
    });

    test('a date that has passed is "overdue" even with km left', () {
      final status = evaluate(
        oilChange(on: DateTime(2026, 1, 10)),
        carAt(141000),
        today,
      )!;

      expect(status.daysLeft, lessThan(0));
      expect(status.level, DueLevel.overdue);
    });

    test('a custom lead time changes when "due soon" starts', () {
      final status = evaluate(
        oilChange(),
        carAt(145500),
        today,
        lead: const LeadTime(km: 2000),
      )!;

      expect(status.kmLeft, 1500);
      expect(status.level, DueLevel.dueSoon);
    });

    test('progress is the larger of km used and time used', () {
      // 3,500 of 7,000 km used (0.5); 30 of ~243 days used (~0.12).
      final status = evaluate(oilChange(), carAt(143500), today)!;

      expect(status.progress, closeTo(0.5, 0.0001));
    });

    test('AC7: progress is clamped to the 0-1 range', () {
      final over = evaluate(oilChange(), carAt(160000), today)!;
      final under = evaluate(oilChange(), carAt(139000), today)!;

      expect(over.progress, 1);
      expect(under.progress, greaterThanOrEqualTo(0));
    });

    test('a battery is judged by date only', () {
      final status = evaluate(
        ServiceRecord(
          type: ServiceType.battery,
          km: 100000,
          date: DateTime(2025, 11, 25),
        ),
        carAt(150000),
        today,
      )!;

      expect(status.kmLeft, isNull);
      expect(status.daysLeft, 370);
      expect(status.level, DueLevel.onTrack);
    });

    test('"other" services have no status', () {
      final status = evaluate(
        ServiceRecord(type: ServiceType.other, km: 1, date: today),
        carAt(1),
        today,
      );

      expect(status, isNull);
    });
  });
}
