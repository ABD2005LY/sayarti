import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/validation/field_error.dart';
import 'package:sayarti/features/garage/domain/entities/car_draft.dart';
import 'package:sayarti/features/garage/domain/usecases/validate_car.dart';

import '../../../helpers/fixtures.dart';

void main() {
  const validate = ValidateCar();

  CarDraft draft({int? year = 2020, int? avg = 40}) => CarDraft(
    make: 'Toyota',
    model: 'Yaris',
    year: year,
    plate: '5-123456',
    odometer: 50000,
    avgDailyKm: avg,
    insuranceExpiry: dayFromToday(100),
    registrationExpiry: dayFromToday(100),
  );

  group('ValidateCar (CAR-01)', () {
    test('a complete draft has no errors', () {
      expect(validate(draft(), testToday), isEmpty);
    });

    test('every required field is reported', () {
      final errors = validate(const CarDraft(), testToday);
      expect(errors.keys, containsAll(CarField.values));
      expect(errors[CarField.make]?.code, FieldErrorCode.required);
      expect(errors[CarField.odometer]?.code, FieldErrorCode.positive);
    });

    test('the year must be between 1980 and next year', () {
      expect(
        validate(draft(year: 1979), testToday)[CarField.year]?.limit,
        2027,
      );
      expect(validate(draft(year: 1980), testToday), isEmpty);
      expect(validate(draft(year: 2027), testToday), isEmpty);
      expect(
        validate(draft(year: 2028), testToday)[CarField.year]?.code,
        FieldErrorCode.yearRange,
      );
    });

    test('the daily average must be believable', () {
      expect(validate(draft(avg: 0), testToday), contains(CarField.avgDailyKm));
      expect(
        validate(draft(avg: 1501), testToday),
        contains(CarField.avgDailyKm),
      );
      expect(validate(draft(avg: 1500), testToday), isEmpty);
    });
  });
}
