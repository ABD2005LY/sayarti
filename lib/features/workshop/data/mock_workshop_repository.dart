import 'package:sayarti/core/data/watch_value.dart';
import 'package:sayarti/features/auth/domain/repositories/auth_repository.dart';
import 'package:sayarti/features/garage/data/mock_car_repository.dart';
import 'package:sayarti/features/maintenance/data/mock_service_repository.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_entry.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/maintenance/domain/usecases/latest_by_type.dart';
import 'package:sayarti/features/workshop/domain/entities/workshop_customer.dart';
import 'package:sayarti/features/workshop/domain/repositories/workshop_repository.dart';

/// An in-memory [WorkshopRepository] computed from the mock cars and
/// services.
class MockWorkshopRepository implements WorkshopRepository {
  /// Creates the repository on top of the other mocks.
  new({required this._cars, required this._services, required this._auth});

  final MockCarRepository _cars;
  final MockServiceRepository _services;
  final AuthRepository _auth;

  @override
  Stream<List<WorkshopCustomer>> watchCustomers(String workshopId) =>
      watchValue([_cars.changes, _services.changes], () {
        final all = _services.all;
        final visits = <String, DateTime>{};
        for (final s in all.where((s) => s.addedBy.id == workshopId)) {
          final last = visits[s.carId];
          if (last == null || s.date.isAfter(last)) visits[s.carId] = s.date;
        }
        return [
          for (final MapEntry(key: carId, value: lastVisit) in visits.entries)
            if (_cars.carById(carId) case final car?)
              WorkshopCustomer(
                car: car,
                ownerName: _auth.userById(car.ownerId)?.name ?? '',
                ownerPhone: _auth.userById(car.ownerId)?.phone ?? '',
                lastVisit: lastVisit,
                lastOilChange: const LatestByType()(
                  all.where((s) => s.carId == carId),
                )[ServiceType.oil],
              ),
        ];
      });

  @override
  Stream<List<ServiceEntry>> watchAddedOn(String workshopId, DateTime day) =>
      watchValue(
        [_services.changes],
        () => [
          for (final s in _services.all)
            if (s.addedBy.id == workshopId && s.date == day) s,
        ],
      );
}
