import 'package:sayarti/features/maintenance/domain/entities/next_service.dart';

/// How urgent a service is.
enum DueLevel {
  /// Nothing to do yet.
  onTrack,

  /// Within the owner's lead time: remind now.
  dueSoon,

  /// Past the due distance or the due date.
  overdue,
}

/// Where a service stands today.
class DueStatus {
  /// Creates a status snapshot.
  const new({
    required this.next,
    required this.estimatedKm,
    required this.daysLeft,
    required this.progress,
    required this.level,
    this.kmLeft,
  });

  /// The due point this status refers to.
  final NextService next;

  /// Today's estimated odometer reading.
  final int estimatedKm;

  /// Kilometres left until [NextService.dueKm]; negative when passed; null
  /// for time-only intervals.
  final int? kmLeft;

  /// Calendar days left until [NextService.dueDate]; negative when passed.
  final int daysLeft;

  /// Share of the interval already used, from 0 to 1.
  final double progress;

  /// The urgency derived from [kmLeft], [daysLeft] and the lead time.
  final DueLevel level;
}
