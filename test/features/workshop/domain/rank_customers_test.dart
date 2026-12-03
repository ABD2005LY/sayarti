import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_record.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/workshop/domain/entities/workshop_customer.dart';
import 'package:sayarti/features/workshop/domain/usecases/rank_customers.dart';

import '../../../helpers/fixtures.dart';

void main() {
  const rank = RankCustomers();

  /// A customer whose last oil change was [kmAgo] km and [daysAgo] days ago;
  /// semi-synthetic oil is due every 7,000 km or 8 months.
  WorkshopCustomer customer(String id, {int? kmAgo, int daysAgo = 10}) =>
      WorkshopCustomer(
        car: testCar(id: id),
        ownerName: 'Owner $id',
        ownerPhone: '+218 91 000 0000',
        lastVisit: dayFromToday(-daysAgo),
        lastOilChange: kmAgo == null
            ? null
            : ServiceRecord(
                type: ServiceType.oil,
                km: 100000 - kmAgo,
                date: dayFromToday(-daysAgo),
              ),
      );

  final customers = [
    customer('fine', kmAgo: 1000),
    customer('never'),
    customer('late', kmAgo: 7500),
    customer('soon', kmAgo: 6800),
  ];

  test('most urgent first (WS-03)', () {
    final ranked = rank(customers, testToday);
    expect(ranked.map((c) => c.customer.car.id).take(2), ['late', 'soon']);
    expect(ranked.first.level, DueLevel.overdue);
    expect(ranked.last.oilStatus, isNull);
    expect(ranked.last.level, DueLevel.onTrack);
  });

  test('the "due soon" filter keeps only urgent customers', () {
    final ranked = rank(customers, testToday, dueSoonOnly: true);
    expect(ranked.map((c) => c.customer.car.id), ['late', 'soon']);
  });
}
