import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/router/routes.dart';
import 'package:sayarti/features/auth/domain/entities/app_user.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';

void main() {
  const owner = AppUser(
    id: 'u1',
    name: 'Salem Ali',
    email: 's@example.com',
    role: UserRole.owner,
  );
  final workshop = owner.copyWith(role: UserRole.workshop);
  const newUser = AppUser(id: 'u2', name: 'New', email: 'n@example.com');

  group('Routes.redirect', () {
    test('signed-out users only reach the open pages', () {
      expect(Routes.redirect(null, Routes.splash), isNull);
      expect(Routes.redirect(null, Routes.onboarding), isNull);
      expect(Routes.redirect(null, Routes.signIn), isNull);
      expect(Routes.redirect(null, Routes.garage), Routes.signIn);
      expect(Routes.redirect(null, Routes.workshop), Routes.signIn);
    });

    test('a user without a role must choose one (AUTH-04)', () {
      expect(Routes.redirect(newUser, Routes.garage), Routes.role);
      expect(Routes.redirect(newUser, Routes.role), isNull);
    });

    test('signing in or choosing a role lands on the home of the role', () {
      expect(Routes.redirect(owner, Routes.signIn), Routes.garage);
      expect(Routes.redirect(workshop, Routes.role), Routes.workshop);
    });

    test('owners stay out of the workshop pages', () {
      expect(Routes.redirect(owner, Routes.workshopScan), Routes.garage);
      expect(Routes.redirect(owner, Routes.car('c1')), isNull);
      expect(Routes.redirect(owner, Routes.splash), isNull);
    });

    test('workshops stay in their pages but share the add-service form', () {
      expect(Routes.redirect(workshop, Routes.garage), Routes.workshop);
      expect(Routes.redirect(workshop, Routes.workshopScan), isNull);
      expect(Routes.redirect(workshop, '/cars/c1/add-service'), isNull);
      expect(Routes.redirect(workshop, Routes.onboarding), isNull);
    });
  });

  group('path builders', () {
    test('add-service carries the type and token only when given', () {
      expect(Routes.addService('c1'), '/cars/c1/add-service');
      expect(
        Routes.addService('c1', type: ServiceType.oil, token: 'K7P-29Q'),
        '/cars/c1/add-service?type=oil&token=K7P-29Q',
      );
    });

    test('scan, QR and car paths', () {
      expect(Routes.scan(), Routes.workshopScan);
      expect(Routes.scan(code: 'ABC-123'), '/workshop/scan?code=ABC-123');
      expect(Routes.showQr('c1'), '/cars/c1/qr');
      expect(Routes.car('c1'), '/garage/cars/c1');
    });
  });
}
