import 'package:sayarti/features/auth/domain/entities/app_user.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';

/// Every path in the app, so screens never build a URL by hand.
abstract final class Routes {
  /// First frame while the session is checked.
  static const String splash = '/splash';

  /// Three slides before the first sign-in.
  static const String onboarding = '/onboarding';

  /// Sign in and sign up (AUTH-01 to AUTH-03).
  static const String signIn = '/sign-in';

  /// Owner or workshop (AUTH-04).
  static const String role = '/role';

  /// The owner's Garage tab (CAR-03).
  static const String garage = '/garage';

  /// The owner's Reminders tab (REM-01 to REM-03).
  static const String reminders = '/reminders';

  /// The owner's Reports tab (REP-01).
  static const String reports = '/reports';

  /// The owner's Profile tab (SET-01, SET-02).
  static const String profile = '/profile';

  /// The add-car form (CAR-01).
  static const String addCar = '/add-car';

  /// The workshop's home (WS-03).
  static const String workshop = '/workshop';

  /// The workshop's scanner (WS-02).
  static const String workshopScan = '/workshop/scan';

  /// The workshop's profile and settings.
  static const String workshopProfile = '/workshop/profile';

  /// Car details (CAR-02, MAINT-02), inside the Garage tab.
  static String car(String carId) => '$garage/cars/$carId';

  /// The add-service form for [carId] (MAINT-01); a workshop passes the QR
  /// [token] it redeemed (WS-02).
  static String addService(String carId, {ServiceType? type, String? token}) {
    final query = {'type': ?type?.name, 'token': ?token};
    return Uri(
      path: '/cars/$carId/add-service',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  /// The one-time QR code of [carId] (WS-01).
  static String showQr(String carId) => '/cars/$carId/qr';

  /// The scanner with a code already filled in.
  static String scan({String? code}) => Uri(
    path: workshopScan,
    queryParameters: code == null ? null : {'code': code},
  ).toString();

  /// The home screen of a [role].
  static String homeFor(UserRole role) => switch (role) {
    UserRole.owner => garage,
    UserRole.workshop => workshop,
  };

  /// Where to send a user who opens [path]; null lets them through.
  ///
  /// Signed-out users only see the splash, onboarding and sign-in pages; a
  /// new user picks a role first; owners and workshops stay in their own
  /// part of the app, except the add-service form they share.
  static String? redirect(AppUser? user, String path) {
    const open = {splash, onboarding, signIn};
    if (user == null) return open.contains(path) ? null : signIn;
    final userRole = user.role;
    if (userRole == null) return path == role ? null : role;
    if (path == signIn || path == role) return homeFor(userRole);
    if (path == splash || path == onboarding) return null;
    final inWorkshop = path.startsWith(workshop);
    final shared = path.endsWith('/add-service');
    return switch (userRole) {
      UserRole.workshop => inWorkshop || shared ? null : homeFor(userRole),
      UserRole.owner => inWorkshop ? homeFor(userRole) : null,
    };
  }
}
