import 'package:sayarti/core/time/calendar.dart';
import 'package:sayarti/features/garage/domain/entities/car.dart';
import 'package:sayarti/features/garage/domain/entities/document_status.dart';
import 'package:sayarti/features/garage/domain/usecases/evaluate_document_status.dart';
import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';
import 'package:sayarti/features/maintenance/domain/entities/lead_time.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_entry.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/maintenance/domain/usecases/evaluate_due_status.dart';
import 'package:sayarti/features/maintenance/domain/usecases/latest_by_type.dart';
import 'package:sayarti/features/reminders/domain/entities/reminder.dart';

/// Lists everything the owner should hear about, most urgent first
/// (REM-01, REM-02).
///
/// Each car contributes the next due point of every service type it has a
/// record for, plus its two documents. The oil filter follows the oil change,
/// so one reminder covers both.
class BuildReminders {
  /// Creates the use case from its building blocks.
  const new({
    this._evaluate = const EvaluateDueStatus(),
    this._documents = const EvaluateDocumentStatus(),
    this._latest = const LatestByType(),
  });

  final EvaluateDueStatus _evaluate;
  final EvaluateDocumentStatus _documents;
  final LatestByType _latest;

  /// Returns the reminders for [cars] given their [services] on [today].
  ///
  /// A reminder whose id is in [snoozedUntil] stays hidden while that day is
  /// after [today].
  List<Reminder> call({
    required List<Car> cars,
    required List<ServiceEntry> services,
    required DateTime today,
    LeadTime lead = const LeadTime(),
    Map<String, DateTime> snoozedUntil = const {},
  }) {
    final reminders = <Reminder>[];
    for (final car in cars) {
      final latest = _latest(services.where((s) => s.carId == car.id));
      for (final MapEntry(key: type, value: last) in latest.entries) {
        if (type == ServiceType.oilFilter) continue;
        final status = _evaluate(last, car.usage, today, lead: lead);
        if (status == null) continue;
        reminders.add(
          Reminder(
            car: car,
            kind: ReminderKind.service,
            serviceType: type,
            level: status.level,
            daysLeft: status.daysLeft,
            kmLeft: status.kmLeft,
            dueDate: status.next.dueDate,
            progress: status.progress,
          ),
        );
      }
      reminders
        ..add(_document(car, CarDocument.insurance, today))
        ..add(_document(car, CarDocument.registration, today));
    }

    final visible = reminders.where((r) {
      final until = snoozedUntil[r.id];
      return until == null || !until.isAfter(today);
    }).toList();
    return visible..sort(compareByUrgency);
  }

  /// Overdue first, then due soon, then on track; earlier due days first.
  static int compareByUrgency(Reminder a, Reminder b) {
    final byLevel = b.level.index.compareTo(a.level.index);
    return byLevel != 0 ? byLevel : a.daysLeft.compareTo(b.daysLeft);
  }

  Reminder _document(Car car, CarDocument document, DateTime today) {
    final expiry = switch (document) {
      CarDocument.insurance => car.insuranceExpiry,
      CarDocument.registration => car.registrationExpiry,
    };
    final status = _documents(expiry, today);
    return Reminder(
      car: car,
      kind: switch (document) {
        CarDocument.insurance => ReminderKind.insurance,
        CarDocument.registration => ReminderKind.registration,
      },
      level: status.level,
      daysLeft: status.daysLeft,
      dueDate: calendarDay(expiry),
    );
  }
}

/// The urgency levels in display order, most urgent first.
const List<DueLevel> levelsByUrgency = [
  DueLevel.overdue,
  DueLevel.dueSoon,
  DueLevel.onTrack,
];
