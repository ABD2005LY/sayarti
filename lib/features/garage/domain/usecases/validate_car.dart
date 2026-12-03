import 'package:sayarti/core/validation/field_error.dart';
import 'package:sayarti/features/garage/domain/entities/car_draft.dart';

/// The fields of the add-car form that can be invalid.
enum CarField {
  /// The manufacturer.
  make,

  /// The model.
  model,

  /// The model year.
  year,

  /// The plate.
  plate,

  /// The odometer.
  odometer,

  /// The average daily distance.
  avgDailyKm,

  /// The insurance expiry.
  insuranceExpiry,

  /// The registration expiry.
  registrationExpiry,
}

/// Validates the add-car form (CAR-01).
class ValidateCar {
  /// Creates the validator; it holds no state.
  const new();

  /// Oldest model year accepted, from CAR-01.
  static const int firstYear = 1980;

  /// Highest believable average; more is a typing mistake, not a taxi.
  static const int maxDailyKm = 1500;

  /// Returns one error per invalid field of [draft]; empty when it can be
  /// saved. [today] sets the latest model year: next year's models are sold
  /// from the autumn before.
  Map<CarField, FieldError> call(CarDraft draft, DateTime today) {
    final errors = <CarField, FieldError>{};
    const required = FieldError(FieldErrorCode.required);
    const positive = FieldError(FieldErrorCode.positive);
    final maxYear = today.year + 1;

    if (draft.make.trim().isEmpty) errors[CarField.make] = required;
    if (draft.model.trim().isEmpty) errors[CarField.model] = required;
    final year = draft.year;
    if (year == null || year < firstYear || year > maxYear) {
      errors[CarField.year] = FieldError(
        FieldErrorCode.yearRange,
        limit: maxYear,
      );
    }
    if (draft.plate.trim().isEmpty) errors[CarField.plate] = required;
    final odometer = draft.odometer;
    if (odometer == null || odometer <= 0) errors[CarField.odometer] = positive;
    final avg = draft.avgDailyKm;
    if (avg == null || avg <= 0 || avg > maxDailyKm) {
      errors[CarField.avgDailyKm] = positive;
    }
    if (draft.insuranceExpiry == null) {
      errors[CarField.insuranceExpiry] = required;
    }
    if (draft.registrationExpiry == null) {
      errors[CarField.registrationExpiry] = required;
    }
    return errors;
  }
}
