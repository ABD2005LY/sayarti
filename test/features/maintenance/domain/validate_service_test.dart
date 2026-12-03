import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/validation/field_error.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_draft.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/maintenance/domain/usecases/validate_service.dart';

import '../../../helpers/fixtures.dart';

void main() {
  const validate = ValidateService();
  final lastKmDate = dayFromToday(-10);

  Map<ServiceField, FieldError> check(ServiceDraft draft) =>
      validate(draft, lastKm: 100000, lastKmDate: lastKmDate, today: testToday);

  group('ValidateService (MAINT-01)', () {
    test('a valid draft has no errors', () {
      final draft = ServiceDraft(
        type: ServiceType.oil,
        km: 100500,
        date: testToday,
        cost: 210,
      );
      expect(check(draft), isEmpty);
    });

    test('km must be positive and the date is required', () {
      final errors = check(const ServiceDraft(type: ServiceType.oil));
      expect(errors[ServiceField.km]?.code, FieldErrorCode.positive);
      expect(errors[ServiceField.date]?.code, FieldErrorCode.required);
    });

    test('the date cannot be in the future', () {
      final draft = ServiceDraft(
        type: ServiceType.oil,
        km: 100500,
        date: dayFromToday(1),
      );
      expect(check(draft)[ServiceField.date]?.code, FieldErrorCode.future);
    });

    test('a recent reading below the last record is rejected', () {
      final draft = ServiceDraft(
        type: ServiceType.oil,
        km: 99000,
        date: lastKmDate,
      );
      final error = check(draft)[ServiceField.km];
      expect(error?.code, FieldErrorCode.kmLower);
      expect(error?.limit, 100000);
    });

    test('an old receipt below the last record is accepted', () {
      final draft = ServiceDraft(
        type: ServiceType.brakes,
        km: 90000,
        date: dayFromToday(-200),
      );
      expect(check(draft), isEmpty);
    });

    test('the cost cannot be negative', () {
      final draft = ServiceDraft(
        type: ServiceType.oil,
        km: 100500,
        date: testToday,
        cost: -1,
      );
      expect(check(draft)[ServiceField.cost]?.code, FieldErrorCode.positive);
    });
  });
}
