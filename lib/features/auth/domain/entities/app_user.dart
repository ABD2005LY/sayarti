/// Which home screen a user gets (AUTH-04).
///
/// Stored by [name] in `users/{uid}`, so values may be added but never
/// renamed.
enum UserRole {
  /// A car owner: Garage, Reminders, Reports and Profile.
  owner,

  /// A workshop: scans owners' codes and adds service records.
  workshop,
}

/// A signed-in person, owner or workshop.
class AppUser {
  /// Creates a user; [role] is null until the user picks one.
  const new({
    required this.id,
    required this.name,
    required this.email,
    this.role,
    this.city = '',
    this.phone = '',
    this.workshopName,
    this.verified = false,
  });

  /// The Firebase Auth uid.
  final String id;

  /// The person's full name.
  final String name;

  /// The sign-in email.
  final String email;

  /// Owner or workshop; null right after sign-up (AUTH-04).
  final UserRole? role;

  /// The city, shown to workshops and used for future search.
  final String city;

  /// The phone number a workshop can call.
  final String phone;

  /// The trading name of a workshop.
  final String? workshopName;

  /// Whether the admin has verified this workshop.
  final bool verified;

  /// The name shown to others: a workshop's trading name when it has one.
  String get displayName => workshopName ?? name;

  /// The first word of [name], used in greetings.
  String get firstName => name.trim().split(' ').first;

  /// Returns a copy with the given fields replaced.
  AppUser copyWith({UserRole? role, String? workshopName, bool? verified}) =>
      AppUser(
        id: id,
        name: name,
        email: email,
        role: role ?? this.role,
        city: city,
        phone: phone,
        workshopName: workshopName ?? this.workshopName,
        verified: verified ?? this.verified,
      );
}
