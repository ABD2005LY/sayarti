import 'package:sayarti/core/demo/demo_ids.dart';
import 'package:sayarti/features/auth/domain/entities/app_user.dart';

/// A mock account: the public profile and its password.
class DemoAccount {
  /// Creates an account.
  const new(this.user, this.password);

  /// The profile.
  final AppUser user;

  /// The password, compared in plain text because nothing leaves the device.
  final String password;
}

/// The demo accounts, taken from the prototype so both tell the same story.
List<DemoAccount> demoAccounts() => const [
  DemoAccount(
    AppUser(
      id: DemoIds.salem,
      name: 'Salem Ali',
      email: 'salem@example.com',
      role: UserRole.owner,
      city: 'Tripoli',
      phone: '+218 91 234 5678',
    ),
    DemoIds.password,
  ),
  DemoAccount(
    AppUser(
      id: DemoIds.hamza,
      name: 'Hamza Ben Omran',
      email: 'hamza@example.com',
      role: UserRole.workshop,
      city: 'Misrata',
      phone: '+218 92 555 0101',
      workshopName: 'Hamza Auto Service',
      verified: true,
    ),
    DemoIds.password,
  ),
  DemoAccount(
    AppUser(
      id: DemoIds.nour,
      name: 'Nour Mohammed',
      email: 'nour@example.com',
      role: UserRole.owner,
      city: 'Misrata',
      phone: '+218 94 765 4321',
    ),
    DemoIds.password,
  ),
];
