/// Calendar-day helpers shared by every feature.
///
/// Service dates, odometer dates and expiry dates are calendar days, not
/// instants: a service done "on 1 August" must stay on 1 August whatever the
/// time zone or daylight-saving change. Day arithmetic is therefore done on
/// UTC midnights built from the local date, so a DST shift can never turn one
/// day into 23 or 25 hours.
library;

/// Returns [moment] as a calendar day: the local date with the time removed.
DateTime calendarDay(DateTime moment) =>
    DateTime(moment.year, moment.month, moment.day);

/// Whole calendar days from [from] to [to]; negative when [to] is earlier.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// Adds [months] to a calendar day.
///
/// Day overflow rolls into the next month, as [DateTime] does: 31 January plus
/// one month is 3 March in a non-leap year. An interval measured in months
/// therefore never ends before that many months have passed. See spec MAINT-03.
DateTime addMonths(DateTime day, int months) =>
    DateTime(day.year, day.month + months, day.day);
