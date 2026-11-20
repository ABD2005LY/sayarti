# Research R1: Documentation standards for an academic capstone repository

Date: 2026-11-20. Project: Sayarti (Flutter + Firebase car-maintenance tracker), one student, University of Benghazi.

## Summary

An examiner can audit a student project only if the repository answers three questions without help: what was built and why (requirements, architecture, decisions), how it was built (issues, commits, journal, releases), and what the student did versus what AI did (disclosure). Use a small set of well-known conventions (a lightweight ISO 29148 SRS, user stories, arc42-lite, C4 levels 1-3, MADR decision records, Diataxis folders, Conventional Commits, SemVer, Keep a Changelog, GitHub Projects) and keep each document short. Link every artefact to the next (requirement -> issue -> PR/commit -> test -> changelog entry) so the process is traceable, not merely described.

Evidence note: the sources I could open are listed at the end. ISO/IEC/IEEE 29148, the ACM generative-AI policy and a few journal/AI-policy pages returned HTTP 403, so statements about those come from general knowledge and are marked "(not verified from the primary text)".

## 1. Requirements (SRS + user stories)

Finding. ISO/IEC/IEEE 29148 is the standard for requirements engineering; its software requirements specification (SRS) covers purpose, scope, product perspective, functions, users, constraints, specific requirements (functional, non-functional, interfaces) and verification (not verified from the primary text). A tool vendor's 29148 template page lists per-requirement attributes worth keeping: Id, Text, Rationale, Source, Type (functional / non-functional), Priority, Status, Verification Method (Test, Demonstration, Inspection, Analysis) (reqview.com).
Martin Fowler's user-story article: a story is a small chunk of behaviour, "As a ... I want ... so that ...", and Bill Wake's INVEST checklist (Independent, Negotiable, Valuable, Estimable, Small, Testable) tests its quality. The article does not cover acceptance criteria; the common practice is Given/When/Then lines per story.

Recommendation for Sayarti:
- One file `docs/reference/srs.md` with sections: 1 Purpose and scope; 2 Stakeholders and users (owner-driver, family fleet user); 3 Product perspective (mobile app + Firebase); 4 Constraints and assumptions (Arabic/RTL, unreliable connectivity, free-tier Firebase); 5 Functional requirements `FR-001...`; 6 Non-functional requirements `NFR-001...` (usability, performance, security, privacy, offline behaviour); 7 Verification matrix.
- Give every requirement the attributes above (id, rationale, MoSCoW priority, status, verification method). Use "shall", one idea per requirement, each testable.
- `docs/requirements/user-stories.md`: each story `US-xx` in "As a / I want / so that" form, INVEST-checked, with 2-4 Given/When/Then acceptance criteria and the FR ids it satisfies. Each story also becomes a GitHub issue with the same id.
- Why: the examiner can trace a requirement to its story, issue, test and screenshot. A 6-8 page SRS is enough; do not pad to the full standard.

## 2. Architecture documentation

arc42 (arc42.org overview) has 12 sections: 1 Introduction and goals, 2 Constraints, 3 Context and scope, 4 Solution strategy, 5 Building block view, 6 Runtime view, 7 Deployment view, 8 Crosscutting concepts, 9 Architectural decisions, 10 Quality requirements, 11 Risks and technical debt, 12 Glossary. The building block view is usually the largest.

C4 (c4model.com): zoom levels of abstraction: system context, containers (applications and data stores), components (inside a container), code. The site says context + container diagrams are "sufficient for most software development teams", and you need only the levels that add value.

Recommendation:
- `docs/explanation/architecture.md` following arc42 numbering. Sections 7, 8, 10, 11 can be half a page each; section 9 only links to the ADR folder; section 12 is the glossary (include Arabic terms).
- C4 level 1 (user, Sayarti, Firebase Auth/Firestore/Storage/FCM), level 2 (Flutter app, Firestore, Storage, any Cloud Functions), level 3 (inside the Flutter app: screens, state management, repositories, services, models). Skip level 4; the source is the code level. Write diagrams as Mermaid or PlantUML text plus an exported PNG so they render everywhere and diff cleanly.
- Runtime view: 2-3 sequence diagrams (sign-in, add maintenance record, reminder notification).
- Why: arc42 gives the examiner a familiar checklist; C4 keeps diagrams consistent in scale.

## 3. Architecture Decision Records

Nygard (Cognitect blog, 2011): one significant decision per record; sections Title (short noun phrase), Status (proposed / accepted / deprecated / superseded), Context (forces, value-neutral, facts), Decision ("We will ..."), Consequences (positive, negative, neutral); one or two pages; stored in the repository, numbered sequentially, numbers never reused; reversed decisions stay and are marked superseded.

MADR (adr.github.io/madr): adds Decision Drivers, Considered Options, Decision Outcome (with Consequences and optional Confirmation), Pros and Cons of the Options, More Information; optional YAML front matter (status, date, decision-makers); file names `NNNN-title-with-dashes.md` in `docs/decisions/`.

Recommendation: use MADR (it forces the "considered options" an examiner wants) in `docs/decisions/`, with status and date in front matter. Aim for 8-12 ADRs, for example: Flutter vs native/React Native; Firebase vs custom backend; state management; Firestore data model; offline strategy; authentication method; localisation/RTL; notification approach; branching and release strategy; use of an AI assistant. Add `0000-template.md` and an index table in `docs/decisions/README.md`. Write each ADR on the day the decision is made (the date is evidence); never rewrite an accepted decision, supersede it.

## 4. Documentation organisation (Diataxis) and README

Diataxis (diataxis.fr) names four forms of documentation for four user needs: tutorials, how-to guides, reference, explanation. (The home page lists them; I did not open the subpages for detailed definitions.)

Mapping for Sayarti:
- Tutorials: `docs/tutorials/` - "Run Sayarti for the first time" (learning-oriented, ends with a working app).
- How-to: `docs/how-to/` - set up a Firebase project, run tests, build an APK, add a language.
- Reference: `docs/reference/` - SRS, data model, Firestore rules, conventions.
- Explanation: `docs/explanation/` - architecture, design rationale, engineering method.
- Process records are not Diataxis types, so keep them in their own folders: `docs/decisions/`, `docs/journal/`, `docs/project-management/`, `docs/ai-disclosure.md`.

README (GitHub Docs: what the project does and why it is useful, how to get started, where to get help, who maintains it; GitHub shows a README from `.github`, root or `docs`, checked in that order. makeareadme.com: name, description, visuals, installation, usage, support, roadmap, contributing, authors, license, project status; file `README.md` at top level; move long material elsewhere). Recommended README (about 150 lines max): title and one-line pitch; screenshot strip; course/author block (university, faculty, course, instructor, semester); badges; features; tech stack; quick start (under 10 commands); "Examiner's guide" table linking to every part of docs (requirements, architecture, ADRs, plan, journal, tests, AI disclosure); 5-line method summary; licence.

## 5. Process records

Conventional Commits 1.0.0: `type(scope): description`, optional body and footers; `fix` = PATCH, `feat` = MINOR, `BREAKING CHANGE:` footer or `!` = MAJOR; other types (build, chore, ci, docs, style, refactor, perf, test) are allowed.
SemVer 2.0.0: MAJOR.MINOR.PATCH; 0.y.z is initial development with an unstable API; 1.0.0 defines the public API; pre-release via `-alpha.1`; a released version is immutable.
Keep a Changelog 1.1.0: written for people; an entry per version; latest first; ISO 8601 dates; an `Unreleased` section; groups Added, Changed, Deprecated, Removed, Fixed, Security; state that SemVer is followed.
GitHub templates (GitHub Docs): issue templates (`.md` with `name:`/`about:` front matter) or YAML issue forms (`name:`, `description:`, required fields, optional `config.yml`) live in `.github/ISSUE_TEMPLATE/`; the PR template can be `.github/pull_request_template.md` (or root/docs).
GitHub Projects: table, board and roadmap layouts over issues and PRs, custom fields (target date, estimate, single-select priority, iteration), built-in automations. Milestones: group issues/PRs with a due date and a completion percentage. Labels: ten defaults (bug, documentation, enhancement, question, ...), editable. Linking: closing keywords (close/closes/closed, fix/fixes/fixed, resolve/resolves/resolved) in a PR description close the issue only when the PR targets the default branch; a keyword in a commit also closes it when merged to default, but the PR is then not shown as linked.

Recommendation:
- Versions: `v0.1.0` (auth + vehicles), `v0.2.0` (maintenance records), ... `v1.0.0` = submission build. Tag each in git, create a GitHub Release, and mirror it in `CHANGELOG.md`.
- Commits: Conventional Commits with scope = feature area (`feat(reminders): ...`), issue reference in the footer (`Refs #12`). Even as a solo developer, use short branches (`feat/12-add-vehicle`) merged by PR so each issue has a visible PR with a description; put `Closes #12` in the PR body.
- Issue forms: `user-story.yml` (story, acceptance criteria, FR ids), `bug.yml` (steps, expected, actual, device, screenshot), `task.yml` (day task with estimate). PR template checklist: linked issue, tests run, screenshots, docs updated, changelog updated, AI use declared (yes/no + where).
- Labels: type (`type:feature`, `type:bug`, `type:docs`, `type:research`, `type:chore`), priority (`prio:must/should/could`), area (`area:auth`, `area:vehicles`, `area:reminders`, `area:ui`, `area:infra`), `ai-assisted`.
- Milestones = releases/sprints with due dates. Project board columns: Backlog, Ready, In progress, In review, Done; custom fields: Estimate (hours), Target date, Priority, Requirement id. Roadmap view grouped by milestone. Save dated screenshots of the board and roadmap into `docs/project-management/board-snapshots/` at each sprint end, because boards change and an examiner cannot see their history later.
- Planned vs actual: `docs/project-management/plan.md` (WBS, schedule, risks, definition of done) and a short retrospective per sprint comparing planned and actual hours.

## 6. Engineering journal / development log

What I could verify: only secondary summaries from a web search (pages not opened, so not in Sources): such notebooks are dated, record what was tried, what failed and why, design decisions and reasons, test results, snippets and lessons; a journal records what happened while a notebook also explains what was learned; not every code revision belongs in it. Treat this as practitioner guidance, not a standard.

Recommendation: `docs/journal/YYYY-MM-DD.md`, one short file per working day, created the same day (commit dates then prove timing). Fixed template:
1. Goal for today (linked issue ids).
2. What I did (3-8 bullets, commit/PR links).
3. Problems and how I solved them (error text, what was tried, root cause).
4. Decisions made (link to ADR if significant).
5. Tests run and results.
6. AI assistance used today (tool, purpose, what I accepted, rejected or changed).
7. Hours spent (planned vs actual) and what I learned.
8. Next step.
Do not backfill entries later; if unavoidable, label them "written later on <date>". Include failures; a record with no problems looks implausible.

## 7. Disclosing AI assistance

Verified principles from one university policy (Florida Tech provost guidance): the course syllabus must state whether generative-AI use is allowed; students disclose all permitted use, naming the tool, version, access date and the specific task; students own the work and are responsible for its accuracy, originality and appropriateness; the disclosure affirms the output was reviewed, edited or verified rather than accepted as-is; it publishes template statements including a "Code Generation Support" one (framework generated; code reviewed, modified, debugged, optimised).
Not verified from primary text (pages returned 403): the ACM policy that generative AI cannot be an author and its use must be disclosed, and Johns Hopkins guidance that failing to disclose required use may be academic misconduct. Common pattern in the search summaries: the instructor sets permission, disclosure is required whenever AI contributes to submitted work, the student stays accountable.

Recommendation: confirm the course's AI rule with the instructor in writing and quote it in the disclosure file. Create `docs/ai-disclosure.md` with: policy followed; tools and versions (e.g. Claude Code, model name, dates); a table of use categories (research, boilerplate code, debugging, documentation drafting, test generation) stating what was AI-drafted vs written by the student; verification practice (every AI change read, run, tested and committed by the student); what the AI did not do (requirement choices, ADR decisions); links to dated logs of significant sessions in `docs/ai-log/`; and a signed statement of responsibility. Add an `Assisted-by: <tool>` commit trailer for substantial AI contributions and the `ai-assisted` label on PRs, plus one line in each journal entry. Be specific rather than "AI was used"; include nothing you cannot explain in an oral defence.

## 8. Recommended repository layout

```
sayarti/
├── README.md                    # pitch, screenshots, examiner's guide, quick start
├── CHANGELOG.md                 # Keep a Changelog + SemVer
├── CONTRIBUTING.md              # branching, commit convention, PR rules, definition of done
├── LICENSE
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   ├── config.yml
│   │   ├── user-story.yml
│   │   ├── bug.yml
│   │   └── task.yml
│   ├── pull_request_template.md
│   └── workflows/ci.yml         # flutter analyze + flutter test
├── lib/  test/  integration_test/  android/  ios/  pubspec.yaml   # the product
├── firebase/                    # firestore.rules, indexes, config notes
├── docs/
│   ├── README.md                # index of all docs
│   ├── requirements/
│   │   ├── user-stories.md
│   │   └── traceability-matrix.md   # FR -> US -> issue -> test
│   ├── reference/
│   │   ├── srs.md
│   │   ├── data-model.md
│   │   └── conventions.md
│   ├── explanation/
│   │   ├── architecture.md      # arc42 sections 1-12
│   │   ├── diagrams/            # C4 L1-L3 + sequence (source + PNG)
│   │   ├── engineering-method.md
│   │   └── design-rationale.md  # UX, Arabic/RTL
│   ├── tutorials/getting-started.md
│   ├── how-to/                  # setup-firebase.md, run-tests.md, build-apk.md
│   ├── decisions/               # MADR: 0000-template.md, 0001-....md, README.md index
│   ├── project-management/
│   │   ├── plan.md              # WBS, schedule, risks, definition of done
│   │   ├── sprints/             # sprint-01.md (goal, backlog, retro, planned vs actual)
│   │   └── board-snapshots/     # dated PNGs of board and roadmap
│   ├── journal/                 # 2026-MM-DD.md, one per working day
│   ├── testing/                 # test-plan.md, test-report.md
│   ├── screenshots/             # named by feature and version
│   ├── ai-disclosure.md
│   ├── ai-log/                  # dated notes of significant AI sessions
│   └── research/                # research notes (this file)
```

## 9. Priorities if time is short

1. README with examiner's guide + AI disclosure file (cheapest, highest trust).
2. Daily journal and dated ADRs written as events happen.
3. Issues with user stories, milestones, board, PRs with `Closes #n`, Conventional Commits.
4. SRS with traceability matrix; arc42-lite with C4 levels 1-3.
5. Tagged releases and CHANGELOG matching the milestones.

## Sources (pages actually opened)

- https://arc42.org/overview
- https://c4model.com/abstractions
- https://c4model.com/diagrams
- https://www.cognitect.com/blog/2011/11/15/documenting-architecture-decisions
- https://adr.github.io/madr/
- https://diataxis.fr/
- https://www.conventionalcommits.org/en/v1.0.0/
- https://semver.org/
- https://keepachangelog.com/en/1.1.0/
- https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/about-issue-and-pull-request-templates
- https://docs.github.com/en/issues/planning-and-tracking-with-projects/learning-about-projects/about-projects
- https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/linking-a-pull-request-to-an-issue
- https://docs.github.com/en/issues/using-labels-and-milestones-to-track-work/about-milestones
- https://docs.github.com/en/issues/using-labels-and-milestones-to-track-work/managing-labels
- https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-readmes
- https://www.makeareadme.com/
- https://www.martinfowler.com/bliki/UserStory.html
- https://reqview.com/doc/iso-iec-ieee-29148-templates/
- https://www.fit.edu/provost/academic-standards-guidelines-and-processes/responsible-use-of-generative-ai-in-academic-work/

Not opened (HTTP 403/404), so not relied on as sources: iso.org 29148 page, acm.org AI policy pages, Wikipedia 29148, joehallenbeck.com, ep.jhu.edu.
