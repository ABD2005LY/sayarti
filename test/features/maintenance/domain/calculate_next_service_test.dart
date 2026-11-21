import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/features/maintenance/domain/entities/oil_type.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_record.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/maintenance/domain/usecases/calculate_next_service.dart';

void main() {
  const calculate = CalculateNextService();

  ServiceRecord record(ServiceType type, int km, DateTime date) =>
      ServiceRecord(type: type, km: km, date: date);

  group('CalculateNextService (spec MAINT-03)', () {
    test('AC1: semi-synthetic oil is due at +7,000 km or +8 months', () {
      final next = calculate(
        record(ServiceType.oil, 139800, DateTime(2026, 8)),
        OilType.semiSynthetic,
      );

      expect(next, isNotNull);
      expect(next!.dueKm, 146800);
      expect(next.dueDate, DateTime(2027, 4));
    });

    test('mineral and synthetic oil use their own intervals', () {
      final service = record(ServiceType.oil, 50000, DateTime(2026));

      final mineral = calculate(service, OilType.mineral)!;
      final synthetic = calculate(service, OilType.synthetic)!;

      expect(mineral.dueKm, 55000);
      expect(mineral.dueDate, DateTime(2026, 7));
      expect(synthetic.dueKm, 60000);
      expect(synthetic.dueDate, DateTime(2027));
    });

    test('an oil filter follows the oil interval', () {
      final next = calculate(
        record(ServiceType.oilFilter, 10000, DateTime(2026)),
        OilType.synthetic,
      )!;

      expect(next.dueKm, 20000);
    });

    test('types other than oil ignore the oil type', () {
      final service = record(ServiceType.brakes, 30000, DateTime(2026));

      final a = calculate(service, OilType.mineral)!;
      final b = calculate(service, OilType.synthetic)!;

      expect(a.dueKm, 50000);
      expect(a.dueKm, b.dueKm);
      expect(a.dueDate, b.dueDate);
    });

    test('AC2: a battery has a due date but no due km', () {
      final next = calculate(
        record(ServiceType.battery, 80000, DateTime(2026, 5, 10)),
        OilType.semiSynthetic,
      )!;

      expect(next.dueKm, isNull);
      expect(next.dueDate, DateTime(2028, 5, 10));
    });

    test('AC3: "other" has no interval, so no due point', () {
      final next = calculate(
        record(ServiceType.other, 80000, DateTime(2026, 5, 10)),
        OilType.semiSynthetic,
      );

      expect(next, isNull);
    });
  });
}
