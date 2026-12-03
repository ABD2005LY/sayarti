import 'package:sayarti/core/time/calendar.dart';
import 'package:sayarti/features/garage/domain/entities/document_status.dart';
import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';

/// Decides whether insurance or registration needs renewing (REM-02).
///
/// Documents warn 30 days ahead: a renewal at the traffic office usually
/// takes that long, so a later warning would be too late to act on.
class EvaluateDocumentStatus {
  /// Creates the use case; it holds no state.
  const new();

  /// Days before expiry when the warning starts, from REM-02.
  static const int warningDays = 30;

  /// Returns the status of a document expiring on [expiry], seen on [today].
  DocumentStatus call(DateTime expiry, DateTime today) {
    final daysLeft = daysBetween(today, expiry);
    return DocumentStatus(
      daysLeft: daysLeft,
      level: daysLeft < 0
          ? DueLevel.overdue
          : daysLeft <= warningDays
          ? DueLevel.dueSoon
          : DueLevel.onTrack,
    );
  }
}
