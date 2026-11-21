# T-009: Next-service calculation and odometer estimate

| | |
|---|---|
| Requirement | [MAINT-03, MAINT-04](../02-requirements.md) · [spec MAINT-03](../specs/MAINT-03-next-service-calculation.md) |
| Issue | #9 |
| Sprint / date | Sprint 1 · written 2026-11-20, run and committed 2026-11-21 |
| Branch / PR | `feat/8-app-foundation` · first pull request |

## Goal

Implement the app's core business rule: when is the next service due, and how close is it now? Every screen that shows a reminder (garage, car details, reminders tab) will use this one piece of code, so it comes first and is tested hardest.

## Steps

1. Wrote the acceptance criteria into the spec first (AC1 to AC7 and the edge cases), so the tests had a precise target.
2. **Tests before code.** Wrote the four test files from those criteria while `lib/` was still empty. The first run, on 21 Nov, was made against the test commit alone: it fails to compile (`Method not found: 'daysBetween'`, `'ServiceRecord'`, and so on). That is the "red" step.
3. Wrote the smallest code that makes the tests pass: a calendar helper in `lib/core/time/` and the `maintenance` domain layer. With it, **26/26 tests pass** ("green").
4. Ran the strict analyzer. It suggested two Dart 3.14 forms, applied with `dart fix` (explained below), and the tests stayed green.

## How the rule works

```
next service = last service + interval     (interval depends on the type and, for oil, the oil grade)
due km       = last km + interval km
due date     = last date + interval months
estimated km = last odometer + average km per day × days since that reading
km left      = due km − estimated km
days left    = due date − today
level        = overdue   if km left < 0 or days left < 0
               due soon  if km left ≤ 500 or days left ≤ 7      (lead time, REM-01)
               on track  otherwise
progress     = max(km used, time used), kept between 0 and 1
```

"Whichever comes first" is why both `kmLeft` and `daysLeft` are checked: a car driven little still needs its oil changed when the months run out.

## Files

| File | Change |
|---|---|
| `lib/core/time/calendar.dart` | created: calendar-day helpers. Days are counted on UTC midnights so a daylight-saving change can never turn one day into 23 hours. |
| `lib/features/maintenance/domain/entities/*.dart` | created: `ServiceType`, `OilType`, `ServiceRecord`, `VehicleUsage`, `ServiceInterval` (the interval table), `NextService`, `LeadTime`, `DueLevel`, `DueStatus` |
| `lib/features/maintenance/domain/usecases/calculate_next_service.dart` | created: due km and due date |
| `lib/features/maintenance/domain/usecases/estimate_odometer.dart` | created: MAINT-04 |
| `lib/features/maintenance/domain/usecases/evaluate_due_status.dart` | created: level and progress |
| `test/core/time/calendar_test.dart`, `test/features/maintenance/domain/*_test.dart` | created: 26 tests |

## Tests and evidence

| Test file | What it proves |
|---|---|
| `calendar_test` (7) | day counting across months and years; 31 Jan + 1 month = 3 Mar; 29 Feb 2028 + 12 months = 1 Mar 2029 |
| `calculate_next_service_test` (6) | AC1 (semi-synthetic oil at 139,800 km on 1 Aug 2026 → 146,800 km or 1 Apr 2027), each oil grade, oil filter, brakes, battery (date only), "other" (no schedule) |
| `estimate_odometer_test` (4) | AC4 (146,400 km), same-day reading, AC5 (a reading dated in the future never lowers the estimate), a car that is not driven |
| `evaluate_due_status_test` (9) | due soon, overdue by 1 km, on track, overdue by date, a custom lead time, progress 0.5, progress clamped, battery days left, "other" |

Coverage of this code: **51/51 lines (100%)**.

## Decisions and problems

| Decision or problem | Resolution |
|---|---|
| Dates as UTC instants would make "days left" wrong around midnight and daylight-saving changes. | Dates are local calendar days (`DateTime(y, m, d)`); only the day count uses UTC midnights. This is a project rule in [CLAUDE.md](../../CLAUDE.md). |
| Adding months to 31 January has no 31 February. | Follows Dart's `DateTime` normalisation (3 March); written into the spec as an accepted edge case and tested. |
| Two new Dart 3.14 forms flagged by the strict lints. | `const new(...)` declares the unnamed constructor without repeating the class name; `this._calculateNext` in a named parameter sets a private field while callers still write `calculateNext:`. Both are standard Dart 3.14; applied with `dart fix`. |
| The use case needs its two helpers, but tests may want to replace them. | They are constructor parameters with default values: plain dependency injection, no framework needed in the domain layer. |

## Commits

- `test(maintenance): specify next-service and odometer rules`
- `feat(maintenance): calculate the next service and its due status`

## ملخص بالعربي

هذي أهم قاعدة في التطبيق: متى الصيانة الجاية؟ الجواب: عند **أقرب** موعد من اثنين، الكيلومترات أو الشهور. مثلًا زيت نص صناعي غيرته على 139,800 كم يوم 1 أغسطس، يستحق عند 146,800 كم أو يوم 1 أبريل، واللي يجي قبل.

وبما إن صاحب السيارة ما يدخلش العداد كل يوم، نقدّر الكيلومترات الحالية من متوسط مشيه اليومي. بعدها نصنّف الحالة:
- **متأخرة**: فات الموعد بالكيلو أو بالتاريخ.
- **قريبة**: باقي 500 كم أو 7 أيام أو أقل.
- **تمام**: غير ذلك.

الطريقة test-first: كتبنا الاختبارات من معايير القبول في الـ spec قبل أي كود، وشغلناها فطاحت (أحمر)، بعدين كتبنا الكود فنجحت الـ 26 كلها (أخضر)، والتغطية 100%.

ملاحظتين من Dart 3.14 لازم تفهمهم:
- `const new(...)` هو نفس الـ constructor العادي، بس بدل ما تكرر اسم الكلاس تكتب `new`.
- `this._calculateNext` يعبّي حقل خاص، والمستدعي يكتب الاسم بدون شرطة: `calculateNext:`.
