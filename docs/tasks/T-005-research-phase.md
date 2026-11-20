# T-005: Research phase (R1–R4)

| | |
|---|---|
| Sprint / date | Sprint 1 · 2026-11-20 |
| Output | [`docs/research/`](../research/) (four reports) → ADR-0003 to ADR-0007 |

## Goal

Answer the open technical questions with current, cited sources before writing code, so that the design rests on facts rather than memory.

## Steps

1. Listed what was still uncertain after the proposal: how to structure an auditable academic repository; which Flutter package versions work together on the current SDK; how to build the CI/CD pipeline securely; and what the free Firebase plan really allows.
2. Turned each into one question with a clear deliverable, chosen so the questions do not overlap (different sources, different consumers in the project).
3. Ran the four questions **in parallel** with four AI research agents. Every agent had the same rules: primary sources only, cite only pages actually opened, mark anything unverified, write one report file and touch nothing else.
4. Reviewed each report, noting the parts marked unverified (for example ISO 29148 pages that refused access, the Java version for the emulator, the Play Integrity quotas).
5. Turned the findings into decisions: ADR-0003 (Spark plan limits), ADR-0004 (package set), ADR-0005 (CI/CD, release-please, pinned actions), ADR-0006 (notifications without Cloud Functions), ADR-0007 (QR tokens).

| Agent | Question | Key finding |
|---|---|---|
| R1 | Academic repository standards | Trace requirement → issue → PR → test; arc42 + C4 + ADRs; daily journal; AI disclosure |
| R2 | Flutter architecture and packages | Official guide maps to MVVM + repositories; verified versions for Flutter 3.50.1 / Dart 3.14 |
| R3 | CI/CD with GitHub Actions | Current action versions pinned by SHA; release-please for Dart; emulator rules tests |
| R4 | Firebase on the free plan | No Cloud Functions or Storage on Spark; listener + local notification; rules patterns for QR tokens |

## Decisions and problems

- R3 recommended squash merges; the project keeps merge commits instead, so each task's individual commits stay visible ([ADR-0005](../adr/0005-github-flow-conventional-commits-and-ci-gates.md)).
- R1 suggested `docs/decisions/`; the project keeps `docs/adr/`, the name promised in the proposal.

## ملخص بالعربي

قبل كتابة الكود قسّمنا الأسئلة التقنية المفتوحة إلى أربعة أسئلة مستقلة، وأعطينا كل سؤال لوكيل بحث (agent) مستقل يعمل بالتوازي مع البقية: معايير المستودع الأكاديمي، وحزم Flutter وإصداراتها، وخط CI/CD، وحدود Firebase المجانية. كل وكيل مُلزم بمصادر أساسية فقط، وبذكر الروابط التي فتحها فعلًا. بعدها راجعنا التقارير وحوّلنا النتائج إلى قرارات معمارية (ADRs).
