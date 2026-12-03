# ADR-0009: In-memory mock repositories until the Firebase data layer lands

- **Status:** accepted
- **Date:** 2026-12-03

## Context

Milestone 2 (the midterm submission, due 3 December 2026) asks for every screen of the proposal to work, every page link to work, and the screens to show realistic (mock) data. The sprint plan built the backend first (Security Rules, Auth, cars repository) and the screens one sprint at a time, so by the milestone date only the domain rules existed. The screens are needed now; the Firebase data layer is not, and building it in a rush would skip the emulator tests that ADR-0005 and CLAUDE.md require before any `firestore.rules` change.

## Decision

- Every feature's domain layer gets its repository interface now (`AuthRepository`, `CarRepository`, `ServiceRepository`, `QrTokenRepository`, `WorkshopRepository`, `SettingsRepository`).
- The data layer implements each interface with an **in-memory mock** seeded with the prototype's demo data (the same accounts, cars and service history), dated relative to today so the demo always shows on-track, due-soon and overdue items.
- The mocks follow the rules the Firestore implementation and Security Rules will enforce: unique emails, the role saved once, the odometer never decreasing, a workshop writing exactly one service with a redeemed, unexpired token. Watch methods return streams that emit the current value and every change, like Firestore's `snapshots()`.
- Riverpod providers in each feature's `data/` folder choose the implementation. Replacing a mock with its Firebase class changes one provider line and nothing above the data layer.

## Alternatives considered

| Option | Why not chosen |
|---|---|
| Build the Firebase repositories first | Not possible by the milestone date without skipping the Security Rules tests. |
| Hard-code lists inside each screen | Fast, but every screen would have to be rewritten later, and the business rules (due dates, token checks) would not run. |
| Use the Firestore emulator as the demo backend | Needs Java and the emulator running on every examiner's machine. |

## Consequences

- The app runs on any phone or emulator with no account and no network; data resets when the app restarts.
- The mocks are covered by unit tests, so they also document the contract the Firebase implementations must keep.
- The backend tasks (T-011, T-013, T-017, T-021, T-023) now only add data-layer classes and their tests; the screens are done.
