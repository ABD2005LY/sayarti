# 5. Project Plan and Management

How the work is planned, tracked and recorded. The plan looks forward; the [daily journal](journal/) records what actually happened, on the day it happened. Where the two differ, the journal is the truth and this plan is updated.

## 5.1 Method

Scrum adapted for one developer:

| Practice | How it is applied |
|---|---|
| Sprints | Six sprints, two weeks each (Sprint 3 has three), from the proposal timeline. |
| Backlog | GitHub Issues, one per task, labelled and assigned to a milestone (= sprint). |
| Board | GitHub Projects board: `Backlog → Ready → In progress → In review → Done`, plus a roadmap view by milestone. |
| Daily work | One working session per day. Each session starts from the board and ends with commits pushed, the task note updated and a journal entry for that day. |
| Sprint review | At the end of each sprint: demo build, screenshots in `docs/assets/screenshots/`, a short review in the journal, plan updated. |
| Retrospective | Two lines in the last journal entry of the sprint: what to keep, what to change. |

## 5.2 Task lifecycle

```mermaid
flowchart LR
    A[Issue with<br/>acceptance criteria] --> B[Branch<br/>feat/ID-short-name]
    B --> C[Small commits<br/>Conventional Commits]
    C --> D[Pull request<br/>template checklist]
    D --> E{CI green?}
    E -- no --> C
    E -- yes --> F[Merge to main<br/>issue closes]
    F --> G[Task note + journal<br/>+ CHANGELOG]
```

- **Definition of Ready:** the issue states the requirement ID, acceptance criteria and the sprint.
- **Definition of Done:** acceptance criteria met; tests written and passing; `flutter analyze` clean; CI green; user-visible text in both ARB files; task note written in [`docs/tasks/`](tasks/); journal entry for the day; CHANGELOG updated when the change is user-visible.
- The repository was bootstrapped with direct commits to `main` on the first day; from then on every change goes through a branch and a pull request, and `main` is protected.

## 5.3 Labels and milestones

| Label group | Labels |
|---|---|
| Type | `type: feature`, `type: docs`, `type: chore`, `type: bug`, `type: test`, `type: research` |
| Area | `area: auth`, `area: garage`, `area: maintenance`, `area: reminders`, `area: workshop`, `area: reports`, `area: settings`, `area: ci`, `area: backend` |
| Priority | `priority: high`, `priority: medium`, `priority: low` |
| Process | `ai-assisted`, `risk` |

Milestones are the sprints below, each with its due date.

## 5.4 Sprint plan

| Sprint | Dates | Goal | Requirements | Status |
|---|---|---|---|---|
| Proposal | 1 – 2 Nov 2026 | Idea, proposal, interactive prototype | – | done |
| 1 · Foundation | 8 – 21 Nov | Research, repository, architecture, Firebase project, first CI, first domain rule | MAINT-03, MAINT-04 | done (rules v1 carried over) |
| 2 · Backend and auth | 22 Nov – 5 Dec | App shell, localisation, authentication, roles, cars, Security Rules; **Milestone 2 (3 Dec): all screens with mock data** | AUTH-01..04, CAR-01, SET-01 | in progress |
| 3 · Core features | 6 – 26 Dec | Garage, maintenance log, history, odometer | CAR-02, CAR-03, MAINT-01, MAINT-02 | planned |
| 4 · Integration and offline | 27 Dec – 9 Jan | Workshop QR flow, reminders, notifications, reports | WS-01..03, REM-01..03, NOTIF-01, REP-01 | planned |
| 5 · Quality | 10 – 23 Jan 2027 | Tests to 75%, usability test, performance, PDF export, privacy | REP-02, SET-02, all NFRs | planned |
| 6 · Release | 24 Jan – 6 Feb 2027 | CD to testers, user guide, final report, presentation | – | planned |

```mermaid
gantt
    title Sayarti delivery plan (Fall 2026)
    dateFormat YYYY-MM-DD
    axisFormat %d %b
    section Proposal
    Idea, proposal, prototype      :done,    p0, 2026-11-01, 2026-11-03
    section Build
    S1 Foundation                  :active,  s1, 2026-11-08, 2026-11-22
    S2 Backend and auth            :         s2, 2026-11-22, 2026-12-06
    S3 Core features               :         s3, 2026-12-06, 2026-12-27
    S4 Integration and offline     :         s4, 2026-12-27, 2027-01-10
    section Finish
    S5 Quality and usability tests :         s5, 2027-01-10, 2027-01-24
    S6 Release and report          :         s6, 2027-01-24, 2027-02-07
```

## 5.5 Day-by-day plan for the next two sprints

Planned sessions. Each one ends with its own commits and journal entry, so the repository history shows the real pace of the work.

| Day | Session goal | Requirement / issue |
|---|---|---|
| Fri 20 Nov | Research phase, repository and docs foundation, Flutter scaffold, Firebase setup, first domain rule with tests, CI | MAINT-03, MAINT-04 |
| Sat 21 Nov | Firestore Security Rules v1 with emulator tests; data model final; Sprint 1 review | NFR-SEC-01 |
| Sun 22 Nov | App shell: Material 3 theme, Arabic/English localisation, router | SET-01 |
| Mon 23 Nov | Auth data layer: repository, failures, unit tests | AUTH-01 |
| Tue 24 Nov | Sign-in and sign-up screens with validation | AUTH-01 |
| Wed 25 Nov | Google Sign-In and password reset | AUTH-02, AUTH-03 |
| Thu 26 Nov | Role choice and `users/{uid}` profile; router guards | AUTH-04 |
| Fri 27 Nov | Cars repository and rules tests | CAR-01 |
| Sat 28 Nov | Add-car screen and validation | CAR-01 |
| Sun 29 Nov – Wed 2 Dec | Garage dashboard first version; widget tests | CAR-03 |
| Thu 3 Dec | **Milestone 2 (midterm):** all 14 screens with mock data and navigation, pulled forward from Sprints 3–4 ([T-035](tasks/T-035-milestone-2-screens.md)) | #36 |
| Fri 4 – Sat 5 Dec | Security Rules v1, Firebase auth repository, Sprint 2 review and progress report | #11 |

Sprints 3–6 are planned at sprint level above and broken into days at the start of each sprint.

## 5.6 Where the evidence lives

| Evidence | Location |
|---|---|
| What was planned | this file, GitHub milestones and issues |
| What was done each day | [`docs/journal/`](journal/) (one file per working day) |
| How each task was done, step by step | [`docs/tasks/`](tasks/) (one file per task) |
| Why a technical choice was made | [`docs/adr/`](adr/) |
| How AI was used | [`docs/ai-log.md`](ai-log.md) |
| Code history | commit log (Conventional Commits), pull requests, tags and GitHub Releases |
| Product state | screenshots per sprint in [`docs/assets/screenshots/`](assets/screenshots/) |
