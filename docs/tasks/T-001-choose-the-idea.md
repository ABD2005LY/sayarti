# T-001: Choose the project idea

| | |
|---|---|
| Sprint / date | Proposal · 2026-11-01 |
| Output | the "Sayarti" concept, written up in proposal Sections 2–3 |

## Goal

Pick an idea that solves a real local problem, fits the instructor's template (a primary user, a secondary/admin user, a core workflow, notifications, reports, offline), and can be finished by one Flutter developer in one term.

## Steps

1. Listed criteria: everyday problem in Libya; two user roles; a workflow that is more than CRUD; buildable on a free backend.
2. Round 1 (rejected): blood-donation matcher, pharmacy medicine finder, QR attendance, medication reminder. The author asked for ideas outside healthcare.
3. Round 2: virtual queue, bank-cash availability, car maintenance tracker, used-textbook exchange.
4. Chose the **car maintenance tracker**:
   - the problem is daily and local (the oil-change sticker on the windshield);
   - two real roles (owner and workshop) connected by a QR code, which existing logbook apps lack;
   - the core rule (km or date, whichever comes first) is testable domain logic;
   - every module runs on Firebase's free plan.

## Decisions

The workshop QR link became the differentiator and later its own decision record ([ADR-0007](../adr/0007-single-use-qr-tokens.md)).

## ملخص بالعربي

اخترنا فكرة «سيارتي» بعد جولتين من الأفكار. الجولة الأولى رُفضت، وفي الثانية اخترنا تطبيق صيانة السيارة لأنه يحل مشكلة يومية حقيقية في ليبيا، وفيه دوران واضحان (المالك والورشة) يربطهما رمز QR، وهذا هو ما يميزه عن التطبيقات الموجودة. وقاعدة «الكيلومترات أو التاريخ، أيهما يأتي أولًا» منطق يمكن اختباره، وكل شيء يعمل على خطة Firebase المجانية.
