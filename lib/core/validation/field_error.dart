/// Why a form field is invalid, independent of language.
enum FieldErrorCode {
  /// The field is empty.
  required,

  /// The number must be greater than zero.
  positive,

  /// The year is outside 1980 to next year (CAR-01).
  yearRange,

  /// The date is after today (MAINT-01).
  future,

  /// The odometer is lower than the last record (CAR-02).
  kmLower,

  /// The email address is malformed (AUTH-01).
  email,

  /// The password is shorter than eight characters (AUTH-01).
  password,
}

/// A validation error for one field; the presentation layer translates it.
class FieldError {
  /// Creates an error; [limit] carries the number the message needs, such as
  /// the last odometer reading or the latest allowed year.
  const new(this.code, {this.limit});

  /// What is wrong.
  final FieldErrorCode code;

  /// The bound that was broken, when the message shows one.
  final int? limit;

  @override
  String toString() => 'FieldError($code, limit: $limit)';
}
