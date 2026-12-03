import 'package:sayarti/core/validation/field_error.dart';

/// Validates a new odometer reading (CAR-02).
///
/// Odometers only go forward, so a lower value is a typing mistake; the
/// Security Rules reject it too, this check only gives a faster message.
class ValidateOdometer {
  /// Creates the validator; it holds no state.
  const new();

  /// Returns the error for [km] given the last reading [lastKm], or null.
  FieldError? call(int? km, int lastKm) {
    if (km == null || km <= 0) return const FieldError(FieldErrorCode.positive);
    if (km < lastKm) return FieldError(FieldErrorCode.kmLower, limit: lastKm);
    return null;
  }
}
