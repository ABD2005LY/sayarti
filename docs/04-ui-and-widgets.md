# 4. User Interface and Widgets

The screen structure was validated first in the [interactive prototype](../prototype/) (14 screens, Arabic and English, light and dark). This document maps those screens to the Flutter implementation and keeps an inventory of the widgets used, updated as each screen is built.

## 4.1 Screens and navigation

```mermaid
flowchart TB
    splash[Splash] --> onboarding[Onboarding] --> auth[Sign in / Sign up]
    auth --> role[Choose role]
    role --> garage
    role --> wsHome
    subgraph owner[Owner - bottom navigation]
        garage[Garage] --> carDetails[Car details]
        carDetails --> addService[Add service]
        carDetails --> showQr[Show QR]
        garage --> addCar[Add car]
        reminders[Reminders]
        reports[Reports]
        profile[Profile and settings]
    end
    subgraph workshop[Workshop]
        wsHome[Today and customers] --> scan[Scan QR] --> wsAdd[Add service]
    end
```

| Screen | Requirement | Prototype | Flutter status |
|---|---|---|---|
| Splash | – | yes | planned |
| Onboarding | – | yes | planned |
| Sign in / Sign up | AUTH-01..03 | yes | planned |
| Choose role | AUTH-04 | yes | planned |
| Garage | CAR-03 | yes | planned |
| Add car | CAR-01 | yes | planned |
| Car details | CAR-02, MAINT-02 | yes | planned |
| Add service | MAINT-01, MAINT-03 | yes | planned |
| Show QR | WS-01 | yes | planned |
| Workshop today | WS-03 | yes | planned |
| Scan QR | WS-02 | yes | planned |
| Reminders | REM-01..03 | yes | planned |
| Reports | REP-01, REP-02 | yes | planned |
| Profile and settings | SET-01, SET-02 | yes | planned |

## 4.2 Design system

Carried over from the prototype so the app and the prototype look the same.

| Token | Light | Dark | Use |
|---|---|---|---|
| Brand (seed) | `#0A6B7A` petrol teal | `#4FBECD` | primary actions, active tab |
| Accent | `#E08A00` amber | `#F2A83C` | floating action button, highlights (the oil-warning lamp) |
| Good / warning / critical | `#1A7A45` / `#A35F00` / `#BD3128` | `#5BC98D` / `#ECAA45` / `#F27D73` | status pills: on track, due soon, overdue |
| Typeface | IBM Plex Sans Arabic | same | Arabic and Latin text |

Material 3 `ColorScheme.fromSeed` generates the remaining roles from the brand colour; the status colours are a `ThemeExtension` so widgets read them from the theme, never as literals.

## 4.3 Widget inventory

Filled in as screens are implemented: which Flutter widget is used, where, and why it was chosen over an alternative.

| Widget | Where | Why |
|---|---|---|
| *(first entries arrive with the app shell in Sprint 2)* | | |
