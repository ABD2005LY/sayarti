import 'package:sayarti/core/result/failure.dart';

/// The outcome of a repository call: a value or a typed [Failure].
///
/// Errors are values rather than exceptions so every caller has to handle
/// them, and so a screen can show a translated message (ADR-0004).
sealed class Result<T> {
  /// Base constructor for [Ok] and [Err].
  const new();

  /// The value when this is an [Ok], otherwise null.
  T? get valueOrNull => switch (this) {
    Ok(:final value) => value,
    Err() => null,
  };

  /// The failure when this is an [Err], otherwise null.
  Failure? get failureOrNull => switch (this) {
    Ok() => null,
    Err(:final failure) => failure,
  };
}

/// A successful result holding [value].
final class Ok<T> extends Result<T> {
  /// Wraps [value].
  const new(this.value);

  /// The value produced by the call.
  final T value;
}

/// A failed result holding [failure].
final class Err<T> extends Result<T> {
  /// Wraps [failure].
  const new(this.failure);

  /// Why the call failed.
  final Failure failure;
}
