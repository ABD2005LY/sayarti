# T-008: Flutter scaffold with Clean Architecture

| | |
|---|---|
| Requirement | [NFR-QA-01, NFR-QA-02](../02-requirements.md) |
| Issue | #8 |
| Sprint / date | Sprint 1 · 2026-11-21 |
| Branch / PR | `feat/8-app-foundation` · first pull request |

## Goal

Create the Flutter project in the existing repository with strict lints and the folder structure from [ADR-0004](../adr/0004-clean-architecture-mvvm-riverpod.md), without overwriting the documentation already there.

## Steps

1. Used the project's own SDK, Flutter 3.50.1 ([ADR-0008](../adr/0008-pin-flutter-per-project.md)). Its Android artifacts failed to download on the first try (a file was locked, most likely by the antivirus scanning it); the second try succeeded.
2. Ran `flutter create --org com.abd2005ly --project-name sayarti --platforms android,ios --empty .` inside the repository. `create` never overwrites existing files, so `README.md`, `.gitignore` and `docs/` stayed as they were. `--empty` gives a one-screen app instead of the counter demo, so there is no demo code to delete.
3. Replaced `flutter_lints` with `very_good_analysis` (stricter: documentation on public APIs, no redundant arguments, and others). Generated files are excluded from analysis.
4. Set `environment: flutter: ^3.50.1` in `pubspec.yaml`, matching `FLUTTER_VERSION` in CI.
5. Added `.gitattributes` so text files are stored with LF line endings. Without it, Windows (CRLF) and the Linux CI runner (LF) would disagree and `dart format --set-exit-if-changed` would fail on CI only.
6. Kept the root widget as a placeholder with an icon and no text: the theme, router and localisation come with the app shell (T-012), and the project rule says every visible string goes through the ARB files.

## Folder structure

```
lib/
  main.dart                     entry point
  core/                         shared code: time helpers now; Result/Failure, theme, router, l10n later
  features/
    maintenance/
      domain/                   pure Dart (no Flutter, no Firebase)
        entities/
        usecases/
      data/                     Firestore DTOs and repositories (Sprint 3)
      presentation/             screens and view models (Sprint 3)
test/                           mirrors lib/
```

Git does not store empty folders, so `data/` and `presentation/` appear with their first file.

## Decisions and problems

| Decision or problem | Resolution |
|---|---|
| The Flutter 3.50 template imports Material from the `material_ui` package, not `package:flutter/material.dart`. | Kept. Material is now published separately from the framework (R2 noted the same move in go_router 18), so UI code imports `package:material_ui/material_ui.dart`. The domain layer imports neither. |
| Android application ID | `com.abd2005ly.sayarti`. It cannot change after the first Play Store release, so it was set at creation. |

## Commits

- `chore: scaffold the Flutter app for Android and iOS`

## ملخص بالعربي

أنشأنا مشروع Flutter داخل نفس الريبو بالأمر `flutter create`، وهذا الأمر ما يكتبش فوق الملفات الموجودة، فالوثائق ما تأثرتش. استعملنا قواعد تحليل صارمة (very_good_analysis)، يعني أي ملاحظة صغيرة توقف الـ CI.

أضفنا ملف `.gitattributes` لسبب مهم: Windows يحط في آخر كل سطر رمزين (CRLF) وLinux رمز واحد (LF). بدونه، فحص التنسيق كان بيطيح على GitHub بس وينجح عندك.

ترتيب المجلدات حسب Clean Architecture:
- `domain`: القواعد، Dart صافي.
- `data`: التعامل مع Firebase.
- `presentation`: الشاشات.

وفي Flutter 3.50 صارت مكتبة Material حزمة منفصلة اسمها `material_ui`.
