<div align="center">

# Sayarti · سيارتي

**Your car's service history, always with you.**

A Flutter app that keeps a car's maintenance history and reminds its owner before the next oil change, insurance renewal or registration renewal is due. Partner workshops add each service by scanning a one-time QR code.

[![CI](https://github.com/ABD2005LY/sayarti/actions/workflows/ci.yml/badge.svg)](https://github.com/ABD2005LY/sayarti/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter)
![Firebase](https://img.shields.io/badge/Firebase-Spark%20plan-FFCA28?logo=firebase&logoColor=black)
![Architecture](https://img.shields.io/badge/architecture-Clean%20%2B%20MVVM-0A6B7A)
![Commits](https://img.shields.io/badge/commits-Conventional-FE5196?logo=conventionalcommits&logoColor=white)

Mobile Application Development capstone · Abdulrahman Rushdi (6161) · Faculty of Information Technology, University of Benghazi · Fall 2026

</div>

---

## Examiner's guide

| You want to see | Go to |
|---|---|
| The idea and the proposal | [Vision and scope](docs/01-vision-and-scope.md) · [Proposal PDF (EN / AR)](docs/submissions/01-proposal/) |
| What the app must do | [Requirements](docs/02-requirements.md) (user stories, acceptance criteria, traceability) |
| How it is built | [Architecture](docs/03-architecture.md) · [Data model](docs/data-model.md) · [Decisions (ADRs)](docs/adr/) |
| How the work is planned and tracked | [Project plan](docs/05-project-plan.md) · [Project board and issues](https://github.com/ABD2005LY/sayarti/issues) · [Milestones](https://github.com/ABD2005LY/sayarti/milestones) |
| What happened each day | [Development journal](docs/journal/) |
| How each task was done | [Task notes](docs/tasks/) |
| How research and AI assistance were used | [Engineering method](docs/06-engineering-method.md) · [Research reports](docs/research/) · [AI usage log](docs/ai-log.md) |
| Quality gates | [CI workflow](.github/workflows/ci.yml) · [Actions runs](https://github.com/ABD2005LY/sayarti/actions) |
| The interactive prototype | [`prototype/`](prototype/) (open `index.html` in a browser) |

## The problem

In Libya the private car is the main way to get anywhere, yet maintenance is tracked with a sticker on the windshield and a paper notebook at the workshop. Services happen late, insurance expires unnoticed, and when a car is sold there is no proof of its history. Existing logbook apps rely on the owner typing everything and do not connect the owner with the workshop that does the work.

## The solution

| | |
|---|---|
| **Smart reminders** | The next service is due by distance or date, whichever comes first. The odometer is estimated between updates, and reminders fire on the phone, even offline. |
| **Workshop QR link** | The owner shows a one-time QR code (valid 10 minutes); the workshop scans it and adds the record in seconds. No account sharing. |
| **Documents** | Insurance and registration expiry reminders. |
| **Reports** | Spending per month and per category; service history as PDF when selling the car. |
| **Arabic first** | Full right-to-left Arabic and English, light and dark. |

## Screens

All 14 screens run in Flutter (Milestone 2, 3 Dec 2026) with demo data, on an Android emulator:

| Garage | Car details | Add service | Show QR |
|:-:|:-:|:-:|:-:|
| <img src="docs/assets/screenshots/flutter/en-01-garage.png" width="190"> | <img src="docs/assets/screenshots/flutter/en-02-car-details.png" width="190"> | <img src="docs/assets/screenshots/flutter/en-03-add-service.png" width="190"> | <img src="docs/assets/screenshots/flutter/en-04-show-qr.png" width="190"> |
| **Reminders** | **Reports** | **Workshop** | **Scan QR** |
| <img src="docs/assets/screenshots/flutter/en-05-reminders.png" width="190"> | <img src="docs/assets/screenshots/flutter/en-06-reports.png" width="190"> | <img src="docs/assets/screenshots/flutter/en-07-workshop.png" width="190"> | <img src="docs/assets/screenshots/flutter/en-08-scan.png" width="190"> |
| **Profile** | **Arabic: Garage** | **Arabic: Sign in** | **Arabic: Onboarding** |
| <img src="docs/assets/screenshots/flutter/en-09-profile.png" width="190"> | <img src="docs/assets/screenshots/flutter/ar-01-garage.png" width="190"> | <img src="docs/assets/screenshots/flutter/ar-02-sign-in.png" width="190"> | <img src="docs/assets/screenshots/flutter/ar-03-onboarding.png" width="190"> |

### Try the demo

The app starts in Arabic; switch to English in **Profile → Language**. Sign in with a demo account: tap **Use** on the sign-in screen, or type it. All demo accounts share the password `demo1234`.

| Account | Role | What to try |
|---|---|---|
| `salem@example.com` | Car owner with two cars | Garage → Hyundai Elantra → **Show QR** → **Continue as the workshop (demo)** → **Check** → **Save** → **See it as Salem**: the record appears in the history, added by the workshop. |
| `hamza@example.com` | Verified workshop | Today's records, customers due soon, scanning a code. |
| `nour@example.com` | Car owner | A second customer of the workshop. |

The data is demo data kept in memory ([ADR-0009](docs/adr/0009-mock-repositories-for-the-ui-milestone.md)); it resets when the app restarts. The Firebase data layer replaces it next.

### Prototype

The screens were designed and validated in an interactive prototype before any Flutter code was written.

| Garage | Car details | Add service | Show QR |
|:-:|:-:|:-:|:-:|
| <img src="docs/assets/screenshots/prototype/en-01-garage.png" width="190"> | <img src="docs/assets/screenshots/prototype/en-02-car-details.png" width="190"> | <img src="docs/assets/screenshots/prototype/en-03-add-service.png" width="190"> | <img src="docs/assets/screenshots/prototype/en-04-show-qr.png" width="190"> |
| **Reminders** | **Reports** | **Workshop** | **Arabic (RTL)** |
| <img src="docs/assets/screenshots/prototype/en-05-reminders.png" width="190"> | <img src="docs/assets/screenshots/prototype/en-06-reports.png" width="190"> | <img src="docs/assets/screenshots/prototype/en-07-workshop.png" width="190"> | <img src="docs/assets/screenshots/prototype/ar-01-garage.png" width="190"> |

## Architecture

Clean Architecture with feature-first folders and MVVM on Riverpod; Firebase as a serverless backend on the free plan. Full description in [docs/03-architecture.md](docs/03-architecture.md).

```mermaid
flowchart TB
    subgraph app[Flutter app - one codebase, owner and workshop roles]
        p[Presentation<br/>screens + Riverpod view models] --> d[Domain<br/>entities, use cases, repository interfaces]
        dt[Data<br/>repositories, DTOs, data sources] -. implements .-> d
    end
    dt <--> fs[(Cloud Firestore<br/>offline cache + Security Rules)]
    dt --> au[Firebase Auth]
    dt --> ln[Local notifications<br/>on-device reminders]
```

| Layer | Holds | Depends on |
|---|---|---|
| Presentation | screens, widgets, view models (`Notifier`) | domain |
| Domain | entities, use cases, repository interfaces: **pure Dart** | nothing |
| Data | repository implementations, Firestore DTOs, data sources | domain, Firebase |

## Tech stack

| Area | Choice | Why |
|---|---|---|
| Client | Flutter 3.50.1, Dart 3.14 | one codebase, RTL-ready, first-party Firebase plugins ([ADR-0002](docs/adr/0002-flutter-for-the-client.md)) |
| State and DI | Riverpod 3 | view models plus dependency injection, easy to fake in tests ([ADR-0004](docs/adr/0004-clean-architecture-mvvm-riverpod.md)) |
| Navigation | go_router | declarative routes, role-based redirects |
| Backend | Firebase Auth, Cloud Firestore, FCM, Crashlytics | no server to build or host; free Spark plan ([ADR-0003](docs/adr/0003-firebase-serverless-on-spark.md)) |
| Reminders | flutter_local_notifications | scheduled on the device, work offline ([ADR-0006](docs/adr/0006-reminders-on-device-and-listener-notifications.md)) |
| Quality | very_good_analysis, flutter_test, mocktail, Firebase Emulator | strict lints, unit/widget/rules tests |
| CI/CD | GitHub Actions, release-please, Firebase App Distribution | gates on every pull request; signed builds on tags ([ADR-0005](docs/adr/0005-github-flow-conventional-commits-and-ci-gates.md)) |

## Project structure

```
sayarti/
├── lib/
│   ├── core/                 # Result/Failure, theme, router, localisation
│   └── features/<feature>/   # presentation/ domain/ data/
├── test/                     # mirrors lib/
├── prototype/                # interactive HTML/CSS/JS prototype
├── docs/
│   ├── 01..06-*.md           # vision, requirements, architecture, UI, plan, method
│   ├── adr/                  # architecture decision records
│   ├── specs/                # one spec per feature
│   ├── research/             # research reports R1–R4
│   ├── journal/              # one entry per working day
│   ├── tasks/                # one note per task
│   ├── data-model.md · ai-log.md
│   └── submissions/          # everything handed to the instructor
├── .github/                  # CI workflow, issue and PR templates, Dependabot
├── CLAUDE.md                 # rules the AI assistant must follow
└── CHANGELOG.md
```

## How the work is run

- **Sprints** follow the proposal timeline (six sprints, ending 6 February 2027); each sprint is a GitHub milestone.
- **Every task** is an issue with acceptance criteria → a branch → small [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) → a pull request with a review checklist → CI → merge.
- **Every working day** has a [journal entry](docs/journal/); **every task** has a [task note](docs/tasks/); **every significant decision** has an [ADR](docs/adr/).
- **AI assistance** is disclosed in the [AI usage log](docs/ai-log.md) and in `Assisted-by:` commit trailers, following the policy in proposal Section 13.

## Getting started

Requirements: Flutter 3.50.1 (stable), Android SDK, a Firebase project.

```bash
git clone https://github.com/ABD2005LY/sayarti.git
cd sayarti
flutter pub get
flutter test
flutter run
```

The prototype needs no setup: open `prototype/index.html` in a browser.

## Status

**Milestone 2 (midterm, 3 Dec 2026):** every screen of the proposal works in Flutter with demo data. Every link between pages works; the app is available in Arabic and English, in light and dark themes. 107 automated tests pass, including widget tests that walk through the owner and workshop journeys. Next: Firestore Security Rules and the Firebase data layer behind the same repository interfaces (Sprint 2–3). See the [project plan](docs/05-project-plan.md), [task T-035](docs/tasks/T-035-milestone-2-screens.md) and the [latest journal entry](docs/journal/2026-12-03.md).
