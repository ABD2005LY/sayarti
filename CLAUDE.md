# CLAUDE.md: rules for the AI coding assistant

This file is read by the AI assistant before every task, so its output follows this project's architecture and conventions. Humans: the same rules are described in [`docs/06-engineering-method.md`](docs/06-engineering-method.md).

## Project

Sayarti: a Flutter car-maintenance tracker with a Firebase backend (Auth, Firestore, FCM) on the free Spark plan. Android first; Arabic (RTL) and English.

## Architecture rules

- Feature-first folders under `lib/features/<feature>/` with exactly three layers: `presentation/`, `domain/`, `data/`.
- **The domain layer never imports Flutter (`package:flutter/...`) or Firebase.** It holds entities, value objects, repository interfaces (abstract classes) and use cases.
- The data layer implements the domain's repository interfaces, maps Firestore documents through DTOs, and converts every exception into a typed `Failure`.
- The presentation layer uses Riverpod; view models are `Notifier`/`AsyncNotifier` classes. Widgets never call Firebase directly.
- Shared code lives in `lib/core/` (Result/Failure, theme, router, localisation).

## Coding rules

- `flutter analyze` must report zero issues; run `dart format .` before committing.
- Comments explain **why**, never restate **what**. Public classes and methods in domain and data have `///` doc comments. Business rules cite their spec, e.g. `See spec MAINT-03`.
- No commented-out code. Every TODO names an issue: `// TODO(#42): ...`.
- All user-visible text goes in `lib/l10n/app_en.arb` and `app_ar.arb`; never hard-code strings in widgets.
- Use directional widgets and properties (`EdgeInsetsDirectional`, `AlignmentDirectional`) so RTL works.
- Dates are local calendar days (`DateTime(y, m, d)`); never compare calendar dates as UTC instants.

## Tests

- Domain rules are written test-first from the spec's acceptance criteria.
- Test files mirror `lib/` under `test/`.
- Keep coverage of domain and data at or above 75%.

## Process

- Conventional Commits: `type(scope): summary`, scopes = feature names, `ci`, `docs`, `deps`, `firebase`. Put the requirement ID in the body.
- Add the trailer `Assisted-by: Claude Code` to commits you helped write.
- Work on a branch and open a pull request; do not push to `main` directly.
- After a task: update its note in `docs/tasks/`, the day's journal in `docs/journal/`, and `docs/ai-log.md`.

## Never

- Commit secrets, keystores, service-account keys or `.env` files.
- Change `firestore.rules` without adding or updating emulator tests.
- Accept code the author cannot explain line by line.
