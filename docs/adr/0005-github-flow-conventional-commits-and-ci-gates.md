# ADR-0005: GitHub Flow, Conventional Commits and CI quality gates

- **Status:** accepted
- **Date:** 2026-11-20 · based on research [R1](../research/01-academic-repository-standards.md) and [R3](../research/03-ci-cd-github-actions.md)

## Context

A solo developer has no second reviewer, so quality must be enforced by automation, and the history must show how the work progressed. The proposal (Section 12) commits to CI on every pull request and CD on version tags.

## Decision

- **Branching:** GitHub Flow; `main` protected; every change after the initial bootstrap goes through a branch and a pull request, merged with a merge commit to keep each task's commits visible.
- **Commits:** Conventional Commits 1.0.0 with module scopes; requirement IDs in the body; `Assisted-by:` trailer when AI helped.
- **CI** (`.github/workflows/ci.yml`, every pull request and push to `main`): format check, `flutter analyze`, tests with a 75% coverage gate on domain and data code, Security Rules tests in the Firebase Emulator, debug APK build.
- **CD** (`.github/workflows/cd.yml`, on version tags): signed release build with the keystore from encrypted secrets, Crashlytics symbols, Firebase App Distribution, rules deploy, GitHub Release.
- **Versioning:** release-please (release type `dart`) reads the Conventional Commits, maintains `CHANGELOG.md`, bumps `pubspec.yaml` and opens the release pull request.
- **Hardening:** least-privilege `permissions:` per workflow, third-party actions pinned to commit SHAs, Dependabot for GitHub Actions and pub packages.

## Alternatives considered

| Option | Why not chosen |
|---|---|
| Commit directly to `main` | No review point and no place for CI to block a bad change. |
| Squash merging | Collapses each task into one commit and hides the step-by-step history the examiner wants to see. |
| semantic-release | Node-centric; release-please supports Dart's `pubspec.yaml` natively. |
| Codemagic / Bitrise | Extra service and account; GitHub Actions is free for this repository and lives next to the code. |

## Consequences

- Every change has a pull request that links its issue and shows CI evidence.
- The changelog and version numbers are generated, not hand-edited.
- CD needs secrets (keystore, Firebase credentials) configured once in the repository settings before the first release (Sprint 6).
