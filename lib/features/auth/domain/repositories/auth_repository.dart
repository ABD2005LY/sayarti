import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/auth/domain/entities/app_user.dart';

/// Sign-in, sign-up and the user's profile (AUTH-01 to AUTH-04).
///
/// The mock implementation keeps accounts in memory for the Milestone 2 demo;
/// the Firebase Auth implementation (T-013) replaces it behind this interface.
abstract interface class AuthRepository {
  /// The signed-in user, or null when signed out.
  AppUser? get currentUser;

  /// Signs in with email and password.
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  });

  /// Creates an account; the new user has no role yet.
  Future<Result<AppUser>> signUp({
    required String name,
    required String email,
    required String password,
  });

  /// Signs in with a Google account (AUTH-02).
  Future<Result<AppUser>> signInWithGoogle();

  /// Sends a reset email without revealing whether the account exists
  /// (AUTH-03).
  Future<Result<void>> sendPasswordReset(String email);

  /// Saves the role once, right after sign-up (AUTH-04).
  Future<Result<AppUser>> chooseRole(UserRole role);

  /// Signs the current user out.
  Future<void> signOut();

  /// Deletes the current user's account (SET-02).
  Future<Result<void>> deleteAccount();

  /// Signs in as one of the demo accounts without a password, so the demo
  /// can switch between the owner and the workshop phone.
  Future<Result<AppUser>> signInAsDemo(String userId);

  /// Looks up another user's public profile, such as a car's owner.
  AppUser? userById(String id);
}
