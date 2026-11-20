# ADR-0003: Firebase as a serverless backend on the free Spark plan

- **Status:** accepted
- **Decided:** 2026-11-01 (proposal, Section 6) · **Refined:** 2026-11-20 after research [R4](../research/04-firebase-backend.md)

## Context

The app needs sign-in, a synced database that works offline, and push messages. There is no budget, and opening a Google Cloud billing account (needed for the Blaze plan) may be difficult from Libya. Research R4 confirmed that the Spark plan does **not** include Cloud Functions, and that Cloud Storage for Firebase now requires Blaze as well.

## Decision

Use Firebase with no custom server, limited to services that are free on Spark:

| Service | Use |
|---|---|
| Authentication | email/password and Google Sign-In |
| Cloud Firestore | all app data, with offline persistence and Security Rules |
| Cloud Messaging | device token stored for a later push upgrade |
| Crashlytics | crash reports |
| App Distribution | beta builds to testers |
| App Check (Play Integrity) | protect the backend from non-app clients, monitor mode first |

Firebase project: `sayarti-6161` (created 2026-11-20).

## Alternatives considered

| Option | Why not chosen |
|---|---|
| Custom Node.js or Django server | Must be built, hosted and secured; hosting costs money; out of scope for one term. |
| Supabase | Good PostgreSQL option, but weaker offline support in Flutter than Firestore's built-in cache. |
| Firebase with Cloud Functions (Blaze) | Requires a billing account; kept as an optional upgrade path. |

## Consequences

- No photo or receipt uploads in the MVP (no Cloud Storage).
- The "workshop added a record" notification uses a Firestore listener plus a local notification instead of a server push ([ADR-0006](0006-reminders-on-device-and-listener-notifications.md)).
- Free quotas are project-wide (about 50,000 reads and 20,000 writes per day), so screens read from the cache first and paginate with `limit(20)`.
- Access control lives in Security Rules, which are tested in the emulator in CI.
