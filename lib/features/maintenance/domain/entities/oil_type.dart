/// Engine oil grade, which decides the oil-change interval.
///
/// Stored by [name] in Firestore, so values may be added but never renamed.
enum OilType {
  /// Mineral oil: the shortest interval.
  mineral,

  /// Semi-synthetic oil: the most common grade in local workshops.
  semiSynthetic,

  /// Fully synthetic oil: the longest interval.
  synthetic,
}
