# 2. Requirements

Lightweight Software Requirements Specification for a one-developer, one-term project. Each functional requirement is a user story with testable acceptance criteria; IDs are used in issues, branch names, commits, specs and tests so every line of code can be traced back to a requirement.

**Status values:** `planned` → `in progress` → `done` (updated as work lands; see the [traceability matrix](#25-traceability-matrix)).

## 2.1 Functional requirements

### Authentication and profile

| ID | Story | Acceptance criteria | Priority | Sprint |
|---|---|---|---|---|
| AUTH-01 | As a user I can create an account and sign in with email and password. | Invalid email or a password under 8 characters is rejected before any request; wrong credentials show a clear message; the session survives an app restart. | High | 2 |
| AUTH-02 | As a user I can sign in with Google. | One tap opens Google sign-in; cancelling returns to the sign-in screen without an error. | High | 2 |
| AUTH-03 | As a user I can reset a forgotten password. | A reset email is sent; the screen confirms without revealing whether the email exists. | High | 2 |
| AUTH-04 | As a new user I choose my role: car owner or workshop. | The role is saved once in `users/{uid}`; the app opens the matching home screen; a new workshop starts unverified. | High | 2 |

### Cars

| ID | Story | Acceptance criteria | Priority | Sprint |
|---|---|---|---|---|
| CAR-01 | As an owner I can add a car. | Make, model, year (1980 – next year), plate, odometer, average daily km, oil type, insurance and registration expiry are required and validated. | High | 2 |
| CAR-02 | As an owner I can update the odometer. | A value lower than the last record is rejected in the app and by the Security Rules. | High | 3 |
| CAR-03 | As an owner I see all my cars on the Garage dashboard. | Each card shows estimated odometer, progress to the next oil change and document status; loading, empty, error and offline states are designed. | High | 3 |

### Maintenance

| ID | Story | Acceptance criteria | Priority | Sprint |
|---|---|---|---|---|
| MAINT-01 | As an owner I can log a service. | Type, km, date (not in the future) and cost are validated; the record appears immediately (optimistic) and can be undone. | High | 3 |
| MAINT-02 | As an owner I see the service history of a car. | Newest first, 20 per page with cursor pagination; records added by a workshop are labelled. | High | 3 |
| MAINT-03 | The app calculates when the next service is due. | Due at whichever comes first: km interval or month interval for the service type and oil type ([spec](specs/MAINT-03-next-service-calculation.md)). | High | 1 |
| MAINT-04 | The app estimates the odometer between updates. | `lastKm + avgDailyKm × days since lastKmDate`, never lower than `lastKm`. | High | 1 |

### Reminders and notifications

| ID | Story | Acceptance criteria | Priority | Sprint |
|---|---|---|---|---|
| REM-01 | As an owner I get a reminder before a service is due. | Fires when ≤ lead km or ≤ lead days remain (default 500 km / 7 days); scheduled on the device, so it works offline; rescheduled after reboot. | High | 4 |
| REM-02 | As an owner I get a reminder before insurance or registration expires. | Fires 30 days before expiry and on the expiry date. | High | 4 |
| REM-03 | As an owner I am asked weekly to update the odometer. | One reminder per week; can be turned off in settings. | Medium | 4 |
| NOTIF-01 | As an owner I am notified when a workshop adds a record. | Push via FCM when available; otherwise a real-time listener shows a local notification while the app is running. | Medium | 4 |

### Workshop mode

| ID | Story | Acceptance criteria | Priority | Sprint |
|---|---|---|---|---|
| WS-01 | As an owner I show a one-time QR code for my car. | The code holds only a random token, valid for 10 minutes, single use; a countdown is visible. | High | 4 |
| WS-02 | As a workshop I scan the owner's code and add a service. | Expired, used or unknown codes are rejected with a clear message; the workshop can write exactly one service to that car. | High | 4 |
| WS-03 | As a workshop I see customers who are due soon. | List of cars the workshop has serviced, sorted by urgency, filter "due soon". | Medium | 4 |

### Reports and settings

| ID | Story | Acceptance criteria | Priority | Sprint |
|---|---|---|---|---|
| REP-01 | As an owner I see what I spend. | Monthly totals (6 or 12 months), totals by category, cost per km, per car or all cars. | Medium | 4 |
| REP-02 | As an owner I export the service history as PDF. | One PDF per car with all records and who added them. | Medium | 5 |
| SET-01 | As a user I choose language and theme. | Arabic (RTL) and English; light, dark or system theme; all text from ARB files. | High | 2 |
| SET-02 | As a user I can export my data and delete my account. | Export as JSON; deletion removes the user's cars and services after a confirmation. | Medium | 5 |

## 2.2 Non-functional requirements

| ID | Requirement | How it is verified |
|---|---|---|
| NFR-PERF-01 | Cold start to an interactive screen in under 2 s on a mid-range Android phone. | DevTools timeline, average of 5 launches |
| NFR-PERF-02 | Steady 60 FPS while scrolling lists. | DevTools performance overlay in profile mode |
| NFR-SEC-01 | Users read and write only their own data; enforced by Firestore Security Rules. | Rules unit tests in the Firebase Emulator (CI) |
| NFR-SEC-02 | A workshop writes to a car only with a valid, unexpired, unused QR token. | Rules unit tests |
| NFR-OFF-01 | Reading data and logging a service work offline and sync later. | Manual test in airplane mode; integration test |
| NFR-I18N-01 | Full Arabic (RTL) and English UI. | Widget tests in both locales; golden screenshots |
| NFR-A11Y-01 | Touch targets ≥ 48 dp; text scales to 130% without clipping. | Widget tests; manual check |
| NFR-QA-01 | ≥ 75% unit-test coverage of domain and data layers. | CI coverage gate |
| NFR-QA-02 | 0 analyzer errors and warnings with strict lints. | CI gate |

## 2.3 Constraints

- One developer, one academic term (proposal timeline ends 6 February 2027).
- Firebase **Spark (free) plan** must be enough for the MVP; anything needing billing (Cloud Functions) is optional. See [research R4](research/04-firebase-backend.md).
- Android first; Flutter stable channel.

## 2.4 Assumptions

- Owners update the odometer at least monthly; the estimate covers the gaps.
- Workshops have an Android phone with a camera.

## 2.5 Traceability matrix

Filled in as each requirement is implemented: requirement → spec → GitHub issue → code → tests. "UI done (mock data)" means the screens and domain rules work against the in-memory repositories ([ADR-0009](adr/0009-mock-repositories-for-the-ui-milestone.md)); the requirement is `done` when its Firebase data layer and Security Rules tests land.

| Requirement | Spec | Issue | Code | Tests | Status |
|---|---|---|---|---|---|
| MAINT-03 | [spec](specs/MAINT-03-next-service-calculation.md) | #9 | `lib/features/maintenance/domain/` | `test/features/maintenance/domain/` (22 tests) | domain done |
| MAINT-04 | [spec](specs/MAINT-03-next-service-calculation.md#odometer-estimate) | #9 | `lib/features/maintenance/domain/usecases/estimate_odometer.dart` | `estimate_odometer_test.dart` (4 tests) | domain done |
| AUTH-01..04 | – | #36 | `lib/features/auth/` | `test/features/auth/`, `test/core/router/` | UI done (mock data) |
| CAR-01..03 | – | #36 | `lib/features/garage/` | `test/features/garage/` | UI done (mock data) |
| MAINT-01, MAINT-02 | – | #36 | `lib/features/maintenance/` | `test/features/maintenance/` | UI done (mock data) |
| WS-01..03 | – | #36 | `lib/features/workshop/` | `test/features/workshop/` | UI done (mock data) |
| REM-01, REM-02 | – | #36 | `lib/features/reminders/` | `test/features/reminders/` | in-app list done; notifications planned |
| REP-01 | – | #36 | `lib/features/reports/` | `test/features/reports/` | UI done (mock data) |
| SET-01, SET-02 | – | #36 | `lib/features/settings/`, `lib/l10n/` | `test/features/settings/` | UI done (mock data) |
| All others | – | – | – | – | planned |
