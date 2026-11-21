# ADR-0008: Pin the Flutter SDK version per project

- **Status:** accepted
- **Date:** 2026-11-20

## Context

The plan was to upgrade the machine's only Flutter SDK from 3.41.9 to 3.50.1 before starting the app. The upgrade succeeded, but a few minutes later the SDK was switched back to 3.41.9: another project on the same machine pins 3.41.9 because its golden (screenshot) tests depend on the exact Flutter version. One shared SDK cannot serve two projects that need different versions, and changing it under a running test suite breaks that suite.

## Decision

- Sayarti uses its own SDK: Flutter **3.50.1**, installed separately (a shallow clone of the `3.50.1` tag) next to the shared one. The other project keeps 3.41.9 untouched.
- The version is recorded in three places that must agree: the CI workflow (`FLUTTER_VERSION: 3.50.1`, the exact build that gates every merge), the README, and `pubspec.yaml` (`environment: flutter: ^3.50.1`, the minimum; an exact pin there would block `pub get` on a patch release).
- Upgrading Flutter is a deliberate change: a pull request that updates all three, runs CI, and records any breaking change.

## Alternatives considered

| Option | Why not chosen |
|---|---|
| Upgrade the shared SDK anyway | Breaks the other project's golden tests; it was reverted within minutes. |
| Stay on 3.41.9 | The research (R2) verified the package set against the current stable release; staying behind would mean older packages and rework later. |
| FVM (Flutter Version Management) | A good tool for this; a plain separate SDK is enough for one project and needs no extra tool. Can be adopted later without changing this decision. |

## Consequences

- Builds are reproducible: local, CI and any examiner's machine use the same Flutter version.
- The IDE must point to the project's SDK (set in the editor, not in the repository).
