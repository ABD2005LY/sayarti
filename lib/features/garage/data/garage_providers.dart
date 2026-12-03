import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayarti/features/garage/data/mock_car_repository.dart';
import 'package:sayarti/features/garage/domain/repositories/car_repository.dart';

/// The mock car store; other mocks listen to its changes.
final mockCarRepositoryProvider = Provider<MockCarRepository>(
  (ref) => MockCarRepository(),
);

/// The [CarRepository] the app uses: the mock until T-017.
final carRepositoryProvider = Provider<CarRepository>(
  (ref) => ref.watch(mockCarRepositoryProvider),
);
