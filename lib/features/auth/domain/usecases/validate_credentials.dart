import 'package:sayarti/core/validation/field_error.dart';

/// Checks sign-in and sign-up input before any request is sent (AUTH-01).
class ValidateCredentials {
  /// Creates the validator; it holds no state.
  const new();

  /// Shortest password accepted, from requirement AUTH-01.
  static const int minPasswordLength = 8;

  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Returns the error for [value] as an email address, or null if valid.
  FieldError? email(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return const FieldError(FieldErrorCode.required);
    if (!_email.hasMatch(trimmed)) {
      return const FieldError(FieldErrorCode.email);
    }
    return null;
  }

  /// Returns the error for [value] as a password, or null if valid.
  FieldError? password(String value) {
    if (value.isEmpty) return const FieldError(FieldErrorCode.required);
    if (value.length < minPasswordLength) {
      return const FieldError(FieldErrorCode.password);
    }
    return null;
  }

  /// Returns the error for [value] as a person's name, or null if valid.
  FieldError? name(String value) =>
      value.trim().isEmpty ? const FieldError(FieldErrorCode.required) : null;
}
