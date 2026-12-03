import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/reminders/domain/entities/reminder.dart';
import 'package:sayarti/features/reminders/domain/usecases/build_reminders.dart';

import '../../../helpers/fixtures.dart';

void main() {
  const build = BuildReminders();
  final car = testCar(insuranceInDays: 12, registrationInDays: -3);
  final services = [
    // Semi-synthetic oil 6,600 km ago: 400 km left, so due soon.
    testService(type: ServiceType.oil, km: 93400, daysAgo: 100),
    testService(id: 'f', type: ServiceType.oilFilter, km: 93400, daysAgo: 100),
    testService(id: 'b', type: ServiceType.brakes, km: 99000, daysAgo: 30),
    testService(id: 'x', type: ServiceType.other, km: 99000, daysAgo: 30),
  ];

  test(
    'one reminder per scheduled service plus both documents (REM-01/02)',
    () {
      final reminders = build(
        cars: [car],
        services: services,
        today: testToday,
      );
      final ids = reminders.map((r) => r.id).toList();
      expect(
        ids,
        containsAll([
          'car-1:oil',
          'car-1:brakes',
          'car-1:insurance',
          'car-1:registration',
        ]),
      );
      // The filter follows the oil and "other" has no schedule.
      expect(ids, isNot(contains('car-1:oilFilter')));
      expect(ids, isNot(contains('car-1:other')));
    },
  );

  test('sorted overdue, then due soon, then on track', () {
    final reminders = build(cars: [car], services: services, today: testToday);
    expect(reminders.first.kind, ReminderKind.registration);
    expect(reminders.first.level, DueLevel.overdue);
    expect(reminders.map((r) => r.level).toList(), [
      DueLevel.overdue,
      DueLevel.dueSoon,
      DueLevel.dueSoon,
      DueLevel.onTrack,
    ]);
    final oil = reminders.firstWhere((r) => r.serviceType == ServiceType.oil);
    expect(oil.kmLeft, 400);
    expect(oil.progress, greaterThan(0.9));
  });

  test('a snoozed reminder is hidden until its day', () {
    final reminders = build(
      cars: [car],
      services: services,
      today: testToday,
      snoozedUntil: {'car-1:oil': dayFromToday(7), 'car-1:brakes': testToday},
    );
    final ids = reminders.map((r) => r.id);
    expect(ids, isNot(contains('car-1:oil')));
    expect(ids, contains('car-1:brakes'));
  });

  test('a car without services still gets its documents', () {
    final reminders = build(cars: [car], services: const [], today: testToday);
    expect(reminders, hasLength(2));
    expect(levelsByUrgency.first, DueLevel.overdue);
  });
}
