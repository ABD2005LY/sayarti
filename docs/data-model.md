# Data Model (Cloud Firestore)

The data model from proposal Section 6, refined by research [R4](research/04-firebase-backend.md). The Security Rules that enforce it live in [`firestore.rules`](../firestore.rules) (version 1 with emulator tests is planned for 21 November 2026).

```mermaid
erDiagram
    USER ||--o{ CAR : owns
    CAR ||--o{ SERVICE : has
    CAR ||--o{ QR_TOKEN : "is shared by"
    USER ||--o{ SERVICE : "adds (workshop)"
    USER ||--o| WORKSHOP : "is (role = workshop)"
    USER {
        string uid PK
        string name
        string city
        string role "owner | workshop"
        string fcmToken
    }
    CAR {
        string carId PK
        string ownerId FK
        string make
        string model
        int year
        string plate
        int lastKm
        date lastKmDate
        int avgDailyKm
        string oilType "mineral | semi | synthetic"
        date insuranceExpiry
        date registrationExpiry
    }
    SERVICE {
        string serviceId PK "= QR token id when added by a workshop"
        string type
        int km
        date date
        number cost
        string notes
        map addedBy "kind, id, name"
    }
    QR_TOKEN {
        string token PK "random"
        string carId FK
        string ownerId FK
        timestamp expiresAt "now + 10 min"
        string redeemedBy
        bool consumed
    }
    WORKSHOP {
        string id PK
        string name
        string city
        bool verified "set by admin only"
    }
```

## Collections

| Path | Written by | Read by |
|---|---|---|
| `users/{uid}` | the user | the user |
| `cars/{carId}` | the owner; a workshop may only raise `lastKm`, in the same batch as its service | the owner |
| `cars/{carId}/services/{serviceId}` | the owner; a workshop creates one, with `serviceId` = its redeemed token | the owner; the workshop that added it |
| `qrTokens/{token}` | the owner creates; a workshop redeems (`redeemedBy`, `consumed` only, before `expiresAt`) | by exact ID only (no listing) |
| `workshops/{id}` | the workshop (profile); `verified` by the admin only | any signed-in user |

## Rules intent

1. Every request must be signed in.
2. Owners read and write only their own cars and services.
3. `lastKm` never decreases.
4. A workshop's access to a car is one service through one valid token ([ADR-0007](adr/0007-single-use-qr-tokens.md)).
5. Field types and allowed keys are validated on create and update.

## Quota notes (Spark plan)

- Project-wide free quota: about 50,000 reads, 20,000 writes and 20,000 deletes per day, 1 GiB stored.
- Lists use `limit(20)` with cursor pagination; screens read from the offline cache first.
- `get()` / `exists()` inside rules count as billed reads.

## Indexes

To be added with the queries that need them (for example services ordered by date per car), in `firestore.indexes.json`.
