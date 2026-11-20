# Spec MAINT-03 / MAINT-04: next service due and odometer estimate

| | |
|---|---|
| Requirements | [MAINT-03, MAINT-04](../02-requirements.md#maintenance) |
| Layer | domain (pure Dart, no Flutter or Firebase) |
| Status | in progress (Sprint 1) |

## User story

As a car owner, I want the app to tell me when the next service is due, by distance or by date, so I don't have to remember intervals or trust a faded sticker.

## Rules

### Intervals

| Service type | Interval |
|---|---|
| Oil change, oil filter | depends on oil type: mineral 5,000 km / 6 months · semi-synthetic 7,000 km / 8 months · synthetic 10,000 km / 12 months |
| Air filter | 15,000 km / 12 months |
| Tires | 40,000 km / 48 months |
| Brakes | 20,000 km / 12 months |
| Battery | 24 months (no km limit) |
| Other | no interval, so no reminder |

### Next due point

For the latest service of a type: `dueKm = service.km + interval.km` and `dueDate = service.date + interval.months`. The service is due at **whichever comes first**. Month overflow follows the calendar (a service on 31 January plus 1 month normalises to 3 March, as `DateTime` does).

### Odometer estimate {#odometer-estimate}

Between updates: `estimatedKm = lastKm + avgDailyKm × max(0, days since lastKmDate)`, rounded to whole km. The estimate is never lower than `lastKm`.

### Status

Given a lead time (default 500 km / 7 days):

- **overdue** if `kmLeft < 0` or `daysLeft < 0`;
- **due soon** if not overdue and (`kmLeft ≤ lead km` or `daysLeft ≤ lead days`);
- **on track** otherwise.

Progress (0–1) is the larger of the share of the km interval used and the share of the time interval used.

## Acceptance criteria

1. Semi-synthetic oil changed at 139,800 km on 2026-08-01 is due at 146,800 km or on 2027-04-01.
2. A battery service has a due date but no due km.
3. A service of type "other" returns no due point.
4. With `lastKm` 145,200 recorded 20 days ago and 60 km/day, the estimate is 146,400 km.
5. A future `lastKmDate` never lowers the estimate below `lastKm`.
6. 400 km left with the default lead time is "due soon"; −1 km left is "overdue"; 3,000 km and 200 days left is "on track".
7. Progress is clamped to 0–1.

## Edge cases

- Day-of-month overflow (31 Jan + 1 month).
- Leap years (29 Feb + 12 months → 1 Mar).
- Time zones: dates are compared as calendar days in local time, never as UTC instants.
