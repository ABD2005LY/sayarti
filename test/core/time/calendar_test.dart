import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/time/calendar.dart';

void main() {
  group('calendarDay', () {
    test('drops the time of day', () {
      expect(
        calendarDay(DateTime(2026, 11, 20, 23, 59)),
        DateTime(2026, 11, 20),
      );
    });
  });

  group('daysBetween', () {
    test('counts whole calendar days, ignoring the time of day', () {
      expect(
        daysBetween(DateTime(2026, 11, 1, 23), DateTime(2026, 11, 2, 1)),
        1,
      );
    });

    test('is negative when the second day is earlier', () {
      expect(daysBetween(DateTime(2026, 11, 20), DateTime(2026, 11, 17)), -3);
    });

    test('crosses a year boundary', () {
      expect(daysBetween(DateTime(2026, 12, 31), DateTime(2027)), 1);
    });
  });

  group('addMonths', () {
    test('adds whole months', () {
      expect(addMonths(DateTime(2026, 8), 8), DateTime(2027, 4));
    });

    test('rolls day overflow into the next month (spec edge case)', () {
      // 31 Feb 2027 does not exist, so it normalises to 3 March.
      expect(addMonths(DateTime(2027, 1, 31), 1), DateTime(2027, 3, 3));
    });

    test('handles 29 February plus one year (spec edge case)', () {
      expect(addMonths(DateTime(2028, 2, 29), 12), DateTime(2029, 3));
    });
  });
}
