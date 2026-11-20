# 1. Vision and Scope

> **Sayarti (سيارتي)** keeps a car's service history and reminds its owner before the next oil change, insurance renewal or registration renewal is due. Partner workshops add each service to the owner's log by scanning a one-time QR code.

| | |
|---|---|
| Course | Mobile Application Development (capstone) |
| Student | Abdulrahman Rushdi (6161) |
| Faculty | Faculty of Information Technology, University of Benghazi |
| Term | Fall 2026 |
| Proposal | [`docs/submissions/01-proposal/`](submissions/01-proposal/) (English and Arabic PDF) |

## 1.1 Problem

In Libya the private car is the main way people reach work, university and family, and the hot, dusty climate wears oil, filters and tires faster. Maintenance tracking is still manual: a small sticker on the windshield, the owner's memory, and the workshop's paper notebook.

**Problem statement.** Car owners have no simple, reliable way to know when the next service or document renewal is due, and no trustworthy record of what was done.

| Question | Answer |
|---|---|
| What fails today? | Services happen late; insurance and registration expire unnoticed (fines); no proof of history when the car is sold. |
| Who suffers most? | Daily commuters and high-mileage drivers; small workshops that cannot remind customers. |
| Why do existing apps fail? | Generic logbook apps (Drivvo, Fuelio, Simply Auto) rely entirely on manual entry and do not connect the owner with the workshop. |

## 1.2 Users

| Role | Uses the app to | Persona |
|---|---|---|
| Car owner (primary) | track cars, get reminders, see spending | Salem, 32, Tripoli, drives about 60 km a day |
| Workshop (secondary) | log a service by scanning the owner's QR, see who is due | Hamza, 45, owns a three-bay workshop in Misrata |
| Administrator | verify new workshops in the Firebase console | the developer |

Full personas and the user scenario are in proposal Section 4.

## 1.3 Goals, non-goals, anti-goals

**Goals**

- **G1** Every car has a complete digital service history.
- **G2** No owner misses a due service or document renewal (reminders work offline).
- **G3** A workshop records a service in under 30 seconds.
- **G4** The build is professional: layered architecture, tests, CI/CD, documented decisions.

**Non-goals (this term)**

- Payments, a parts marketplace, maps of workshops, fuel logging, OCR of the odometer.
- iOS release (the code stays iOS-ready, but only Android is tested and distributed).

**Anti-goals (would be a failure even if it "works")**

- An app that only works with internet: reminders must fire offline.
- An app that asks the owner to type everything: the workshop path must be faster than writing on a sticker.
- Collecting more personal data than the feature needs, or letting a workshop see an owner's other cars.

## 1.4 Scope

| Priority | Modules |
|---|---|
| **High (MVP)** | Authentication and profile · Garage dashboard · Maintenance log with next-service calculation · Workshop Mode (QR) · Smart reminders |
| **Medium** | Push notification to the owner · Reports and PDF export · Offline mode with sync |
| **Backlog** | Fuel log · Nearby workshops (Google Maps) · Odometer OCR |

## 1.5 Success criteria

Measured in Sprint 5 (details in proposal Section 10):

- ≥ 75% unit-test coverage of domain logic; 0 analyzer errors or warnings on `main`.
- Cold start under 2 s; 60 FPS while scrolling; crash-free sessions ≥ 99% in beta.
- Over 90% task completion and SUS ≥ 80 in a usability test with 8 owners and 2 workshops.
