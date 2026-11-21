# T-010: CI workflow

| | |
|---|---|
| Issue | #10 |
| Sprint / date | Sprint 1 · drafted 2026-11-20, running from 2026-11-21 |
| Output | [`.github/workflows/ci.yml`](../../.github/workflows/ci.yml) |

## Goal

Every pull request and every push to `main` is checked automatically, so that broken formatting, lint issues, failing tests or a build that does not compile cannot reach `main` unnoticed.

## Steps

1. Took the action versions from the CI research ([R3](../research/03-ci-cd-github-actions.md)) and pinned each one to a full commit SHA, with the version in a comment. A tag can be moved by whoever controls the action; a SHA cannot.
2. Gave the workflow the smallest permission it needs (`contents: read`) and turned off credential persistence in `actions/checkout`.
3. Job **analyze-test** (the quality gate):
   - `dart format --set-exit-if-changed`: fails if any file is not formatted.
   - `flutter analyze --fatal-infos`: fails on any lint, including infos.
   - `flutter test --coverage`, then [very_good_coverage](https://github.com/VeryGoodOpenSource/very_good_coverage) fails the job if coverage drops below **75%**.
4. Job **debug-apk** runs only after the gate passes, builds a debug APK and keeps it as a downloadable artifact for 7 days, so anyone can install the exact build of a pull request.
5. `concurrency` cancels an older run on the same branch when a new commit arrives, which saves CI minutes.
6. The Flutter version comes from one variable, `FLUTTER_VERSION`, kept equal to `pubspec.yaml` and the README ([ADR-0008](../adr/0008-pin-flutter-per-project.md)).

## Decisions and problems

| Decision | Why |
|---|---|
| Coverage counts only `domain` and `data` | Business rules live there. Screens are checked with widget tests, but a coverage number on generated UI code says little. Generated files (`*.g.dart`, `*.freezed.dart`, `l10n`, `firebase_options.dart`) are excluded. |
| No release job yet | Signing keys and release-please come in Sprint 6 ([ADR-0005](../adr/0005-github-flow-conventional-commits-and-ci-gates.md)); the debug APK is enough until then. |
| No rules job yet | The `rules-tests` job is added together with `firestore.rules` (#11), so the job tests something real from its first run. |

## ملخص بالعربي

الـ CI هو "حارس" يشتغل تلقائيًا على GitHub مع كل Pull Request. يتأكد من أربعة أشياء بالترتيب: تنسيق الكود، والتحليل الثابت بدون أي ملاحظة، ونجاح كل الاختبارات، وأن تغطية الاختبارات لطبقتي domain و data ما تقلش عن 75%. لو نجح، يبني نسخة APK تجريبية تقدر تنزلها من صفحة الـ PR. ثبّتنا كل action برقم commit (SHA) بدل رقم الإصدار، لأن رقم الإصدار ممكن صاحبه يغيّره، أما الـ SHA فما يتغيرش. وأعطينا الـ workflow أقل صلاحية يحتاجها (قراءة فقط).
