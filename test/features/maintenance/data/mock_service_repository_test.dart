import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/auth/data/mock_auth_repository.dart';
import 'package:sayarti/features/garage/data/mock_car_repository.dart';
import 'package:sayarti/features/maintenance/data/mock_service_repository.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_draft.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/workshop/data/mock_qr_token_repository.dart';

import '../../../helpers/fixtures.dart';

void main() {
  late MockCarRepository cars;
  late MockQrTokenRepository tokens;
  late MockServiceRepository services;

  setUp(() {
    cars = MockCarRepository(
      cars: [
        testCar(),
        testCar(id: 'car-2', ownerId: 'owner-2'),
      ],
      latency: Duration.zero,
    );
    tokens = MockQrTokenRepository(
      cars: cars,
      auth: MockAuthRepository(latency: Duration.zero),
      latency: Duration.zero,
    );
    services = MockServiceRepository(
      cars: cars,
      tokens: tokens,
      services: [
        testService(type: ServiceType.oil, km: 90000, daysAgo: 100),
        testService(
          id: 's-2',
          type: ServiceType.brakes,
          km: 95000,
          daysAgo: 50,
        ),
        testService(
          id: 's-3',
          carId: 'car-2',
          type: ServiceType.oil,
          km: 1,
          daysAgo: 1,
        ),
      ],
      latency: Duration.zero,
    );
  });

  ServiceDraft oilAt(int km, {int daysAgo = 0}) => ServiceDraft(
    type: ServiceType.oil,
    km: km,
    date: dayFromToday(-daysAgo),
    cost: 210,
    notes: ' 5W-30 ',
  );

  test('history is newest first and per car (MAINT-02)', () async {
    final history = await services.watchServices('car-1').first;
    expect(history.map((s) => s.id), ['s-2', 's-1']);
    final both = await services.watchServicesOfCars(['car-1', 'car-2']).first;
    expect(both.first.id, 's-3');
  });

  test('an owner logs a service and the odometer rises', () async {
    final result = await services.addService(
      'car-1',
      oilAt(100500),
      ownerAuthor,
    );
    expect(result.valueOrNull?.notes, '5W-30');
    expect(cars.carById('car-1')?.lastKm, 100500);
  });

  test('an old receipt does not lower the odometer', () async {
    await services.addService('car-1', oilAt(80000, daysAgo: 400), ownerAuthor);
    expect(cars.carById('car-1')?.lastKm, 100000);
  });

  test('owners cannot write to cars that are not theirs', () async {
    final result = await services.addService('car-2', oilAt(5), ownerAuthor);
    expect(result.failureOrNull, isA<PermissionFailure>());
    expect(
      (await services.addService(
        'missing',
        oilAt(5),
        ownerAuthor,
      )).failureOrNull,
      isA<NotFoundFailure>(),
    );
    expect(
      (await services.addService(
        'car-1',
        const ServiceDraft(type: ServiceType.oil),
        ownerAuthor,
      )).failureOrNull,
      isA<ValidationFailure>(),
    );
  });

  test(
    'a workshop writes exactly once with a redeemed token (WS-02)',
    () async {
      final noToken = await services.addService(
        'car-1',
        oilAt(100500),
        workshopAuthor,
      );
      expect(noToken.failureOrNull, isA<PermissionFailure>());

      final token = (await tokens.createToken(
        carId: 'car-1',
        ownerId: 'owner-1',
      )).valueOrNull!;
      await tokens.redeem(token.code, workshopAuthor.id);

      final first = await services.addService(
        'car-1',
        oilAt(100500),
        workshopAuthor,
        token: token.code,
      );
      expect(first.valueOrNull?.addedBy.name, 'Workshop One');

      final second = await services.addService(
        'car-1',
        oilAt(100600),
        workshopAuthor,
        token: token.code,
      );
      expect(second.failureOrNull, isA<TokenUsedFailure>());
    },
  );

  test('undo deletes the record; deleting an unknown id fails', () async {
    final saved = await services.addService(
      'car-1',
      oilAt(100500),
      ownerAuthor,
    );
    expect(
      await services.deleteService(saved.valueOrNull!.id),
      isA<Ok<void>>(),
    );
    expect(
      (await services.deleteService('missing')).failureOrNull,
      isA<NotFoundFailure>(),
    );
  });

  test(
    'services of deleted cars are removed; workshop list by author',
    () async {
      await services.deleteServicesOfCars(['car-1']);
      expect(services.all.single.id, 's-3');
      expect(await services.watchAddedBy(ownerAuthor.id).first, hasLength(1));
    },
  );
}
