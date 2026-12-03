import 'package:sayarti/features/maintenance/domain/entities/service_author.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_record.dart';

/// A saved service record with everything the history screen shows
/// (MAINT-01, MAINT-02).
///
/// It extends [ServiceRecord], so the due-date rules accept it directly.
class ServiceEntry extends ServiceRecord {
  /// Creates a saved record.
  const new({
    required this.id,
    required this.carId,
    required super.type,
    required super.km,
    required super.date,
    required this.cost,
    required this.addedBy,
    this.notes = '',
  });

  /// The document id.
  final String id;

  /// The car the service was done on.
  final String carId;

  /// What the owner paid, in Libyan dinars.
  final double cost;

  /// Free text such as the oil grade.
  final String notes;

  /// Who wrote the record.
  final ServiceAuthor addedBy;
}
