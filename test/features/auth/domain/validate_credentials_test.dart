import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/validation/field_error.dart';
import 'package:sayarti/features/auth/domain/usecases/validate_credentials.dart';

void main() {
  const validate = ValidateCredentials();

  group('ValidateCredentials (AUTH-01)', () {
    test('rejects an empty or malformed email', () {
      expect(validate.email('')?.code, FieldErrorCode.required);
      expect(validate.email('salem@')?.code, FieldErrorCode.email);
      expect(validate.email('salem example.com')?.code, FieldErrorCode.email);
      expect(validate.email(' salem@example.com '), isNull);
    });

    test('rejects a password under 8 characters', () {
      expect(validate.password('')?.code, FieldErrorCode.required);
      expect(validate.password('1234567')?.code, FieldErrorCode.password);
      expect(validate.password('12345678'), isNull);
    });

    test('requires a name', () {
      expect(validate.name('  ')?.code, FieldErrorCode.required);
      expect(validate.name('Salem'), isNull);
    });
  });
}
