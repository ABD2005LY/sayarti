# ADR-0007: Single-use, time-limited QR tokens for workshop access

- **Status:** accepted
- **Date:** 2026-11-20 · based on research [R4](../research/04-firebase-backend.md)

## Context

A workshop must add a service to a customer's car without getting any standing access to the owner's account or other cars, and without the owner typing anything.

## Decision

- The owner app creates `qrTokens/{token}` with a random, unguessable ID, the car ID, the owner ID and `expiresAt = now + 10 minutes`. The QR code contains only the token ID.
- Listing tokens is denied; a token can only be read by its exact ID.
- A workshop redeems the token by updating only `redeemedBy` and `consumed`, and only while `request.time < expiresAt`.
- The service the workshop creates uses the **token ID as its document ID**, so one token can produce at most one service.
- A workshop may raise the car's `lastKm` only in the same batch as its service, and never lower it.
- All of this is enforced in `firestore.rules` and covered by emulator tests.

## Alternatives considered

| Option | Why not chosen |
|---|---|
| Owner shares the car ID | Gives permanent write access to anyone who sees it once. |
| Workshop "follows" the owner | Standing access; more data shared than needed. |
| QR code holding the car data itself | Cannot be revoked and leaks data on the code. |

## Consequences

- Each rule check uses `get()` on the token, which counts as a billed read on the free quota; the cost is small (one or two reads per workshop visit).
- Expired tokens remain until cleaned up; the owner app deletes its own expired tokens on launch.
