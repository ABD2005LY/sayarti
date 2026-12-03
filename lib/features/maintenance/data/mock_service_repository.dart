import 'dart:async';

import 'package:sayarti/core/data/watch_value.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/core/time/calendar.dart';
import 'package:sayarti/features/garage/domain/repositories/car_repository.dart';
import 'package:sayarti/features/maintenance/data/demo_services.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_author.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_draft.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_entry.dart';
import 'package:sayarti/features/maintenance/domain/repositories/service_repository.dart';
import 'package:sayarti/features/workshop/domain/repositories/qr_token_repository.dart';

/// An in-memory [ServiceRepository] seeded with the demo history.
///
/// Like the planned Firestore batch write, saving a service also consumes the
/// workshop's token and raises the car's odometer (data model, rules 3-4).
class MockServiceRepository implements ServiceRepository {
  /// Creates the repository on top of the car and token repositories.
  new({
    required this._cars,
    required this._tokens,
    List<ServiceEntry>? services,
    this.latency = const Duration(milliseconds: 300),
  }) {
    _services.addAll(services ?? demoServices(calendarDay(DateTime.now())));
  }

  /// How long each write waits.
  final Duration latency;

  final CarRepository _cars;
  final QrTokenRepository _tokens;
  final List<ServiceEntry> _services = [];
  final StreamController<void> _changes = StreamController.broadcast();
  int _sequence = 0;

  /// Fires after every write; the workshop mock listens to it.
  Stream<void> get changes => _changes.stream;

  /// Every record, newest first, for the other mock repositories.
  List<ServiceEntry> get all => _sorted(_services);

  @override
  Stream<List<ServiceEntry>> watchServices(String carId) => watchValue([
    changes,
  ], () => _sorted(_services.where((s) => s.carId == carId)));

  @override
  Stream<List<ServiceEntry>> watchServicesOfCars(List<String> carIds) {
    final wanted = carIds.toSet();
    return watchValue([
      changes,
    ], () => _sorted(_services.where((s) => wanted.contains(s.carId))));
  }

  @override
  Stream<List<ServiceEntry>> watchAddedBy(String authorId) => watchValue([
    changes,
  ], () => _sorted(_services.where((s) => s.addedBy.id == authorId)));

  @override
  Future<Result<ServiceEntry>> addService(
    String carId,
    ServiceDraft draft,
    ServiceAuthor author, {
    String? token,
  }) async {
    await Future<void>.delayed(latency);
    final car = _cars.carById(carId);
    if (car == null) return const Err(NotFoundFailure());
    final km = draft.km;
    final date = draft.date;
    if (km == null || date == null) return const Err(ValidationFailure());

    switch (author.kind) {
      case AuthorKind.owner:
        if (car.ownerId != author.id) return const Err(PermissionFailure());
      case AuthorKind.workshop:
        if (token == null) return const Err(PermissionFailure());
        final consumed = await _tokens.consume(
          token,
          workshopId: author.id,
          carId: carId,
        );
        if (consumed case Err(:final failure)) return Err(failure);
    }

    final entry = ServiceEntry(
      id: 's-new-${++_sequence}',
      carId: carId,
      type: draft.type,
      km: km,
      date: calendarDay(date),
      cost: draft.cost ?? 0,
      notes: draft.notes.trim(),
      addedBy: author,
    );
    _services.add(entry);
    if (!date.isBefore(car.lastKmDate) && km >= car.lastKm) {
      await _cars.updateOdometer(carId, km, date);
    }
    _changes.add(null);
    return Ok(entry);
  }

  @override
  Future<Result<void>> deleteService(String serviceId) async {
    final before = _services.length;
    _services.removeWhere((s) => s.id == serviceId);
    if (_services.length == before) return const Err(NotFoundFailure());
    _changes.add(null);
    return const Ok(null);
  }

  @override
  Future<Result<void>> deleteServicesOfCars(List<String> carIds) async {
    final doomed = carIds.toSet();
    _services.removeWhere((s) => doomed.contains(s.carId));
    _changes.add(null);
    return const Ok(null);
  }

  /// Newest first; on the same day the higher reading first (MAINT-02).
  static List<ServiceEntry> _sorted(Iterable<ServiceEntry> services) =>
      services.toList()..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : b.km.compareTo(a.km);
      });
}
