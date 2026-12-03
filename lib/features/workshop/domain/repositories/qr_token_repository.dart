import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/workshop/domain/entities/qr_redemption.dart';
import 'package:sayarti/features/workshop/domain/entities/qr_token.dart';

/// Creates and redeems single-use QR tokens (WS-01, WS-02, ADR-0007).
abstract interface class QrTokenRepository {
  /// Creates a new token for [carId], valid for ten minutes.
  Future<Result<QrToken>> createToken({
    required String carId,
    required String ownerId,
  });

  /// Redeems [code] for [workshopId]; fails when the code is unknown,
  /// expired or used.
  Future<Result<QrRedemption>> redeem(String code, String workshopId);

  /// Marks [code] as used for a service on [carId] by [workshopId].
  Future<Result<void>> consume(
    String code, {
    required String workshopId,
    required String carId,
  });

  /// The newest token still valid, if any. Demo only: stands in for the
  /// camera when both phones are simulated on one device.
  QrToken? latestActiveToken();
}
