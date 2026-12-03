import 'package:sayarti/features/maintenance/domain/entities/service_entry.dart';
import 'package:sayarti/features/workshop/domain/entities/workshop_customer.dart';

/// The workshop's own view of its customers and work (WS-03).
abstract interface class WorkshopRepository {
  /// The cars [workshopId] has serviced; emits again after every change.
  Stream<List<WorkshopCustomer>> watchCustomers(String workshopId);

  /// The services [workshopId] added on [day], newest first.
  Stream<List<ServiceEntry>> watchAddedOn(String workshopId, DateTime day);
}
