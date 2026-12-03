import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayarti/features/garage/data/garage_providers.dart';
import 'package:sayarti/features/maintenance/data/mock_service_repository.dart';
import 'package:sayarti/features/maintenance/domain/repositories/service_repository.dart';
import 'package:sayarti/features/workshop/data/workshop_providers.dart';

/// The mock service store; the workshop mock listens to its changes.
final mockServiceRepositoryProvider = Provider<MockServiceRepository>(
  (ref) => MockServiceRepository(
    cars: ref.watch(carRepositoryProvider),
    tokens: ref.watch(qrTokenRepositoryProvider),
  ),
);

/// The [ServiceRepository] the app uses: the mock until T-021.
final serviceRepositoryProvider = Provider<ServiceRepository>(
  (ref) => ref.watch(mockServiceRepositoryProvider),
);
