/// Why an operation failed, in terms the user interface can translate.
///
/// The data layer converts every exception into one of these, so a screen
/// never shows a raw exception (architecture, section 3.8). Each subtype maps
/// to one translated message.
sealed class Failure implements Exception {
  /// Base constructor for the failure subtypes.
  const new();
}

/// The device has no connection.
final class NetworkFailure extends Failure {
  /// Creates the failure.
  const new();
}

/// The backend did not answer or answered with an error.
final class ServerFailure extends Failure {
  /// Creates the failure.
  const new();
}

/// The email and password do not match an account (AUTH-01).
final class InvalidCredentialsFailure extends Failure {
  /// Creates the failure.
  const new();
}

/// An account with the email already exists (AUTH-01).
final class EmailInUseFailure extends Failure {
  /// Creates the failure.
  const new();
}

/// The signed-in user may not read or write this data (NFR-SEC-01).
final class PermissionFailure extends Failure {
  /// Creates the failure.
  const new();
}

/// The requested document does not exist.
final class NotFoundFailure extends Failure {
  /// Creates the failure.
  const new();
}

/// The QR token is older than ten minutes (WS-02).
final class TokenExpiredFailure extends Failure {
  /// Creates the failure.
  const new();
}

/// The QR token was already used once (WS-02).
final class TokenUsedFailure extends Failure {
  /// Creates the failure.
  const new();
}

/// No owner is showing a QR code right now, so a simulated scan has nothing
/// to read (demo only).
final class NoActiveTokenFailure extends Failure {
  /// Creates the failure.
  const new();
}

/// The typed or scanned code matches no token (WS-02).
final class InvalidTokenFailure extends Failure {
  /// Creates the failure.
  const new();
}

/// A new odometer reading is lower than the last record (CAR-02).
final class OdometerLowerFailure extends Failure {
  /// Creates the failure; [lastKm] is shown in the message.
  const new(this.lastKm);

  /// The last recorded reading the new value may not go below.
  final int lastKm;
}

/// The input broke a rule the screen should have caught first.
final class ValidationFailure extends Failure {
  /// Creates the failure.
  const new();
}

/// Anything not covered above.
final class UnknownFailure extends Failure {
  /// Creates the failure.
  const new();
}
