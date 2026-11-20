# T-007: Repository and documentation foundation

| | |
|---|---|
| Sprint / date | Sprint 1 · 2026-11-20 |
| Output | repository layout, `docs/`, `.github/` templates, `CLAUDE.md`, `CHANGELOG.md`, `README.md` |

## Goal

Set up a repository an examiner can audit: product documents, design decisions, process records and deliverables, each in a predictable place.

## Steps

1. Kept the folder names promised in proposal Section 15 (`docs/specs`, `docs/adr`, `docs/data-model.md`, `docs/ai-log.md`, `docs/submissions/01..04`), and added `docs/research`, `docs/journal`, `docs/tasks`, `docs/assets`.
2. Wrote the numbered core documents: vision and scope, requirements (user stories with acceptance criteria and a traceability matrix), architecture (arc42-lite with C4 diagrams in Mermaid), UI and widgets, project plan (sprints, Gantt, day-by-day plan, task lifecycle), engineering method (research method, AI policy, standards).
3. Recorded seven ADRs from the proposal and the research phase.
4. Added the process records: journal (one file per working day), task notes (one per task, with an Arabic study summary), AI usage log.
5. Added GitHub templates: a task issue form with acceptance criteria, a bug form, a pull-request checklist copied from proposal Section 13, and Dependabot for actions and pub packages.
6. Wrote `CLAUDE.md` with the architecture and coding rules for the AI assistant, and `CHANGELOG.md` in Keep a Changelog format.
7. Captured 16 prototype screenshots (8 screens × English/Arabic) with a headless browser for the README.

## Files

| File | Purpose |
|---|---|
| `README.md` | front page with an examiner's guide |
| `docs/01..06-*.md` | core documents |
| `docs/adr/0001..0007` | decisions |
| `docs/journal/`, `docs/tasks/` | process records |
| `.github/ISSUE_TEMPLATE/`, `.github/pull_request_template.md`, `.github/dependabot.yml` | collaboration templates |

## ملخص بالعربي

جهزنا هيكل المستودع بحيث يجد الأستاذ كل شيء في مكان متوقع: وثائق المنتج (الرؤية والمتطلبات والمعمارية)، والقرارات (ADRs)، وسجلات العمل (اليوميات وملاحظات المهام وسجل الذكاء الاصطناعي)، والتسليمات. واحتفظنا بنفس أسماء المجلدات التي وعدنا بها في البروبوزل حتى لا يكون هناك تناقض.
