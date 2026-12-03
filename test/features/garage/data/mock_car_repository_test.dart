import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/demo/demo_ids.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/garage/data/mock_car_repository.dart';
import 'package:sayarti/features/garage/domain/entities/car_draft.dart';

import '../../../helpers/fixtures.dart';

void main() {
  late MockCarRepository repository;

  setUp(() => repository = MockCarRepository(latency: Duration.zero));

  test('the demo garage has two cars for Salem and one for Nour', () async {
    final salem = await repository.watchCars(DemoIds.salem).first;
    expect(salem.map((c) => c.name), ['Hyundai Elantra', 'Toyota Corolla']);
    expect(await repository.watchCars(DemoIds.nour).first, hasLength(1));
  });

  test('adding a car emits the new list', () async {
    final emitted = repository.watchCars('owner-1').take(2).toList();
    final result = await repository.addCar(
      'owner-1',
      CarDraft(
        make: ' Kia ',
        model: 'Rio',
        year: 2019,
        plate: '5-1',
        odometer: 1000,
        avgDailyKm: 30,
        insuranceExpiry: dayFromToday(10),
        registrationExpiry: dayFromToday(20),
      ),
    );
    expect(result.valueOrNull?.make, 'Kia');
    final lists = await emitted;
    expect(lists.first, isEmpty);
    expect(lists.last.single.model, 'Rio');
  });

  test('the odometer only goes forward (CAR-02)', () async {
    final lower = await repository.updateOdometer(
      DemoIds.elantra,
      1000,
      testToday,
    );
    expect(
      lower.failureOrNull,
      isA<OdometerLowerFailure>().having((f) => f.lastKm, 'lastKm', 145200),
    );
    final higher = await repository.updateOdometer(
      DemoIds.elantra,
      146000,
      testToday,
    );
    expect(higher.valueOrNull?.lastKm, 146000);
    expect(repository.carById(DemoIds.elantra)?.lastKmDate, testToday);
    expect(
      (await repository.updateOdometer('missing', 1, testToday)).failureOrNull,
      isA<NotFoundFailure>(),
    );
  });

  test('deleting an owner removes only their cars (SET-02)', () async {
    expect(await repository.deleteCarsOf(DemoIds.salem), isA<Ok<void>>());
    expect(await repository.watchCar(DemoIds.elantra).first, isNull);
    expect(repository.carById(DemoIds.picanto), isNotNull);
  });

  test('a car copy keeps its identity', () {
    final car = testCar();
    final renewed = car.copyWith(insuranceExpiry: dayFromToday(365));
    expect(renewed.id, car.id);
    expect(renewed.insuranceExpiry, dayFromToday(365));
    expect(renewed.usage.lastKm, car.lastKm);
  });
}
