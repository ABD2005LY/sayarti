/* Domain layer: pure business rules with no DOM, storage or network access.
   It mirrors lib/features/maintenance/domain in the Flutter app, so the same rules can be unit-tested. */
window.Sayarti = window.Sayarti || {};
(function (S) {
  'use strict';

  const DAY = 864e5;

  // Intervals per service type. Oil depends on the oil type; an oil filter is changed with the oil.
  const OIL = {
    mineral: { km: 5000, months: 6 },
    semi: { km: 7000, months: 8 },
    synthetic: { km: 10000, months: 12 }
  };
  const INTERVALS = {
    airFilter: { km: 15000, months: 12 },
    tires: { km: 40000, months: 48 },
    brakes: { km: 20000, months: 12 },
    battery: { km: null, months: 24 }
  };
  const SERVICE_TYPES = ['oil', 'oilFilter', 'airFilter', 'tires', 'brakes', 'battery', 'other'];

  const pad = n => String(n).padStart(2, '0');
  // Dates are stored as local 'YYYY-MM-DD' strings; toISOString() would shift them across midnight in UTC+2.
  const isoLocal = d => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
  const parse = s => { const [y, m, d] = s.split('-').map(Number); return new Date(y, m - 1, d); };
  const startOfDay = d => new Date(d.getFullYear(), d.getMonth(), d.getDate());
  const daysBetween = (a, b) => Math.round((startOfDay(b) - startOfDay(a)) / DAY);
  // Date normalizes month overflow (month 14 becomes February of the next year), like Dart's DateTime.
  const addMonths = (s, months) => { const d = parse(s); return new Date(d.getFullYear(), d.getMonth() + months, d.getDate()); };

  function intervalFor(type, oilType) {
    if (type === 'oil' || type === 'oilFilter') return OIL[oilType] || OIL.semi;
    return INTERVALS[type] || null;
  }

  /** Odometer between updates: last record + average daily distance × days since that record. */
  function estimateKm(car, now) {
    const days = Math.max(0, daysBetween(parse(car.lastKmDate), now));
    return Math.round(car.lastKm + car.avgDailyKm * days);
  }

  /** Same rule as calculateNextService() in the app: due at whichever comes first, km or date. */
  function nextDue(service, car) {
    const interval = intervalFor(service.type, car.oilType);
    if (!interval) return null;
    return {
      dueKm: interval.km ? service.km + interval.km : null,
      dueDate: addMonths(service.date, interval.months),
      interval
    };
  }

  /** Where a service stands today. `lead` is how early to warn: { km, days }. */
  function dueStatus(service, car, now, lead) {
    const due = nextDue(service, car);
    if (!due) return null;
    const est = estimateKm(car, now);
    const kmLeft = due.dueKm != null ? due.dueKm - est : null;
    const daysLeft = daysBetween(now, due.dueDate);
    const kmUsed = due.dueKm != null ? (est - service.km) / due.interval.km : 0;
    const totalDays = daysBetween(parse(service.date), due.dueDate);
    const timeUsed = totalDays > 0 ? daysBetween(parse(service.date), now) / totalDays : 1;
    const overdue = (kmLeft != null && kmLeft < 0) || daysLeft < 0;
    const soon = !overdue && ((kmLeft != null && kmLeft <= lead.km) || daysLeft <= lead.days);
    return {
      ...due, est, kmLeft, daysLeft,
      // Whichever runs out first decides how full the bar is.
      progress: Math.min(1, Math.max(0, kmUsed, timeUsed)),
      level: overdue ? 'overdue' : soon ? 'soon' : 'ok'
    };
  }

  /** Documents warn 30 days ahead, the time a renewal usually takes. */
  function docStatus(expiry, now) {
    const daysLeft = daysBetween(now, parse(expiry));
    return { daysLeft, level: daysLeft < 0 ? 'overdue' : daysLeft <= 30 ? 'soon' : 'ok' };
  }

  function latestByType(services) {
    const latest = {};
    for (const s of services) {
      const cur = latest[s.type];
      if (!cur || s.date > cur.date || (s.date === cur.date && s.km > cur.km)) latest[s.type] = s;
    }
    return latest;
  }

  const RANK = { overdue: 0, soon: 1, ok: 2 };
  const worst = levels => levels.filter(Boolean).sort((a, b) => RANK[a] - RANK[b])[0] || 'ok';

  /** Everything the owner should hear about, most urgent first. Snoozed items stay hidden until their date. */
  function reminders(cars, now, lead, snoozed) {
    const today = isoLocal(now);
    const out = [];
    for (const car of cars) {
      const latest = car.latest || {};
      for (const type of Object.keys(latest)) {
        // The oil filter follows the oil change, so one reminder covers both.
        if (type === 'oilFilter') continue;
        const st = dueStatus(latest[type], car, now, lead);
        if (st) out.push({ id: `${car.id}:${type}`, car, kind: 'service', type, st, level: st.level });
      }
      for (const kind of ['insurance', 'registration']) {
        const st = docStatus(car[kind + 'Expiry'], now);
        out.push({ id: `${car.id}:${kind}`, car, kind, type: kind, st, level: st.level });
      }
    }
    return out
      .filter(r => !(snoozed && snoozed[r.id] && snoozed[r.id] > today))
      .sort((a, b) => RANK[a.level] - RANK[b.level] || a.st.daysLeft - b.st.daysLeft);
  }

  function validateService(v, car, now) {
    const e = {};
    if (!SERVICE_TYPES.includes(v.type)) e.type = { key: 'err.required' };
    if (!(v.km > 0)) e.km = { key: 'err.positive' };
    if (!v.date) e.date = { key: 'err.required' };
    else if (parse(v.date) > startOfDay(now)) e.date = { key: 'err.future' };
    // A reading taken after the last odometer record cannot be lower than it; old receipts are allowed.
    else if (car && v.km > 0 && v.date >= car.lastKmDate && v.km < car.lastKm) e.km = { key: 'err.kmLower', params: { km: car.lastKm } };
    if (v.cost !== '' && !(Number(v.cost) >= 0)) e.cost = { key: 'err.positive' };
    return e;
  }

  function validateCar(v, now) {
    const e = {};
    const maxYear = now.getFullYear() + 1;
    if (!v.make) e.make = { key: 'err.required' };
    if (!v.model.trim()) e.model = { key: 'err.required' };
    if (!(v.year >= 1980 && v.year <= maxYear)) e.year = { key: 'err.year', params: { y: String(maxYear) } };
    if (!v.plate.trim()) e.plate = { key: 'err.required' };
    if (!(v.lastKm > 0)) e.odo = { key: 'err.positive' };
    if (!(v.avgDailyKm > 0 && v.avgDailyKm <= 1500)) e.avg = { key: 'err.positive' };
    if (!v.insuranceExpiry) e.ins = { key: 'err.required' };
    if (!v.registrationExpiry) e.reg = { key: 'err.required' };
    return e;
  }

  function validateOdometer(km, car) {
    if (!(km > 0)) return { key: 'err.positive' };
    if (km < car.lastKm) return { key: 'err.kmLower', params: { km: car.lastKm } };
    return null;
  }

  S.Domain = {
    DAY, OIL, SERVICE_TYPES, isoLocal, parse, startOfDay, daysBetween, addMonths, intervalFor,
    estimateKm, nextDue, dueStatus, docStatus, latestByType, worst, reminders,
    validateService, validateCar, validateOdometer
  };
})(window.Sayarti);
