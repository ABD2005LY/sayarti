import 'package:sayarti/features/garage/domain/entities/car.dart';

/// What a workshop learns after scanning a valid code (WS-02): the one car
/// it may add a service to, and whose car it is.
class QrRedemption {
  /// Creates the result of a scan.
  const new({required this.code, required this.car, required this.ownerName});

  /// The redeemed code, passed on when the service is saved.
  final String code;

  /// The car unlocked by the code.
  final Car car;

  /// The owner's name, shown on the add-service form.
  final String ownerName;
}
