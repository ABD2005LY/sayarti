import 'package:sayarti/features/garage/domain/entities/car.dart';
import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';

/// What a reminder is about.
enum ReminderKind {
  /// A service, such as an oil change (REM-01).
  service,

  /// The insurance renewal (REM-02).
  insurance,

  /// The registration renewal (REM-02).
  registration,
}

/// One thing the owner should hear about.
class Reminder {
  /// Creates a reminder.
  const new({
    required this.car,
    required this.kind,
    required this.level,
    required this.daysLeft,
    required this.dueDate,
    this.serviceType,
    this.kmLeft,
    this.progress = 0,
  });

  /// The car it belongs to.
  final Car car;

  /// Service or document.
  final ReminderKind kind;

  /// The service type when [kind] is [ReminderKind.service].
  final ServiceType? serviceType;

  /// How urgent it is.
  final DueLevel level;

  /// Days left until it is due; negative when late.
  final int daysLeft;

  /// Kilometres left, for distance-based services.
  final int? kmLeft;

  /// The due day.
  final DateTime dueDate;

  /// Share of the interval used, from 0 to 1; 0 for documents.
  final double progress;

  /// A stable id, used to remember snoozes: `carId:oil`.
  String get id => '${car.id}:${serviceType?.name ?? kind.name}';
}
