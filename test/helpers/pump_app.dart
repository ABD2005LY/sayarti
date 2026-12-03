import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/app.dart';
import 'package:sayarti/features/auth/data/auth_providers.dart';
import 'package:sayarti/features/auth/data/mock_auth_repository.dart';
import 'package:sayarti/features/garage/data/garage_providers.dart';
import 'package:sayarti/features/garage/data/mock_car_repository.dart';
import 'package:sayarti/features/maintenance/data/maintenance_providers.dart';
import 'package:sayarti/features/maintenance/data/mock_service_repository.dart';
import 'package:sayarti/features/settings/data/in_memory_settings_repository.dart';
import 'package:sayarti/features/settings/data/settings_providers.dart';
import 'package:sayarti/features/settings/domain/entities/app_settings.dart';
import 'package:sayarti/features/workshop/data/mock_qr_token_repository.dart';
import 'package:sayarti/features/workshop/data/workshop_providers.dart';

/// Starts the whole app, as `main` does, on a phone-sized screen.
///
/// The mocks answer without their demo latency so the tests do not wait,
/// and the app starts in [language] (Arabic, the app's default, otherwise
/// English so finders can use the English strings).
Future<ProviderContainer> pumpSayarti(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
}) async {
  tester.view
    ..physicalSize = const Size(1080, 2400)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(
        InMemorySettingsRepository(AppSettings(language: language)),
      ),
      authRepositoryProvider.overrideWith(
        (ref) => MockAuthRepository(latency: Duration.zero),
      ),
      mockCarRepositoryProvider.overrideWith(
        (ref) => MockCarRepository(latency: Duration.zero),
      ),
      qrTokenRepositoryProvider.overrideWith(
        (ref) => MockQrTokenRepository(
          cars: ref.watch(carRepositoryProvider),
          auth: ref.watch(authRepositoryProvider),
          latency: Duration.zero,
        ),
      ),
      mockServiceRepositoryProvider.overrideWith(
        (ref) => MockServiceRepository(
          cars: ref.watch(carRepositoryProvider),
          tokens: ref.watch(qrTokenRepositoryProvider),
          latency: Duration.zero,
        ),
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const SayartiApp()),
  );
  await tester.pump();
  return container;
}

/// Lets streams, zero-length delays and page transitions finish.
///
/// `pumpAndSettle` cannot be used: spinners and the QR countdown keep
/// scheduling frames, so the app never "settles".
Future<void> settle(WidgetTester tester, [int frames = 8]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Scrolls the top screen's vertical list until [finder] finds a widget.
///
/// Lists build their children lazily, so a widget far down may not exist
/// until the list is scrolled.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  final list = find
      .byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      )
      .last;
  for (var i = 0; i < 30 && finder.evaluate().isEmpty; i++) {
    await tester.drag(list, const Offset(0, -300));
    await tester.pump();
  }
  await tester.ensureVisible(finder.first);
}

/// Taps the widget [finder] finds after scrolling it into view.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await scrollTo(tester, finder);
  // A snack bar from the previous step can cover a button at the bottom.
  tester
      .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger).first)
      .removeCurrentSnackBar();
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

/// Taps the bottom-navigation tab labelled [label].
Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await settle(tester);
}

/// Signs in from the sign-in screen with the demo account named [name].
Future<void> signInWithDemo(WidgetTester tester, String name) async {
  final tile = find.ancestor(
    of: find.text(name),
    matching: find.byType(ListTile),
  );
  await tapVisible(
    tester,
    find.descendant(of: tile, matching: find.text('Use')),
  );
  await tapVisible(tester, find.widgetWithText(FilledButton, 'Sign in'));
  await settle(tester);
}
