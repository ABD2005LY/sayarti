import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/validation/field_error.dart';
import 'package:sayarti/features/garage/domain/usecases/validate_odometer.dart';

void main() {
  const validate = ValidateOdometer();

  test('a reading lower than the last record is rejected (CAR-02)', () {
    final error = validate(99999, 100000);
    expect(error?.code, FieldErrorCode.kmLower);
    expect(error?.limit, 100000);
  });

  test('an empty or zero reading is rejected', () {
    expect(validate(null, 100)?.code, FieldErrorCode.positive);
    expect(validate(0, 0)?.code, FieldErrorCode.positive);
  });

  test('an equal or higher reading is accepted', () {
    expect(validate(100000, 100000), isNull);
    expect(validate(100500, 100000), isNull);
  });
}
