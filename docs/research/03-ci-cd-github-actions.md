# 03 - CI/CD with GitHub Actions for Sayarti (Flutter + Firebase), Nov 2026

## Summary
Use two workflows: `ci.yml` (PR + push to main, read-only token, Flutter pinned, rules tests via `firebase emulators:exec`) and `cd.yml` (on `v*` tags, a protected `production` environment, Workload Identity Federation instead of JSON keys). Let release-please (Dart strategy) own versioning, `CHANGELOG.md` and tags; it suits a single Flutter app better than semantic-release because it needs no Node tooling around `pubspec.yaml`. Pin every third-party action to a full commit SHA, keep them fresh with Dependabot, and enforce everything through a ruleset on `main` with required status checks.

Versions were read from each repo's GitHub "latest release" API on 2026-11-20; SHAs were resolved from the tags via the GitHub API.

| Action / tool | Version | Commit SHA |
|---|---|---|
| actions/checkout | v7.0.1 | 3d3c42e5aac5ba805825da76410c181273ba90b1 |
| actions/setup-java | v6.3.0 | d1374f8ac74474200d16ef8ecee22c7ae7a51880 |
| actions/cache | v6.1.0 | 55cc8345863c7cc4c66a329aec7e433d2d1c52a9 |
| actions/upload-artifact | v7.0.2 | cf430e030ddbb5b0abf93d22962f4752f3646cd9 |
| actions/setup-node | v7.1.0 | 949feb2413d6458794dcd2491c4babbbce0c15c1 |
| subosito/flutter-action | v2.23.0 | 1a449444c387b1966244ae4d4f8c696479add0b2 |
| VeryGoodOpenSource/very_good_coverage | v3.0.0 (its README still shows v2) | c953fca3e24a915e111cc6f55f03f756dcb3964c |
| google-github-actions/auth | v3 | 7c6bc770dae815cd3e89ee6cdf493a5fab2cc093 |
| googleapis/release-please-action | v5.0.0 | 45996ed1f6d02564a971a2fa1b5860e934307cf7 |
| softprops/action-gh-release | v3.0.4 | 8a0cd651e5b2365bd640854a3fa5dfc70e4875f3 |
| firebase-tools (npm, pin it) | 15.37.0 (Node >=20) | n/a |
| wzieba/Firebase-Distribution-Github-Action | v1.7.1 (last release Mar 2025; not recommended) | bd494989dd4bec0343f78adee87fe66e48279ad6 |

## 1. Flutter setup and caching
Use `subosito/flutter-action` with exact `flutter-version: 3.50.1`, `channel: stable`, `cache: true` (caches SDK and pub cache). Optionally `flutter-version-file: pubspec.yaml` with an exact `environment.flutter` (README requirement) so one file is the source of truth. `setup-java` with `cache: gradle` handles Gradle. Cache `~/.cache/firebase/emulators` with `actions/cache` (the Firebase docs recommend this). Add `concurrency` with `cancel-in-progress` for CI. Expect roughly 6-10 min per CI run on ubuntu-latest (my estimate, not from a primary source; the APK build dominates, about 2-4 min warm).

## 2. Coverage gate (75% on domain/data)
`very_good_coverage` takes only `path`, `min_coverage` (0-100) and `exclude` (space-separated globs). Scope the gate to domain/data by excluding presentation, generated code and `main`. Run `flutter test --coverage` first. Alternative: filter `lcov.info` with `lcov --extract` and gate the filtered file.

## 3. Firestore rules tests with the emulator
Keep a `firestore-tests/` Node package with `@firebase/rules-unit-testing`, a pinned `firebase-tools` devDependency and a runner (mocha/jest/vitest). Run `npx firebase emulators:exec --only firestore --project demo-sayarti "npm test"`. A `demo-` project id keeps the emulator offline with no login. `emulators:exec` starts the emulators, runs the command and stops them; the Firebase docs call it more appropriate for CI than `emulators:start`. Java: the docs state JDK 11+, but firebase-tools has an open PR (#11431) adding a deprecation warning for Java < 25, so use Temurin 21 now and be ready to bump to 25 when the warning appears. Set `JAVA_TOOL_OPTIONS=-Xmx2g` if you hit heap errors. Point `--config` at the root `firebase.json` when running from the subfolder.

## 4. Android release signing
Never commit the keystore or `key.properties` (gitignore both). Secrets: `KEYSTORE_BASE64` (`base64 -w0 upload-keystore.jks`), `KEYSTORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS`. In the CD job decode into `$RUNNER_TEMP`, write `android/key.properties`, build, then delete both. This is the official Flutter pattern (`key.properties` + `signingConfigs.create("release")` in `app/build.gradle.kts` loading `rootProject.file("key.properties")` with an exists-check so debug builds work without it). The Flutter page's snippet has both a debug and a release `signingConfig` line in `release {}`; keep only the release one. Use Play App Signing with an upload key so a leak is recoverable. Scope secrets to the `production` environment, not the repo. Build with `--obfuscate --split-debug-info=build/symbols` and upload the symbols.

## 5. Firebase: App Distribution, Crashlytics symbols, deploys
Use the firebase-tools CLI, not a third-party action, authenticated through Workload Identity Federation via `google-github-actions/auth` (writes Application Default Credentials that firebase-tools uses). This avoids long-lived JSON keys and the legacy `FIREBASE_TOKEN` (`login:ci`). Distribution command (Firebase docs): `firebase appdistribution:distribute <file> --app <APP_ID> --groups "<aliases>" --release-notes-file <file>`; distribute the APK to testers. Crashlytics symbols: `firebase crashlytics:symbols:upload --app=<APP_ID> build/symbols` (from my knowledge of the Crashlytics Flutter docs; I did not open that page, so check `--help` once). Deploy: `firebase deploy --only firestore:rules,functions:<name>`. Create a dedicated deploy service account with only the needed roles (Firebase App Distribution Admin, Firebase Rules Admin, Cloud Functions Admin, Service Account User, Artifact Registry Writer, Crashlytics symbol upload role) and restrict the WIF provider with an attribute condition on `assertion.repository`. The pool/provider setup is a one-time gcloud/console task that I did not verify against a primary source.

## 6. Changelog and tags: release-please vs semantic-release
Pick release-please with `release-type: dart` (documented as "a repository with a pubspec.yaml and a CHANGELOG.md"): it reads Conventional Commits, opens a release PR that bumps `pubspec.yaml` and `CHANGELOG.md`, and on merge creates the tag and GitHub Release. semantic-release needs Node plugins and exec/git glue to rewrite `pubspec.yaml` and releases on every push, which fits a reviewed student workflow less well. Gotchas:
1. Tags/releases created with the default `GITHUB_TOKEN` do not trigger other workflows. Give release-please a fine-grained PAT or GitHub App token (`RELEASE_PLEASE_TOKEN`) so the tag fires `cd.yml`; otherwise run CD jobs in the same workflow gated on `release_created`.
2. Non-conforming commits are ignored: enforce a Conventional Commits PR-title check (squash merge keeps the title) or commitlint.
3. Use `--build-number=${{ github.run_number }}` for the Android versionCode; version name comes from `pubspec.yaml`.

## 7. Security hardening
- Top-level `permissions: contents: read`; widen per job only (GitHub secure-use guide).
- Pin third-party actions by full SHA from the original repo with a `# vX.Y.Z` comment; Dependabot updates both.
- Avoid `pull_request_target`; CI needs no secrets (demo project), so fork PRs are safe.
- Pass untrusted values (PR titles, branch names) through `env:`, not `${{ }}` inside `run:`.
- Prefer OIDC/WIF over stored cloud keys; gate keystore secrets with an environment that has a required reviewer.
- `.github/dependabot.yml`: `github-actions`, `pub`, `npm` (`/firestore-tests`), `gradle` (`/android`), weekly, grouped.
- Enable secret scanning + push protection; if public, CodeQL for the `actions` language.

## 8. Example `ci.yml`
```yaml
name: CI
on:
  pull_request:
  push:
    branches: [main]
concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true
permissions:
  contents: read
env:
  FLUTTER_VERSION: 3.50.1
jobs:
  analyze-test:
    name: analyze-test
    runs-on: ubuntu-latest
    timeout-minutes: 20
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with: { persist-credentials: false }
      - uses: subosito/flutter-action@1a449444c387b1966244ae4d4f8c696479add0b2 # v2.23.0
        with: { channel: stable, flutter-version: "${{ env.FLUTTER_VERSION }}", cache: true }
      - run: flutter pub get
      - run: dart format --output=none --set-exit-if-changed .
      - run: flutter analyze --fatal-infos
      - run: flutter test --coverage
      - uses: VeryGoodOpenSource/very_good_coverage@c953fca3e24a915e111cc6f55f03f756dcb3964c # v3.0.0
        with:
          path: coverage/lcov.info
          min_coverage: 75
          exclude: "**/presentation/** **/*.g.dart **/*.freezed.dart **/l10n/** lib/main*.dart"
  rules-tests:
    name: rules-tests
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with: { persist-credentials: false }
      - uses: actions/setup-java@d1374f8ac74474200d16ef8ecee22c7ae7a51880 # v6.3.0
        with: { distribution: temurin, java-version: "21" }
      - uses: actions/setup-node@949feb2413d6458794dcd2491c4babbbce0c15c1 # v7.1.0
        with:
          node-version: 22
          cache: npm
          cache-dependency-path: firestore-tests/package-lock.json
      - uses: actions/cache@55cc8345863c7cc4c66a329aec7e433d2d1c52a9 # v6.1.0
        with:
          path: ~/.cache/firebase/emulators
          key: fb-emulators-${{ runner.os }}-${{ hashFiles('firestore-tests/package-lock.json') }}
      - run: npm ci
        working-directory: firestore-tests
      - run: npx firebase emulators:exec --config ../firebase.json --only firestore --project demo-sayarti "npm test"
        working-directory: firestore-tests
  debug-apk:
    name: debug-apk
    needs: [analyze-test]
    runs-on: ubuntu-latest
    timeout-minutes: 25
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with: { persist-credentials: false }
      - uses: actions/setup-java@d1374f8ac74474200d16ef8ecee22c7ae7a51880 # v6.3.0
        with: { distribution: temurin, java-version: "17", cache: gradle }
      - uses: subosito/flutter-action@1a449444c387b1966244ae4d4f8c696479add0b2 # v2.23.0
        with: { channel: stable, flutter-version: "${{ env.FLUTTER_VERSION }}", cache: true }
      - run: flutter pub get
      - run: flutter build apk --debug
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: debug-apk
          path: build/app/outputs/flutter-apk/app-debug.apk
          retention-days: 7
```
JDK 17 for the Gradle build is an assumption; check the Flutter 3.50 docs for the minimum and bump if needed. Flutter 3.50.1 is taken from the project brief; I could not verify that release.

## 9. Example `release-please.yml` (creates the tag)
```yaml
name: release-please
on:
  push:
    branches: [main]
permissions:
  contents: write
  pull-requests: write
jobs:
  release-please:
    runs-on: ubuntu-latest
    steps:
      - uses: googleapis/release-please-action@45996ed1f6d02564a971a2fa1b5860e934307cf7 # v5.0.0
        with:
          token: ${{ secrets.RELEASE_PLEASE_TOKEN }}  # PAT/App token so the tag triggers cd.yml
          config-file: release-please-config.json     # {"packages":{".":{"release-type":"dart"}}}
          manifest-file: .release-please-manifest.json
```

## 10. Example `cd.yml`
```yaml
name: CD
on:
  push:
    tags: ["v*"]
permissions:
  contents: read
concurrency:
  group: cd-${{ github.ref }}
  cancel-in-progress: false
env:
  FLUTTER_VERSION: 3.50.1
jobs:
  release:
    runs-on: ubuntu-latest
    environment: production        # required reviewer; secrets live here
    timeout-minutes: 40
    permissions:
      contents: write              # upload release assets
      id-token: write              # WIF
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with: { persist-credentials: false }
      - uses: actions/setup-java@d1374f8ac74474200d16ef8ecee22c7ae7a51880 # v6.3.0
        with: { distribution: temurin, java-version: "17", cache: gradle }
      - uses: actions/setup-node@949feb2413d6458794dcd2491c4babbbce0c15c1 # v7.1.0
        with: { node-version: 22 }
      - uses: subosito/flutter-action@1a449444c387b1966244ae4d4f8c696479add0b2 # v2.23.0
        with: { channel: stable, flutter-version: "${{ env.FLUTTER_VERSION }}", cache: true }
      - run: flutter pub get
      - name: Restore keystore
        env:
          KEYSTORE_BASE64: ${{ secrets.KEYSTORE_BASE64 }}
          KEYSTORE_PASSWORD: ${{ secrets.KEYSTORE_PASSWORD }}
          KEY_PASSWORD: ${{ secrets.KEY_PASSWORD }}
          KEY_ALIAS: ${{ secrets.KEY_ALIAS }}
        run: |
          echo "$KEYSTORE_BASE64" | base64 -d > "$RUNNER_TEMP/upload-keystore.jks"
          {
            echo "storeFile=$RUNNER_TEMP/upload-keystore.jks"
            echo "storePassword=$KEYSTORE_PASSWORD"
            echo "keyPassword=$KEY_PASSWORD"
            echo "keyAlias=$KEY_ALIAS"
          } > android/key.properties
      - name: Build signed APK and AAB
        run: |
          flutter build apk --release --obfuscate --split-debug-info=build/symbols --build-number=${{ github.run_number }}
          flutter build appbundle --release --obfuscate --split-debug-info=build/symbols --build-number=${{ github.run_number }}
      - name: Remove signing material
        if: always()
        run: rm -f android/key.properties "$RUNNER_TEMP/upload-keystore.jks"
      - uses: google-github-actions/auth@7c6bc770dae815cd3e89ee6cdf493a5fab2cc093 # v3
        with:
          workload_identity_provider: ${{ vars.WIF_PROVIDER }}
          service_account: ${{ vars.DEPLOY_SA }}
      - name: Crashlytics symbols, App Distribution, deploy
        env:
          APP_ID: ${{ vars.FIREBASE_ANDROID_APP_ID }}
          PROJECT: ${{ vars.FIREBASE_PROJECT_ID }}
        run: |
          npm i -g firebase-tools@15.37.0
          firebase crashlytics:symbols:upload --app="$APP_ID" build/symbols
          awk '/^## /{n++} n==1' CHANGELOG.md > release-notes.md
          firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk \
            --app "$APP_ID" --groups "testers" --release-notes-file release-notes.md
          firebase deploy --project "$PROJECT" --only firestore:rules,functions:sayarti_fn
      - uses: softprops/action-gh-release@8a0cd651e5b2365bd640854a3fa5dfc70e4875f3 # v3.0.4
        with:
          body_path: release-notes.md
          files: |
            build/app/outputs/flutter-apk/app-release.apk
            build/app/outputs/bundle/release/app-release.aab
```
Notes: release-please already creates the GitHub Release with the changelog body, so this step mainly attaches the binaries; keep `body_path` only if you disable release-please's release creation. Rename `functions:sayarti_fn` to your function.

## 11. Repository settings checklist
- [ ] Rulesets on `main`: require PR, required status checks `analyze-test`, `rules-tests`, `debug-apk` (up to date), block force pushes and deletions, linear history, no bypass list.
- [ ] Tag ruleset for `v*`: restrict creation/update/deletion to admin / the release-please identity.
- [ ] Actions > General: default `GITHUB_TOKEN` read-only; require approval for outside contributors; allow only selected actions or require SHA pinning.
- [ ] Environment `production`: required reviewer, deployment tags `v*`; keystore secrets and WIF variables live here.
- [ ] Secrets: `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS`, `RELEASE_PLEASE_TOKEN`. Variables: `WIF_PROVIDER`, `DEPLOY_SA`, `FIREBASE_ANDROID_APP_ID`, `FIREBASE_PROJECT_ID`.
- [ ] Dependabot alerts + version updates (`github-actions`, `pub`, `npm`, `gradle`); secret scanning + push protection.
- [ ] Squash merge only, PR title as commit message, plus a Conventional Commits PR-title check.
- [ ] `.gitignore`: `android/key.properties`, `*.jks`, `*.keystore`, `build/symbols`, service-account JSON.
- [ ] Rotate secrets if a log leaks them; review logs after the first CD run.

## 12. Sources (opened or queried)
- https://docs.github.com/en/actions/reference/security/secure-use
- https://firebase.google.com/docs/emulator-suite/install_and_configure
- https://firebase.google.com/docs/app-distribution/android/distribute-cli
- https://docs.flutter.dev/deployment/android
- https://api.github.com/repos/{actions/checkout, actions/setup-java, actions/cache, actions/upload-artifact, actions/setup-node, subosito/flutter-action, VeryGoodOpenSource/very_good_coverage, google-github-actions/auth, googleapis/release-please-action, softprops/action-gh-release, wzieba/Firebase-Distribution-Github-Action, firebase/firebase-tools}/releases/latest (plus git/ref tags for SHAs)
- https://raw.githubusercontent.com/subosito/flutter-action/main/README.md
- https://raw.githubusercontent.com/VeryGoodOpenSource/very_good_coverage/main/README.md
- https://raw.githubusercontent.com/googleapis/release-please-action/main/README.md
- https://raw.githubusercontent.com/googleapis/release-please/main/docs/customizing.md
- https://raw.githubusercontent.com/firebase/firebase-tools/master/package.json
- https://github.com/firebase/firebase-tools/pull/11431 (found via GitHub search API; Java 25 deprecation warning, open)
