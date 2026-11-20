# R4 - Firebase backend constraints and best practices (as of 2026-11-20)

## Summary
On the Spark plan Sayarti can use Firestore (50K reads / 20K writes / 20K deletes per day, 1 GiB), Auth, FCM, Crashlytics, App Distribution and App Check at no cost, but Cloud Functions and Cloud Storage are Blaze-only, so the MVP must have no Functions and no Storage. The "workshop added a record" push should be replaced by a Firestore snapshot listener in the owner app plus a local notification, which works only while the app process is alive or on next launch, not as a true background push. All security (owner-only data, km monotonicity, 10-minute single-use QR redemption) lives in Firestore Security Rules, which must be unit-tested in the Emulator Suite, because there is no server to enforce anything else.

## 1. Spark plan: what is free, what needs Blaze
Per the pricing page and Firestore quotas page:
- Firestore (Standard): 1 GiB stored, 10 GiB/month egress, 50K reads, 20K writes, 20K deletes per day. Quotas are per project (not per app or user); daily reset about midnight Pacific. TTL deletes, PITR and backups need billing.
- Auth: email/password and Google Sign-In free; Phone (SMS) needs Blaze. Do not use phone auth.
- FCM, Crashlytics (mobile), App Distribution: no-cost. App Check: no-cost (quotas vary by provider).
- Cloud Functions: not available on Spark.
- Cloud Storage: since 2026-02-03 a project must be on Blaze to use Storage or keep an appspot.com default bucket; Spark calls return 402/403. (The pricing page wording about Storage is slightly inconsistent; the Storage FAQ is explicit, so treat it as Blaze-only.)
- Over quota on Spark: operations fail until the daily reset (no surprise bills, but outages).

**Decision:** MVP uses Auth + Firestore + FCM (optional) + Crashlytics + App Distribution only. No Functions, no Storage. Receipts/photos are out of scope (or kept on device only). Keep the design Blaze-ready.

## 2. No-billing notification for "workshop added a record"
FCM messages must be sent by a trusted server (Functions/Admin SDK); the Flutter FCM docs assume an app server, and embedding a service account in the app is unsafe. Alternative:
- Owner app holds a snapshot listener on `cars/{carId}/services` (ordered by `date`, limited), using `docChanges` for `added` docs where `addedBy != myUid` and `metadata.hasPendingWrites == false`; then fire a local notification (`flutter_local_notifications`). On app start run a catch-up query (`createdAt > lastSeenTimestamp` stored locally) to catch records added while the app was closed.
- Limits: listeners run only while the process is alive; Android Doze or swipe-away stops them, so no instant notification when closed (the user sees it at next launch). Cost: 1 read per changed doc plus initial results (cache-backed after first load).
- Also show an in-app "new record from workshop X" badge on the car card.
- Upgrade path if Blaze ever becomes available: 2nd-gen Firestore-triggered Function on `cars/{carId}/services/{id}` sends FCM to `users/{ownerId}.fcmToken`. Keep storing `fcmToken` but do not depend on it.
- Maintenance reminders (insurance, registration, service due) are scheduled locally: no backend cost.

**Decision:** snapshot listener + local notification + catch-up query on launch; document the "not real-time when closed" limitation.

## 3. FlutterFire setup, key safety, App Check
- Setup: install Firebase CLI, `firebase login`, `dart pub global activate flutterfire_cli`, run `flutterfire configure`; it registers apps and generates `lib/firebase_options.dart`. Then `await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` after `WidgetsFlutterBinding.ensureInitialized()`. Android needs API 24+. Re-run when adding platforms/services. For emulator-only work `Firebase.initializeApp(demoProjectId: 'demo-...')` is supported.
- Committing: Firebase docs say API keys for Firebase services are OK to include in code or checked-in config files; they identify the project and do not authorise access. `firebase_options.dart` is described as non-secret identifiers. Real protection = Security Rules + App Check.
- Do: in Google Cloud console > Credentials, check the auto-created "Android key" API restrictions list only the needed Firebase APIs (firebase.googleapis.com, logging.googleapis.com, plus product-specific such as firebaseappcheck.googleapis.com) and no Generative Language/Gemini API; optionally add Android app restriction (package + SHA-1). Never commit service-account JSON, Admin SDK keys or non-Firebase API keys; add them to `.gitignore`.
- App Check (Android, Play Integrity): free. Needs the Cloud project linked in Play Console (Release > App integrity), the app registered under App Check with the signing SHA-256, `firebase_app_check` activated with the Play Integrity provider before other Firebase calls (debug provider for dev). Token TTL default 1 hour (30 min - 7 days). The page points to a separate quotas page for Play Integrity limits; numbers not verified. Works best for Play-distributed apps; sideloaded APKs (App Distribution) may be rejected once enforced. Roll out in monitor mode, enforce only after testing.

**Decision:** commit both config files; restrict the key; enable App Check in monitor mode at MVP, enforce after Play/App Distribution paths are tested. App Check never replaces Rules.

## 4. Offline persistence and pagination
- Android and iOS: persistence enabled by default (web disabled). Default cache threshold 100 MB (min 1 MB; `CACHE_SIZE_UNLIMITED` disables cleanup). Dart: `FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true, cacheSizeBytes: 50 * 1024 * 1024);`
- Offline writes queue locally and sync later; `metadata.hasPendingWrites` / `isFromCache` expose state. Rules run server-side at sync time, so a queued write (lower km, expired token) fails later: handle the error and revert UI. QR redemption must be online (transaction or `Source.server`), because expiry uses server `request.time`.
- Listeners do not fire on metadata-only changes unless `includeMetadataChanges` is set.
- Pagination: `orderBy('date', descending: true).limit(20)`, then `startAfterDocument(lastDoc)` (document-snapshot cursors avoid ties; with field-value cursors add a second orderBy). Avoid offset paging (skipped docs are billed).
- Prefer cache-first reads for static lists; listeners only on screens that need them.

## 5. Security Rules patterns
- Owner-only: `request.auth.uid == resource.data.ownerId`; on create check `request.resource.data.ownerId == request.auth.uid`; keep `ownerId` immutable.
- Field validation: `request.resource.data.lastKm >= resource.data.lastKm`, type checks (`is int`), and `request.resource.data.diff(resource.data).affectedKeys().hasOnly([...])` to whitelist changed fields.
- Time-limited tokens: `request.time` is server time. On redemption check `request.time < resource.data.expiresAt`. On creation require `expiresAt > request.time && expiresAt <= request.time + duration.value(10, 'm')` (clients cannot pass an exact server time). Token ids must be random 128-bit; allow `get`, never `list`.
- Cross-document: `get()`, `exists()`, `getAfter()` need full paths with `$(var)`. Each call is a billed read even if the request is denied. Limits: 10 per single-doc/query request, 20 per multi-doc/transaction/batch, 1,000 expressions, call depth 20; cached calls do not count.
- Role: workshop privilege comes from `workshops/{uid}.verified`, set only by an admin (Console/Admin SDK bypass rules); clients may create their workshop doc only with `verified == false`.
- Testing: `firebase init emulators` (Firestore) then `firebase emulators:exec --only firestore "npm test"` with `@firebase/rules-unit-testing`: `initializeTestEnvironment({projectId:'demo-sayarti', firestore:{rules}})`, seed with `withSecurityRulesDisabled`, act via `authenticatedContext(uid).firestore()`, assert with `assertSucceeds` / `assertFails`, `clearFirestore()` between tests, `cleanup()` at the end. Required cases: other user's car read (fail), km decrease (fail), workshop without token (fail), expired token (fail), token reuse / second service (fail), unverified workshop (fail), happy path (pass). Seed tokens with `expiresAt` in the past/future relative to the real clock. (Start command is standard CLI usage; the unit-test page itself only links to emulator setup.)

## 6. Auth: email/password and Google Sign-In
- Email/password: enable in Console > Authentication > Sign-in method; free. Create `users/{uid}` on first sign-in.
- Google Sign-In on Android: register the app SHA-1 (docs require it) under Project settings > Your apps > SHA certificate fingerprints; also add SHA-256 (needed for App Check Play Integrity). Register debug-keystore fingerprints AND the release / Play App Signing fingerprints (missing release SHA is the classic "works in debug only" failure). Enable the Google provider, then re-download `google-services.json` so it contains the OAuth client entries. The Android flow uses Credential Manager with the Web-application client ID; verify the exact `google_sign_in` Flutter API for your pinned version (not verified here).
- Role (owner vs workshop) is a Firestore field, not a custom claim (claims need Admin SDK/Functions), so Rules must never grant extra power from `users.role` alone.

## Draft firestore.rules
Design: workshop doc id = workshop uid. Service doc id = QR token id, so one token yields at most one service (`create` only for workshops). The token doc carries a small car snapshot (make, model, plate, lastKm) so a workshop never needs read access to `cars`. The workshop bumps car `lastKm` in the same batch with a restricted update that must include `lastTokenId`.

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function signedIn() { return request.auth != null; }
    function isOwner(ownerId) { return signedIn() && request.auth.uid == ownerId; }
    function unchanged(f) { return request.resource.data[f] == resource.data[f]; }
    function verifiedWorkshop() {
      return signedIn()
        && exists(/databases/$(database)/documents/workshops/$(request.auth.uid))
        && get(/databases/$(database)/documents/workshops/$(request.auth.uid)).data.verified == true;
    }
    function carOwner(carId) {
      return get(/databases/$(database)/documents/cars/$(carId)).data.ownerId;
    }
    // Workshop service create: id == redeemed token id; token valid; km not below car km.
    function validWorkshopService(carId, tokenId) {
      let tok = get(/databases/$(database)/documents/qrTokens/$(tokenId)).data;
      let car = get(/databases/$(database)/documents/cars/$(carId)).data;
      return tok.carId == carId
        && tok.redeemedBy == request.auth.uid
        && tok.consumed == true
        && request.time < tok.expiresAt
        && request.resource.data.addedBy == request.auth.uid
        && request.resource.data.type is string
        && request.resource.data.km is int
        && request.resource.data.km >= car.lastKm
        && request.resource.data.cost is number && request.resource.data.cost >= 0;
    }

    match /users/{uid} {
      allow read: if signedIn() && request.auth.uid == uid;
      allow create: if signedIn() && request.auth.uid == uid
        && request.resource.data.role in ['owner', 'workshop']
        && request.resource.data.name is string && request.resource.data.name.size() <= 80;
      allow update: if signedIn() && request.auth.uid == uid && unchanged('role');
      allow delete: if false;
    }

    match /workshops/{id} {
      allow read: if signedIn();
      allow create: if signedIn() && request.auth.uid == id && request.resource.data.verified == false;
      // 'verified' is flipped only by an admin (Console / Admin SDK bypass rules).
      allow update: if signedIn() && request.auth.uid == id && unchanged('verified');
      allow delete: if false;
    }

    match /cars/{carId} {
      allow read: if isOwner(resource.data.ownerId);
      allow create: if isOwner(request.resource.data.ownerId)
        && request.resource.data.lastKm is int && request.resource.data.lastKm >= 0
        && request.resource.data.year is int;
      allow update:
        // owner edits own car; ownerId immutable; km never decreases
        if (isOwner(resource.data.ownerId)
              && unchanged('ownerId')
              && request.resource.data.lastKm is int
              && request.resource.data.lastKm >= resource.data.lastKm)
        // verified workshop bumps odometer only, in the same batch as its service
        || (verifiedWorkshop()
              && request.resource.data.diff(resource.data).affectedKeys()
                   .hasOnly(['lastKm', 'lastKmDate', 'lastTokenId'])
              && request.resource.data.lastKm >= resource.data.lastKm
              && existsAfter(/databases/$(database)/documents/cars/$(carId)/services/$(request.resource.data.lastTokenId)));
      allow delete: if isOwner(resource.data.ownerId);

      match /services/{serviceId} {
        allow read: if isOwner(carOwner(carId));
        allow create:
          if (isOwner(carOwner(carId))
                && request.resource.data.addedBy == request.auth.uid
                && request.resource.data.km >= get(/databases/$(database)/documents/cars/$(carId)).data.lastKm)
          || (verifiedWorkshop() && validWorkshopService(carId, serviceId));
        allow update: if isOwner(carOwner(carId))
          && resource.data.addedBy == request.auth.uid
          && unchanged('km') && unchanged('addedBy');
        allow delete: if isOwner(carOwner(carId));
      }
    }

    match /qrTokens/{token} {
      // get by unguessable id only; never list.
      allow get: if signedIn();
      allow list: if false;

      allow create: if isOwner(request.resource.data.ownerId)
        && request.resource.data.ownerId == carOwner(request.resource.data.carId)
        && request.resource.data.consumed == false
        && !('redeemedBy' in request.resource.data && request.resource.data.redeemedBy != null)
        && request.resource.data.expiresAt > request.time
        && request.resource.data.expiresAt <= request.time + duration.value(10, 'm');

      // Redemption: verified workshop, unexpired, unused, only these two fields change.
      allow update: if verifiedWorkshop()
        && resource.data.consumed == false
        && request.time < resource.data.expiresAt
        && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['redeemedBy', 'consumed'])
        && request.resource.data.redeemedBy == request.auth.uid
        && request.resource.data.consumed == true;

      allow delete: if isOwner(resource.data.ownerId);
    }

    match /{document=**} { allow read, write: if false; }
  }
}
```
Caveats to confirm in the emulator: the rules are a draft and untested; the owner-path `get(cars/$(carId))` inside `create` doubles as the km check; if `lastTokenId` is missing in the workshop car update, evaluation errors and denies (intended). Workshop must finish within 10 minutes of the owner generating the QR, otherwise a new token is needed. Rough cost of one workshop visit: redeem (1 write + 1 get), service batch (about 3 gets + 1 write) and car update (about 2 gets + 1 write): roughly 10 billable operations, negligible versus daily quotas.

## Risks for the free plan
1. No Functions: no push when the app is closed, no scheduled jobs, no server-side validation beyond Rules, no admin tooling; `verified` must be flipped by hand in the Console.
2. No Storage (Blaze required since 2026-02-03): no photos, receipts or PDFs.
3. Daily quotas are project-wide (50K reads / 20K writes); many users with live listeners could exhaust reads and cause hard failure until the midnight-Pacific reset. Use cache, `limit(20)`, few listeners.
4. Rule `get()`/`exists()` reads are billed even on denied requests; a token-guessing scanner burns read quota (App Check helps).
5. Offline-queued writes can fail at sync (km, expiry) and confuse UX.
6. QR security rests on random 128-bit ids, 10-minute expiry and `list: false`; a photographed QR can be redeemed by any verified workshop within 10 minutes. Accept and document.
7. App Check with Play Integrity needs Play-linked project and SHA-256; sideloaded test APKs may be blocked once enforced; quota page not verified.
8. Google Sign-In breaks in release if the Play App Signing SHA-1/SHA-256 is not registered.
9. Spark limits and policies change (Storage did in 2026): re-check the pricing page before final submission. Firestore location is permanent: pick a European location at creation.
10. Rules are the only security layer: the emulator test suite is mandatory.

## Sources (pages actually opened)
- https://firebase.google.com/pricing
- https://firebase.google.com/docs/firestore/quotas
- https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024
- https://firebase.google.com/docs/firestore/security/rules-conditions
- https://firebase.google.com/docs/app-check/android/play-integrity-provider
- https://firebase.google.com/docs/projects/api-keys
- https://firebase.google.com/docs/firestore/manage-data/enable-offline
- https://firebase.google.com/docs/flutter/setup
- https://firebase.google.com/docs/rules/unit-tests
- https://firebase.google.com/docs/auth/android/google-signin
- https://firebase.google.com/docs/firestore/query-data/query-cursors
- https://firebase.google.com/docs/cloud-messaging/flutter/client
