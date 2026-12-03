import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_author.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_draft.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_entry.dart';

/// Reads and writes service records (MAINT-01, MAINT-02, WS-02).
abstract interface class ServiceRepository {
  /// The services of [carId], newest first; emits again after every change.
  Stream<List<ServiceEntry>> watchServices(String carId);

  /// The services of all [carIds], newest first, for reminders and reports.
  Stream<List<ServiceEntry>> watchServicesOfCars(List<String> carIds);

  /// The services written by [authorId], newest first, for a workshop's
  /// own list (WS-03).
  Stream<List<ServiceEntry>> watchAddedBy(String authorId);

  /// Saves a validated [draft] on [carId] as [author].
  ///
  /// A workshop must pass the QR [token] it redeemed; the token is consumed
  /// in the same write, so it cannot add a second record (WS-02). A reading
  /// newer than the car's last one also raises the car's odometer.
  Future<Result<ServiceEntry>> addService(
    String carId,
    ServiceDraft draft,
    ServiceAuthor author, {
    String? token,
  });

  /// Deletes one record; used by the undo action after saving (MAINT-01).
  Future<Result<void>> deleteService(String serviceId);

  /// Deletes every record of [carIds] (SET-02).
  Future<Result<void>> deleteServicesOfCars(List<String> carIds);
}
