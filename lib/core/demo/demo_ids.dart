/// Ids of the demo accounts and cars shared by the mock repositories.
///
/// The mock data stands in for Firestore until the backend tasks land
/// (T-011, T-013, T-017); keeping the ids in one place lets the seed of each
/// feature refer to the others without importing them.
abstract final class DemoIds {
  /// Salem Ali, the demo car owner.
  static const String salem = 'u-salem';

  /// Hamza Auto Service, the demo workshop.
  static const String hamza = 'u-hamza';

  /// Nour Mohammed, a second owner who is a customer of the workshop.
  static const String nour = 'u-nour';

  /// Salem's Hyundai Elantra.
  static const String elantra = 'c-elantra';

  /// Salem's Toyota Corolla.
  static const String corolla = 'c-corolla';

  /// Nour's Kia Picanto.
  static const String picanto = 'c-picanto';

  /// The password of every demo account.
  static const String password = 'demo1234';
}
