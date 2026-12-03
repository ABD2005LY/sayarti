import 'package:sayarti/core/demo/demo_ids.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/auth/data/demo_accounts.dart';
import 'package:sayarti/features/auth/domain/entities/app_user.dart';
import 'package:sayarti/features/auth/domain/repositories/auth_repository.dart';

/// An in-memory [AuthRepository] for the Milestone 2 demo.
///
/// It follows the same rules as Firebase Auth will (unique emails, the role
/// saved once), so the screens behave the same when T-013 replaces it.
class MockAuthRepository implements AuthRepository {
  /// Creates the repository with [accounts] (the demo accounts by default)
  /// and a simulated network [latency].
  new({
    List<DemoAccount>? accounts,
    this.latency = const Duration(milliseconds: 400),
  }) : _accounts = [...(accounts ?? demoAccounts())];

  /// How long each call waits, so loading states are visible in the demo.
  final Duration latency;

  final List<DemoAccount> _accounts;
  AppUser? _current;
  int _sequence = 0;

  @override
  AppUser? get currentUser => _current;

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    final account = _byEmail(email);
    // One message for both cases, so the screen does not reveal which
    // emails have accounts.
    if (account == null || account.password != password) {
      return const Err(InvalidCredentialsFailure());
    }
    return Ok(_current = account.user);
  }

  @override
  Future<Result<AppUser>> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    if (_byEmail(email) != null) return const Err(EmailInUseFailure());
    final user = AppUser(
      id: 'u-new-${++_sequence}',
      name: name.trim(),
      email: email.trim(),
    );
    _accounts.add(DemoAccount(user, password));
    return Ok(_current = user);
  }

  @override
  Future<Result<AppUser>> signInWithGoogle() => signInAsDemo(DemoIds.salem);

  @override
  Future<Result<void>> sendPasswordReset(String email) async {
    await Future<void>.delayed(latency);
    return const Ok(null);
  }

  @override
  Future<Result<AppUser>> chooseRole(UserRole role) async {
    await Future<void>.delayed(latency);
    final user = _current;
    if (user == null) return const Err(PermissionFailure());
    // The role is written once; changing it later would orphan the data
    // created under the first role (AUTH-04).
    if (user.role != null) return const Err(PermissionFailure());
    final updated = role == UserRole.workshop
        ? user.copyWith(role: role, workshopName: user.name)
        : user.copyWith(role: role);
    _replace(updated);
    return Ok(_current = updated);
  }

  @override
  Future<void> signOut() async {
    _current = null;
  }

  @override
  Future<Result<void>> deleteAccount() async {
    await Future<void>.delayed(latency);
    final user = _current;
    if (user == null) return const Err(PermissionFailure());
    _accounts.removeWhere((a) => a.user.id == user.id);
    _current = null;
    return const Ok(null);
  }

  @override
  Future<Result<AppUser>> signInAsDemo(String userId) async {
    await Future<void>.delayed(latency);
    final user = userById(userId);
    if (user == null) return const Err(NotFoundFailure());
    return Ok(_current = user);
  }

  @override
  AppUser? userById(String id) {
    for (final account in _accounts) {
      if (account.user.id == id) return account.user;
    }
    return null;
  }

  DemoAccount? _byEmail(String email) {
    final wanted = email.trim().toLowerCase();
    for (final account in _accounts) {
      if (account.user.email.toLowerCase() == wanted) return account;
    }
    return null;
  }

  void _replace(AppUser user) {
    final index = _accounts.indexWhere((a) => a.user.id == user.id);
    _accounts[index] = DemoAccount(user, _accounts[index].password);
  }
}
