import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/auth/data/demo_accounts.dart';
import 'package:sayarti/features/auth/data/mock_auth_repository.dart';
import 'package:sayarti/features/auth/domain/entities/app_user.dart';
import 'package:sayarti/features/garage/data/mock_car_repository.dart';
import 'package:sayarti/features/workshop/data/mock_qr_token_repository.dart';
import 'package:sayarti/features/workshop/domain/entities/qr_token.dart';

import '../../../helpers/fixtures.dart';

void main() {
  late DateTime now;
  late MockQrTokenRepository tokens;

  setUp(() {
    now = DateTime(2026, 12, 3, 9, 41);
    tokens = MockQrTokenRepository(
      cars: MockCarRepository(cars: [testCar()], latency: Duration.zero),
      auth: MockAuthRepository(
        accounts: const [
          DemoAccount(
            AppUser(id: 'owner-1', name: 'Owner One', email: 'o@example.com'),
            'password1',
          ),
        ],
        latency: Duration.zero,
      ),
      latency: Duration.zero,
      clock: () => now,
      random: Random(7),
    );
  });

  Future<QrToken> create() async => (await tokens.createToken(
    carId: 'car-1',
    ownerId: 'owner-1',
  )).valueOrNull!;

  test(
    'a token is a random XXX-XXX code valid for 10 minutes (WS-01)',
    () async {
      final token = await create();
      expect(token.code, matches(RegExp(r'^[A-Z2-9]{3}-[A-Z2-9]{3}$')));
      expect(token.expiresAt, now.add(const Duration(minutes: 10)));
      expect(token.remainingAt(now), const Duration(minutes: 10));
      expect(
        token.remainingAt(now.add(const Duration(hours: 1))),
        Duration.zero,
      );
    },
  );

  test('only the owner can create a token for an existing car', () async {
    expect(
      (await tokens.createToken(
        carId: 'car-1',
        ownerId: 'someone',
      )).failureOrNull,
      isA<PermissionFailure>(),
    );
    expect(
      (await tokens.createToken(
        carId: 'missing',
        ownerId: 'owner-1',
      )).failureOrNull,
      isA<NotFoundFailure>(),
    );
  });

  test(
    'redeeming returns the car and owner; typed codes are normalised',
    () async {
      final token = await create();
      final typed = token.code.replaceAll('-', '').toLowerCase();
      final result = await tokens.redeem(typed, 'ws-1');
      expect(result.valueOrNull?.car.id, 'car-1');
      expect(result.valueOrNull?.ownerName, 'Owner One');
    },
  );

  test('unknown, expired and used codes are rejected (WS-02)', () async {
    expect(
      (await tokens.redeem('AAA-AAA', 'ws-1')).failureOrNull,
      isA<InvalidTokenFailure>(),
    );

    final token = await create();
    await tokens.redeem(token.code, 'ws-1');
    expect(
      (await tokens.redeem(token.code, 'ws-2')).failureOrNull,
      isA<TokenUsedFailure>(),
    );

    expect(
      await tokens.consume(token.code, workshopId: 'ws-1', carId: 'car-1'),
      isA<Ok<void>>(),
    );
    expect(
      (await tokens.consume(
        token.code,
        workshopId: 'ws-1',
        carId: 'car-1',
      )).failureOrNull,
      isA<TokenUsedFailure>(),
    );

    final late = await create();
    now = now.add(const Duration(minutes: 10));
    expect(
      (await tokens.redeem(late.code, 'ws-1')).failureOrNull,
      isA<TokenExpiredFailure>(),
    );
  });

  test('consuming needs the redeeming workshop and the same car', () async {
    final token = await create();
    expect(
      (await tokens.consume(
        token.code,
        workshopId: 'ws-1',
        carId: 'car-1',
      )).failureOrNull,
      isA<PermissionFailure>(),
    );
    await tokens.redeem(token.code, 'ws-1');
    now = now.add(const Duration(minutes: 11));
    expect(
      (await tokens.consume(
        token.code,
        workshopId: 'ws-1',
        carId: 'car-1',
      )).failureOrNull,
      isA<TokenExpiredFailure>(),
    );
  });

  test('the latest active token is found for the simulated scan', () async {
    expect(tokens.latestActiveToken(), isNull);
    final first = await create();
    now = now.add(const Duration(minutes: 1));
    final second = await create();
    expect(tokens.latestActiveToken()?.code, second.code);
    expect(first.code, isNot(second.code));
    now = now.add(const Duration(minutes: 20));
    expect(tokens.latestActiveToken(), isNull);
  });

  test('normalize keeps codes of other lengths as typed', () {
    expect(MockQrTokenRepository.normalize('k7p 29q'), 'K7P-29Q');
    expect(MockQrTokenRepository.normalize('abc'), 'ABC');
  });
}
