import 'package:sayarti/core/time/calendar.dart';
import 'package:sayarti/features/maintenance/domain/entities/next_service.dart';
import 'package:sayarti/features/maintenance/domain/entities/oil_type.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_interval.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_record.dart';

/// Calculates when the service after [ServiceRecord] is due.
///
/// The service is due at whichever comes first: the interval's distance after
/// the last service, or its months after the last service's date. Oil ages
/// even when a car is rarely driven, so the date limit always applies.
/// See spec MAINT-03.
class CalculateNextService {
  /// Creates the use case; it holds no state.
  const new();

  /// Returns the next due point for [last] in a car using [oil], or null when
  /// the service type has no interval.
  NextService? call(ServiceRecord last, OilType oil) {
    final interval = ServiceInterval.forType(last.type, oil);
    if (interval == null) return null;

    final km = interval.km;
    return NextService(
      dueKm: km == null ? null : last.km + km,
      dueDate: addMonths(calendarDay(last.date), interval.months),
      interval: interval,
    );
  }
}
