import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayarti/features/auth/data/auth_providers.dart';
import 'package:sayarti/features/garage/data/garage_providers.dart';
import 'package:sayarti/features/maintenance/data/maintenance_providers.dart';
import 'package:sayarti/features/workshop/data/mock_qr_token_repository.dart';
import 'package:sayarti/features/workshop/data/mock_workshop_repository.dart';
import 'package:sayarti/features/workshop/domain/repositories/qr_token_repository.dart';
import 'package:sayarti/features/workshop/domain/repositories/workshop_repository.dart';

/// The [QrTokenRepository] the app uses: the mock until T-023.
final qrTokenRepositoryProvider = Provider<QrTokenRepository>(
  (ref) => MockQrTokenRepository(
    cars: ref.watch(carRepositoryProvider),
    auth: ref.watch(authRepositoryProvider),
  ),
);

/// The [WorkshopRepository] the app uses: the mock until T-025.
final workshopRepositoryProvider = Provider<WorkshopRepository>(
  (ref) => MockWorkshopRepository(
    cars: ref.watch(mockCarRepositoryProvider),
    services: ref.watch(mockServiceRepositoryProvider),
    auth: ref.watch(authRepositoryProvider),
  ),
);
