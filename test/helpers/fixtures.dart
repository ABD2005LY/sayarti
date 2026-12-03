import 'package:sayarti/features/garage/domain/entities/car.dart';
import 'package:sayarti/features/maintenance/domain/entities/oil_type.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_author.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_entry.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';

/// The fixed "today" of the tests, so results never depend on the clock.
final DateTime testToday = DateTime(2026, 12, 3);

/// The calendar day [offset] days from [testToday].
DateTime dayFromToday(int offset) =>
    DateTime(testToday.year, testToday.month, testToday.day + offset);

/// An owner used as the author of test services.
const ServiceAuthor ownerAuthor = ServiceAuthor(
  kind: AuthorKind.owner,
  id: 'owner-1',
  name: 'Owner One',
);

/// A workshop used as the author of test services.
const ServiceAuthor workshopAuthor = ServiceAuthor(
  kind: AuthorKind.workshop,
  id: 'ws-1',
  name: 'Workshop One',
);

/// A car whose odometer was read today at [km], so estimates equal [km].
Car testCar({
  String id = 'car-1',
  String ownerId = 'owner-1',
  int km = 100000,
  int avgDailyKm = 50,
  OilType oil = OilType.semiSynthetic,
  int insuranceInDays = 200,
  int registrationInDays = 200,
}) => Car(
  id: id,
  ownerId: ownerId,
  make: 'Toyota',
  model: 'Corolla',
  year: 2018,
  plate: '8-120577',
  lastKm: km,
  lastKmDate: testToday,
  avgDailyKm: avgDailyKm,
  oilType: oil,
  insuranceExpiry: dayFromToday(insuranceInDays),
  registrationExpiry: dayFromToday(registrationInDays),
);

/// A saved service on [carId].
ServiceEntry testService({
  required ServiceType type,
  required int km,
  required int daysAgo,
  String id = 's-1',
  String carId = 'car-1',
  double cost = 100,
  ServiceAuthor by = ownerAuthor,
}) => ServiceEntry(
  id: id,
  carId: carId,
  type: type,
  km: km,
  date: dayFromToday(-daysAgo),
  cost: cost,
  addedBy: by,
);
