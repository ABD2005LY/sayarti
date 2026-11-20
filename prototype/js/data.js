/* Data layer: a light mock backend that lives in this browser.
   - route():   the "server", with the same access rules the Firestore Security Rules enforce
   - request(): simulated network (latency, offline, forced failure) that logs every call
   - Repository functions: cache-first reads, retries, optimistic writes and an offline sync queue */
window.Sayarti = window.Sayarti || {};
(function (S) {
  'use strict';
  const Dom = S.Domain;
  const KEYS = { db: 'sayarti.db.v1', cache: 'sayarti.cache.v1', queue: 'sayarti.queue.v1', session: 'sayarti.session.v1' };

  /* ---------- storage: localStorage when the browser allows it, memory otherwise ---------- */
  const mem = {};
  const store = {
    get(k, fallback) {
      if (k in mem) return mem[k];
      try {
        const raw = localStorage.getItem(k);
        if (raw) return (mem[k] = JSON.parse(raw));
      } catch (e) { /* blocked storage or a corrupt value: fall back */ }
      return fallback;
    },
    set(k, v) {
      mem[k] = v;
      try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) { /* private mode: keep it in memory */ }
    },
    del(k) {
      delete mem[k];
      try { localStorage.removeItem(k); } catch (e) { /* nothing to remove */ }
    }
  };

  const clone = v => (v === undefined ? v : JSON.parse(JSON.stringify(v)));
  const sleep = ms => new Promise(r => setTimeout(r, ms));
  const pad = n => String(n).padStart(2, '0');
  const today = () => Dom.isoLocal(new Date());
  const dayOffset = n => { const d = new Date(); d.setDate(d.getDate() + n); return Dom.isoLocal(d); };

  /* ---------- events ---------- */
  const handlers = {};
  const on = (ev, fn) => { (handlers[ev] = handlers[ev] || new Set()).add(fn); return () => handlers[ev].delete(fn); };
  const fire = (ev, payload) => (handlers[ev] || []).forEach(fn => fn(payload));

  /* ---------- seed data, dated relative to today so the demo always looks current ---------- */
  const defaultSettings = () => ({ leadKm: 500, leadDays: 7, notify: { service: true, insurance: true, registration: true, odometer: true } });

  function seed() {
    const ws = { kind: 'workshop', id: 'u-hamza', name: 'Hamza Auto Service' };
    const salem = { kind: 'owner', id: 'u-salem', name: 'Salem Ali' };
    let n = 0;
    const svc = (carId, type, km, daysAgo, cost, by, notes) => ({
      id: 's-' + (++n), carId, type, km, date: dayOffset(-daysAgo), cost, notes: notes || '', addedBy: by,
      createdAt: Date.now() - daysAgo * Dom.DAY
    });
    return {
      users: [
        { id: 'u-salem', name: 'Salem Ali', email: 'salem@example.com', password: 'demo1234', role: 'owner', city: 'Tripoli', settings: defaultSettings() },
        { id: 'u-hamza', name: 'Hamza Ben Omran', workshopName: 'Hamza Auto Service', email: 'hamza@example.com', password: 'demo1234', role: 'workshop', city: 'Misrata', verified: true, settings: defaultSettings() },
        { id: 'u-nour', name: 'Nour Mohammed', email: 'nour@example.com', password: 'demo1234', role: 'owner', city: 'Misrata', settings: defaultSettings() }
      ],
      cars: [
        { id: 'c-elantra', ownerId: 'u-salem', make: 'Hyundai', model: 'Elantra', year: 2013, plate: '5-482913', lastKm: 145200, lastKmDate: dayOffset(-20), avgDailyKm: 60, oilType: 'semi', insuranceExpiry: dayOffset(12), registrationExpiry: dayOffset(160), createdAt: 1 },
        { id: 'c-corolla', ownerId: 'u-salem', make: 'Toyota', model: 'Corolla', year: 2018, plate: '8-120577', lastKm: 62300, lastKmDate: dayOffset(-5), avgDailyKm: 35, oilType: 'synthetic', insuranceExpiry: dayOffset(200), registrationExpiry: dayOffset(-3), createdAt: 2 },
        { id: 'c-picanto', ownerId: 'u-nour', make: 'Kia', model: 'Picanto', year: 2016, plate: '5-339104', lastKm: 98400, lastKmDate: dayOffset(-30), avgDailyKm: 45, oilType: 'mineral', insuranceExpiry: dayOffset(90), registrationExpiry: dayOffset(45), createdAt: 3 }
      ],
      services: [
        svc('c-elantra', 'oil', 139800, 110, 210, ws, '5W-30 semi-synthetic, 4 L'),
        svc('c-elantra', 'oilFilter', 139800, 110, 45, ws),
        svc('c-elantra', 'brakes', 137400, 150, 320, ws, 'Front pads'),
        svc('c-elantra', 'airFilter', 138300, 135, 60, ws),
        svc('c-elantra', 'battery', 134400, 200, 450, salem),
        svc('c-elantra', 'oil', 132600, 230, 195, ws),
        svc('c-elantra', 'oilFilter', 132600, 230, 40, ws),
        svc('c-elantra', 'tires', 132000, 240, 1400, salem, '4 new tires'),
        svc('c-elantra', 'oil', 126000, 340, 190, ws),
        svc('c-corolla', 'oil', 60000, 70, 260, ws, '0W-20 synthetic'),
        svc('c-corolla', 'oilFilter', 60000, 70, 50, ws),
        svc('c-corolla', 'airFilter', 60000, 70, 55, ws),
        svc('c-corolla', 'brakes', 53400, 260, 280, ws),
        svc('c-corolla', 'oil', 48500, 400, 240, salem),
        svc('c-picanto', 'oil', 91200, 190, 150, ws),
        svc('c-picanto', 'oilFilter', 91200, 190, 35, ws)
      ],
      tokens: [], notifications: [], seq: 1000
    };
  }

  function loadDb() {
    let db = store.get(KEYS.db);
    if (!db) { db = seed(); store.set(KEYS.db, db); }
    return db;
  }
  const saveDb = db => store.set(KEYS.db, db);
  const newId = (db, prefix) => `${prefix}-${(++db.seq).toString(36)}`;

  /* ---------- the mock server ---------- */
  class ApiError extends Error {
    constructor(status, code, params) { super(code); this.status = status; this.code = code; this.params = params; }
  }
  const publicUser = u => { const copy = { ...u }; delete copy.password; return copy; };
  const withLatest = (db, car) => ({ ...car, latest: Dom.latestByType(db.services.filter(s => s.carId === car.id)) });
  const requireRole = (me, role) => { if (me.role !== role) throw new ApiError(403, 'permission'); };

  function makeCode() {
    const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    const r = new Uint32Array(6);
    if (window.crypto && crypto.getRandomValues) crypto.getRandomValues(r);
    else for (let i = 0; i < 6; i++) r[i] = Math.floor(Math.random() * 1e9);
    const c = Array.from(r, x => alphabet[x % alphabet.length]).join('');
    return `${c.slice(0, 3)}-${c.slice(3)}`;
  }

  function route(method, path, body, uid) {
    const db = loadDb();
    const [p, qs] = path.split('?');
    const q = Object.fromEntries(new URLSearchParams(qs || ''));
    const seg = p.split('/').filter(Boolean);
    const ok = (data, status = 200) => ({ status, data: clone(data) });
    const now = new Date();

    if (method === 'POST' && p === '/auth/signin') {
      const u = db.users.find(x => x.email.toLowerCase() === String(body.email).trim().toLowerCase());
      if (!u || u.password !== body.password) throw new ApiError(401, 'auth');
      return ok(publicUser(u));
    }
    if (method === 'POST' && p === '/auth/signup') {
      if (db.users.some(x => x.email.toLowerCase() === body.email.trim().toLowerCase())) throw new ApiError(409, 'exists');
      const u = { id: newId(db, 'u'), name: body.name.trim(), email: body.email.trim(), password: body.password, role: null, city: '', settings: defaultSettings() };
      db.users.push(u); saveDb(db);
      return ok(publicUser(u), 201);
    }
    if (method === 'POST' && p === '/auth/google') {
      const u = db.users.find(x => x.id === 'u-salem');
      if (!u) throw new ApiError(404, 'notFound');
      return ok(publicUser(u));
    }

    // Everything below needs a signed-in user, like request.auth != null in the Security Rules.
    const me = db.users.find(x => x.id === uid);
    if (!me) throw new ApiError(401, 'permission');

    if (p === '/users/me' && method === 'PATCH') {
      if (body.role) {
        if (me.role) throw new ApiError(403, 'permission');
        me.role = body.role;
        if (body.role === 'workshop') { me.workshopName = me.name; me.verified = false; }
      }
      if (body.settings) me.settings = { ...me.settings, ...body.settings, notify: { ...me.settings.notify, ...(body.settings.notify || {}) } };
      saveDb(db);
      return ok(publicUser(me));
    }
    if (p === '/users/me' && method === 'DELETE') {
      const carIds = db.cars.filter(c => c.ownerId === me.id).map(c => c.id);
      db.services = db.services.filter(s => !carIds.includes(s.carId));
      db.cars = db.cars.filter(c => c.ownerId !== me.id);
      db.tokens = db.tokens.filter(t => t.ownerId !== me.id);
      db.notifications = db.notifications.filter(n => n.userId !== me.id);
      db.users = db.users.filter(u => u.id !== me.id);
      saveDb(db);
      return ok(null, 204);
    }
    if (p === '/users/me/export' && method === 'GET') {
      const cars = db.cars.filter(c => c.ownerId === me.id);
      return ok({ user: publicUser(me), cars, services: db.services.filter(s => cars.some(c => c.id === s.carId)) });
    }

    if (seg[0] === 'cars') {
      if (seg.length === 1 && method === 'GET') {
        return ok(db.cars.filter(c => c.ownerId === me.id).sort((a, b) => a.createdAt - b.createdAt).map(c => withLatest(db, c)));
      }
      if (seg.length === 1 && method === 'POST') {
        requireRole(me, 'owner');
        const v = {
          make: body.make, model: String(body.model || ''), year: Number(body.year), plate: String(body.plate || ''),
          lastKm: Number(body.lastKm), avgDailyKm: Number(body.avgDailyKm), oilType: Dom.OIL[body.oilType] ? body.oilType : 'semi',
          insuranceExpiry: body.insuranceExpiry, registrationExpiry: body.registrationExpiry
        };
        if (Object.keys(Dom.validateCar(v, now)).length) throw new ApiError(422, 'unknown');
        const car = { id: newId(db, 'c'), ownerId: me.id, ...v, lastKmDate: today(), createdAt: Date.now() };
        db.cars.push(car); saveDb(db);
        return ok(withLatest(db, car), 201);
      }
      const car = db.cars.find(c => c.id === seg[1]);
      if (!car) throw new ApiError(404, 'notFound');
      const isOwner = car.ownerId === me.id;

      if (seg.length === 2) {
        if (!isOwner) throw new ApiError(403, 'permission');
        if (method === 'GET') return ok(withLatest(db, car));
        if (method === 'PATCH') {
          if (body.lastKm != null) {
            const err = Dom.validateOdometer(Number(body.lastKm), car);
            if (err) throw new ApiError(422, 'kmLower', err.params);
            car.lastKm = Number(body.lastKm); car.lastKmDate = today();
          }
          if (body.insuranceExpiry) car.insuranceExpiry = body.insuranceExpiry;
          if (body.registrationExpiry) car.registrationExpiry = body.registrationExpiry;
          saveDb(db);
          return ok(withLatest(db, car));
        }
      }

      if (seg[2] === 'services' && method === 'GET') {
        if (!isOwner) throw new ApiError(403, 'permission');
        const all = db.services.filter(s => s.carId === car.id)
          .sort((a, b) => b.date.localeCompare(a.date) || b.createdAt - a.createdAt);
        const limit = Number(q.limit) || 20;
        const start = q.after ? all.findIndex(s => s.id === q.after) + 1 : 0;
        const items = all.slice(start, start + limit);
        return ok({ items, next: start + limit < all.length ? items[items.length - 1].id : null });
      }
      if (seg[2] === 'services' && method === 'POST') {
        let by;
        if (isOwner) by = { kind: 'owner', id: me.id, name: me.name };
        else {
          // A workshop may write only with a token it redeemed for this car, once, before it expires.
          const tok = db.tokens.find(t => t.code === body.token && t.carId === car.id && t.redeemedBy === me.id);
          if (!tok) throw new ApiError(403, 'permission');
          if (tok.expiresAt < Date.now()) throw new ApiError(410, 'expired');
          if (tok.consumed) throw new ApiError(409, 'used');
          tok.consumed = true;
          by = { kind: 'workshop', id: me.id, name: me.workshopName || me.name };
        }
        const v = { type: body.type, km: Number(body.km), date: body.date, cost: body.cost === '' ? '' : Number(body.cost) };
        const errs = Dom.validateService(v, car, now);
        if (errs.km && errs.km.key === 'err.kmLower') throw new ApiError(422, 'kmLower', errs.km.params);
        if (Object.keys(errs).length) throw new ApiError(422, 'unknown');
        const s = { id: newId(db, 's'), carId: car.id, type: v.type, km: v.km, date: v.date, cost: v.cost === '' ? 0 : v.cost, notes: String(body.notes || ''), addedBy: by, createdAt: Date.now() };
        db.services.push(s);
        if (v.date >= car.lastKmDate && v.km >= car.lastKm) { car.lastKm = v.km; car.lastKmDate = v.date; }
        if (by.kind === 'workshop') {
          db.notifications.push({ id: newId(db, 'n'), userId: car.ownerId, carId: car.id, type: s.type, km: s.km, ws: by.name, read: false, createdAt: Date.now() });
        }
        saveDb(db);
        return ok({ service: s, car: withLatest(db, car) }, 201);
      }
    }

    if (seg[0] === 'services' && seg.length === 2 && method === 'DELETE') {
      const s = db.services.find(x => x.id === seg[1]);
      if (!s) throw new ApiError(404, 'notFound');
      const car = db.cars.find(c => c.id === s.carId);
      if (!car || car.ownerId !== me.id) throw new ApiError(403, 'permission');
      db.services = db.services.filter(x => x.id !== s.id);
      saveDb(db);
      return ok(null, 204);
    }

    if (p === '/qr-tokens' && method === 'POST') {
      const car = db.cars.find(c => c.id === body.carId);
      if (!car) throw new ApiError(404, 'notFound');
      if (car.ownerId !== me.id) throw new ApiError(403, 'permission');
      const tok = { code: makeCode(), carId: car.id, ownerId: me.id, expiresAt: Date.now() + 10 * 60e3, redeemedBy: null, consumed: false, createdAt: Date.now() };
      db.tokens = db.tokens.filter(t => t.expiresAt > Date.now() - 3600e3);
      db.tokens.push(tok); saveDb(db);
      return ok({ code: tok.code, expiresAt: tok.expiresAt }, 201);
    }
    if (seg[0] === 'qr-tokens' && seg[2] === 'redeem' && method === 'POST') {
      requireRole(me, 'workshop');
      const code = decodeURIComponent(seg[1]).trim().toUpperCase();
      const tok = db.tokens.find(t => t.code === code);
      if (!tok) throw new ApiError(404, 'badCode');
      if (tok.expiresAt < Date.now()) throw new ApiError(410, 'expired');
      if (tok.consumed || (tok.redeemedBy && tok.redeemedBy !== me.id)) throw new ApiError(409, 'used');
      tok.redeemedBy = me.id; saveDb(db);
      const car = db.cars.find(c => c.id === tok.carId);
      const owner = db.users.find(u => u.id === tok.ownerId);
      if (!car || !owner) throw new ApiError(404, 'badCode');
      return ok({ car: withLatest(db, car), owner: { id: owner.id, name: owner.name }, code, expiresAt: tok.expiresAt });
    }

    if (p === '/workshop/records' && method === 'GET') {
      requireRole(me, 'workshop');
      const day = today();
      return ok(db.services.filter(s => s.addedBy.id === me.id && s.date === day)
        .sort((a, b) => b.createdAt - a.createdAt)
        .map(s => {
          const car = db.cars.find(c => c.id === s.carId);
          const owner = car && db.users.find(u => u.id === car.ownerId);
          return { ...s, carName: car ? `${car.make} ${car.model}` : '', ownerName: owner ? owner.name : '' };
        }));
    }
    if (p === '/workshop/customers' && method === 'GET') {
      requireRole(me, 'workshop');
      const lead = { km: me.settings.leadKm, days: me.settings.leadDays };
      const rank = { overdue: 0, soon: 1, ok: 2 };
      const carIds = [...new Set(db.services.filter(s => s.addedBy.id === me.id).map(s => s.carId))];
      const rows = carIds.map(id => db.cars.find(c => c.id === id)).filter(Boolean).map(car => {
        const owner = db.users.find(u => u.id === car.ownerId);
        const visits = db.services.filter(s => s.carId === car.id && s.addedBy.id === me.id).map(s => s.date).sort();
        const latest = Dom.latestByType(db.services.filter(s => s.carId === car.id));
        const st = latest.oil ? Dom.dueStatus(latest.oil, car, now, lead) : null;
        return {
          carId: car.id, carName: `${car.make} ${car.model}`, plate: car.plate, ownerName: owner ? owner.name : '',
          lastVisit: visits[visits.length - 1], status: st && { level: st.level, kmLeft: st.kmLeft, daysLeft: st.daysLeft }
        };
      }).sort((a, b) => rank[a.status ? a.status.level : 'ok'] - rank[b.status ? b.status.level : 'ok']);
      return ok(q.due === 'soon' ? rows.filter(r => r.status && r.status.level !== 'ok') : rows);
    }

    if (p === '/notifications' && method === 'GET') {
      return ok(db.notifications.filter(n => n.userId === me.id && !n.read).map(n => {
        const car = db.cars.find(c => c.id === n.carId);
        return { ...n, carName: car ? `${car.make} ${car.model}` : '' };
      }));
    }
    if (p === '/notifications/read' && method === 'POST') {
      db.notifications.forEach(n => { if (n.userId === me.id) n.read = true; });
      saveDb(db);
      return ok(null, 204);
    }

    if (p === '/reports' && method === 'GET') {
      const months = Number(q.months) === 6 ? 6 : 12;
      const cars = db.cars.filter(c => c.ownerId === me.id && (!q.car || q.car === 'all' || c.id === q.car));
      const first = new Date(now.getFullYear(), now.getMonth() - months + 1, 1);
      const keys = Array.from({ length: months }, (_, i) => {
        const d = new Date(first.getFullYear(), first.getMonth() + i, 1);
        return `${d.getFullYear()}-${pad(d.getMonth() + 1)}`;
      });
      const inRange = db.services.filter(s => cars.some(c => c.id === s.carId) && s.date >= Dom.isoLocal(first));
      const byMonth = Object.fromEntries(keys.map(k => [k, 0]));
      const byCat = {};
      for (const s of inRange) {
        const k = s.date.slice(0, 7);
        if (k in byMonth) byMonth[k] += s.cost;
        byCat[s.type] = (byCat[s.type] || 0) + s.cost;
      }
      const total = inRange.reduce((sum, s) => sum + s.cost, 0);
      let driven = 0;
      for (const c of cars) {
        const kms = inRange.filter(s => s.carId === c.id).map(s => s.km);
        if (kms.length) driven += Math.max(0, Dom.estimateKm(c, now) - Math.min(...kms));
      }
      return ok({
        months: keys.map(k => ({ key: k, total: byMonth[k] })),
        cats: Object.entries(byCat).map(([type, sum]) => ({ type, total: sum })).sort((a, b) => b.total - a.total),
        total, count: inRange.length, perKm: driven > 0 ? total / driven : null
      });
    }

    throw new ApiError(404, 'notFound');
  }

  /* ---------- simulated network, with a request log ---------- */
  const Log = {
    items: [], seq: 0,
    add(entry) {
      const item = { id: ++this.seq, at: new Date(), ...entry };
      this.items.unshift(item);
      if (this.items.length > 80) this.items.pop();
      fire('log');
      return item.id;
    },
    update(id, patch) {
      const item = this.items.find(x => x.id === id);
      if (item) Object.assign(item, patch);
      fire('log');
    },
    clear() { this.items = []; fire('log'); }
  };

  const Net = {
    online: true, failNext: false, latency: 700,
    set(patch) {
      Object.assign(Net, patch);
      fire('net');
      if (patch.online === true) flush();
    }
  };

  const Session = {
    uid() { const s = store.get(KEYS.session, null); return s && s.uid; },
    set(uid) { store.set(KEYS.session, { uid }); fire('session'); },
    clear() { store.del(KEYS.session); fire('session'); }
  };

  async function request(method, path, body, kind) {
    const started = performance.now();
    const id = Log.add({ kind: kind || 'network', method, path, status: '…' });
    // Offline requests fail fast, the way a phone with no connection does.
    await sleep(Net.online ? Net.latency * (0.75 + Math.random() * 0.5) : 120);
    const ms = Math.round(performance.now() - started);
    if (!Net.online) { Log.update(id, { status: 'ERR', ms }); throw new ApiError(0, 'network'); }
    if (Net.failNext) {
      Net.failNext = false; fire('net');
      Log.update(id, { status: 500, ms });
      throw new ApiError(500, 'server');
    }
    try {
      const res = route(method, path, body, Session.uid());
      Log.update(id, { status: res.status, ms });
      return res.data;
    } catch (e) {
      const err = e instanceof ApiError ? e : new ApiError(500, 'unknown');
      Log.update(id, { status: err.status, ms });
      throw err;
    }
  }

  // The app waits 1 s, 2 s, 4 s; shortened here so the demo stays quick.
  const BACKOFF = [400, 800, 1600];
  async function withRetry(fn, path) {
    for (let attempt = 0; ; attempt++) {
      try { return await fn(); }
      catch (e) {
        // Only temporary server failures are retried. Offline waits for the connection instead,
        // and permission or validation errors would fail the same way every time.
        if (e.code !== 'server' || attempt >= BACKOFF.length) throw e;
        Log.add({ kind: 'retry', path, n: attempt + 1, ms: BACKOFF[attempt], status: '↻' });
        await sleep(BACKOFF[attempt]);
      }
    }
  }

  const toFailure = e => ({ key: 'err.' + ((e && e.code) || 'unknown'), params: e && e.params, code: (e && e.code) || 'unknown' });

  // Reads are retried; writes are not, because repeating a POST could create the record twice.
  async function call(method, path, body) {
    try {
      return method === 'GET' ? await withRetry(() => request(method, path), path) : await request(method, path, body);
    } catch (e) { throw toFailure(e); }
  }

  /* ---------- cache and offline queue ---------- */
  const Cache = {
    data: store.get(KEYS.cache, {}),
    get(k) { return this.data[k]; },
    set(k, v) { this.data[k] = v; store.set(KEYS.cache, this.data); },
    drop(prefix) {
      for (const k of Object.keys(this.data)) if (k.startsWith(prefix)) delete this.data[k];
      store.set(KEYS.cache, this.data);
    },
    clear() { this.data = {}; store.del(KEYS.cache); }
  };
  const ck = key => `${Session.uid() || 'anon'}:${key}`;

  const Queue = {
    items: store.get(KEYS.queue, []),
    size() { return this.items.length; },
    push(item) { this.items.push(item); store.set(KEYS.queue, this.items); fire('queue'); },
    set(items) { this.items = items; store.set(KEYS.queue, items); fire('queue'); }
  };

  let flushing = false;
  async function flush() {
    if (flushing || !Queue.size() || !Net.online) return;
    flushing = true;
    const items = Queue.items.slice();
    Queue.set([]);
    const idMap = {};
    let done = 0, rejected = 0;
    for (let i = 0; i < items.length; i++) {
      const it = items[i];
      let path = it.path;
      for (const tmp of Object.keys(idMap)) path = path.split(tmp).join(idMap[tmp]);
      try {
        const data = await request(it.method, path, it.body, 'sync');
        // A car created offline gets its real id now; later queued writes for it use that id.
        if (it.body && it.body.tmpId && data) idMap[it.body.tmpId] = data.id || (data.service && data.service.id);
        done++;
      } catch (e) {
        if (e.code === 'network') { Queue.set(items.slice(i).concat(Queue.items)); break; }
        rejected++;
      }
    }
    flushing = false;
    // Cached copies still hold temporary ids, so screens fetch fresh data after a sync.
    Cache.drop(ck(''));
    fire('synced', { done, rejected });
  }

  async function mutate({ method, path, body, optimistic }) {
    const parts = (optimistic || []).map(o => ({ k: ck(o.key), before: Cache.get(ck(o.key)), apply: o.apply }));
    const pending = !Net.online;
    // Optimistic update: the screen shows the change before the server confirms it.
    parts.forEach(pt => { if (pt.before !== undefined) Cache.set(pt.k, pt.apply(clone(pt.before), pending)); });
    if (pending) {
      Queue.push({ method, path, body });
      Log.add({ kind: 'queued', method, path, status: 'QUEUED' });
      return { queued: true };
    }
    try {
      return { data: await request(method, path, body) };
    } catch (e) {
      // Rollback: put back exactly what the cache held before.
      parts.forEach(pt => { if (pt.before !== undefined) Cache.set(pt.k, pt.before); });
      throw toFailure(e);
    }
  }

  function setCar(car) {
    Cache.set(ck(`car:${car.id}`), car);
    const list = Cache.get(ck('cars'));
    if (list) Cache.set(ck('cars'), list.map(c => (c.id === car.id ? car : c)));
  }

  /** Cache-first read: cached data right away, then the network; errors fall back to the cache. */
  async function load(key, path, onState, alive) {
    const isAlive = alive || (() => true);
    const k = ck(key);
    const cached = Cache.get(k);
    if (cached !== undefined) {
      Log.add({ kind: 'cache', method: 'GET', path, status: 'HIT', ms: 0 });
      onState({ status: 'data', data: clone(cached), fromCache: true });
    } else {
      onState({ status: 'loading' });
    }
    try {
      const data = await withRetry(() => request('GET', path), path);
      if (!isAlive()) return;
      // Changes waiting in the queue are not on the server yet, so the cached copy stays the truth.
      if (Queue.size() && cached !== undefined) return;
      Cache.set(k, data);
      onState({ status: 'data', data: clone(data), fromCache: false });
    } catch (e) {
      if (!isAlive()) return;
      const failure = toFailure(e);
      if (cached !== undefined) onState({ status: 'data', data: clone(cached), fromCache: true, failure });
      else onState({ status: 'error', failure });
    }
  }

  /* ---------- repository: what the screens call ---------- */
  const tmpId = () => 'tmp-' + Date.now().toString(36) + Math.floor(Math.random() * 1e4).toString(36);

  S.Data = {
    Net, Log, Session, on, load, flush, KEYS, store,
    queueSize: () => Queue.size(),
    peek: key => clone(Cache.get(ck(key))),

    currentUser() {
      const uid = Session.uid();
      if (!uid) return null;
      const u = loadDb().users.find(x => x.id === uid);
      return u ? publicUser(u) : null;
    },
    signInAs(uid) {
      if (!loadDb().users.some(u => u.id === uid)) return false;
      Session.set(uid);
      return true;
    },
    signOut() { Session.clear(); },

    async signIn(email, password) { const u = await call('POST', '/auth/signin', { email, password }); Session.set(u.id); return u; },
    async signUp(name, email, password) { const u = await call('POST', '/auth/signup', { name, email, password }); Session.set(u.id); return u; },
    async google() { const u = await call('POST', '/auth/google'); Session.set(u.id); return u; },
    setRole: role => call('PATCH', '/users/me', { role }),
    saveSettings: settings => call('PATCH', '/users/me', { settings }),
    exportData: () => call('GET', '/users/me/export'),
    async deleteAccount() { await call('DELETE', '/users/me'); Cache.drop(ck('')); Session.clear(); },

    async addCar(v) {
      const id = tmpId();
      const res = await mutate({
        method: 'POST', path: '/cars', body: { ...v, tmpId: id },
        optimistic: [{ key: 'cars', apply: (list, pending) => [...list, { ...v, id, lastKmDate: today(), latest: {}, pending }] }]
      });
      if (res.data) {
        const list = Cache.get(ck('cars'));
        if (list) Cache.set(ck('cars'), list.map(c => (c.id === id ? res.data : c)));
      }
      return res;
    },

    async updateOdometer(car, km) {
      const patch = c => ({ ...c, lastKm: km, lastKmDate: today() });
      const res = await mutate({
        method: 'PATCH', path: `/cars/${car.id}`, body: { lastKm: km },
        optimistic: [
          { key: `car:${car.id}`, apply: patch },
          { key: 'cars', apply: list => list.map(c => (c.id === car.id ? patch(c) : c)) }
        ]
      });
      if (res.data) setCar(res.data);
      return res;
    },

    async renewDoc(car, kind) {
      const field = kind + 'Expiry';
      const from = car[field] > today() ? car[field] : today();
      const next = Dom.isoLocal(Dom.addMonths(from, 12));
      const patch = c => ({ ...c, [field]: next });
      const res = await mutate({
        method: 'PATCH', path: `/cars/${car.id}`, body: { [field]: next },
        optimistic: [
          { key: `car:${car.id}`, apply: patch },
          { key: 'cars', apply: list => list.map(c => (c.id === car.id ? patch(c) : c)) }
        ]
      });
      if (res.data) setCar(res.data);
      return { ...res, until: next };
    },

    /** Owner: optimistic and queued offline. Workshop: waits for the server, which checks the QR token. */
    addService(car, v, opts) {
      if (opts && opts.token) return call('POST', `/cars/${car.id}/services`, { ...v, token: opts.token }).then(data => ({ data }));
      const id = tmpId();
      const record = { id, carId: car.id, ...v, cost: v.cost === '' ? 0 : Number(v.cost), addedBy: { kind: 'owner' }, createdAt: Date.now() };
      const bump = (c, pending) => {
        const latest = { ...(c.latest || {}) };
        const cur = latest[v.type];
        if (!cur || v.date >= cur.date) latest[v.type] = { ...record, pending };
        const newer = v.date >= c.lastKmDate && v.km >= c.lastKm;
        return { ...c, latest, ...(newer ? { lastKm: v.km, lastKmDate: v.date } : {}) };
      };
      // mutate() updates the cache before its first await, so callers can navigate right away.
      return mutate({
        method: 'POST', path: `/cars/${car.id}/services`, body: { ...v, tmpId: id },
        optimistic: [
          { key: `services:${car.id}`, apply: (page, pending) => ({ ...page, items: [{ ...record, pending }, ...page.items] }) },
          { key: `car:${car.id}`, apply: bump },
          { key: 'cars', apply: (list, pending) => list.map(c => (c.id === car.id ? bump(c, pending) : c)) }
        ]
      }).then(res => {
        if (res.data) {
          setCar(res.data.car);
          const page = Cache.get(ck(`services:${car.id}`));
          if (page) Cache.set(ck(`services:${car.id}`), { ...page, items: page.items.map(s => (s.id === id ? res.data.service : s)) });
        }
        return res;
      });
    },

    async deleteService(carId, serviceId) {
      const drop = page => ({ ...page, items: page.items.filter(s => s.id !== serviceId) });
      if (serviceId.startsWith('tmp-')) {
        // Still waiting in the offline queue: cancel it there instead of asking the server.
        Queue.set(Queue.items.filter(it => !(it.body && it.body.tmpId === serviceId)));
        const page = Cache.get(ck(`services:${carId}`));
        if (page) Cache.set(ck(`services:${carId}`), drop(page));
        return;
      }
      await mutate({ method: 'DELETE', path: `/services/${serviceId}`, optimistic: [{ key: `services:${carId}`, apply: drop }] });
      setCar(await call('GET', `/cars/${carId}`));
    },

    createToken: carId => call('POST', '/qr-tokens', { carId }),
    redeem: code => call('POST', `/qr-tokens/${encodeURIComponent(code)}/redeem`),
    // Stands in for the camera: the newest code that has not been used yet.
    latestOpenToken() {
      const t = loadDb().tokens.filter(x => !x.redeemedBy && !x.consumed && x.expiresAt > Date.now()).sort((a, b) => b.createdAt - a.createdAt)[0];
      return t ? t.code : null;
    },
    notifications: () => call('GET', '/notifications'),
    markNotificationsRead: () => call('POST', '/notifications/read'),
    get: path => call('GET', path),

    snapshot() {
      const db = loadDb();
      const safe = { ...db, users: db.users.map(u => ({ ...u, password: '••••••••' })) };
      return { counts: { u: db.users.length, c: db.cars.length, s: db.services.length }, json: JSON.stringify(safe, null, 2) };
    },
    reset() {
      store.del(KEYS.db);
      Queue.set([]);
      Cache.clear();
      Session.clear();
      Log.clear();
    }
  };
})(window.Sayarti);
