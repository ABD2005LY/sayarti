/// The kinds of maintenance a car owner can log.
///
/// Stored by [name] in Firestore, so values may be added but never renamed.
enum ServiceType {
  /// Engine oil change.
  oil,

  /// Oil filter, normally replaced together with the oil.
  oilFilter,

  /// Engine air filter.
  airFilter,

  /// Tire replacement.
  tires,

  /// Brake pads or discs.
  brakes,

  /// Car battery.
  battery,

  /// Anything else; has no interval, so it never triggers a reminder.
  other,
}
