import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/demo/demo_ids.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/auth/data/mock_auth_repository.dart';
import 'package:sayarti/features/auth/domain/entities/app_user.dart';

void main() {
  late MockAuthRepository repository;

  setUp(() => repository = MockAuthRepository(latency: Duration.zero));

  test('signs in a demo account in any letter case', () async {
    final result = await repository.signIn(
      email: 'SALEM@example.com',
      password: DemoIds.password,
    );
    expect(result.valueOrNull?.id, DemoIds.salem);
    expect(repository.currentUser?.firstName, 'Salem');
  });

  test('a wrong password gives the same failure as an unknown email', () async {
    final wrong = await repository.signIn(
      email: 'salem@example.com',
      password: 'nope-nope',
    );
    final unknown = await repository.signIn(
      email: 'nobody@example.com',
      password: DemoIds.password,
    );
    expect(wrong.failureOrNull, isA<InvalidCredentialsFailure>());
    expect(unknown.failureOrNull, isA<InvalidCredentialsFailure>());
    expect(repository.currentUser, isNull);
  });

  test(
    'sign-up rejects a used email and starts new users without a role',
    () async {
      final taken = await repository.signUp(
        name: 'Other',
        email: 'salem@example.com',
        password: 'password1',
      );
      expect(taken.failureOrNull, isA<EmailInUseFailure>());

      final created = await repository.signUp(
        name: ' Amal Saad ',
        email: 'amal@example.com',
        password: 'password1',
      );
      expect(created.valueOrNull?.name, 'Amal Saad');
      expect(created.valueOrNull?.role, isNull);
    },
  );

  test('the role is saved once (AUTH-04)', () async {
    await repository.signUp(
      name: 'Amal',
      email: 'amal@example.com',
      password: 'password1',
    );
    final first = await repository.chooseRole(UserRole.workshop);
    expect(first.valueOrNull?.role, UserRole.workshop);
    expect(first.valueOrNull?.displayName, 'Amal');
    expect(first.valueOrNull?.verified, isFalse);

    final second = await repository.chooseRole(UserRole.owner);
    expect(second.failureOrNull, isA<PermissionFailure>());
  });

  test('choosing a role needs a signed-in user', () async {
    final result = await repository.chooseRole(UserRole.owner);
    expect(result.failureOrNull, isA<PermissionFailure>());
  });

  test('Google sign-in, demo switching and lookups', () async {
    expect(
      (await repository.signInWithGoogle()).valueOrNull?.id,
      DemoIds.salem,
    );
    expect(
      (await repository.signInAsDemo(DemoIds.hamza)).valueOrNull?.role,
      UserRole.workshop,
    );
    expect(
      (await repository.signInAsDemo('nobody')).failureOrNull,
      isA<NotFoundFailure>(),
    );
    expect(repository.userById(DemoIds.nour)?.name, 'Nour Mohammed');
    expect(repository.userById('nobody'), isNull);
  });

  test('password reset always succeeds (AUTH-03)', () async {
    final result = await repository.sendPasswordReset('nobody@example.com');
    expect(result, isA<Ok<void>>());
  });

  test('sign-out and account deletion', () async {
    expect(
      (await repository.deleteAccount()).failureOrNull,
      isA<PermissionFailure>(),
    );
    await repository.signInAsDemo(DemoIds.nour);
    await repository.signOut();
    expect(repository.currentUser, isNull);

    await repository.signInAsDemo(DemoIds.nour);
    expect(await repository.deleteAccount(), isA<Ok<void>>());
    expect(repository.currentUser, isNull);
    expect(repository.userById(DemoIds.nour), isNull);
  });
}
