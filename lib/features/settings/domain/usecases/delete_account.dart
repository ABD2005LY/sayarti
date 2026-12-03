import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/auth/domain/repositories/auth_repository.dart';
import 'package:sayarti/features/garage/domain/entities/car.dart';
import 'package:sayarti/features/garage/domain/repositories/car_repository.dart';
import 'package:sayarti/features/maintenance/domain/repositories/service_repository.dart';

/// Deletes the user's account with all their cars and services (SET-02).
///
/// Services go first and the account last: if a step fails the user can
/// still sign in and try again, and no service is left without its car.
class DeleteAccount {
  /// Creates the use case from the three repositories it touches.
  const new({
    required this._auth,
    required this._cars,
    required this._services,
  });

  final AuthRepository _auth;
  final CarRepository _cars;
  final ServiceRepository _services;

  /// Deletes the account of [userId], who owns [cars].
  Future<Result<void>> call(String userId, List<Car> cars) async {
    final removed = await _services.deleteServicesOfCars([
      for (final car in cars) car.id,
    ]);
    if (removed is Err<void>) return removed;
    final carsRemoved = await _cars.deleteCarsOf(userId);
    if (carsRemoved is Err<void>) return carsRemoved;
    return await _auth.deleteAccount();
  }
}
