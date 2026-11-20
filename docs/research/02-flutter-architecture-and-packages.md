# R2: Flutter architecture guidance and package set (as of 2026-11-20)

## Summary
Flutter 3.50.1 (released 2026-11-20, Dart 3.14.0) is the current stable, and every package below resolves against its SDK constraints. The Flutter team's official guide prescribes a UI layer (View + ViewModel) and a Data layer (Repository + Service) with an optional Domain layer (use-cases), which maps cleanly onto Sayarti's presentation/domain/data folders if Riverpod Notifiers play the ViewModel role. Most packages shipped major versions in 2026 (Riverpod 3, Firebase 5/6/7/17 lines, flutter_local_notifications 23, freezed 4), so pin the versions in this file and expect the breaking changes listed under Pitfalls; qr_flutter (last published 2023) is the one stale dependency.

## Architecture guidance

### What the Flutter team recommends (docs.flutter.dev/app-architecture)
- Two required layers: **UI layer** and **Data layer**. A **Domain layer** is optional, "for complex logic" (merging several repositories, very complex logic, or logic reused by several view models). The guide says add use-cases only when needed.
- UI layer = **View** (widgets, only trivial show/hide, animation, layout and routing logic) + **ViewModel** (turns app data into UI state, exposes commands). One view to one view model.
- Data layer = **Repository** (single source of truth for one kind of data; caching, retries, error handling; maps raw data to domain models) + **Service** (wraps exactly one data source such as Firestore, FCM or a platform API; stateless).
- Repositories must not depend on each other; combine them in a view model or a use-case.
- Recommendations page: strongly recommend separate UI/data layers, repository pattern with abstract classes, MVVM, unidirectional data flow, immutable models, dependency injection, unit tests for every service/repository/view model plus fakes. Recommend: Commands, freezed/built_value for models, go_router ("preferred way to write 90% of Flutter applications"), role-based names (HomeViewModel, HomeScreen, UserRepository).
- The guide calls these "guidelines, not steadfast rules" and uses `provider`/ChangeNotifier in examples. It does not prescribe Riverpod; Riverpod Notifiers as view models and Riverpod providers as the DI container keep every principle. Offline-first and feature-first folders are not covered by the guide (feature-first is a project choice, compatible with it).

### Mapping to Sayarti

| Flutter guide | Sayarti folder | Contents |
|---|---|---|
| View | `features/<f>/presentation/` | Screens and widgets (ConsumerWidget), no logic |
| ViewModel | `features/<f>/presentation/` | Riverpod `Notifier` / `AsyncNotifier` + immutable UI state (freezed) |
| Domain (optional) | `features/<f>/domain/` | Entities, abstract repository interfaces, use-cases (e.g. NextServiceDue, CostSummary) |
| Repository (impl) | `features/<f>/data/repositories/` | Implements the domain interface; maps DTO to entity; Firestore offline cache is the local source |
| Service | `features/<f>/data/services/` or `core/` | Thin wrappers: Firestore, FirebaseAuth, FCM, local notifications, secure storage |

Notes for the design:
- Keep the domain layer pure Dart (no Flutter, no Firebase imports) so the 75% coverage target is cheap: put business rules (service intervals, due dates, cost totals, validation) in domain use-cases and test them with mocktail fakes.
- The guide treats domain as optional; for Sayarti it is justified by the coverage requirement and reminder rules. Skip use-cases that only forward a repository call.
- Riverpod as DI: expose abstract repositories via `Provider`, override them with fakes in tests via `ProviderContainer(overrides: [...])`.
- Separate Firestore DTOs (with `fromJson`/`toJson`) from domain entities only where shapes differ (the guide marks this as conditional for large apps).
- go_router: one `GoRouter` provider; use `redirect` driven by auth state for sign-in gating.
- Riverpod codegen is **optional** per riverpod.dev (generator packages are "optional packages for using code generation"). Recommendation: hand-written `Notifier`/`AsyncNotifier` + `NotifierProvider`, skipping riverpod_annotation/generator. build_runner is still needed for freezed/json_serializable.
- l10n: ARB workflow (`flutter: generate: true`, `l10n.yaml`, `app_en.arb` template + `app_ar.arb`); `GlobalMaterialLocalizations.delegates` supplies RTL directionality.

## Packages

Versions are the latest stable on pub.dev on 2026-11-20 (pub.dev API). Flutter 3.50.1 / Dart 3.14 satisfies all constraints (highest requirement: freezed 4 at Dart >=3.13; several need Flutter >=3.44).

| Package | Version | Purpose in Sayarti | Notes / breaking changes |
|---|---|---|---|
| flutter_riverpod | ^3.5.0 (2026-11-06) | State management / DI; Notifiers as view models | Riverpod 3: failing providers auto-retry (up to 10x); providers paused when off-screen; using `Ref` after dispose throws (guard with `ref.mounted`); `StateProvider`/`StateNotifierProvider`/`ChangeNotifierProvider` moved to `flutter_riverpod/legacy.dart` (avoid); `==` filtering for all providers; `Ref` lost its type parameter, `AutoDispose*` types merged, Family notifiers removed (pass args via constructor); `ProviderObserver` takes one context object; errors wrapped in `ProviderException`. |
| riverpod_annotation / riverpod_generator | ^4.0.8 / ^4.0.10 (2026-11-06) | Optional codegen (`@riverpod`) | Optional; not in the recommended set. |
| riverpod_lint | ^3.2.0 (2026-11-06) | Optional Riverpod lints | v3 installs as an analyzer plugin in `analysis_options.yaml` (`plugins: riverpod_lint: ^3.2.0`), not custom_lint (last published 2025-09). Requires `analyzer >=13 <15`; check it coexists with other tooling. |
| go_router | ^18.1.4 (2026-11-09, Flutter >=3.44) | Routing, auth redirects, deep links | Flutter-team package (flutter.dev publisher). 15.0: URLs case sensitive by default; 16.0: GoRouteData changes (go_router_builder >=3); 17.0: ShellRoute observers notified; 18.0: moves to material_ui/cupertino_ui, needs Flutter 3.44+. |
| freezed (dev) | ^4.0.3 (2026-10-17, Dart >=3.13) | Immutable models, unions, copyWith | 3.0: `map`/`when` removed (use pattern matching); classes must be `abstract` or `sealed` (`abstract class X with _$X`). 4.0: constructor parameters no longer `final`; `@unfreezed` can no longer define immutable fields. |
| freezed_annotation | ^3.1.0 (2025-07-02) | Annotations for freezed | Latest; no newer release. |
| json_serializable (dev) | ^6.15.2 (2026-10-20) | Firestore map to model | Pair with json_annotation. |
| json_annotation | ^4.12.0 (2026-05-15) | Annotations | |
| build_runner (dev) | ^2.17.1 (2026-10-14) | Runs generators | `dart run build_runner build -d`. |
| very_good_analysis (dev) | ^11.0.0 (2026-09-03, Dart ^3.13) | Strict lints | v11 adds rules (`use_declaring_parameters`, `async_return_with_no_await`, ...). `flutter_lints` 6.0.0 (2025-05-27) is the lighter official alternative. Exclude `**/*.g.dart`, `**/*.freezed.dart`, `lib/l10n/**`, `lib/firebase_options.dart` from analysis. |
| mocktail (dev) | ^1.0.5 (2026-04-10) | Mocks/fakes for unit tests | No codegen; register fallback values for custom types. |
| firebase_core | ^5.2.0 (2026-11-16, Flutter >=3.44) | Firebase init | `flutterfire configure`; `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` before `runApp`. Firebase docs: Android minSdk 24. |
| firebase_auth | ^7.1.0 (2026-11-16) | Email / Google sign-in | 7.0: Firebase BoM 35, Android minSdk 24, iOS SDK 13. 6.0 removed `fetchSignInMethodsForEmail`, `updateEmail` (use `verifyBeforeUpdateEmail`), `dynamicLinkDomain`. |
| cloud_firestore | ^7.2.0 (2026-11-16) | Primary database, offline persistence | 7.0: minSdk 24, iOS SDK 13. 6.0 removed deprecated functions. |
| firebase_messaging | ^17.1.0 (2026-11-16) | Push (FCM) | Request Android 13+ POST_NOTIFICATIONS at runtime; background handler must be a top-level function. Changelog not opened; read it when upgrading. |
| firebase_crashlytics | ^6.1.0 (2026-11-16) | Crash reporting | `flutterfire configure` adds the Gradle plugin if the plugin is already in pubspec. |
| google_sign_in | ^7.2.0 (2025-09-17, Flutter >=3.29) | Google login feeding Firebase Auth | 7.0 breaking: singleton `GoogleSignIn.instance`; must `await initialize()` exactly once first; authentication and authorization (access tokens, server auth code) are separate calls. Android needs `google-services.json` with a web OAuth client (`client_type: 3`) or an explicit `serverClientId`. Flutter-team package; not abandoned. |
| flutter_local_notifications | ^23.0.3 (2026-11-18, Flutter >=3.44) | On-device scheduled reminders | 19.0: `uiLocalNotificationDateInterpretation` removed; 20.0: positional params became named (`initialize`, `show`, `cancel`, `zonedSchedule`); 21.0: minSdk 24, compileSdk 36; 23.0: compileSdk 37, AGP 9.1.1. Needs core library desugaring (`desugar_jdk_libs` 2.1.4), Java 17, multiDex. See Pitfalls for alarms. |
| timezone | ^0.11.2 (2026-10-12) | `TZDateTime` for `zonedSchedule` | Call `tz.initializeTimeZones()`; it cannot detect the device zone. |
| flutter_timezone | ^5.1.1 (2026-10-03) | Detect device IANA zone | Not on the requested list but needed with timezone; feed to `tz.setLocalLocation`. |
| mobile_scanner | ^7.5.0 (2026-11-01, Flutter >=3.29) | QR scanning | 7.0: `EncryptionType.none` removed, error/placeholder builders changed, initial camera facing `unknown`. 7.1: Java 17; 7.1.3: Android minSdk 23. Needs CAMERA permission handling. |
| qr_flutter | ^4.1.0 (2023-05-14) | QR display | Last published 3 years ago, not flagged discontinued, constraint `sdk >=2.19.6 <4.0.0` so it still resolves. Maintenance risk; see Pitfalls. |
| fl_chart | ^1.3.1 (2026-11-09) | Cost/mileage charts | Active 1.x line. |
| pdf | ^3.13.1 (2026-09-19) | PDF reports | Embed a TTF with Arabic glyphs and set RTL text direction (not verified here; test early). |
| printing | ^5.15.1 (2026-09-19) | Preview/share/print PDF | |
| connectivity_plus | ^7.3.2 (2026-10-01) | Online/offline indicator | Reports network interface, not real internet reachability; Firestore handles sync itself. |
| flutter_secure_storage | ^11.2.0 (2026-09-16) | Sensitive local data | 10.0 replaced Jetpack Security with a custom cipher, minSdk 23, `resetOnError` default true; 11.0 removed deprecated algorithms (pre-v10 data unreadable), `sharedPreferencesName` replaced by `storageNamespace`, minSdk 24, compileSdk 37. New project: no migration issue. Firebase Auth persists its own session, so this package may be unnecessary. |
| intl | any (resolves to 0.20.3, 2026-06-25) | Formatting, ARB | Flutter docs use `intl: any`; the SDK pins the version via flutter_localizations. |
| flutter_localizations | sdk: flutter | Material/Cupertino strings, RTL | SDK package. |
| shared_preferences | ^2.5.6 (2026-10-05) | Non-sensitive prefs (locale, theme) | Prefer the async API in new code. |

### Maintenance summary
- Fresh (published within about 2 months): Riverpod packages, go_router, freezed, json_serializable, build_runner, very_good_analysis, all Firebase packages, flutter_local_notifications, timezone, mobile_scanner, fl_chart, pdf, printing, connectivity_plus, flutter_secure_storage, shared_preferences, flutter_timezone.
- Older but not abandoned: google_sign_in (2025-09, Flutter team), freezed_annotation (2025-07), flutter_lints (2025-05, official), json_annotation (2026-05), mocktail (2026-04), intl (2026-06).
- Stale: **qr_flutter** (2023-05). **custom_lint** (2025-09) is not needed with riverpod_lint 3.x.
- No package inspected was flagged discontinued on pub.dev.

### Recommended pubspec lines
```yaml
dependencies:
  flutter_riverpod: ^3.5.0
  go_router: ^18.1.4
  freezed_annotation: ^3.1.0
  json_annotation: ^4.12.0
  firebase_core: ^5.2.0
  firebase_auth: ^7.1.0
  cloud_firestore: ^7.2.0
  firebase_messaging: ^17.1.0
  firebase_crashlytics: ^6.1.0
  google_sign_in: ^7.2.0
  flutter_local_notifications: ^23.0.3
  timezone: ^0.11.2
  flutter_timezone: ^5.1.1
  mobile_scanner: ^7.5.0
  qr_flutter: ^4.1.0
  fl_chart: ^1.3.1
  pdf: ^3.13.1
  printing: ^5.15.1
  connectivity_plus: ^7.3.2
  flutter_secure_storage: ^11.2.0
  shared_preferences: ^2.5.6
  intl: any
  flutter_localizations:
    sdk: flutter
dev_dependencies:
  build_runner: ^2.17.1
  freezed: ^4.0.3
  json_serializable: ^6.15.2
  very_good_analysis: ^11.0.0
  mocktail: ^1.0.5
  flutter_test:
    sdk: flutter
```
Run `flutter pub get` once to confirm resolution; this research did not resolve the full set together.

## Pitfalls
1. **Android exact alarms.** Per the flutter_local_notifications README: either declare `SCHEDULE_EXACT_ALARM` and call `requestExactAlarmsPermission()` (user can revoke it), or declare `USE_EXACT_ALARM` (no prompt, needs target API 33+, store review may audit it). If the permission is missing, the plugin logs an error and recurring notifications are not scheduled. Maintenance reminders are not alarm-clock use, so prefer an inexact `AndroidScheduleMode` unless exact times matter. Android's own docs on the Android 14 behavior were not opened.
2. **Other reminder requirements:** `POST_NOTIFICATIONS` runtime prompt (`requestNotificationsPermission()`), `RECEIVE_BOOT_COMPLETED` plus `ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver` manifest entries so reminders survive reboot; some OEMs restrict background work.
3. **Gradle toolchain is demanding.** flutter_local_notifications 23 needs AGP 9.1.1+, compileSdk 37, Java 17, core library desugaring, multiDex. flutter_secure_storage 11 also needs compileSdk 37. Set minSdk to at least 24. Do not downgrade plugins to dodge this.
4. **google_sign_in 7 breaks old tutorials.** No `GoogleSignIn().signIn()`; use `GoogleSignIn.instance`, `await initialize()` once, then the new authenticate/authorization calls. Missing SHA-1/SHA-256 or web client ID shows up as misleading `canceled` errors. Exact method names were not verified in the README; check it.
5. **Riverpod 3.** Old tutorials use `StateNotifier`/`StateProvider` (now legacy). Auto-retry (10x) can repeat Firestore errors silently; configure `retry`. Check `ref.mounted` after every `await` in Notifiers. Errors arrive wrapped in `ProviderException`. In tests use a fresh `ProviderContainer` per test and dispose it.
6. **Freezed 3/4 syntax.** Use `abstract class Foo with _$Foo` (or `sealed`), no `.when/.map`, no `final` in constructor parameters under freezed 4.
7. **Firestore offline writes.** Writes apply locally at once, but an awaited `set()` may not complete until the server acknowledges. Do not block the UI on that future; use snapshot streams (and metadata) for a "pending sync" indicator.
8. **Arabic PDF.** The `pdf` package has no default Arabic font; bundle a TTF and test RTL layout and glyph joining early.
9. **qr_flutter is stale.** Isolate QR rendering behind one widget so it can be swapped. Replacement packages were not evaluated here.
10. **Do not mix the guide's `provider` package with Riverpod.** Riverpod providers are the DI container.
11. **Coverage.** The 75% target covers domain logic; exclude generated files (`*.g.dart`, `*.freezed.dart`, `l10n/`) from lcov or the number will be misleading.
12. **Flutter 3.50.1 is one day old** (3.50.0 was 2026-11-11). Pin the SDK for the team (e.g. FVM) so everyone builds identically.

## Sources
Opened during this research:
- https://docs.flutter.dev/app-architecture/guide
- https://docs.flutter.dev/app-architecture/recommendations
- https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization
- https://firebase.google.com/docs/flutter/setup
- https://riverpod.dev/docs/3.0_migration
- https://riverpod.dev/docs/introduction/getting_started
- https://pub.dev/api/packages/{name} (JSON; versions, dates, SDK constraints for every package above)
- https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json (Flutter stable 3.50.1, Dart 3.14.0)
- https://pub.dev/packages/flutter_local_notifications and https://pub.dev/packages/flutter_local_notifications/changelog
- https://pub.dev/packages/google_sign_in/changelog
- https://pub.dev/packages/google_sign_in_android
- https://pub.dev/packages/freezed/changelog
- https://pub.dev/packages/firebase_auth/changelog
- https://pub.dev/packages/cloud_firestore/changelog
- https://pub.dev/packages/flutter_secure_storage/changelog
- https://pub.dev/packages/qr_flutter
- https://pub.dev/packages/mobile_scanner/changelog
- https://pub.dev/packages/go_router/changelog
- https://pub.dev/packages/very_good_analysis/changelog
- https://pub.dev/packages/riverpod_lint

Attempted, returned 404: https://riverpod.dev/docs/introduction/why_riverpod.
Not opened (claims from the pub.dev API only): firebase_messaging, firebase_crashlytics, fl_chart, pdf, printing, connectivity_plus, shared_preferences, mocktail.
