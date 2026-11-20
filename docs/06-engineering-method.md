# 6. Engineering Method

How the project is researched, built, verified and documented. The aim is that an examiner can reconstruct every step: why a decision was made, how a feature was built, and how it was checked.

```mermaid
flowchart LR
    R[Research<br/>parallel questions] --> D[Decisions<br/>ADRs]
    D --> S[Spec per feature<br/>acceptance criteria]
    S --> T[Tests first<br/>for domain rules]
    T --> I[Implement in<br/>small commits]
    I --> V[Review + CI gates]
    V --> M[Merge]
    M --> J[Task note + journal]
    J -. lessons .-> S
```

## 6.1 Research method

Before writing code, the open technical questions were split into four **independent** questions, so they could be investigated in parallel without overlapping. Each question was given to a separate AI research agent with the same rules: use primary sources only (standards bodies, official documentation, package pages), cite only pages actually opened, mark anything that could not be verified, and write one report into [`docs/research/`](research/). The author then reviewed each report, checked the key claims, and turned the findings into Architecture Decision Records and this plan.

| Agent | Question | Report | Fed into |
|---|---|---|---|
| R1 | Which documentation standards and repository structure let an examiner audit both product and process? | [01-academic-repository-standards.md](research/01-academic-repository-standards.md) | repository layout, ADR-0001, ADR-0005, journal and task-note formats, [ai-log](ai-log.md) |
| R2 | What is the current, compatible Flutter package set and the official architecture guidance? | [02-flutter-architecture-and-packages.md](research/02-flutter-architecture-and-packages.md) | ADR-0004, `pubspec.yaml` |
| R3 | What is the current, secure way to build this CI/CD pipeline with GitHub Actions? | [03-ci-cd-github-actions.md](research/03-ci-cd-github-actions.md) | ADR-0005, `.github/workflows/` |
| R4 | Which Firebase constraints (free plan, rules, offline) shape the backend? | [04-firebase-backend.md](research/04-firebase-backend.md) | ADR-0003, ADR-0006, [data model](data-model.md), `firestore.rules` |

**Why split it this way:** each question has a different body of sources (standards, pub.dev, GitHub Actions, Firebase) and a different consumer in the project, so the reports could be written at the same time and reviewed one by one. Questions that depend on each other (for example the exact CI commands depend on the package set) are reconciled by the author when writing the ADRs.

## 6.2 Development workflow

1. **Spec.** Each feature starts with a short spec in [`docs/specs/`](specs/): user story, acceptance criteria, edge cases, linked requirement ID.
2. **Plan.** The files and interfaces to create in each layer are listed in the issue before coding.
3. **Tests first** for domain rules: unit tests are written from the acceptance criteria and must fail before the implementation exists.
4. **Small steps** on a feature branch: one use case, repository or screen per commit.
5. **Review** with the [pull request checklist](../.github/pull_request_template.md).
6. **CI gates** (format, analyze, tests, coverage, rules tests, build) must pass before merge.
7. **Record:** task note, journal entry, CHANGELOG.

## 6.3 AI-assisted development policy

AI is used as a pair programmer under the rules in proposal Section 13, which this repository follows:

- The author writes or approves every spec and plan, owns every line, and must be able to explain any of it.
- AI output is accepted only after it passes tests, the review checklist and CI.
- Architecture decisions, the final Security Rules and anything involving secrets are human decisions.
- Every AI-assisted task is recorded in [`docs/ai-log.md`](ai-log.md), the commit carries an `Assisted-by:` trailer, and the issue carries the `ai-assisted` label.
- [`CLAUDE.md`](../CLAUDE.md) gives the assistant the project's architecture rules, so its output follows this repository's conventions instead of generic patterns.

## 6.4 Coding standards

- Strict lints; `flutter analyze` must report zero issues.
- Comments explain **why** (a business rule, an intent, a trade-off), never restate **what** the code says; public domain and data APIs have `///` doc comments.
- Business rules point to their spec ID (for example `See spec MAINT-03`).
- No commented-out code; every TODO names an issue: `// TODO(#42): ...`.
- All user-visible text comes from ARB files.

## 6.5 Testing strategy

| Level | What | Tool | Target |
|---|---|---|---|
| Unit | Domain rules and use cases; repositories with fakes | `flutter_test`, `mocktail` | ≥ 75% coverage of domain + data |
| Widget | Each screen's states (loading, data, empty, error), both locales | `flutter_test` | every screen |
| Security Rules | Allowed and denied reads/writes per role | Firebase Emulator, `@firebase/rules-unit-testing` | every rule |
| Integration | Sign in → add car → log service → reminder scheduled | `integration_test` | key flows |
| Manual | Usability test with 8 owners and 2 workshops; offline checks | test script + SUS questionnaire | Sprint 5 |

## 6.6 Version control

- **Branching:** GitHub Flow. `main` is always releasable; work happens on `feat/…`, `fix/…`, `docs/…`, `chore/…` branches, merged by pull request with a merge commit, so the individual commits of each task stay visible in the history.
- **Commits:** [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/): `type(scope): summary`, for example `feat(maintenance): calculate next service due (MAINT-03)`. Scopes are the feature modules plus `ci`, `docs`, `deps`, `firebase`.
- **Linking:** pull requests say `Closes #n`; commit bodies name the requirement ID.
- **Versions:** [Semantic Versioning](https://semver.org); `0.x` during development, `1.0.0` at the final release; each version is a tag and a GitHub Release.
- **Changelog:** [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) format in [`CHANGELOG.md`](../CHANGELOG.md).

## 6.7 Documentation practice

| Record | When | Format |
|---|---|---|
| Journal entry | the same day as the work | [`docs/journal/YYYY-MM-DD.md`](journal/): goal, what was done, problems and fixes, decisions, AI use, next step |
| Task note | when a task is finished | [`docs/tasks/T-NNN-name.md`](tasks/): goal, steps, files, tests, commits, and a short Arabic summary for the author's own study |
| ADR | when a significant technical choice is made | [`docs/adr/NNNN-title.md`](adr/): context, decision, consequences, status |
| Spec | before a feature is built | [`docs/specs/ID-title.md`](specs/) |
