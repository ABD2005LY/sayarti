# T-006: Toolchain and Firebase project

| | |
|---|---|
| Issue | #6 |
| Sprint / date | Sprint 1 · 2026-11-20 – 21 |
| Output | Flutter 3.50.1 for this project · Firebase project `sayarti-6161` with Android and iOS apps · `lib/firebase_options.dart` |

## Goal

Start the app on the current stable Flutter with a Firebase project ready to connect.

## Steps

1. Checked the toolchain: Flutter 3.41.9 (pinned to a tag, not on the stable channel), Git, GitHub CLI, Firebase CLI 15.10, FlutterFire CLI 1.3.1.
2. Looked up the latest stable release from the Flutter repository: **3.50.1**.
3. Upgraded the shared SDK; it reached 3.50.1, then was switched back to 3.41.9 by another project on the same machine whose golden tests need that exact version (seen in the SDK's git reflog).
4. Instead of fighting over one SDK, installed a separate Flutter 3.50.1 for Sayarti and recorded the decision in [ADR-0008](../adr/0008-pin-flutter-per-project.md).
5. Created the Firebase project with the CLI: `firebase projects:create sayarti-6161 --display-name "Sayarti"`.
6. *(21 Nov)* Registered the apps with the Firebase CLI:
   ```
   firebase apps:create android "Sayarti Android" --package-name com.abd2005ly.sayarti --project sayarti-6161
   firebase apps:create ios "Sayarti iOS" --bundle-id com.abd2005ly.sayarti --project sayarti-6161
   ```
7. Downloaded each app's configuration (`firebase apps:sdkconfig`) and generated `lib/firebase_options.dart` from it with a small script, in the same shape `flutterfire configure` writes.
8. Added `firebase_core` and initialised Firebase in `main.dart` before `runApp`.

## Decisions and problems

| Problem | Fix |
|---|---|
| Shared SDK reverted to 3.41.9 by another project | Separate SDK per project ([ADR-0008](../adr/0008-pin-flutter-per-project.md)) |
| Some engine downloads failed during the first upgrade (slow network, files locked by a running test) | The separate SDK downloads its own artifacts; nothing shared is locked |
| `flutterfire configure`, and even `flutterfire --version`, hung for over 10 minutes with no output under Dart 3.14 (FlutterFire CLI 1.3.1) | Did its two steps by hand with the official Firebase CLI: register the apps, then write the options file from their downloaded configuration. Same result, every step visible. |
| Should `firebase_options.dart` be in git? | Yes. Firebase API keys identify the project and are not secrets ([Firebase docs](https://firebase.google.com/docs/projects/api-keys)); data is protected by Security Rules (#11) and App Check. The app cannot build without the file, and CI needs it. |
| `google-services.json` and `GoogleService-Info.plist` | Not added: with options passed from Dart, Core, Auth and Firestore do not need them. They come back with Crashlytics (Sprint 5), whose Gradle plugin reads them. |
| Android minimum SDK | Firebase needs API 24; Flutter 3.50's default is already 24, so nothing changed. |

## ملخص بالعربي

حاولنا تحديث Flutter المشترك على الجهاز إلى 3.50.1، لكن مشروعًا آخر على نفس الجهاز يحتاج 3.41.9 لاختبارات الصور (golden tests)، فأُرجع الإصدار بعد دقائق. الحل الاحترافي: SDK منفصل لمشروع سيارتي، وتثبيت الإصدار في ثلاثة أماكن (pubspec و CI و README) حتى يكون البناء قابلًا للتكرار. وأنشأنا مشروع Firebase باسم sayarti-6161 من سطر الأوامر.

يوم 21 سجّلنا تطبيق Android وتطبيق iOS في المشروع. أداة `flutterfire` علّقت، فسوينا خطواتها يدويًا بأداة Firebase الرسمية: نزّلنا إعدادات كل تطبيق، وولّدنا منها ملف `firebase_options.dart`. الملف هذا ينرفع على GitHub عادي، لأن مفاتيح Firebase تعرّف المشروع بس وماهيش سرية، والحماية الحقيقية تكون بقواعد الأمان (Security Rules).
