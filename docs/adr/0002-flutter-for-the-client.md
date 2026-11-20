# ADR-0002: Flutter for the mobile client

- **Status:** accepted
- **Decided:** 2026-11-01 (proposal, Section 6) · **Recorded:** 2026-11-20

## Context

The app targets Android first, must be iOS-ready, and needs a fully right-to-left Arabic interface with an English option. One developer builds it in one term. The course examples use .NET MAUI; the course template lists Flutter and React Native as accepted cross-platform choices.

## Decision

Build the client with Flutter (stable channel; 3.50.1 at the start of development) and Dart.

## Alternatives considered

| Option | Why not chosen |
|---|---|
| .NET MAUI | No prior experience; smaller ecosystem for Firebase (no first-party plugins). |
| React Native | No prior experience; the author's existing projects are Flutter. |
| Native Kotlin | Android only; doubles the work if iOS is ever needed. |

## Consequences

- One codebase; Flutter draws its own widgets, so screens look the same on every device.
- Official FlutterFire plugins exist for every Firebase service used.
- Stateful hot reload shortens UI iterations.
- The team (one person) must keep the SDK on the stable channel; the SDK was upgraded from 3.41.9 to 3.50.1 before the first line of app code.
