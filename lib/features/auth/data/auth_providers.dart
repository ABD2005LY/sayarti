import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayarti/features/auth/data/mock_auth_repository.dart';
import 'package:sayarti/features/auth/domain/repositories/auth_repository.dart';

/// The [AuthRepository] the app uses: the in-memory mock until T-013.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => MockAuthRepository(),
);
