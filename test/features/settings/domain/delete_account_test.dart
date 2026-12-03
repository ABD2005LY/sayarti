import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/demo/demo_ids.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/auth/data/mock_auth_repository.dart';
import 'package:sayarti/features/garage/data/mock_car_repository.dart';
import 'package:sayarti/features/maintenance/data/mock_service_repository.dart';
import 'package:sayarti/features/settings/data/in_memory_settings_repository.dart';
import 'package:sayarti/features/settings/domain/entities/app_settings.dart';
import 'package:sayarti/features/settings/domain/usecases/delete_account.dart';
import 'package:sayarti/features/workshop/data/mock_qr_token_repository.dart';

void main() {
  test('deletes the cars, their services and the account (SET-02)', () async {
    final auth = MockAuthRepository(latency: Duration.zero);
    final cars = MockCarRepository(latency: Duration.zero);
    final services = MockServiceRepository(
      cars: cars,
      tokens: MockQrTokenRepository(cars: cars, auth: auth),
      latency: Duration.zero,
    );
    await auth.signInAsDemo(DemoIds.salem);
    final salemCars = await cars.watchCars(DemoIds.salem).first;

    final result = await DeleteAccount(
      auth: auth,
      cars: cars,
      services: services,
    )(DemoIds.salem, salemCars);

    expect(result, isA<Ok<void>>());
    expect(await cars.watchCars(DemoIds.salem).first, isEmpty);
    expect(services.all.where((s) => s.carId == DemoIds.elantra), isEmpty);
    expect(services.all.where((s) => s.carId == DemoIds.picanto), isNotEmpty);
    expect(auth.userById(DemoIds.salem), isNull);
  });

  test('fails when nobody is signed in', () async {
    final auth = MockAuthRepository(latency: Duration.zero);
    final cars = MockCarRepository(latency: Duration.zero);
    final result = await DeleteAccount(
      auth: auth,
      cars: cars,
      services: MockServiceRepository(
        cars: cars,
        tokens: MockQrTokenRepository(cars: cars, auth: auth),
      ),
    )('nobody', const []);
    expect(result.failureOrNull, isA<PermissionFailure>());
  });

  test('settings keep their values and defaults (SET-01)', () async {
    final repository = InMemorySettingsRepository();
    expect(repository.load().language, AppLanguage.arabic);
    expect(repository.load().leadTime.days, 7);
    await repository.save(
      const AppSettings().copyWith(
        language: AppLanguage.english,
        themeMode: AppThemeMode.dark,
        leadDays: 14,
        notifyOdometer: false,
      ),
    );
    final saved = repository.load();
    expect(saved.language.code, 'en');
    expect(saved.themeMode, AppThemeMode.dark);
    expect(saved.leadTime.days, 14);
    expect(saved.notifyOdometer, isFalse);
    expect(saved.notifyService, isTrue);
  });
}
