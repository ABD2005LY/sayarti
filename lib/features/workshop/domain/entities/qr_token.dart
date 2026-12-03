/// A single-use code that lets one workshop add one service to one car
/// (WS-01, ADR-0007).
class QrToken {
  /// Creates a token.
  const new({
    required this.code,
    required this.carId,
    required this.ownerId,
    required this.expiresAt,
    this.redeemedBy,
    this.consumed = false,
  });

  /// How long a token stays valid, from WS-01.
  static const Duration lifetime = Duration(minutes: 10);

  /// The random code shown as a QR image and as text, such as `K7P-29Q`.
  final String code;

  /// The car the token unlocks.
  final String carId;

  /// The owner who created it.
  final String ownerId;

  /// The instant after which the token is rejected.
  final DateTime expiresAt;

  /// The workshop that scanned it, once scanned.
  final String? redeemedBy;

  /// Whether a service has already been written with it.
  final bool consumed;

  /// Whether the token can no longer be used at [now].
  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);

  /// Time left at [now], never negative.
  Duration remainingAt(DateTime now) {
    final left = expiresAt.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  /// Returns a copy marked as scanned by a workshop or as used.
  QrToken copyWith({String? redeemedBy, bool? consumed}) => QrToken(
    code: code,
    carId: carId,
    ownerId: ownerId,
    expiresAt: expiresAt,
    redeemedBy: redeemedBy ?? this.redeemedBy,
    consumed: consumed ?? this.consumed,
  );
}
