import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/router/owner_shell.dart';
import 'package:sayarti/core/router/routes.dart';
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';
import 'package:sayarti/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:sayarti/features/auth/presentation/screens/role_screen.dart';
import 'package:sayarti/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:sayarti/features/auth/presentation/screens/splash_screen.dart';
import 'package:sayarti/features/garage/presentation/screens/add_car_screen.dart';
import 'package:sayarti/features/garage/presentation/screens/car_details_screen.dart';
import 'package:sayarti/features/garage/presentation/screens/garage_screen.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/maintenance/presentation/screens/add_service_screen.dart';
import 'package:sayarti/features/reminders/presentation/screens/reminders_screen.dart';
import 'package:sayarti/features/reports/presentation/screens/reports_screen.dart';
import 'package:sayarti/features/settings/presentation/screens/profile_screen.dart';
import 'package:sayarti/features/workshop/presentation/screens/scan_qr_screen.dart';
import 'package:sayarti/features/workshop/presentation/screens/show_qr_screen.dart';
import 'package:sayarti/features/workshop/presentation/screens/workshop_home_screen.dart';

/// The app's router: every screen and the links between them.
///
/// It re-runs [Routes.redirect] whenever the session changes, so signing in,
/// choosing a role or signing out lands on the right screen by itself.
final routerProvider = Provider<GoRouter>((ref) {
  final sessionChanges = ValueNotifier<int>(0);
  ref
    ..listen(sessionProvider, (_, _) => sessionChanges.value++)
    ..onDispose(sessionChanges.dispose);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: sessionChanges,
    redirect: (context, state) =>
        Routes.redirect(ref.read(sessionProvider), state.uri.path),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(path: Routes.signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(path: Routes.role, builder: (_, _) => const RoleScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => OwnerShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.garage,
                builder: (_, _) => const GarageScreen(),
                routes: [
                  GoRoute(
                    path: 'cars/:carId',
                    builder: (_, state) =>
                        CarDetailsScreen(carId: state.pathParameters['carId']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.reminders,
                builder: (_, _) => const RemindersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.reports,
                builder: (_, _) => const ReportsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      // Forms open above the tabs, full screen, and return where they came
      // from when closed.
      GoRoute(path: Routes.addCar, builder: (_, _) => const AddCarScreen()),
      GoRoute(
        path: '/cars/:carId/add-service',
        builder: (_, state) => AddServiceScreen(
          carId: state.pathParameters['carId']!,
          initialType: ServiceType.values
              .asNameMap()[state.uri.queryParameters['type']],
          token: state.uri.queryParameters['token'],
        ),
      ),
      GoRoute(
        path: '/cars/:carId/qr',
        builder: (_, state) =>
            ShowQrScreen(carId: state.pathParameters['carId']!),
      ),
      GoRoute(
        path: Routes.workshop,
        builder: (_, _) => const WorkshopHomeScreen(),
        routes: [
          GoRoute(
            path: 'scan',
            builder: (_, state) =>
                ScanQrScreen(initialCode: state.uri.queryParameters['code']),
          ),
          GoRoute(path: 'profile', builder: (_, _) => const ProfileScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
