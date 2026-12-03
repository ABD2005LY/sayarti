import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/demo/demo_ids.dart';
import 'package:sayarti/core/time/calendar.dart';
import 'package:sayarti/features/auth/data/mock_auth_repository.dart';
import 'package:sayarti/features/garage/data/mock_car_repository.dart';
import 'package:sayarti/features/maintenance/data/mock_service_repository.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_author.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_draft.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/workshop/data/mock_qr_token_repository.dart';
import 'package:sayarti/features/workshop/data/mock_workshop_repository.dart';

void main() {
  late MockCarRepository cars;
  late MockQrTokenRepository tokens;
  late MockServiceRepository services;
  late MockWorkshopRepository workshop;

  setUp(() {
    final auth = MockAuthRepository(latency: Duration.zero);
    cars = MockCarRepository(latency: Duration.zero);
    tokens = MockQrTokenRepository(
      cars: cars,
      auth: auth,
      latency: Duration.zero,
    );
    services = MockServiceRepository(
      cars: cars,
      tokens: tokens,
      latency: Duration.zero,
    );
    workshop = MockWorkshopRepository(
      cars: cars,
      services: services,
      auth: auth,
    );
  });

  test('customers are the cars the workshop has serviced (WS-03)', () async {
    final customers = await workshop.watchCustomers(DemoIds.hamza).first;
    expect(
      customers.map((c) => c.car.id),
      containsAll([DemoIds.elantra, DemoIds.corolla, DemoIds.picanto]),
    );
    final picanto = customers.firstWhere((c) => c.car.id == DemoIds.picanto);
    expect(picanto.ownerName, 'Nour Mohammed');
    expect(picanto.ownerPhone, isNotEmpty);
    expect(picanto.lastOilChange?.km, 91200);
    expect(await workshop.watchCustomers('nobody').first, isEmpty);
  });

  test("today's list shows the service the workshop just added", () async {
    final today = calendarDay(DateTime.now());
    expect(await workshop.watchAddedOn(DemoIds.hamza, today).first, isEmpty);

    final token = (await tokens.createToken(
      carId: DemoIds.picanto,
      ownerId: DemoIds.nour,
    )).valueOrNull!;
    await tokens.redeem(token.code, DemoIds.hamza);
    await services.addService(
      DemoIds.picanto,
      ServiceDraft(type: ServiceType.oil, km: 99000, date: today, cost: 150),
      const ServiceAuthor(
        kind: AuthorKind.workshop,
        id: DemoIds.hamza,
        name: 'Hamza Auto Service',
      ),
      token: token.code,
    );
    final added = await workshop.watchAddedOn(DemoIds.hamza, today).first;
    expect(added.single.km, 99000);
    expect(cars.carById(DemoIds.picanto)?.lastKm, 99000);
  });
}
