import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/reports/domain/usecases/summarize_spending.dart';

import '../../../helpers/fixtures.dart';

void main() {
  const summarize = SummarizeSpending();
  final car = testCar();
  final services = [
    testService(type: ServiceType.oil, km: 99000, daysAgo: 2, cost: 210),
    testService(
      id: 'b',
      type: ServiceType.tires,
      km: 98000,
      daysAgo: 40,
      cost: 1400,
    ),
    testService(
      id: 'c',
      type: ServiceType.oil,
      km: 96000,
      daysAgo: 100,
      cost: 190,
    ),
    // Outside a 6-month window.
    testService(
      id: 'd',
      type: ServiceType.battery,
      km: 90000,
      daysAgo: 300,
      cost: 450,
    ),
  ];

  test('totals the last 6 months, by month and by type (REP-01)', () {
    final summary = summarize(
      services: services,
      cars: [car],
      months: 6,
      today: testToday,
    );
    expect(summary.total, 1800);
    expect(summary.count, 3);
    expect(summary.monthly, hasLength(6));
    expect(summary.monthly.first.month, DateTime(2026, 7));
    expect(summary.monthly.last.month, DateTime(2026, 12));
    expect(summary.monthly.last.total, 210);
    expect(summary.peak?.total, 1400);
    expect(summary.byType.first.type, ServiceType.tires);
    expect(
      summary.byType.map((t) => t.type),
      isNot(contains(ServiceType.battery)),
    );
  });

  test('cost per km divides by the distance driven in the period', () {
    final summary = summarize(
      services: services,
      cars: [car],
      months: 6,
      today: testToday,
    );
    // 100,000 km today minus the lowest reading in the period (96,000 km).
    expect(summary.perKm, closeTo(1800 / 4000, 1e-9));
  });

  test('12 months include older services; an empty period has no peak', () {
    expect(
      summarize(
        services: services,
        cars: [car],
        months: 12,
        today: testToday,
      ).count,
      4,
    );
    final empty = summarize(
      services: const [],
      cars: [car],
      months: 6,
      today: testToday,
    );
    expect(empty.total, 0);
    expect(empty.perKm, isNull);
    expect(empty.peak, isNull);
  });
}
