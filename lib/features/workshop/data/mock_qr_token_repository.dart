import 'dart:math';

import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/auth/domain/repositories/auth_repository.dart';
import 'package:sayarti/features/garage/domain/repositories/car_repository.dart';
import 'package:sayarti/features/workshop/domain/entities/qr_redemption.dart';
import 'package:sayarti/features/workshop/domain/entities/qr_token.dart';
import 'package:sayarti/features/workshop/domain/repositories/qr_token_repository.dart';

/// An in-memory [QrTokenRepository] with the rules of ADR-0007: random,
/// single use, valid for ten minutes.
class MockQrTokenRepository implements QrTokenRepository {
  /// Creates the repository; [clock] and [random] are injectable for tests.
  new({
    required this._cars,
    required this._auth,
    this.latency = const Duration(milliseconds: 500),
    DateTime Function()? clock,
    Random? random,
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? Random.secure();

  /// How long each call waits.
  final Duration latency;

  final CarRepository _cars;
  final AuthRepository _auth;
  final DateTime Function() _clock;
  final Random _random;
  final Map<String, QrToken> _tokens = {};

  // No 0/O or 1/I/L, so a code read aloud or typed is not misread.
  static const String _alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  @override
  Future<Result<QrToken>> createToken({
    required String carId,
    required String ownerId,
  }) async {
    await Future<void>.delayed(latency);
    final car = _cars.carById(carId);
    if (car == null) return const Err(NotFoundFailure());
    if (car.ownerId != ownerId) return const Err(PermissionFailure());
    String code;
    do {
      code = _newCode();
    } while (_tokens.containsKey(code));
    final token = QrToken(
      code: code,
      carId: carId,
      ownerId: ownerId,
      expiresAt: _clock().add(QrToken.lifetime),
    );
    _tokens[code] = token;
    return Ok(token);
  }

  @override
  Future<Result<QrRedemption>> redeem(String code, String workshopId) async {
    await Future<void>.delayed(latency);
    final token = _tokens[normalize(code)];
    if (token == null) return const Err(InvalidTokenFailure());
    if (token.isExpiredAt(_clock())) return const Err(TokenExpiredFailure());
    final redeemedBy = token.redeemedBy;
    if (token.consumed || (redeemedBy != null && redeemedBy != workshopId)) {
      return const Err(TokenUsedFailure());
    }
    final car = _cars.carById(token.carId);
    if (car == null) return const Err(NotFoundFailure());
    _tokens[token.code] = token.copyWith(redeemedBy: workshopId);
    return Ok(
      QrRedemption(
        code: token.code,
        car: car,
        ownerName: _auth.userById(token.ownerId)?.name ?? '',
      ),
    );
  }

  @override
  Future<Result<void>> consume(
    String code, {
    required String workshopId,
    required String carId,
  }) async {
    final token = _tokens[normalize(code)];
    if (token == null ||
        token.redeemedBy != workshopId ||
        token.carId != carId) {
      return const Err(PermissionFailure());
    }
    if (token.isExpiredAt(_clock())) return const Err(TokenExpiredFailure());
    if (token.consumed) return const Err(TokenUsedFailure());
    _tokens[token.code] = token.copyWith(consumed: true);
    return const Ok(null);
  }

  @override
  QrToken? latestActiveToken() {
    final now = _clock();
    QrToken? latest;
    for (final token in _tokens.values) {
      if (token.consumed || token.isExpiredAt(now)) continue;
      if (latest == null || token.expiresAt.isAfter(latest.expiresAt)) {
        latest = token;
      }
    }
    return latest;
  }

  /// Accepts a typed code in any case, with or without the middle dash.
  static String normalize(String code) {
    final compact = code.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
    if (compact.length != 6) return compact;
    return '${compact.substring(0, 3)}-${compact.substring(3)}';
  }

  String _newCode() {
    final chars = List.generate(
      6,
      (_) => _alphabet[_random.nextInt(_alphabet.length)],
    ).join();
    return '${chars.substring(0, 3)}-${chars.substring(3)}';
  }
}
