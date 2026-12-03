# 4. User Interface and Widgets

The screen structure was validated first in the [interactive prototype](../prototype/) (14 screens, Arabic and English, light and dark). This document maps those screens to the Flutter implementation and keeps an inventory of the widgets used, updated as each screen is built.

## 4.1 Screens and navigation

```mermaid
flowchart TB
    splash[Splash] --> onboarding[Onboarding] --> auth[Sign in / Sign up]
    auth --> role[Choose role]
    role --> garage
    role --> wsHome
    subgraph owner[Owner - bottom navigation]
        garage[Garage] --> carDetails[Car details]
        carDetails --> addService[Add service]
        carDetails --> showQr[Show QR]
        garage --> addCar[Add car]
        reminders[Reminders]
        reports[Reports]
        profile[Profile and settings]
    end
    subgraph workshop[Workshop]
        wsHome[Today and customers] --> scan[Scan QR] --> wsAdd[Add service]
    end
```

| Screen | Requirement | Prototype | Flutter status (3 Dec, Milestone 2) |
|---|---|---|---|
| Splash | – | yes | done with mock data · `splash_screen.dart` |
| Onboarding | – | yes | done with mock data · `onboarding_screen.dart` |
| Sign in / Sign up | AUTH-01..03 | yes | done with mock data · `sign_in_screen.dart` |
| Choose role | AUTH-04 | yes | done with mock data · `role_screen.dart` |
| Garage | CAR-03 | yes | done with mock data · `garage_screen.dart` |
| Add car | CAR-01 | yes | done with mock data · `add_car_screen.dart` |
| Car details | CAR-02, MAINT-02 | yes | done with mock data · `car_details_screen.dart` |
| Add service | MAINT-01, MAINT-03 | yes | done with mock data · `add_service_screen.dart` |
| Show QR | WS-01 | yes | done with mock data · `show_qr_screen.dart` |
| Workshop today | WS-03 | yes | done with mock data · `workshop_home_screen.dart` |
| Scan QR | WS-02 | yes | done with mock data · `scan_qr_screen.dart` |
| Reminders | REM-01..03 | yes | done with mock data · `reminders_screen.dart` |
| Reports | REP-01, REP-02 | yes | done with mock data · `reports_screen.dart` |
| Profile and settings | SET-01, SET-02 | yes | done with mock data · `profile_screen.dart` |

## 4.2 Design system

Carried over from the prototype so the app and the prototype look the same.

| Token | Light | Dark | Use |
|---|---|---|---|
| Brand (seed) | `#0A6B7A` petrol teal | `#4FBECD` | primary actions, active tab |
| Accent | `#E08A00` amber | `#F2A83C` | floating action button, highlights (the oil-warning lamp) |
| Good / warning / critical | `#1A7A45` / `#A35F00` / `#BD3128` | `#5BC98D` / `#ECAA45` / `#F27D73` | status pills: on track, due soon, overdue |
| Typeface | IBM Plex Sans Arabic (planned; the platform font for now) | same | Arabic and Latin text |

Material 3 `ColorScheme.fromSeed` generates the remaining roles from the brand colour; the status colours are a `ThemeExtension` so widgets read them from the theme, never as literals.

## 4.3 Navigation

`go_router` (`lib/core/router/`). The owner's four tabs are a `StatefulShellRoute.indexedStack`, so each tab keeps its own back stack and scroll position. Full-screen forms (add car, add service, show QR) are top-level routes pushed over the tabs. `Routes.redirect` is a pure function of the signed-in user and the path, unit-tested in `test/core/router/routes_test.dart`:

| State | Allowed | Otherwise redirected to |
|---|---|---|
| Signed out | splash, onboarding, sign-in | `/sign-in` |
| Signed in, no role | `/role` | `/role` |
| Owner | owner tabs and pages | `/garage` |
| Workshop | `/workshop/*` and the add-service form | `/workshop` |

## 4.4 Widget inventory

Which Flutter widget is used, where, and why it was chosen over an alternative.

| Widget | Where | Why |
|---|---|---|
| `MaterialApp.router` + `GoRouter` | `app.dart` | Declarative routes with redirects driven by the session; deep links later for notifications. |
| `StatefulShellRoute.indexedStack` + `NavigationBar` | `OwnerShell` | Material 3 bottom navigation that keeps each tab's state, unlike rebuilding a `BottomNavigationBar` body. |
| `ThemeExtension<StatusColors>` | `core/theme/status_colors.dart` | Status colours for light and dark read from the theme, never as literals. |
| `AsyncValueView`, `EmptyStateView`, `ErrorStateView` | `core/widgets/state_views.dart` | One place for loading, empty and error states, so every screen shows them the same way. |
| `PageView` + dots | Onboarding | Swipe between the three pages; RTL reverses the swipe direction automatically. |
| `SegmentedButton` | Oil type, report period, workshop filter, language, theme | Material 3 control for 2–3 exclusive choices, all visible at once. |
| `ChoiceChip` | Service type, report car filter, reminder lead days | Wraps onto a second line when there are more choices than fit. |
| `SwitchListTile` | Notification preferences | A whole row is the touch target (NFR-A11Y-01). |
| `Form` + `TextFormField` | Sign-in, add car, add service, odometer | Validation messages come from the domain validators (`FieldError`), so the rules live in one place. |
| `showDatePicker` behind `DateField` | Add car, add service | Localised calendar; read-only field so the keyboard does not open. |
| `LinearProgressIndicator` (`DueProgressBar`) | Car card, reminders | Progress to the next service, coloured by due level. |
| `QrImageView` (qr_flutter) | Show QR | Renders the token offline; on a fixed white card so scanners read it in dark mode. |
| `CustomPainter` (`Viewfinder`) | Scan QR | Camera-style frame until mobile_scanner arrives (T-024). |
| Bars from `FractionallySizedBox` (`MonthlyBars`) | Reports | Six or twelve bars do not need a chart package. |
| `SnackBar` with an action | Add service (undo), reminders (snooze), workshop save | Short confirmation with one follow-up action. |
| `AlertDialog` | Delete account, odometer update, PDF export progress | Confirmation before a destructive or important change. |
| `EdgeInsetsDirectional`, `AlignmentDirectional` | everywhere | Layout mirrors correctly in Arabic (RTL). |
