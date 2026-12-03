import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/validation/field_error.dart';

/// The translated message for a [Failure].
extension FailureText on Failure {
  /// Returns the message to show the user, never the raw error.
  String message(AppLocalizations l10n, AppFormat fmt) => switch (this) {
    NetworkFailure() => l10n.errorNetwork,
    ServerFailure() => l10n.errorServer,
    InvalidCredentialsFailure() => l10n.errorAuth,
    EmailInUseFailure() => l10n.errorExists,
    PermissionFailure() => l10n.errorPermission,
    NotFoundFailure() => l10n.errorNotFound,
    TokenExpiredFailure() => l10n.errorExpired,
    TokenUsedFailure() => l10n.errorUsed,
    NoActiveTokenFailure() => l10n.errorNoToken,
    InvalidTokenFailure() => l10n.errorBadCode,
    OdometerLowerFailure(:final lastKm) => l10n.errorKmLower(fmt.km(lastKm)),
    ValidationFailure() || UnknownFailure() => l10n.errorUnknown,
  };
}

/// The translated message for a [FieldError].
extension FieldErrorText on FieldError {
  /// Returns the message shown under the invalid field.
  String message(AppLocalizations l10n, AppFormat fmt) => switch (code) {
    FieldErrorCode.required => l10n.errorRequired,
    FieldErrorCode.positive => l10n.errorPositive,
    FieldErrorCode.yearRange => l10n.errorYear('${limit ?? ''}'),
    FieldErrorCode.future => l10n.errorFuture,
    FieldErrorCode.kmLower => l10n.errorKmLower(fmt.km(limit ?? 0)),
    FieldErrorCode.email => l10n.errorEmail,
    FieldErrorCode.password => l10n.errorPassword,
  };
}
