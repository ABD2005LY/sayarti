import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';

/// One maintenance job done on a car: what, at which odometer reading, when.
///
/// Only the fields the due-date rules need live here; cost, notes and who
/// added the record belong to the data layer's full document.
class ServiceRecord {
  /// Creates a record of a [type] service done at [km] on [date].
  const new({required this.type, required this.km, required this.date});

  /// What was done.
  final ServiceType type;

  /// Odometer reading when the service was done, in whole kilometres.
  final int km;

  /// Calendar day of the service (time of day is ignored).
  final DateTime date;
}
