import 'package:sayarti/core/validation/field_error.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_draft.dart';

/// The fields of the add-service form that can be invalid.
enum ServiceField {
  /// The odometer reading.
  km,

  /// The service day.
  date,

  /// The cost.
  cost,
}

/// Validates the add-service form (MAINT-01).
class ValidateService {
  /// Creates the validator; it holds no state.
  const new();

  /// Returns one error per invalid field of [draft]; empty when it can be
  /// saved.
  ///
  /// A reading dated on or after the car's last odometer record
  /// ([lastKmDate]) may not be lower than [lastKm]. Older receipts are
  /// allowed below it, because owners often log past services late.
  Map<ServiceField, FieldError> call(
    ServiceDraft draft, {
    required int lastKm,
    required DateTime lastKmDate,
    required DateTime today,
  }) {
    final errors = <ServiceField, FieldError>{};
    final km = draft.km;
    final date = draft.date;

    if (km == null || km <= 0) {
      errors[ServiceField.km] = const FieldError(FieldErrorCode.positive);
    }
    if (date == null) {
      errors[ServiceField.date] = const FieldError(FieldErrorCode.required);
    } else if (date.isAfter(today)) {
      errors[ServiceField.date] = const FieldError(FieldErrorCode.future);
    } else if (km != null && km > 0 && !date.isBefore(lastKmDate)) {
      if (km < lastKm) {
        errors[ServiceField.km] = FieldError(
          FieldErrorCode.kmLower,
          limit: lastKm,
        );
      }
    }
    final cost = draft.cost;
    if (cost != null && cost < 0) {
      errors[ServiceField.cost] = const FieldError(FieldErrorCode.positive);
    }
    return errors;
  }
}
