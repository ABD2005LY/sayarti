// Journeys through the whole app: every screen is reached through its real
// links, as the Milestone 2 brief asks ("all page links work").
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/features/reminders/presentation/providers/reminders_providers.dart';
import 'package:sayarti/features/settings/domain/entities/app_settings.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('a new owner signs up, chooses a role and adds a car', (
    tester,
  ) async {
    await pumpSayarti(tester);
    expect(find.text('Sayarti'), findsOneWidget);

    // Splash, then the three onboarding pages.
    await settle(tester, 25);
    expect(find.text('Every service in one place'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await settle(tester);
    await tester.tap(find.text('Next'));
    await settle(tester);
    await tester.tap(find.text('Get started'));
    await settle(tester);

    // Sign-up (AUTH-01) and role (AUTH-04).
    await tapVisible(tester, find.text('New to Sayarti? Create an account'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Full name'),
      'Test Owner',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Email'),
      'test.owner@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      'longenough1',
    );
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Create account'),
    );
    await settle(tester);
    await tapVisible(tester, find.text('I own a car'));
    await settle(tester);

    // Empty garage, then the add-car form with its example values (CAR-01).
    expect(find.text('No cars yet'), findsOneWidget);
    await tapVisible(tester, find.text('Add your first car'));
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));
    await settle(tester);
    expect(find.text('Car added'), findsOneWidget);
    expect(find.text('Toyota Yaris'), findsWidgets);
  });

  testWidgets('the demo owner logs a service and visits every tab', (
    tester,
  ) async {
    await pumpSayarti(tester);
    await settle(tester, 25);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    await signInWithDemo(tester, 'Salem Ali');

    // Garage → car details → add service → back with Undo (MAINT-01).
    expect(find.text('Hyundai Elantra'), findsWidgets);
    expect(find.text('Toyota Corolla'), findsWidgets);
    await tapVisible(tester, find.text('Hyundai Elantra').first);
    expect(find.text('Show QR'), findsOneWidget);
    await tapVisible(tester, find.text('Add service'));
    expect(find.text('Add a service'), findsOneWidget);
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));
    await settle(tester);
    expect(find.text('Service saved'), findsOneWidget);
    expect(find.text('Show QR'), findsOneWidget);

    // Every owner tab opens its screen.
    await tapTab(tester, 'Reminders');
    expect(find.widgetWithText(AppBar, 'Reminders'), findsOneWidget);
    await tapTab(tester, 'Reports');
    expect(find.widgetWithText(AppBar, 'Reports'), findsOneWidget);
    await tapTab(tester, 'Profile');
    expect(find.text('Salem Ali'), findsWidgets);
    // A tab keeps its own stack: Garage comes back on the car; tapping it
    // again returns to the list.
    await tapTab(tester, 'Garage');
    expect(find.text('Show QR'), findsOneWidget);
    await tapTab(tester, 'Garage');
    expect(find.text('Toyota Corolla'), findsWidgets);
  });

  testWidgets('a workshop scans the owner code and adds the service', (
    tester,
  ) async {
    await pumpSayarti(tester);
    await settle(tester, 25);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    await signInWithDemo(tester, 'Salem Ali');

    // Owner: car details → Show QR (WS-01).
    await tapVisible(tester, find.text('Hyundai Elantra').first);
    await tapVisible(tester, find.text('Show QR'));
    await settle(tester);
    expect(find.text('Code valid for'), findsNothing);
    await tapVisible(tester, find.text('Continue as the workshop (demo)'));
    await settle(tester);

    // Workshop: the code is filled in; checking it opens the form (WS-02).
    expect(find.text('Scan customer QR'), findsOneWidget);
    await tapVisible(tester, find.text('Check'));
    await settle(tester);
    expect(find.text('Add a service'), findsOneWidget);
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Save'));
    await settle(tester);
    expect(find.text('Record added. Salem gets a notification.'), findsOne);

    // Back to the owner: the record is labelled with the workshop.
    await tester.tap(find.text('See it as Salem'));
    await settle(tester, 12);
    expect(find.text('Hyundai Elantra'), findsWidgets);
    await scrollTo(tester, find.text('Added by Hamza Auto Service'));
    expect(find.text('Added by Hamza Auto Service'), findsWidgets);
  });

  testWidgets('reminders and reports buttons work', (tester) async {
    final container = await pumpSayarti(tester);
    int reminderCount() =>
        container.read(remindersProvider).requireValue.length;
    await settle(tester, 25);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    await signInWithDemo(tester, 'Salem Ali');

    // Snooze hides a reminder for 7 days, with Undo (REM-01).
    await tapTab(tester, 'Reminders');
    final before = reminderCount();
    await tapVisible(tester, find.text('Snooze 7 days').first);
    expect(find.text('Snoozed for 7 days'), findsOneWidget);
    expect(reminderCount(), before - 1);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(reminderCount(), before);

    // "Mark done" leads to the matching form or car.
    await tapVisible(tester, find.text('Mark done').first);
    expect(
      find.text('Add a service').evaluate().isNotEmpty ||
          find.text('Show QR').evaluate().isNotEmpty,
      isTrue,
    );

    // Reports: period, per-car filter and export (REP-01).
    await tapTab(tester, 'Reports');
    expect(find.text('Total spent'), findsOneWidget);
    await tapVisible(tester, find.text('12 months'));
    await tapVisible(tester, find.text('Toyota Corolla').first);
    await tapVisible(tester, find.text('All cars'));
    await tapVisible(tester, find.text('Export PDF'));
    await settle(tester, 20);
    expect(find.text('PDF report ready (demo)'), findsOneWidget);
  });

  testWidgets('profile switches language and theme, exports and deletes', (
    tester,
  ) async {
    await pumpSayarti(tester);
    await settle(tester, 25);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    await signInWithDemo(tester, 'Salem Ali');
    await tapTab(tester, 'Profile');

    // Language (SET-01): Arabic turns the whole app right to left.
    await tapVisible(tester, find.text('العربية'));
    expect(
      Directionality.of(tester.element(find.byType(NavigationBar))),
      TextDirection.rtl,
    );
    await tapVisible(tester, find.text('English'));
    expect(find.text('Profile'), findsWidgets);

    // Theme.
    await tapVisible(tester, find.text('Dark'));
    expect(
      Theme.of(tester.element(find.byType(NavigationBar))).brightness,
      Brightness.dark,
    );

    // Export my data (SET-02).
    await tapVisible(tester, find.text('Export my data'));
    expect(find.text('Your data (JSON)'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await settle(tester);

    // Delete account (SET-02): confirm, then back to sign-in.
    await tapVisible(tester, find.text('Delete account'));
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester, 12);
    expect(find.text('Account deleted'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });

  testWidgets('starts in Arabic, right to left', (tester) async {
    await pumpSayarti(tester, language: AppLanguage.arabic);
    expect(find.text('سيارتي'), findsOneWidget);
    final context = tester.element(find.text('سيارتي'));
    expect(Directionality.of(context), TextDirection.rtl);
    await settle(tester, 25);
  });
}
