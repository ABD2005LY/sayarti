import 'package:sayarti/features/maintenance/domain/entities/service_interval.dart';

/// When the next service of a type is due.
class NextService {
  /// Creates a due point; [dueKm] is null for time-only intervals.
  const new({required this.dueDate, required this.interval, this.dueKm});

  /// Odometer reading at which the service is due, if distance matters.
  final int? dueKm;

  /// Calendar day on which the service is due.
  final DateTime dueDate;

  /// The interval this due point was calculated from.
  final ServiceInterval interval;
}
