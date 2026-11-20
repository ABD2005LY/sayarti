# 3. Architecture

Structured after the [arc42](https://arc42.org) template (sections trimmed to what a one-developer app needs) with [C4-style](https://c4model.com) diagrams. Decisions are recorded as ADRs in [`docs/adr/`](adr/).

## 3.1 Quality goals

| Priority | Quality | Scenario |
|---|---|---|
| 1 | Reliability offline | With no network, the owner opens the Garage, sees cached data, logs a service, and the reminder still fires on time. |
| 2 | Security | A workshop cannot read an owner's other cars; a QR code older than 10 minutes, or already used, is rejected by the database itself. |
| 3 | Maintainability and testability | A business rule (e.g. service intervals) changes in one class in the domain layer and is covered by unit tests that need no Flutter or Firebase. |

## 3.2 Constraints

- Flutter (stable) for the client; Android first, iOS-ready ([ADR-0002](adr/0002-flutter-for-the-client.md)).
- Firebase on the free Spark plan; no custom server ([ADR-0003](adr/0003-firebase-serverless-on-spark.md)).
- One developer, one term; CI must keep quality without a second reviewer ([ADR-0005](adr/0005-github-flow-conventional-commits-and-ci-gates.md)).

## 3.3 Context (C4 level 1)

```mermaid
flowchart LR
    owner([Car owner])
    workshop([Workshop])
    admin([Administrator])
    app[Sayarti mobile app]
    firebase[(Firebase backend)]
    owner -- tracks cars, logs services,<br/>gets reminders --> app
    workshop -- scans owner QR,<br/>adds service records --> app
    app -- auth, data, push --> firebase
    admin -- verifies workshops --> firebase
```

## 3.4 Containers (C4 level 2)

```mermaid
flowchart TB
    subgraph phone[Android phone]
        app[Flutter app<br/>owner mode + workshop mode]
        cache[(Firestore offline cache)]
        sched[On-device reminder scheduler]
        secure[(Secure storage<br/>Keystore)]
        app <--> cache
        app --> sched
        app --> secure
    end
    subgraph firebase[Firebase - Google Cloud]
        auth[Authentication<br/>email + Google]
        fs[(Cloud Firestore<br/>+ Security Rules)]
        fcm[Cloud Messaging]
        fn[Cloud Function<br/>optional, needs Blaze]
        crash[Crashlytics]
    end
    app -- sign in, ID token --> auth
    app <-- read / write, live sync --> fs
    fs -. new service .-> fn -. push .-> fcm -. notification .-> app
    app -- crash reports --> crash
```

The Cloud Function path is dashed because it needs the Blaze (billing) plan; without it the owner app listens to Firestore in real time and raises a local notification ([NOTIF-01](02-requirements.md#reminders-and-notifications)).

## 3.5 Components (C4 level 3): layers inside each feature

```mermaid
flowchart TB
    subgraph presentation[Presentation]
        screens[Screens and widgets]
        vm[Riverpod Notifiers<br/>view models]
        screens --> vm
    end
    subgraph domain[Domain - pure Dart]
        uc[Use cases]
        ent[Entities and value objects]
        repo_if[Repository interfaces]
        uc --> ent
        uc --> repo_if
    end
    subgraph data[Data]
        repo_impl[Repository implementations]
        dto[DTOs and mappers]
        src[Data sources<br/>Firestore, Auth, notifications]
        repo_impl --> dto
        repo_impl --> src
    end
    vm --> uc
    repo_impl -. implements .-> repo_if
```

**Dependency rule:** presentation → domain ← data. The domain layer imports neither Flutter nor Firebase, so its rules are tested with plain `dart test`-style unit tests ([ADR-0004](adr/0004-clean-architecture-mvvm-riverpod.md)).

### Feature modules

| Module | Responsibility | Requirements |
|---|---|---|
| `auth` | sign-in, sign-up, password reset, role | AUTH-01..04 |
| `garage` | cars, odometer, dashboard | CAR-01..03 |
| `maintenance` | service log, next-service rules, odometer estimate | MAINT-01..04 |
| `reminders` | scheduling and listing reminders | REM-01..03 |
| `workshop` | QR tokens, scanning, customers | WS-01..03 |
| `reports` | spending charts, PDF export | REP-01..02 |
| `settings` | language, theme, privacy | SET-01..02 |
| `core` | shared Result/Failure types, theme, routing, localisation | – |

## 3.6 Runtime view

### Workshop adds a service through the QR code (WS-01, WS-02, NOTIF-01)

```mermaid
sequenceDiagram
    autonumber
    actor O as Owner app
    actor W as Workshop app
    participant F as Cloud Firestore
    O->>F: create qrTokens/{code} (carId, expiresAt = now + 10 min)
    O-->>W: shows QR code (holds the random code only)
    W->>F: redeem code (rules check: exists, not expired, not used)
    F-->>W: car summary
    W->>F: create cars/{carId}/services/{id} (rules check: token redeemed by this workshop)
    F-->>O: snapshot listener receives the new service
    O->>O: local notification "Oil change recorded"
```

### Cache-first read (every list screen)

```mermaid
sequenceDiagram
    autonumber
    participant UI as Screen
    participant VM as View model
    participant R as Repository
    participant FS as Firestore (with offline cache)
    UI->>VM: watch(provider)
    VM->>R: watchCars()
    R->>FS: snapshots()
    FS-->>R: cached snapshot (immediately)
    R-->>VM: Result.success(cars)
    VM-->>UI: AsyncData (offline banner if fromCache)
    FS-->>R: server snapshot (when online)
    R-->>VM: Result.success(updated cars)
```

## 3.7 Deployment view

```mermaid
flowchart LR
    dev[Developer laptop] -- git push / PR --> gh[GitHub repository]
    gh -- every PR --> ci[GitHub Actions CI<br/>format, analyze, test, coverage, build]
    gh -- version tag --> cd[GitHub Actions CD<br/>signed APK/AAB]
    cd --> dist[Firebase App Distribution<br/>testers' phones]
    cd --> rules[Firestore Security Rules deploy]
```

## 3.8 Cross-cutting concepts

| Concept | Approach |
|---|---|
| State management | Riverpod; view models expose `AsyncValue` so every screen handles loading, data, empty and error the same way. |
| Errors | Data sources map exceptions to typed `Failure`s; the UI shows translated messages, never raw exceptions. |
| Offline | Firestore offline persistence; optimistic writes; connectivity banner. |
| Localisation | `flutter_localizations` + ARB files (ar, en); layout uses directional widgets so RTL works. |
| Security | Firebase Auth ID tokens; Security Rules tested in the emulator; secrets only in GitHub encrypted secrets. |
| Testing | Unit tests for domain rules, widget tests for screens, rules tests for Firestore, integration tests for key flows. |
| Observability | Crashlytics for crashes; `debugPrint` only in debug builds. |

## 3.9 Architecture decisions

See [`docs/adr/`](adr/) for the full list with context and consequences.

## 3.10 Risks and technical debt

Tracked in proposal Section 9 and as GitHub issues labelled `risk`.

## 3.11 Glossary

| Term | Meaning |
|---|---|
| Service | One maintenance job on a car (oil change, filter, tires, brakes, battery, other). |
| Interval | Distance and time between two services of the same type, e.g. 7,000 km or 8 months. |
| Lead time | How early a reminder fires before the due point (default 500 km / 7 days). |
| QR token | A random single-use code, valid 10 minutes, that lets one workshop add one service to one car. |
