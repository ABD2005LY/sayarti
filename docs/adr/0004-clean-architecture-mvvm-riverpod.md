# ADR-0004: Clean Architecture, feature-first, MVVM with Riverpod

- **Status:** accepted
- **Decided:** 2026-11-01 (proposal, Section 11) · **Confirmed:** 2026-11-20 after research [R2](../research/02-flutter-architecture-and-packages.md)

## Context

The instructor asked for an explicit code architecture with justified concepts. The business rules (service intervals, due dates, QR token rules) must be testable without Flutter or Firebase, and the app must keep working offline. Research R2 compared this plan with the Flutter team's official *Guide to app architecture* (UI layer with views and view models, data layer with repositories and services, optional domain layer with use cases).

## Decision

- **Feature-first** folders: `lib/features/<feature>/{presentation,domain,data}` plus `lib/core/`.
- **Clean Architecture dependency rule:** presentation → domain ← data; the domain layer is pure Dart.
- **MVVM:** Riverpod `Notifier`/`AsyncNotifier` classes are the view models; widgets only render state and forward events. This maps one-to-one onto the official guide's "view / view model".
- **Repository pattern:** interfaces in the domain, implementations in the data layer (the guide's "repositories" and "services").
- **Dependency injection** through Riverpod providers; tests override them with fakes.
- **Errors** as values: repositories return a `Result` (success or a typed `Failure`).
- **Immutable models** with `freezed`; JSON mapping with `json_serializable`.

Package set (versions verified in R2 for Flutter 3.50.1 / Dart 3.14):

| Purpose | Package |
|---|---|
| State and DI | `flutter_riverpod ^3.5.0` (no code generation, to keep the build simple) |
| Navigation | `go_router ^18.1.4` |
| Models | `freezed ^4.0.3`, `freezed_annotation ^3.1.0`, `json_serializable ^6.15.2`, `build_runner ^2.17.1` |
| Firebase | `firebase_core ^5.2.0`, `firebase_auth ^7.1.0`, `cloud_firestore ^7.2.0`, `firebase_messaging ^17.1.0`, `firebase_crashlytics ^6.1.0`, `google_sign_in ^7.2.0` |
| Device | `flutter_local_notifications ^23.0.3`, `timezone ^0.11.2`, `flutter_timezone ^5.1.1`, `connectivity_plus ^7.3.2`, `flutter_secure_storage ^11.2.0`, `shared_preferences ^2.5.6` |
| Features | `mobile_scanner ^7.5.0`, `qr_flutter ^4.1.0`, `fl_chart ^1.3.1`, `pdf ^3.13.1`, `printing ^5.15.1` |
| Quality | `very_good_analysis ^11.0.0`, `mocktail ^1.0.5` |

Packages are added in the sprint that first needs them, not all on day one, so every dependency in `pubspec.yaml` has a feature that uses it.

## Alternatives considered

| Option | Why not chosen |
|---|---|
| BLoC | Also sound; more boilerplate per screen for a solo developer; Riverpod gives DI and state in one tool. |
| Provider + ChangeNotifier | Mutable state and no compile-time safety for dependencies. |
| Layer-first folders (`lib/models`, `lib/screens`, ...) | Spreads one feature across many folders; harder to review a feature as a unit. |
| Riverpod code generation | Extra build step; optional in Riverpod 3; can be adopted later without changing the architecture. |

## Consequences

- Domain rules are covered by fast unit tests; the 75% coverage gate targets domain and data.
- `qr_flutter` was last published in 2023 (R2), so it is wrapped behind one app widget and can be replaced without touching screens.
- Every new feature follows the same folder template, which also keeps the AI assistant's output consistent ([CLAUDE.md](../../CLAUDE.md)).
