import 'package:sayarti/features/garage/domain/entities/car.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_record.dart';

/// A car the workshop has serviced before (WS-03).
class WorkshopCustomer {
  /// Creates a customer entry.
  const new({
    required this.car,
    required this.ownerName,
    required this.ownerPhone,
    required this.lastVisit,
    this.lastOilChange,
  });

  /// The car.
  final Car car;

  /// The owner's name.
  final String ownerName;

  /// The owner's phone, for the call button.
  final String ownerPhone;

  /// The day of the workshop's latest service on this car.
  final DateTime lastVisit;

  /// The car's latest oil change by anyone, which decides how soon the
  /// customer is due back.
  final ServiceRecord? lastOilChange;
}
