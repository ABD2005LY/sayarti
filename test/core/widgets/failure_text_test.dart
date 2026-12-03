import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/validation/field_error.dart';
import 'package:sayarti/core/widgets/failure_text.dart';

void main() {
  const failures = <Failure>[
    NetworkFailure(),
    ServerFailure(),
    InvalidCredentialsFailure(),
    EmailInUseFailure(),
    PermissionFailure(),
    NotFoundFailure(),
    TokenExpiredFailure(),
    TokenUsedFailure(),
    NoActiveTokenFailure(),
    InvalidTokenFailure(),
    OdometerLowerFailure(145200),
    UnknownFailure(),
  ];

  for (final code in const ['en', 'ar']) {
    final l10n = lookupAppLocalizations(Locale(code));
    final fmt = AppFormat(code);

    test('every failure has its own message in "$code"', () {
      final messages = failures.map((f) => f.message(l10n, fmt)).toList();
      expect(messages, everyElement(isNotEmpty));
      expect(messages.toSet(), hasLength(failures.length));
    });

    test('every field error has a message in "$code"', () {
      for (final code in FieldErrorCode.values) {
        expect(FieldError(code, limit: 1980).message(l10n, fmt), isNotEmpty);
      }
    });
  }

  test('the odometer message names the last reading', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(
      const OdometerLowerFailure(145200).message(l10n, AppFormat('en')),
      contains('145,200'),
    );
  });
}
