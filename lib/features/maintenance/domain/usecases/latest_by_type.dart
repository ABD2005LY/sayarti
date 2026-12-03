import 'package:sayarti/features/maintenance/domain/entities/service_record.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';

/// Finds the most recent service of each type.
///
/// The next due point is always counted from the latest service of a type,
/// so this feeds every status shown in the app. See spec MAINT-03.
class LatestByType {
  /// Creates the use case; it holds no state.
  const new();

  /// Returns the latest record per type: the later date wins, and on the same
  /// day the higher odometer reading wins.
  Map<ServiceType, T> call<T extends ServiceRecord>(Iterable<T> records) {
    final latest = <ServiceType, T>{};
    for (final record in records) {
      final current = latest[record.type];
      if (current == null ||
          record.date.isAfter(current.date) ||
          (record.date == current.date && record.km > current.km)) {
        latest[record.type] = record;
      }
    }
    return latest;
  }
}
