import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/auth/data/auth_providers.dart';
import 'package:sayarti/features/auth/domain/entities/app_user.dart';
import 'package:sayarti/features/auth/domain/repositories/auth_repository.dart';

/// The signed-in user, or null; the router redirects on every change.
final sessionProvider = NotifierProvider<SessionController, AppUser?>(
  SessionController.new,
);

/// Whether onboarding was shown in this session, so it is not shown twice.
final onboardingSeenProvider = NotifierProvider<OnboardingSeen, bool>(
  OnboardingSeen.new,
);

/// Another user's public profile, such as the owner of a car.
final ProviderFamily<AppUser?, String> userByIdProvider =
    Provider.family<AppUser?, String>(
      (ref, id) => ref.watch(authRepositoryProvider).userById(id),
    );

/// View model of the sign-in, sign-up and role screens (AUTH-01 to AUTH-04).
///
/// Each action returns the [Failure] to show, or null on success; the state
/// is the signed-in user.
class SessionController extends Notifier<AppUser?> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  AppUser? build() => ref.read(authRepositoryProvider).currentUser;

  /// Signs in with email and password.
  Future<Failure?> signIn(String email, String password) async =>
      _apply(await _repository.signIn(email: email, password: password));

  /// Creates an account.
  Future<Failure?> signUp(String name, String email, String password) async =>
      _apply(
        await _repository.signUp(name: name, email: email, password: password),
      );

  /// Signs in with Google.
  Future<Failure?> signInWithGoogle() async =>
      _apply(await _repository.signInWithGoogle());

  /// Signs in as a demo account, to switch between the owner and workshop.
  Future<Failure?> signInAsDemo(String userId) async =>
      _apply(await _repository.signInAsDemo(userId));

  /// Saves the role chosen after sign-up.
  Future<Failure?> chooseRole(UserRole role) async =>
      _apply(await _repository.chooseRole(role));

  /// Sends a password-reset email.
  Future<Failure?> sendPasswordReset(String email) async =>
      (await _repository.sendPasswordReset(email)).failureOrNull;

  /// Signs out.
  Future<void> signOut() async {
    await _repository.signOut();
    state = null;
  }

  /// Clears the session after the account was deleted elsewhere.
  void markSignedOut() => state = null;

  Failure? _apply(Result<AppUser> result) {
    switch (result) {
      case Ok(:final value):
        state = value;
        return null;
      case Err(:final failure):
        return failure;
    }
  }
}

/// Remembers that onboarding was shown.
class OnboardingSeen extends Notifier<bool> {
  @override
  bool build() => false;

  /// Marks onboarding as shown.
  void markSeen() => state = true;
}
