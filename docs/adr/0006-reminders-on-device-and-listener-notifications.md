# ADR-0006: Reminders scheduled on the device; workshop notifications through a Firestore listener

- **Status:** accepted
- **Date:** 2026-11-20 · based on research [R4](../research/04-firebase-backend.md)

## Context

Reminders are the core value of the app and must work without internet (goal G2). Sending a push when a workshop adds a record normally needs a Cloud Function, which is not available on the free Spark plan ([ADR-0003](0003-firebase-serverless-on-spark.md)).

## Decision

1. **Reminders** (REM-01..03) are computed from cached data and scheduled on the phone with local notifications. They are rescheduled whenever data changes, on every app start and after a reboot.
2. **Workshop notification** (NOTIF-01): the owner app keeps a Firestore snapshot listener on its cars' recent services and raises a local notification for records added by a workshop. On launch, a catch-up query shows anything added while the app was closed.
3. The FCM token is still stored in `users/{uid}`, so a Cloud Function can send real pushes later without changing the client data model.

## Alternatives considered

| Option | Why not chosen |
|---|---|
| Server-side push with a Cloud Function | Needs the Blaze billing plan; kept as an upgrade. |
| Periodic background fetch | Unreliable on Android because of battery optimisation; costs reads. |

## Consequences

- No real-time alert while the app is fully closed; the owner sees it on next launch. This limitation is stated in the user guide.
- Reminder accuracy depends on Android exact-alarm permission; the test plan includes Xiaomi and Samsung phones.
