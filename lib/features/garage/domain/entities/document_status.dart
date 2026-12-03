import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';

/// The two car documents that expire (REM-02).
enum CarDocument {
  /// The insurance policy.
  insurance,

  /// The registration (licence) of the car.
  registration,
}

/// How close a document is to expiry.
class DocumentStatus {
  /// Creates a status.
  const new({required this.daysLeft, required this.level});

  /// Calendar days until expiry; negative when already expired.
  final int daysLeft;

  /// Overdue once expired, due soon in the last 30 days.
  final DueLevel level;
}
