/* App shell: navigation, the guided tour, numbered markers, toasts and the network panel. */
window.Sayarti = window.Sayarti || {};
(function (S) {
  'use strict';
  const D = S.Data, Dom = S.Domain;
  const { icon, esc } = S.UI;
  const t = (k, p) => S.t(k, p);
  const $ = id => document.getElementById(id);

  const pref = {
    get(k, fallback) { try { const v = localStorage.getItem('sayarti.pref.' + k); return v == null ? fallback : v; } catch (e) { return fallback; } },
    set(k, v) { try { localStorage.setItem('sayarti.pref.' + k, v); } catch (e) { /* not remembered, still works */ } }
  };
  const browserLang = String(navigator.language || 'en').toLowerCase().startsWith('ar') ? 'ar' : 'en';
  const hostTheme = document.documentElement.getAttribute('data-theme');
  const reduceMotion = () => window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches;

  const state = S.state = {
    lang: pref.get('lang', browserLang), theme: pref.get('theme', 'auto'), spots: pref.get('spots', '1') === '1',
    screen: null, params: {}, stack: [], renderId: 0, tourIndex: 0, allOpen: false
  };

  // The order a first-time viewer should see the app in.
  const TOUR = [
    { s: 'splash' }, { s: 'onboarding' }, { s: 'auth' }, { s: 'role' },
    { s: 'garage', as: 'owner' }, { s: 'addCar', as: 'owner' }, { s: 'carDetails', as: 'owner', car: 'id' },
    { s: 'addService', as: 'owner', car: 'carId' }, { s: 'qr', as: 'owner', car: 'carId' },
    { s: 'workshopHome', as: 'workshop' }, { s: 'workshopScan', as: 'workshop' },
    { s: 'reminders', as: 'owner' }, { s: 'reports', as: 'owner' }, { s: 'profile', as: 'owner' }
  ];
  // Screens that show server data and should reload when the connection changes.
  const LIVE = new Set(['garage', 'carDetails', 'reminders', 'reports', 'workshopHome']);

  const host = $('host'), phone = $('phone'), wrap = $('deviceWrap'), overlay = $('overlay'), spots = $('spots'), guide = $('guide'), network = $('network');

  /* ---------- timers owned by the current screen ---------- */
  let timers = [];
  function clearTimers() {
    timers.forEach(([kind, h]) => (kind === 'i' ? clearInterval(h) : clearTimeout(h)));
    timers = [];
  }

  /* ---------- overlays inside the phone ---------- */
  let toastTimer = 0;
  function toast(msg, opts) {
    const o = opts || {};
    overlay.querySelectorAll('.toast').forEach(n => n.remove());
    const el = document.createElement('div');
    el.className = 'toast';
    el.setAttribute('role', 'status');
    el.innerHTML = `<span>${msg}</span>${o.action ? `<button type="button" class="toast-action">${o.action}</button>` : ''}`;
    overlay.appendChild(el);
    if (o.action) el.querySelector('button').addEventListener('click', () => { el.remove(); o.onAction(); });
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => { el.classList.add('is-leaving'); setTimeout(() => el.remove(), 260); }, o.action ? 5500 : 3200);
  }

  function push(opts) {
    overlay.querySelectorAll('.push').forEach(n => n.remove());
    const el = document.createElement('button');
    el.type = 'button';
    el.className = 'push';
    el.innerHTML = `<span class="push-ic">${S.GAUGE('push-gauge')}</span><span class="push-main"><span class="push-top"><strong>${t('app.name')}</strong><span>${t('push.now')}</span></span><strong class="push-title">${opts.title}</strong><span class="push-body">${opts.body}</span></span>`;
    overlay.appendChild(el);
    const close = () => { el.classList.add('is-leaving'); setTimeout(() => el.remove(), 320); };
    el.addEventListener('click', () => { close(); if (opts.onTap) opts.onTap(); });
    setTimeout(close, 6500);
  }

  function sheet(html) {
    const wrap = document.createElement('div');
    wrap.className = 'sheet-backdrop';
    wrap.innerHTML = `<div class="sheet" role="dialog" aria-modal="true">${html}</div>`;
    overlay.appendChild(wrap);
    const close = () => { wrap.classList.add('is-leaving'); setTimeout(() => wrap.remove(), 220); };
    wrap.addEventListener('click', e => { if (e.target === wrap || e.target.closest('[data-close]')) close(); });
    wrap.addEventListener('keydown', e => { if (e.key === 'Escape') close(); });
    const first = wrap.querySelector('button');
    if (first) first.focus();
    return { el: wrap, close };
  }

  /* ---------- device-local settings ---------- */
  const snoozeKey = () => 'sayarti.snooze.' + (D.Session.uid() || 'anon');
  const readSnoozed = () => D.store.get(snoozeKey(), {});
  function snooze(rid, days) {
    const s = { ...readSnoozed() };
    const d = new Date(); d.setDate(d.getDate() + days);
    s[rid] = Dom.isoLocal(d);
    D.store.set(snoozeKey(), s);
  }
  function lead() {
    const u = D.currentUser();
    return u && u.settings ? { km: u.settings.leadKm, days: u.settings.leadDays } : { km: 500, days: 7 };
  }
  function signInAs(uid) {
    if (!D.signInAs(uid)) { toast(t('toast.demoGone')); return false; }
    const u = D.currentUser();
    toast(t('toast.as', { name: esc(u.workshopName || u.name) }));
    return true;
  }

  async function checkNotifications() {
    const u = D.currentUser();
    if (!u || u.role !== 'owner' || !D.Net.online) return;
    try {
      const list = await D.notifications();
      if (!list.length) return;
      const n = list[list.length - 1];
      push({
        title: t('push.wsT'),
        body: t('push.wsB', { type: t('svc.' + n.type), km: n.km, ws: esc(n.ws) }),
        onTap: () => go('carDetails', { id: n.carId })
      });
      await D.markNotificationsRead();
    } catch (e) { /* offline or failed: the next visit shows it */ }
  }

  /* ---------- navigation ---------- */
  function homeOf(user) {
    if (!user) return 'auth';
    if (!user.role) return 'role';
    return user.role === 'workshop' ? 'workshopHome' : 'garage';
  }

  function go(name, params, opts) {
    const def = S.Screens[name];
    if (!def) return;
    const p = params || {}, o = opts || {};
    const need = typeof def.auth === 'function' ? def.auth(p) : def.auth;
    const user = D.currentUser();
    if (need && need !== 'none') {
      if (!user) return go('auth', {}, { reset: true });
      if (!user.role && name !== 'role') return go('role', {}, { reset: true });
      if ((need === 'owner' || need === 'workshop') && user.role !== need) return go(homeOf(user), {}, { reset: true });
    }
    if (o.reset) state.stack = [];
    else if (!o.replace && !o.back && state.screen) state.stack.push({ screen: state.screen, params: state.params });
    state.screen = name;
    state.params = p;
    renderScreen(o.static ? '' : o.back ? 'anim-back' : o.tab ? 'anim-fade' : 'anim-in');
  }

  function back() {
    const prev = state.stack.pop();
    if (prev) go(prev.screen, prev.params, { back: true });
    else go(homeOf(D.currentUser()), {}, { reset: true, back: true });
  }

  function renderScreen(anim) {
    const def = S.Screens[state.screen];
    const id = ++state.renderId;
    clearTimers();
    overlay.querySelectorAll('.sheet-backdrop').forEach(n => n.remove());
    const alive = () => id === state.renderId;
    let retry = null;
    const ctx = {
      user: D.currentUser(), alive,
      go: (n, p, o) => { if (alive()) go(n, p, o); },
      back: () => { if (alive()) back(); },
      replace: (n, p) => { if (alive()) go(n, p, { replace: true, static: true }); },
      refresh: () => { if (alive()) renderScreen(''); },
      refreshIf: name => { if (state.screen === name) renderScreen(''); },
      toast, push, sheet, lead, signInAs, checkNotifications, setLang, setTheme, clearTimers,
      timer: h => timers.push(['t', h]),
      interval: h => timers.push(['i', h]),
      load: (key, path, onState) => D.load(key, path, st => { if (alive()) onState(st); }, alive),
      onRetry: fn => { retry = fn; },
      snoozed: readSnoozed, snooze
    };
    host.innerHTML = `<section class="screen ${anim}" data-screen="${state.screen}">${def.render(state.params, ctx)}</section>`;
    const el = host.firstElementChild;
    el.addEventListener('click', e => { if (e.target.closest('[data-action="retry"]') && retry) retry(); });
    def.mount(el, state.params, ctx);
    renderGuide();
    updateTour();
    scheduleSpots();
    setTimeout(scheduleSpots, 380);
  }

  host.addEventListener('click', e => {
    if (e.target.closest('[data-back]')) { back(); return; }
    const g = e.target.closest('[data-go]');
    if (!g || !host.contains(g)) return;
    const params = { ...g.dataset };
    const isTab = 'tab' in params;
    delete params.go; delete params.tab;
    go(g.dataset.go, params, isTab ? { reset: true, tab: true } : {});
  });
  host.addEventListener('keydown', e => {
    if ((e.key === 'Enter' || e.key === ' ') && e.target.matches('[role="button"][data-go]')) { e.preventDefault(); e.target.click(); }
  });

  /* ---------- guided tour ---------- */
  function updateTour() {
    const i = TOUR.findIndex(x => x.s === state.screen);
    if (i >= 0) state.tourIndex = i;
    $('tourStep').textContent = t('tour.step', { n: state.tourIndex + 1, total: TOUR.length });
    $('tourPrev').disabled = state.tourIndex <= 0;
    $('tourNext').disabled = state.tourIndex >= TOUR.length - 1;
  }

  async function tourGo(i) {
    const step = TOUR[i];
    if (!step) return;
    if (step.as) {
      const u = D.currentUser();
      if (!u || u.role !== step.as) {
        if (!signInAs(step.as === 'owner' ? 'u-salem' : 'u-hamza')) return;
      }
    }
    const params = {};
    if (step.car) {
      let cars = D.peek('cars');
      if (!cars) { try { cars = await D.get('/cars'); } catch (f) { cars = []; } }
      const car = cars.find(c => c.id === 'c-elantra') || cars[0];
      if (!car) { go('garage', {}, { reset: true }); return; }
      params[step.car] = car.id;
    }
    go(step.s, params, { reset: true });
  }

  /* ---------- guide panel and numbered markers ---------- */
  const codeify = s => s.replace(/\b(GET|POST|PATCH|DELETE) (\/[^\s,;]+)/g, '<code dir="ltr">$1 $2</code>');

  function renderGuide() {
    const g = S.GUIDE[state.screen];
    if (!g) { guide.innerHTML = ''; return; }
    const L = g[state.lang] || g.en;
    const pick = x => x[state.lang] || x.en;
    const n = TOUR.findIndex(x => x.s === state.screen);
    guide.innerHTML = `
      <header class="guide-head"><span class="eyebrow">${n >= 0 ? t('tour.step', { n: n + 1, total: TOUR.length }) : ''}</span>
        <h2 class="guide-title">${L.title}</h2><p class="guide-purpose">${L.purpose}</p></header>
      <div class="guide-try"><span class="label">${t('guide.try')}</span><p>${L.tryIt}</p></div>
      <section class="guide-block">
        <div class="guide-block-head"><h3>${t('guide.points')}</h3>
          <label class="spot-toggle"><input type="checkbox" id="spotToggle"${state.spots ? ' checked' : ''}><span>${t('guide.spots')}</span></label></div>
        <ol class="points">${g.points.map((pt, i) => `<li class="point" data-i="${i}" tabindex="0"><span class="point-n">${i + 1}</span><span class="point-body"><strong>${pick(pt)[0]}</strong><span class="point-text">${pick(pt)[1]}</span></span></li>`).join('')}</ol>
      </section>
      <section class="guide-block data-box"><h3>${t('guide.data')}</h3><ul>${L.data.map(d => `<li>${codeify(d)}</li>`).join('')}</ul></section>
      <p class="maps"><span class="label">${t('guide.maps')}</span><span>${pick(g.maps)}</span></p>
      <details class="guide-all"${state.allOpen ? ' open' : ''}><summary>${t('guide.all')}</summary>
        <ol class="all-screens">${TOUR.map((st, i) => `<li><button type="button" data-tour="${i}"${st.s === state.screen ? ' aria-current="step"' : ''}><span class="num">${String(i + 1).padStart(2, '0')}</span>${pick(S.GUIDE[st.s]).title}</button></li>`).join('')}</ol></details>
      <div class="guide-accounts"><span class="label">${t('guide.accounts')}</span><div class="acct-row">
        <button type="button" class="btn-chip" data-as="u-salem">${icon('car')}${t('guide.asOwner')}</button>
        <button type="button" class="btn-chip" data-as="u-hamza">${icon('store')}${t('guide.asWorkshop')}</button></div></div>
      <p class="guide-layers small">${t('guide.layers')}</p>`;
  }

  const targetOf = i => {
    const g = S.GUIDE[state.screen];
    const pt = g && g.points[i];
    return pt ? host.querySelector(pt.sel) : null;
  };
  function highlight(i, on) {
    host.querySelectorAll('.is-spot').forEach(n => n.classList.remove('is-spot'));
    spots.querySelectorAll('.spot, .lead').forEach(n => n.classList.toggle('is-active', on && Number(n.dataset.i) === i));
    guide.querySelectorAll('.point').forEach(n => n.classList.toggle('is-active', on && Number(n.dataset.i) === i));
    const el = on && targetOf(i);
    if (el) el.classList.add('is-spot');
  }
  function reveal(i) {
    const el = targetOf(i);
    const sc = el && el.closest('.scroll');
    if (!sc) return;
    const r = el.getBoundingClientRect(), sr = sc.getBoundingClientRect();
    if (r.top < sr.top + 8 || r.bottom > sr.bottom - 8) sc.scrollBy({ top: r.top - sr.top - 32, behavior: reduceMotion() ? 'auto' : 'smooth' });
  }

  // Markers live in a rail beside the phone, on the side that faces the guide; a phone-width page has no room for it.
  function railSide() {
    if (window.innerWidth < 760) return null;
    const g = guide.getBoundingClientRect(), p = phone.getBoundingClientRect();
    return g.left + g.width / 2 < p.left + p.width / 2 ? 'left' : 'right';
  }

  let spotRaf = 0;
  function scheduleSpots() { cancelAnimationFrame(spotRaf); spotRaf = requestAnimationFrame(placeSpots); }
  function placeSpots() {
    const g = S.GUIDE[state.screen];
    const side = railSide();
    if (!state.spots || !g || !side) { spots.innerHTML = ''; return; }
    const active = spots.querySelector('.spot.is-active');
    const activeI = active ? Number(active.dataset.i) : -1;
    const wr = wrap.getBoundingClientRect(), hr = host.getBoundingClientRect(), pr = phone.getBoundingClientRect();
    const pick = x => x[state.lang] || x.en;
    const items = [];
    g.points.forEach((pt, i) => {
      const el = host.querySelector(pt.sel);
      if (!el) return;
      const r = el.getBoundingClientRect();
      if (!r.width && !r.height) return;
      const top = Math.max(r.top, hr.top), bottom = Math.min(r.bottom, hr.bottom);
      const visible = bottom - top > 4;
      // Tall elements are pointed at near their top, short ones at their middle; scrolled-away ones wait at the edge.
      const anchor = visible ? (bottom - top > 96 ? top + 20 : (top + bottom) / 2) : (r.bottom <= hr.top ? hr.top + 12 : hr.bottom - 12);
      items.push({ i, r, top, bottom, visible, anchor, y: anchor });
    });
    // Keep markers at least GAP apart without leaving the phone's height.
    const GAP = 28, minY = pr.top + 18, maxY = pr.bottom - 18;
    items.sort((a, b) => a.anchor - b.anchor);
    items.forEach((it, k) => { it.y = Math.max(it.anchor, k ? items[k - 1].y + GAP : minY); });
    for (let k = items.length - 1; k >= 0; k--) items[k].y = Math.min(items[k].y, k < items.length - 1 ? items[k + 1].y - GAP : maxY);

    const cx = side === 'left' ? pr.left - 22 : pr.right + 22;
    const px = v => (v - wr.left).toFixed(1), py = v => (v - wr.top).toFixed(1);
    let lines = '', marks = '';
    for (const it of items) {
      const on = it.i === activeI;
      if (it.visible) {
        const ex = side === 'left' ? it.r.left : it.r.right;
        const ey = Math.min(Math.max(it.y, it.top + 6), Math.max(it.bottom - 6, it.top + 6));
        const sx = cx + (side === 'left' ? 11 : -11);
        lines += `<path class="lead${on ? ' is-active' : ''}" data-i="${it.i}" d="M${px(sx)} ${py(it.y)}L${px(ex)} ${py(ey)}"/><circle class="lead-dot" cx="${px(ex)}" cy="${py(ey)}" r="2.5"/>`;
      }
      marks += `<button type="button" class="spot${it.visible ? '' : ' is-off'}${on ? ' is-active' : ''}" data-i="${it.i}" style="left:${px(cx - 11)}px;top:${py(it.y - 11)}px" aria-label="${it.i + 1}. ${esc(pick(g.points[it.i])[0])}">${it.i + 1}</button>`;
    }
    spots.innerHTML = `<svg class="leads" aria-hidden="true">${lines}</svg>${marks}`;
  }

  guide.addEventListener('mouseover', e => { const p = e.target.closest('.point'); if (p) highlight(Number(p.dataset.i), true); });
  guide.addEventListener('mouseout', e => { const p = e.target.closest('.point'); if (p && !p.contains(e.relatedTarget)) highlight(-1, false); });
  guide.addEventListener('focusin', e => { const p = e.target.closest('.point'); if (p) { highlight(Number(p.dataset.i), true); reveal(Number(p.dataset.i)); } });
  guide.addEventListener('focusout', e => { if (e.target.closest('.point')) highlight(-1, false); });
  guide.addEventListener('click', e => {
    const p = e.target.closest('.point');
    if (p) { highlight(Number(p.dataset.i), true); reveal(Number(p.dataset.i)); return; }
    const tour = e.target.closest('[data-tour]');
    if (tour) { tourGo(Number(tour.dataset.tour)); return; }
    const as = e.target.closest('[data-as]');
    if (as && signInAs(as.dataset.as)) go(homeOf(D.currentUser()), {}, { reset: true });
  });
  guide.addEventListener('change', e => {
    if (e.target.id !== 'spotToggle') return;
    state.spots = e.target.checked;
    pref.set('spots', state.spots ? '1' : '0');
    placeSpots();
  });
  guide.addEventListener('toggle', e => { if (e.target.matches('.guide-all')) state.allOpen = e.target.open; }, true);

  spots.addEventListener('click', e => {
    const s = e.target.closest('.spot');
    if (!s) return;
    const i = Number(s.dataset.i);
    highlight(i, true);
    reveal(i);
    const item = guide.querySelector(`.point[data-i="${i}"]`);
    if (item && window.innerWidth >= 760) item.scrollIntoView({ block: 'nearest', behavior: reduceMotion() ? 'auto' : 'smooth' });
  });
  spots.addEventListener('mouseover', e => { const s = e.target.closest('.spot'); if (s) highlight(Number(s.dataset.i), true); });
  spots.addEventListener('mouseout', e => { if (e.target.closest('.spot')) highlight(-1, false); });

  // The phone is 780px tall; on a short laptop screen it is scaled down so the whole device stays visible.
  function fitPhone() {
    const k = window.innerWidth >= 760 ? Math.max(0.6, Math.min(1, (window.innerHeight - 96) / 780)) : 1;
    wrap.style.setProperty('--k', k.toFixed(3));
    scheduleSpots();
  }

  host.addEventListener('scroll', scheduleSpots, true);
  host.addEventListener('transitionend', scheduleSpots, true);
  host.addEventListener('animationend', scheduleSpots, true);
  window.addEventListener('resize', fitPhone);
  new MutationObserver(scheduleSpots).observe(host, { childList: true, subtree: true });

  /* ---------- network panel ---------- */
  function renderNetwork() {
    network.innerHTML = `
      <header class="net-head"><h2 class="panel-title">${t('net.title')}</h2><p class="small muted">${t('net.intro')}</p></header>
      <div class="net-controls">
        <div class="ctrl-row"><span class="ctrl-label">${icon('wifi')}${t('net.connection')}</span><span class="ctrl-val" id="netState"></span><button type="button" class="switch" role="switch" id="netOnline" aria-label="${t('net.connection')}"></button></div>
        <div class="ctrl-row"><span class="ctrl-label">${icon('alert')}${t('net.fail')}</span><button type="button" class="switch switch-warn" role="switch" id="netFail" aria-label="${t('net.fail')}"></button></div>
        <p class="hint">${t('net.failHint')}</p>
        <div class="ctrl-row ctrl-range"><label class="ctrl-label" for="netLatency">${icon('clock')}${t('net.latency')}</label><output class="num" id="netLatencyOut" for="netLatency"></output>
          <input type="range" id="netLatency" min="0" max="2000" step="50"></div>
        <p class="queue-line" id="queueLine" hidden></p>
      </div>
      <section class="log-wrap"><div class="log-head"><h3>${t('net.log')}</h3><button type="button" class="btn-ghost sm" id="logClear">${t('net.clear')}</button></div>
        <ol class="log" id="log" dir="ltr"></ol></section>
      <details class="db" id="dbBox"><summary>${t('net.db')} <span class="small muted" id="dbCounts"></span></summary><pre class="json" id="dbJson" dir="ltr"></pre></details>`;
    $('netOnline').addEventListener('click', () => D.Net.set({ online: !D.Net.online }));
    $('netFail').addEventListener('click', () => D.Net.set({ failNext: !D.Net.failNext }));
    $('netLatency').addEventListener('input', e => D.Net.set({ latency: Number(e.target.value) }));
    $('logClear').addEventListener('click', () => D.Log.clear());
    $('dbBox').addEventListener('toggle', renderDb);
    logSeen = Infinity;
    syncNet(); renderLog(); renderDb();
  }

  let lastOnline = D.Net.online;
  function syncNet() {
    if (!$('netOnline')) return;
    $('netOnline').setAttribute('aria-checked', String(D.Net.online));
    const st = $('netState');
    st.textContent = t(D.Net.online ? 'net.online' : 'net.offline');
    st.className = 'ctrl-val ' + (D.Net.online ? 'is-on' : 'is-off');
    $('netFail').setAttribute('aria-checked', String(D.Net.failNext));
    $('netLatency').value = D.Net.latency;
    $('netLatencyOut').textContent = D.Net.latency + ' ms';
    const q = D.queueSize();
    $('queueLine').hidden = !q;
    $('queueLine').innerHTML = `${icon('sync')}<span>${t('net.queue', { n: q })}</span>`;
    $('sbIcons').innerHTML = `${icon(D.Net.online ? 'wifi' : 'cloudOff')}${icon('batteryFull')}`;
    phone.classList.toggle('is-offline', !D.Net.online);
    if (D.Net.online !== lastOnline) {
      lastOnline = D.Net.online;
      if (LIVE.has(state.screen)) renderScreen('');
    }
  }

  let logSeen = Infinity;
  const statusClass = s => {
    if (s === '…') return 'st-pending';
    if (s === 'HIT') return 'st-cache';
    if (s === 'QUEUED') return 'st-queued';
    if (s === 'ERR' || s >= 500) return 'st-err';
    if (s >= 400) return 'st-warn';
    return 'st-ok';
  };
  function renderLog() {
    const log = $('log');
    if (!log) return;
    const items = D.Log.items.slice(0, 40);
    if (!items.length) { log.innerHTML = `<li class="log-empty">${t('net.empty')}</li>`; logSeen = 0; return; }
    log.innerHTML = items.map(it => {
      const fresh = it.id > logSeen ? ' is-new' : '';
      const time = it.at.toLocaleTimeString('en-GB', { hour12: false });
      if (it.kind === 'retry') {
        return `<li class="log-row k-retry${fresh}"><span class="log-time">${time}</span><span class="st st-retry">↻</span><span class="log-path">${esc(it.path)}</span><span class="log-meta">${t('log.retry', { n: it.n, ms: it.ms })}</span></li>`;
      }
      const tag = it.kind !== 'network' ? `<span class="tag tag-${it.kind}">${t('log.' + it.kind)}</span>` : '';
      return `<li class="log-row k-${it.kind}${fresh}"><span class="log-time">${time}</span><span class="st ${statusClass(it.status)}">${esc(String(it.status))}</span><span class="log-path"><b>${it.method}</b> ${esc(it.path)}</span><span class="log-meta">${tag}${it.ms != null ? `<span>${it.ms} ms</span>` : ''}</span></li>`;
    }).join('');
    logSeen = items[0].id;
  }
  function renderDb() {
    const snap = D.snapshot();
    if ($('dbCounts')) $('dbCounts').textContent = `· ${t('net.dbCounts', snap.counts)}`;
    if ($('dbBox') && $('dbBox').open) $('dbJson').textContent = snap.json;
  }

  let logRaf = 0;
  D.on('log', () => { cancelAnimationFrame(logRaf); logRaf = requestAnimationFrame(() => { renderLog(); renderDb(); }); });
  D.on('net', syncNet);
  D.on('queue', syncNet);
  D.on('synced', r => {
    if (r.rejected) toast(t('net.rejected', { n: r.rejected }));
    else if (r.done) toast(t('net.synced', { n: r.done }));
    if (LIVE.has(state.screen)) renderScreen('');
    syncNet();
  });

  /* ---------- language and theme ---------- */
  function applyLang() {
    const root = document.documentElement;
    root.lang = state.lang;
    root.dir = state.lang === 'ar' ? 'rtl' : 'ltr';
    document.querySelectorAll('[data-t]').forEach(n => { n.textContent = t(n.dataset.t); });
    document.querySelectorAll('#langSeg [data-lang]').forEach(b => b.setAttribute('aria-pressed', String(b.dataset.lang === state.lang)));
  }
  function setLang(lang) {
    state.lang = lang;
    pref.set('lang', lang);
    applyLang();
    renderNetwork();
    if (state.screen) renderScreen('');
  }
  function applyTheme() {
    const root = document.documentElement;
    if (state.theme === 'auto') {
      if (hostTheme) root.setAttribute('data-theme', hostTheme); else root.removeAttribute('data-theme');
    } else root.setAttribute('data-theme', state.theme);
    document.querySelectorAll('#themeSeg [data-theme-set]').forEach(b => b.setAttribute('aria-pressed', String(b.dataset.themeSet === state.theme)));
  }
  function setTheme(theme) {
    state.theme = theme;
    pref.set('theme', theme);
    applyTheme();
    if (state.screen === 'profile') renderScreen('');
  }

  /* ---------- top bar ---------- */
  document.querySelectorAll('#langSeg [data-lang]').forEach(b => b.addEventListener('click', () => setLang(b.dataset.lang)));
  document.querySelectorAll('#themeSeg [data-theme-set]').forEach(b => b.addEventListener('click', () => setTheme(b.dataset.themeSet)));
  $('tourPrev').addEventListener('click', () => tourGo(state.tourIndex - 1));
  $('tourNext').addEventListener('click', () => tourGo(state.tourIndex + 1));
  $('resetData').addEventListener('click', () => {
    D.reset();
    S.wsSession = null;
    state.repCar = 'all';
    toast(t('toast.reset'));
    go('splash', { auto: true }, { reset: true });
  });

  function clock() {
    $('sbTime').textContent = new Date().toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit' });
  }

  /* ---------- start ---------- */
  applyTheme();
  applyLang();
  renderNetwork();
  fitPhone();
  clock();
  setInterval(clock, 30000);
  D.flush();
  go('splash', { auto: true }, { reset: true });
})(window.Sayarti);
