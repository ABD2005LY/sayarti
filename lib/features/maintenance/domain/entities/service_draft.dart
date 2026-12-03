import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';

/// The fields of the add-service form, before they are validated (MAINT-01).
class ServiceDraft {
  /// Creates a draft.
  const new({
    required this.type,
    this.km,
    this.date,
    this.cost,
    this.notes = '',
  });

  /// What was done.
  final ServiceType type;

  /// The odometer reading at the service.
  final int? km;

  /// The calendar day of the service.
  final DateTime? date;

  /// The cost in Libyan dinars; null when unknown.
  final double? cost;

  /// Free text.
  final String notes;
}
