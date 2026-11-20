/* Presentation layer: one render() and mount() per screen.
   Screens never touch storage or the mock server directly; they go through S.Data, like widgets
   in the app go through Riverpod providers and repositories. */
window.Sayarti = window.Sayarti || {};
(function (S) {
  'use strict';
  const D = S.Data, Dom = S.Domain;
  const t = (k, p) => S.t(k, p);

  /* ---------- icons and artwork (inline, so nothing can fail to load) ---------- */
  S.ICONS = {
    car: '<path d="M4 15.5 5.6 9.7A2 2 0 0 1 7.5 8.2h9a2 2 0 0 1 1.9 1.5L20 15.5"/><rect x="3" y="15" width="18" height="4.5" rx="1.5"/><path d="M7 17.3h.01M17 17.3h.01"/>',
    plus: '<path d="M12 5v14M5 12h14"/>',
    bell: '<path d="M6 16v-5a6 6 0 1 1 12 0v5l1.5 2h-15z"/><path d="M10 20a2 2 0 0 0 4 0"/>',
    chart: '<path d="M5 20V11M11 20V5M17 20v-7M3 20h18"/>',
    user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
    chevron: '<path d="M15 5l-7 7 7 7"/>',
    chevronEnd: '<path d="M9 5l7 7-7 7"/>',
    qr: '<rect x="4" y="4" width="6" height="6" rx="1"/><rect x="14" y="4" width="6" height="6" rx="1"/><rect x="4" y="14" width="6" height="6" rx="1"/><path d="M14 14h2v2h-2zM18 18h2v2h-2zM14 19h2M19 14h1"/>',
    wrench: '<path d="M14.7 6.3a4 4 0 0 0-5.4 5.4L4 17l3 3 5.3-5.3a4 4 0 0 0 5.4-5.4l-2.5 2.5-2.5-.5-.5-2.5z"/>',
    oil: '<path d="M12 3.5s-6 6.6-6 10.5a6 6 0 0 0 12 0c0-3.9-6-10.5-6-10.5z"/>',
    filter: '<path d="M4 5h16l-6 7v6l-4 2v-8z"/>',
    air: '<path d="M3 9h11a3 3 0 1 0-3-3M3 15h15a3 3 0 1 1-3 3M3 12h8"/>',
    tire: '<circle cx="12" cy="12" r="8.5"/><circle cx="12" cy="12" r="3.5"/><path d="M12 3.5v5M12 15.5v5M3.5 12h5M15.5 12h5"/>',
    brake: '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="2.5"/><path d="M17.7 6.3a8 8 0 0 1 0 11.4"/>',
    battery: '<rect x="3" y="7" width="18" height="12" rx="2"/><path d="M7 7V5h3v2M14 7V5h3v2M6.5 13h3M14.5 13h3M16 11.5v3"/>',
    dots: '<path d="M6 12h.01M12 12h.01M18 12h.01"/>',
    shield: '<path d="M12 3l7 3v5c0 4.5-3 8-7 10-4-2-7-5.5-7-10V6z"/>',
    doc: '<path d="M7 3h7l4 4v14H7z"/><path d="M14 3v4h4M10 12h5M10 16h5"/>',
    check: '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
    close: '<path d="M6 6l12 12M18 6 6 18"/>',
    eye: '<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="3"/>',
    eyeOff: '<path d="M3 3l18 18M10.6 6a10 10 0 0 1 1.4-.1c6 0 9.5 6.1 9.5 6.1a17 17 0 0 1-3 3.6M6.4 7.4A16 16 0 0 0 2.5 12s3.5 6.5 9.5 6.5a9 9 0 0 0 4-.9M9.9 9.9a3 3 0 0 0 4.2 4.2"/>',
    scan: '<path d="M4 8V5a1 1 0 0 1 1-1h3M16 4h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3M8 20H5a1 1 0 0 1-1-1v-3M4 12h16"/>',
    cloudOff: '<path d="M3 3l18 18M7.5 8.3A5 5 0 0 0 7 18h10.5M20.6 16.4A4 4 0 0 0 17 10h-.3A6 6 0 0 0 10 6.2"/>',
    sync: '<path d="M20 11a8 8 0 0 0-14.5-4.5M4 13a8 8 0 0 0 14.5 4.5"/><path d="M5 3v4h4M19 21v-4h-4"/>',
    download: '<path d="M12 4v11M7 10l5 5 5-5M5 20h14"/>',
    logout: '<path d="M15 4h3a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2h-3M10 16l-4-4 4-4M6 12h10"/>',
    trash: '<path d="M5 7h14M10 7V5h4v2M7 7l1 13h8l1-13"/>',
    alert: '<circle cx="12" cy="12" r="9"/><path d="M12 7.5V13M12 16.3v.2"/>',
    phone: '<path d="M6 3h3l1.5 4.5-2 1.5a12 12 0 0 0 6.5 6.5l1.5-2L21 15v3a2 2 0 0 1-2 2A16 16 0 0 1 4 5a2 2 0 0 1 2-2z"/>',
    store: '<path d="M4 9.5 5.5 4h13L20 9.5zM5.5 12v8h13v-8M10 20v-4h4v4"/>',
    google: '<circle cx="12" cy="12" r="9"/><path d="M16.5 12H12M16.5 12a4.5 4.5 0 1 1-1.3-3.2"/>',
    gauge: '<path d="M4.5 17a8.5 8.5 0 1 1 15 0"/><path d="M12 13l4-4"/>',
    clock: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
    globe: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c2.5 2.5 3.5 5.5 3.5 9s-1 6.5-3.5 9c-2.5-2.5-3.5-5.5-3.5-9S9.5 5.5 12 3z"/>',
    moon: '<path d="M20 14.5A8 8 0 1 1 9.5 4 6.5 6.5 0 0 0 20 14.5z"/>',
    wifi: '<path d="M2 8.5a15 15 0 0 1 20 0M5 12a10 10 0 0 1 14 0M8.5 15.5a5 5 0 0 1 7 0M12 19h.01"/>',
    batteryFull: '<rect x="2" y="7" width="18" height="10" rx="2"/><path d="M22 11v2M5 10h10v4H5z"/>'
  };
  const TYPE_ICON = { oil: 'oil', oilFilter: 'filter', airFilter: 'air', tires: 'tire', brakes: 'brake', battery: 'battery', other: 'dots', insurance: 'shield', registration: 'doc' };
  const MAKES = ['Toyota', 'Hyundai', 'Kia', 'Nissan', 'Chevrolet', 'Mercedes-Benz', 'Volkswagen', 'Mitsubishi', 'Other'];
  const DEFAULT_COST = { oil: 210, oilFilter: 45, airFilter: 60, tires: 1400, brakes: 320, battery: 450, other: '' };

  const GAUGE = cls => `<svg class="${cls}" viewBox="0 0 64 64" aria-hidden="true"><path d="M15 49A24 24 0 1 1 49 49" fill="none" stroke="currentColor" stroke-width="5" stroke-linecap="round"/><g class="needle"><path d="M32 32V13" stroke="var(--accent)" stroke-width="4.5" stroke-linecap="round"/></g><circle cx="32" cy="32" r="5" fill="currentColor"/></svg>`;
  S.GAUGE = GAUGE;

  const OB_ART = {
    1: `<svg viewBox="0 0 200 160" aria-hidden="true"><rect x="38" y="14" width="124" height="132" rx="16" fill="var(--surface)" stroke="var(--line)" stroke-width="2"/>
      <g><rect x="54" y="32" width="24" height="24" rx="7" fill="var(--brand-soft)"/><path d="M66 37s-6 6.4-6 10a6 6 0 0 0 12 0c0-3.6-6-10-6-10z" fill="var(--brand)"/><rect x="86" y="36" width="56" height="7" rx="3.5" fill="var(--ink-3)" opacity=".55"/><rect x="86" y="48" width="36" height="5" rx="2.5" fill="var(--ink-3)" opacity=".3"/></g>
      <g><rect x="54" y="68" width="24" height="24" rx="7" fill="var(--brand-soft)"/><circle cx="66" cy="80" r="7" fill="none" stroke="var(--brand)" stroke-width="3"/><rect x="86" y="72" width="48" height="7" rx="3.5" fill="var(--ink-3)" opacity=".55"/><rect x="86" y="84" width="30" height="5" rx="2.5" fill="var(--ink-3)" opacity=".3"/></g>
      <g><rect x="54" y="104" width="24" height="24" rx="7" fill="var(--brand-soft)"/><path d="M59 110h14l-5 6v6l-4 2v-8z" fill="var(--brand)"/><rect x="86" y="108" width="40" height="7" rx="3.5" fill="var(--ink-3)" opacity=".55"/><rect x="86" y="120" width="26" height="5" rx="2.5" fill="var(--ink-3)" opacity=".3"/></g>
      <circle class="ob-pop" cx="156" cy="132" r="20" fill="var(--accent)"/><path d="M147 132l6 6 12-12" stroke="var(--accent-ink)" stroke-width="4" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
    2: `<svg viewBox="0 0 200 170" aria-hidden="true"><path d="M59 141A58 58 0 1 1 141 141" fill="none" stroke="var(--surface-3)" stroke-width="14" stroke-linecap="round"/>
      <path class="ob-arc" d="M59 141A58 58 0 0 1 129 50" fill="none" stroke="var(--brand)" stroke-width="14" stroke-linecap="round" pathLength="1"/>
      <circle class="ob-pop" cx="129" cy="50" r="10" fill="var(--accent)"/>
      <path d="M86 112V96a14 14 0 1 1 28 0v16l5 6H81z" fill="var(--surface)" stroke="var(--ink)" stroke-width="3" stroke-linejoin="round"/><path d="M95 124a5 5 0 0 0 10 0" stroke="var(--ink)" stroke-width="3" fill="none" stroke-linecap="round"/></svg>`,
    3: `<svg viewBox="0 0 200 160" aria-hidden="true"><rect x="62" y="10" width="78" height="140" rx="15" fill="var(--surface)" stroke="var(--ink)" stroke-width="3"/>
      <g fill="none" stroke="var(--ink)" stroke-width="3"><rect x="76" y="34" width="16" height="16" rx="2"/><rect x="110" y="34" width="16" height="16" rx="2"/><rect x="76" y="68" width="16" height="16" rx="2"/></g>
      <g fill="var(--ink)"><rect x="81" y="39" width="6" height="6"/><rect x="115" y="39" width="6" height="6"/><rect x="81" y="73" width="6" height="6"/><rect x="100" y="56" width="6" height="6"/><rect x="110" y="70" width="6" height="6"/><rect x="120" y="60" width="6" height="6"/><rect x="100" y="78" width="6" height="6"/><rect x="118" y="80" width="6" height="6"/></g>
      <rect x="76" y="100" width="50" height="6" rx="3" fill="var(--ink-3)" opacity=".4"/><rect x="84" y="112" width="34" height="5" rx="2.5" fill="var(--ink-3)" opacity=".25"/>
      <circle class="ob-pop" cx="150" cy="122" r="24" fill="var(--accent)"/><path transform="translate(138 110)" d="M14.7 6.3a4 4 0 0 0-5.4 5.4L4 17l3 3 5.3-5.3a4 4 0 0 0 5.4-5.4l-2.5 2.5-2.5-.5-.5-2.5z" fill="none" stroke="var(--accent-ink)" stroke-width="2" stroke-linejoin="round"/></svg>`
  };

  /* ---------- small helpers ---------- */
  const esc = s => String(s == null ? '' : s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const icon = (name, cls) => `<svg class="ic${cls ? ' ' + cls : ''}" viewBox="0 0 24 24" aria-hidden="true" focusable="false">${S.ICONS[name] || ''}</svg>`;
  const km = n => Math.round(n).toLocaleString('en-US');
  const money = n => `${Math.round(n).toLocaleString('en-US')} ${t('st.lyd')}`;
  const locale = () => (S.state.lang === 'ar' ? 'ar-LY-u-nu-latn' : 'en-GB');
  const fmtDate = d => new Intl.DateTimeFormat(locale(), { day: 'numeric', month: 'short', year: 'numeric' }).format(typeof d === 'string' ? Dom.parse(d) : d);
  const monthShort = key => new Intl.DateTimeFormat(locale(), { month: 'short' }).format(new Date(Number(key.slice(0, 4)), Number(key.slice(5, 7)) - 1, 1));
  const monthLong = key => new Intl.DateTimeFormat(locale(), { month: 'long', year: 'numeric' }).format(new Date(Number(key.slice(0, 4)), Number(key.slice(5, 7)) - 1, 1));
  const firstName = name => String(name || '').split(' ')[0];
  const carName = c => `${c.make} ${c.model}`;
  const reduceMotion = () => window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches;
  const errText = f => t(f.key, f.params);

  function appBar(title, opts) {
    const o = opts || {};
    const back = o.back ? `<button type="button" class="icon-btn" data-back aria-label="${t('st.back')}">${icon('chevron', 'flip-rtl')}</button>` : '';
    return `<header class="appbar">${back}<h1 class="appbar-title"${o.titleRegion ? ' data-region="title"' : ''}>${title}</h1><div class="appbar-actions">${o.actions || ''}</div></header>`;
  }
  function tabBar(active) {
    const tabs = [['garage', 'car', 'tab.garage'], ['reminders', 'bell', 'tab.reminders'], ['reports', 'chart', 'tab.reports'], ['profile', 'user', 'tab.profile']];
    return `<nav class="tabbar">${tabs.map(([id, ic, key]) => `<button type="button" class="tab${id === active ? ' is-active' : ''}" ${id === active ? 'aria-current="page"' : `data-go="${id}" data-tab`}>${icon(ic)}<span>${t(key)}</span></button>`).join('')}</nav>`;
  }
  function field(name, label, control, hint) {
    return `<div class="field" data-field="${name}"><label for="f-${name}">${label}</label>${control}${hint ? `<p class="hint">${hint}</p>` : ''}<p class="field-error" id="e-${name}" hidden></p></div>`;
  }
  function segButtons(items, current, attr) {
    return items.map(([value, label]) => `<button type="button" ${attr}="${value}" aria-pressed="${String(value) === String(current)}">${label}</button>`).join('');
  }
  const pill = level => `<span class="pill pill-${level}">${t('lvl.' + level)}</span>`;
  function leftText(st) {
    if (st.level === 'overdue') {
      return st.kmLeft != null && st.kmLeft < 0 ? t('left.kmPast', { km: km(-st.kmLeft) }) : t('left.dayPast', { d: -st.daysLeft });
    }
    return st.kmLeft != null ? t('left.both', { km: km(st.kmLeft), d: st.daysLeft }) : t('left.days', { d: st.daysLeft });
  }
  function docChip(kind, expiry) {
    const st = Dom.docStatus(expiry, new Date());
    const when = st.daysLeft < 0 ? t('g.expired') : t('g.inDays', { n: st.daysLeft });
    return `<span class="chip chip-${st.level}">${icon(kind === 'insurance' ? 'shield' : 'doc')}<span>${t(kind === 'insurance' ? 'g.insurance' : 'g.registration')} · ${when}</span></span>`;
  }
  const offlineBanner = () => `<div class="banner-offline" role="status">${icon('cloudOff')}<span>${t('st.offlineBanner')}</span></div>`;
  const errorView = f => `<div class="state state-error" role="alert">${icon('alert')}<p class="state-title">${esc(errText(f))}</p><button type="button" class="btn btn-tonal" data-action="retry">${icon('sync')}${t('st.retry')}</button></div>`;
  const emptyView = (ic, title, desc, action) => `<div class="state state-empty"><span class="state-ic">${icon(ic)}</span><p class="state-title">${title}</p><p class="muted">${desc}</p>${action || ''}</div>`;
  const skRows = n => `<div class="sk-rows">${Array.from({ length: n }, () => '<div class="sk-row"><span class="sk sk-ic"></span><span class="sk-lines"><span class="sk sk-line"></span><span class="sk sk-line short"></span></span></div>').join('')}</div>`;
  const skCards = n => Array.from({ length: n }, () => '<div class="car-card is-skeleton" aria-hidden="true"><div class="car-top"><span class="sk sk-avatar"></span><span class="sk-lines"><span class="sk sk-line"></span><span class="sk sk-line short"></span></span></div><span class="sk sk-block"></span><span class="sk sk-line"></span></div>').join('');

  function showErrors(form, errors) {
    form.querySelectorAll('.field').forEach(f => {
      const name = f.dataset.field;
      const box = f.querySelector('.field-error');
      const err = errors[name];
      f.classList.toggle('has-error', !!err);
      if (box) { box.hidden = !err; box.textContent = err ? t(err.key, err.params) : ''; }
    });
    const firstBad = form.querySelector('.has-error input, .has-error select, .has-error button');
    if (firstBad) firstBad.focus();
  }
  function busy(btn, on) {
    btn.disabled = on;
    btn.setAttribute('aria-busy', String(on));
    if (on) { btn.dataset.label = btn.innerHTML; btn.innerHTML = '<span class="spinner" aria-hidden="true"></span>' + btn.innerHTML; }
    else if (btn.dataset.label) btn.innerHTML = btn.dataset.label;
  }
  function countUp(el, to) {
    if (reduceMotion()) { el.textContent = km(to); return; }
    const from = Math.max(0, to - 1500), t0 = performance.now();
    const step = now => {
      const k = Math.min(1, (now - t0) / 900);
      el.textContent = km(from + (to - from) * (1 - Math.pow(1 - k, 3)));
      if (k < 1 && el.isConnected) requestAnimationFrame(step);
    };
    requestAnimationFrame(step);
  }
  function wireSeg(root, attr, onPick) {
    root.querySelectorAll(`[${attr}]`).forEach(b => b.addEventListener('click', () => {
      b.parentElement.querySelectorAll(`[${attr}]`).forEach(x => x.setAttribute('aria-pressed', String(x === b)));
      onPick(b.getAttribute(attr));
    }));
  }

  /* A deterministic, QR-looking picture of the code. The app draws a real QR with qr_flutter. */
  function qrSvg(code) {
    let h = 2166136261;
    for (const ch of code) { h ^= ch.charCodeAt(0); h = Math.imul(h, 16777619); }
    const rnd = () => { h ^= h << 13; h ^= h >>> 17; h ^= h << 5; return (h >>> 0) / 4294967296; };
    const N = 25;
    const inFinder = (x, y) => (x < 8 && y < 8) || (x > N - 9 && y < 8) || (x < 8 && y > N - 9);
    let cells = '';
    for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) if (!inFinder(x, y) && rnd() > 0.5) cells += `M${x} ${y}h1v1h-1z`;
    const finder = (x, y) => `M${x} ${y}h7v7h-7zM${x + 1} ${y + 1}v5h5v-5zM${x + 2} ${y + 2}h3v3h-3z`;
    return `<svg viewBox="-2 -2 29 29" shape-rendering="crispEdges" role="img" aria-label="QR ${esc(code)}"><rect x="-2" y="-2" width="29" height="29" fill="var(--qr-bg)"/><path fill="var(--qr-ink)" fill-rule="evenodd" d="${finder(0, 0)}${finder(N - 7, 0)}${finder(0, N - 7)}${cells}"/></svg>`;
  }

  /* ---------- screens ---------- */
  const Screens = {};

  Screens.splash = {
    auth: 'none',
    render: () => `<div class="splash"><div class="splash-logo">${GAUGE('splash-gauge')}<div class="splash-name"><span lang="ar">سيارتي</span><span>Sayarti</span></div></div>
      <p class="splash-tag">${t('splash.tag')}</p><button type="button" class="btn-text splash-skip" data-action="skip">${t('skip')}</button></div>`,
    mount(el, p, ctx) {
      const next = () => {
        const user = D.currentUser();
        let seen = false;
        try { seen = localStorage.getItem('sayarti.onboarded') === '1'; } catch (e) { seen = false; }
        if (user && user.role) ctx.go(user.role === 'workshop' ? 'workshopHome' : 'garage', {}, { reset: true });
        else ctx.go(seen ? 'auth' : 'onboarding', {}, { reset: true });
      };
      el.querySelector('[data-action=skip]').addEventListener('click', next);
      // Only the first launch moves on by itself; opened from the guide, it waits for you.
      if (p.auto) ctx.timer(setTimeout(next, 2300));
    }
  };

  Screens.onboarding = {
    auth: 'none',
    render: () => `<div class="ob"><button type="button" class="btn-text ob-skip" data-action="skip">${t('skip')}</button>
      <div class="ob-viewport"><div class="ob-track" data-region="track">${[1, 2, 3].map(i => `<section class="ob-slide" aria-hidden="${i !== 1}"><div class="ob-art">${OB_ART[i]}</div><h2 class="ob-title">${t('ob.' + i + 't')}</h2><p class="ob-text">${t('ob.' + i + 'd')}</p></section>`).join('')}</div></div>
      <div class="ob-foot"><div class="ob-dots">${[0, 1, 2].map(i => `<button type="button" class="ob-dot" data-dot="${i}" aria-label="${i + 1} / 3"></button>`).join('')}</div>
      <button type="button" class="btn btn-primary ob-next" data-action="next">${t('ob.next')}</button></div></div>`,
    mount(el, p, ctx) {
      const track = el.querySelector('[data-region=track]');
      const slides = el.querySelectorAll('.ob-slide');
      const dots = el.querySelectorAll('.ob-dot');
      const nextBtn = el.querySelector('.ob-next');
      let i = 0;
      const finish = () => { try { localStorage.setItem('sayarti.onboarded', '1'); } catch (e) { /* not saved: shows again next time */ } ctx.go('auth', {}, { reset: true }); };
      const show = n => {
        i = Math.max(0, Math.min(2, n));
        const dir = document.documentElement.dir === 'rtl' ? 1 : -1;
        track.style.transform = `translateX(${dir * i * 100}%)`;
        slides.forEach((s, k) => { s.setAttribute('aria-hidden', String(k !== i)); s.classList.toggle('is-current', k === i); });
        dots.forEach((d, k) => d.setAttribute('aria-current', String(k === i)));
        nextBtn.textContent = t(i === 2 ? 'ob.start' : 'ob.next');
      };
      el.addEventListener('click', e => {
        const a = e.target.closest('[data-action],[data-dot]');
        if (!a) return;
        if (a.dataset.dot) show(Number(a.dataset.dot));
        else if (a.dataset.action === 'next') (i === 2 ? finish() : show(i + 1));
        else if (a.dataset.action === 'skip') finish();
      });
      let x0 = null;
      track.addEventListener('pointerdown', e => { x0 = e.clientX; });
      track.addEventListener('pointerup', e => {
        if (x0 == null) return;
        const dx = (e.clientX - x0) * (document.documentElement.dir === 'rtl' ? -1 : 1);
        if (Math.abs(dx) > 40) show(i + (dx < 0 ? 1 : -1));
        x0 = null;
      });
      show(0);
    }
  };

  Screens.auth = {
    auth: 'none',
    render(p) {
      const mode = p.mode || 'signin';
      const email = p.email != null ? p.email : (mode === 'signin' ? 'salem@example.com' : '');
      const password = p.password != null ? p.password : (mode === 'signin' ? 'demo1234' : '');
      return `<div class="scroll auth-wrap">
        <div class="auth-brand">${GAUGE('auth-gauge')}<h1 class="auth-title">${t(mode === 'signin' ? 'auth.welcome' : 'auth.join')}</h1></div>
        <div class="seg auth-tabs" role="group">${segButtons([['signin', t('auth.signin')], ['signup', t('auth.signup')]], mode, 'data-mode')}</div>
        <form class="form auth-form" novalidate>
          ${mode === 'signup' ? field('name', t('auth.name'), '<input class="input" id="f-name" autocomplete="name">') : ''}
          ${field('email', t('auth.email'), `<input class="input" id="f-email" type="email" autocomplete="username" dir="ltr" value="${esc(email)}">`)}
          ${field('password', t('auth.password'), `<div class="pw-wrap"><input class="input" id="f-password" type="password" dir="ltr" autocomplete="${mode === 'signin' ? 'current-password' : 'new-password'}" value="${esc(password)}"><button type="button" class="icon-btn pw-toggle" data-action="pw" aria-label="${t('auth.show')}" aria-pressed="false">${icon('eye')}</button></div>`)}
          ${mode === 'signin' ? `<button type="button" class="btn-text forgot" data-action="forgot">${t('auth.forgot')}</button>` : ''}
          <div class="form-error" data-region="formError" role="alert" hidden></div>
          <button type="submit" class="btn btn-primary btn-block btn-submit">${t(mode === 'signin' ? 'auth.signin' : 'auth.signup')}</button>
          <div class="divider"><span>${t('auth.or')}</span></div>
          <button type="button" class="btn btn-outline btn-block btn-google" data-action="google">${icon('google')}${t('auth.google')}</button>
        </form>
        <div class="demo-box"><p class="small muted">${t('auth.demo')}</p>
          <div class="demo-row"><span class="demo-who">${icon('car')}<span dir="ltr">salem@example.com</span></span><button type="button" class="btn-chip" data-action="fill" data-email="salem@example.com">${t('auth.use')}</button></div>
          <div class="demo-row"><span class="demo-who">${icon('store')}<span dir="ltr">hamza@example.com</span></span><button type="button" class="btn-chip" data-action="fill" data-email="hamza@example.com">${t('auth.use')}</button></div>
        </div></div>`;
    },
    mount(el, p, ctx) {
      const mode = p.mode || 'signin';
      const form = el.querySelector('form');
      const formError = el.querySelector('[data-region=formError]');
      const val = id => (form.querySelector('#' + id) || { value: '' }).value;
      const done = user => {
        if (!ctx.alive()) return;
        if (!user.role) ctx.go('role', {}, { reset: true });
        else ctx.go(user.role === 'workshop' ? 'workshopHome' : 'garage', {}, { reset: true });
      };
      const fail = (btn, f) => { busy(btn, false); formError.hidden = false; formError.textContent = errText(f); };

      wireSeg(el, 'data-mode', m => ctx.replace('auth', { mode: m }));
      el.addEventListener('click', async e => {
        const a = e.target.closest('[data-action]');
        if (!a) return;
        const act = a.dataset.action;
        if (act === 'pw') {
          const input = form.querySelector('#f-password');
          const show = input.type === 'password';
          input.type = show ? 'text' : 'password';
          a.setAttribute('aria-pressed', String(show));
          a.innerHTML = icon(show ? 'eyeOff' : 'eye');
        } else if (act === 'forgot') {
          const email = val('f-email').trim();
          if (!/^\S+@\S+\.\S+$/.test(email)) showErrors(form, { email: { key: 'err.email' } });
          else ctx.toast(t('auth.resetSent', { email: esc(email) }));
        } else if (act === 'fill') {
          ctx.replace('auth', { mode: 'signin', email: a.dataset.email, password: 'demo1234' });
        } else if (act === 'google') {
          busy(a, true);
          try { done(await D.google()); } catch (f) { fail(a, f); }
        }
      });
      form.addEventListener('submit', async e => {
        e.preventDefault();
        formError.hidden = true;
        const v = { name: val('f-name').trim(), email: val('f-email').trim(), password: val('f-password') };
        const errors = {};
        if (mode === 'signup' && !v.name) errors.name = { key: 'err.required' };
        if (!/^\S+@\S+\.\S+$/.test(v.email)) errors.email = { key: 'err.email' };
        if (v.password.length < 8) errors.password = { key: 'err.password' };
        showErrors(form, errors);
        if (Object.keys(errors).length) return;
        const btn = form.querySelector('.btn-submit');
        busy(btn, true);
        try { done(mode === 'signin' ? await D.signIn(v.email, v.password) : await D.signUp(v.name, v.email, v.password)); }
        catch (f) { fail(btn, f); }
      });
    }
  };

  Screens.role = {
    auth: 'none',
    render: () => `<div class="scroll role-wrap"><h1 class="role-title">${t('role.title')}</h1>
      <div class="role-options">
        <button type="button" class="role-card role-owner" data-role="owner" aria-pressed="true">${icon('car')}<strong>${t('role.ownerT')}</strong><span>${t('role.ownerD')}</span></button>
        <button type="button" class="role-card role-workshop" data-role="workshop" aria-pressed="false">${icon('store')}<strong>${t('role.wsT')}</strong><span>${t('role.wsD')}</span></button>
      </div><p class="small muted">${t('role.note')}</p>
      <button type="button" class="btn btn-primary btn-block role-continue" data-action="continue">${t('st.continue')}</button></div>`,
    mount(el, p, ctx) {
      let role = 'owner';
      wireSeg(el, 'data-role', r => { role = r; });
      el.querySelector('[data-action=continue]').addEventListener('click', async e => {
        const user = D.currentUser();
        if (!user) return ctx.go('auth', {}, { reset: true });
        if (user.role) {
          // Demo accounts already have a role: show that role's side with its demo account.
          if (!ctx.signInAs(role === 'owner' ? 'u-salem' : 'u-hamza')) return;
          return ctx.go(role === 'owner' ? 'garage' : 'workshopHome', {}, { reset: true });
        }
        const btn = e.currentTarget;
        busy(btn, true);
        try { await D.setRole(role); ctx.go(role === 'owner' ? 'garage' : 'workshopHome', {}, { reset: true }); }
        catch (f) { busy(btn, false); ctx.toast(errText(f)); }
      });
    }
  };

  function carCard(car, lead) {
    const now = new Date();
    const oil = car.latest && car.latest.oil;
    const st = oil ? Dom.dueStatus(oil, car, now, lead) : null;
    const level = Dom.worst([st && st.level, Dom.docStatus(car.insuranceExpiry, now).level, Dom.docStatus(car.registrationExpiry, now).level]);
    return `<div class="car-card${car.pending ? ' is-pending' : ''}" role="button" tabindex="0" data-go="carDetails" data-id="${esc(car.id)}">
      <div class="car-top"><span class="car-avatar">${icon('car')}</span><span class="car-name"><strong>${esc(carName(car))}</strong><span class="car-sub">${esc(car.year)} · <span class="plate" dir="ltr">${esc(car.plate)}</span></span></span>
        ${car.pending ? `<span class="pill pill-pending">${icon('sync')}${t('st.pending')}</span>` : pill(level)}</div>
      <div class="car-odo"><span class="label">${icon('gauge')}${t('g.estimated')}</span><span class="odo-val num">≈ ${km(Dom.estimateKm(car, now))} ${t('st.km')}</span></div>
      <div class="car-progress">${st
        ? `<div class="progress-head"><span>${t('g.nextOil')}</span><span class="txt-${st.level}">${leftText(st)}</span></div><div class="bar bar-${st.level}"><span style="--p:${st.progress.toFixed(3)}"></span></div>`
        : `<p class="muted small">${t('g.noService')}</p>`}</div>
      <div class="car-docs">${docChip('insurance', car.insuranceExpiry)}${docChip('registration', car.registrationExpiry)}</div></div>`;
  }

  Screens.garage = {
    auth: 'owner',
    render: (p, ctx) => `${appBar(t('g.title'))}<div class="scroll"><p class="greeting garage-head">${t('g.hello', { name: esc(firstName(ctx.user.name)) })}</p>
      <div data-region="banner"></div><div class="car-list" data-region="cars">${skCards(2)}</div></div>
      <button type="button" class="fab" data-go="addCar" aria-label="${t('g.add')}">${icon('plus')}</button>${tabBar('garage')}`,
    mount(el, p, ctx) {
      const list = el.querySelector('[data-region=cars]');
      const banner = el.querySelector('[data-region=banner]');
      const show = st => {
        banner.innerHTML = st.fromCache && (st.failure || !D.Net.online) ? offlineBanner() : '';
        if (st.status === 'loading') list.innerHTML = skCards(2);
        else if (st.status === 'error') list.innerHTML = errorView(st.failure);
        else if (!st.data.length) list.innerHTML = emptyView('car', t('g.emptyT'), t('g.emptyD'), `<button type="button" class="btn btn-primary" data-go="addCar">${icon('plus')}${t('g.addFirst')}</button>`);
        else list.innerHTML = st.data.map(c => carCard(c, ctx.lead())).join('');
      };
      const load = () => ctx.load('cars', '/cars', show);
      ctx.onRetry(load);
      load();
      ctx.checkNotifications();
    }
  };

  Screens.addCar = {
    auth: 'owner',
    render() {
      const at = n => { const d = new Date(); d.setDate(d.getDate() + n); return Dom.isoLocal(d); };
      return `${appBar(t('ac.title'), { back: true })}<form class="scroll form" novalidate>
        <p class="form-note small">${icon('alert')}${t('ac.example')}</p>
        <div class="row-2">${field('make', t('ac.make'), `<select class="input" id="f-make">${MAKES.map(m => `<option value="${m}"${m === 'Kia' ? ' selected' : ''}>${m === 'Other' ? t('make.other') : m}</option>`).join('')}</select>`)}
        ${field('model', t('ac.model'), '<input class="input" id="f-model" value="Sportage" autocomplete="off">')}</div>
        <div class="row-2">${field('year', t('ac.year'), '<input class="input num" id="f-year" inputmode="numeric" value="2019">')}
        ${field('plate', t('ac.plate'), '<input class="input num" id="f-plate" dir="ltr" value="5-771204" autocomplete="off">')}</div>
        <div class="row-2">${field('odo', t('ac.odo'), '<input class="input num" id="f-odo" inputmode="numeric" value="87500">')}
        ${field('avg', t('ac.avg'), '<input class="input num" id="f-avg" inputmode="numeric" value="40">', t('ac.avgHint'))}</div>
        <div class="field" data-field="oil"><span class="label-like">${t('ac.oil')}</span><div class="seg seg-wide" role="group">${segButtons([['mineral', t('oil.mineral')], ['semi', t('oil.semi')], ['synthetic', t('oil.synthetic')]], 'semi', 'data-oil')}</div></div>
        <div class="row-2">${field('ins', t('ac.ins'), `<input class="input" id="f-ins" type="date" value="${at(180)}">`)}
        ${field('reg', t('ac.reg'), `<input class="input" id="f-reg" type="date" value="${at(300)}">`)}</div>
        <button type="submit" class="btn btn-primary btn-block btn-save">${t('st.save')}</button></form>`;
    },
    mount(el, p, ctx) {
      const form = el.querySelector('form');
      let oilType = 'semi';
      wireSeg(form, 'data-oil', v => { oilType = v; });
      form.addEventListener('submit', async e => {
        e.preventDefault();
        const q = id => form.querySelector('#' + id).value;
        const v = {
          make: q('f-make'), model: q('f-model').trim(), year: Number(q('f-year')), plate: q('f-plate').trim(),
          lastKm: Math.round(Number(q('f-odo'))), avgDailyKm: Number(q('f-avg')), oilType,
          insuranceExpiry: q('f-ins'), registrationExpiry: q('f-reg')
        };
        const errors = Dom.validateCar(v, new Date());
        showErrors(form, errors);
        if (Object.keys(errors).length) return;
        const btn = form.querySelector('.btn-save');
        busy(btn, true);
        try {
          const res = await D.addCar(v);
          ctx.toast(t(res.queued ? 'ac.queued' : 'ac.saved'));
          if (ctx.alive()) ctx.back();
        } catch (f) {
          if (!ctx.alive()) return;
          busy(btn, false);
          ctx.toast(errText(f));
        }
      });
    }
  };

  function historyItems(items) {
    return items.map(s => `<li class="h-item${s.pending ? ' is-pending' : ''}"><span class="h-ic">${icon(TYPE_ICON[s.type] || 'dots')}</span>
      <div class="h-main"><strong>${t('svc.' + s.type)}</strong><span class="muted small">${fmtDate(s.date)} · <span class="num">${km(s.km)}</span> ${t('st.km')}</span>
      <span class="h-by small${s.addedBy && s.addedBy.kind === 'workshop' ? ' is-ws' : ''}">${s.pending ? `${icon('sync')}${t('st.pending')}` : s.addedBy && s.addedBy.kind === 'workshop' ? `${icon('store')}${t('cd.byWs', { name: esc(s.addedBy.name) })}` : t('cd.byYou')}</span></div>
      <span class="h-cost num">${money(s.cost)}</span></li>`).join('');
  }

  Screens.carDetails = {
    auth: 'owner',
    render: () => `${appBar('', { back: true, titleRegion: true })}<div class="scroll" data-region="body"><div class="sk sk-hero"></div>${skRows(3)}</div>`,
    mount(el, p, ctx) {
      const body = el.querySelector('[data-region=body]');
      const title = el.querySelector('[data-region=title]');
      const lead = ctx.lead();
      let rendered = false;
      const draw = (car, fromCache, failure) => {
        title.textContent = carName(car);
        const now = new Date();
        const est = Dom.estimateKm(car, now);
        const latest = car.latest || {};
        const rows = ['oil', 'airFilter', 'brakes', 'tires', 'battery'].filter(ty => latest[ty]).map(ty => {
          const st = Dom.dueStatus(latest[ty], car, now, lead);
          return `<li class="due-row">${icon(TYPE_ICON[ty])}<span class="due-main"><strong>${t('svc.' + ty)}</strong><span class="muted small">${leftText(st)}</span></span>${pill(st.level)}</li>`;
        }).concat(['insurance', 'registration'].map(kind => {
          const st = Dom.docStatus(car[kind + 'Expiry'], now);
          const detail = st.daysLeft < 0 ? t('r.expiredAgo', { d: -st.daysLeft }) : t('r.expiresIn', { d: st.daysLeft });
          return `<li class="due-row">${icon(TYPE_ICON[kind])}<span class="due-main"><strong>${t(kind === 'insurance' ? 'g.insurance' : 'g.registration')}</strong><span class="muted small">${detail}</span></span>${pill(st.level)}</li>`;
        }));
        body.innerHTML = `${fromCache && (failure || !D.Net.online) ? offlineBanner() : ''}
          <section class="odo-card"><div class="odo-top"><span class="label">${icon('gauge')}${t('g.estimated')}</span><button type="button" class="btn-chip" data-action="odo">${t('cd.update')}</button></div>
            <div class="odo-big num"><span data-count="${est}">${km(est)}</span><small>${t('st.km')}</small></div>
            <p class="muted small">${t('cd.lastRecord', { km: km(car.lastKm), date: fmtDate(car.lastKmDate) })}</p>
            <form class="odo-form" novalidate hidden>${field('newKm', t('cd.newKm'), `<input class="input num" id="f-newKm" inputmode="numeric" value="${est}">`)}
              <div class="odo-form-actions"><button type="button" class="btn btn-outline" data-action="odo-cancel">${t('st.cancel')}</button><button type="submit" class="btn btn-primary">${t('st.save')}</button></div></form></section>
          <div class="detail-actions"><button type="button" class="btn btn-primary" data-go="addService" data-car-id="${esc(car.id)}">${icon('wrench')}${t('cd.addService')}</button>
            <button type="button" class="btn btn-outline" data-go="qr" data-car-id="${esc(car.id)}">${icon('qr')}${t('cd.showQr')}</button></div>
          <h2 class="section-title">${t('cd.next')}</h2><ul class="due-list">${rows.join('')}</ul>
          <h2 class="section-title">${t('cd.history')}</h2><div data-region="history">${skRows(3)}</div>`;
        if (!rendered) countUp(body.querySelector('[data-count]'), est);
        rendered = true;
        wireOdometer(car);
        loadHistory();
      };

      const wireOdometer = car => {
        const form = body.querySelector('.odo-form');
        body.querySelector('[data-action=odo]').addEventListener('click', () => { form.hidden = !form.hidden; if (!form.hidden) form.querySelector('input').select(); });
        body.querySelector('[data-action=odo-cancel]').addEventListener('click', () => { form.hidden = true; });
        form.addEventListener('submit', async e => {
          e.preventDefault();
          const value = Math.round(Number(form.querySelector('input').value));
          const err = Dom.validateOdometer(value, car);
          showErrors(form, err ? { newKm: err } : {});
          if (err) return;
          try {
            const res = await D.updateOdometer(car, value);
            ctx.toast(t(res.queued ? 'as.queued' : 'cd.odoSaved'));
            if (ctx.alive()) ctx.refresh();
          } catch (f) { if (ctx.alive()) showErrors(form, { newKm: f }); }
        });
      };

      let next = null;
      const loadHistory = () => {
        const region = body.querySelector('[data-region=history]');
        ctx.load(`services:${p.id}`, `/cars/${p.id}/services?limit=5`, st => {
          if (!region.isConnected) return;
          if (st.status === 'loading') region.innerHTML = skRows(3);
          else if (st.status === 'error') region.innerHTML = errorView(st.failure);
          else if (!st.data.items.length) region.innerHTML = `<p class="muted">${t('cd.histEmpty')}</p>`;
          else {
            next = st.data.next;
            region.innerHTML = `<ol class="history">${historyItems(st.data.items)}</ol>${next ? `<button type="button" class="btn btn-outline btn-block" data-action="more">${t('st.loadMore')}</button>` : ''}`;
          }
        });
      };

      el.addEventListener('click', async e => {
        const btn = e.target.closest('[data-action=more]');
        if (!btn || !next) return;
        busy(btn, true);
        try {
          const page = await D.get(`/cars/${p.id}/services?limit=5&after=${encodeURIComponent(next)}`);
          if (!ctx.alive()) return;
          next = page.next;
          btn.insertAdjacentHTML('beforebegin', `<ol class="history history-more">${historyItems(page.items)}</ol>`);
          if (next) busy(btn, false); else btn.remove();
        } catch (f) { if (ctx.alive()) { busy(btn, false); ctx.toast(errText(f)); } }
      });

      const loadCar = () => ctx.load(`car:${p.id}`, `/cars/${p.id}`, st => {
        if (st.status === 'loading' && !rendered) return;
        if (st.status === 'error') {
          if (st.failure.code === 'notFound' || st.failure.code === 'permission') return ctx.go('garage', {}, { reset: true });
          body.innerHTML = errorView(st.failure);
          return;
        }
        if (st.status === 'data') draw(st.data, st.fromCache, st.failure);
      });
      ctx.onRetry(loadCar);
      loadCar();
    }
  };

  Screens.addService = {
    auth: p => (p.ws ? 'workshop' : 'owner'),
    render: p => `${appBar(t('as.title'), { back: true })}<form class="scroll form" novalidate>
      <p class="form-context" data-region="context"></p>
      <fieldset class="field type-field" data-field="type"><legend class="label-like">${t('as.type')}</legend><div class="type-chips">${Dom.SERVICE_TYPES.map(ty => `<button type="button" class="type-chip" data-type="${ty}" aria-pressed="${ty === (p.type || 'oil')}">${icon(TYPE_ICON[ty])}<span>${t('svc.' + ty)}</span></button>`).join('')}</div><p class="field-error" hidden></p></fieldset>
      <div class="row-2">${field('km', t('as.km'), '<input class="input num" id="f-km" inputmode="numeric">')}${field('date', t('as.date'), '<input class="input" id="f-date" type="date">')}</div>
      <div class="row-2">${field('cost', t('as.cost'), '<input class="input num" id="f-cost" inputmode="decimal">')}${field('notes', t('as.notes'), `<input class="input" id="f-notes" placeholder="${t('as.notesPh')}">`)}</div>
      <section class="next-due" data-region="next" aria-live="polite"></section>
      <button type="submit" class="btn btn-primary btn-block btn-save">${t('st.save')}</button></form>`,
    mount(el, p, ctx) {
      const form = el.querySelector('form');
      const ws = p.ws ? S.wsSession : null;
      if (p.ws && !ws) return ctx.go('workshopScan', {}, { replace: true });
      const cached = ws ? ws.car : D.peek(`car:${p.carId}`) || (D.peek('cars') || []).find(c => c.id === p.carId);
      if (cached) start(cached);
      else {
        // Opened directly (from the tour or a reminder) before the car was cached: fetch it first.
        form.querySelector('.btn-save').disabled = true;
        D.get(`/cars/${p.carId}`).then(c => { if (ctx.alive()) { form.querySelector('.btn-save').disabled = false; start(c); } }, () => ctx.go('garage', {}, { reset: true }));
      }

      function start(car) {
      let type = p.type && Dom.SERVICE_TYPES.includes(p.type) ? p.type : 'oil';
      const $ = id => form.querySelector('#' + id);
      $('f-km').value = Dom.estimateKm(car, new Date());
      $('f-date').value = Dom.isoLocal(new Date());
      $('f-date').max = Dom.isoLocal(new Date());
      $('f-cost').value = DEFAULT_COST[type];
      form.querySelector('[data-region=context]').innerHTML = ws
        ? `${icon('store')}${t('as.wsFor', { owner: esc(ws.ownerName), car: esc(carName(car)) })}`
        : `${icon('car')}${t('as.forCar', { car: esc(carName(car)) })}`;

      const nextBox = form.querySelector('[data-region=next]');
      const preview = () => {
        const v = { type, km: Math.round(Number($('f-km').value)), date: $('f-date').value };
        if (!(v.km > 0) || !v.date) { nextBox.innerHTML = ''; return; }
        const due = Dom.nextDue(v, car);
        const iv = Dom.intervalFor(type, car.oilType);
        if (!due) { nextBox.innerHTML = `<p class="muted small">${t('as.noRule')}</p>`; return; }
        const rule = iv.km == null ? t('as.ruleTime', { m: iv.months })
          : (type === 'oil' || type === 'oilFilter') ? t('as.rule', { kmI: km(iv.km), m: iv.months, oil: t('oil.' + car.oilType) })
          : t('as.ruleGeneric', { kmI: km(iv.km), m: iv.months });
        nextBox.innerHTML = `<div class="next-due-card"><span class="label">${icon('clock')}${t('as.nextT')}</span>
          <p class="next-due-main">${due.dueKm != null ? t('as.nextBody', { km: `<b class="num">${km(due.dueKm)}</b>`, date: `<b>${fmtDate(due.dueDate)}</b>` }) : t('as.nextDate', { date: `<b>${fmtDate(due.dueDate)}</b>` })}</p>
          <p class="muted small">${rule}</p></div>`;
        nextBox.classList.remove('flash'); void nextBox.offsetWidth; nextBox.classList.add('flash');
      };
      wireSeg(form, 'data-type', v => { type = v; $('f-cost').value = DEFAULT_COST[v]; preview(); });
      ['f-km', 'f-date'].forEach(id => $(id).addEventListener('input', preview));
      preview();

      form.addEventListener('submit', async e => {
        e.preventDefault();
        const v = { type, km: Math.round(Number($('f-km').value)), date: $('f-date').value, cost: $('f-cost').value.trim(), notes: $('f-notes').value.trim() };
        const errors = Dom.validateService(v, car, new Date());
        showErrors(form, errors);
        if (Object.keys(errors).length) return;
        const btn = form.querySelector('.btn-save');

        if (ws) {
          busy(btn, true);
          try {
            await D.addService(car, v, { token: ws.code });
            if (!ctx.alive()) return;
            form.innerHTML = `<div class="success"><div class="success-check">${icon('check')}</div><h2 class="success-title">${t('as.wsSaved', { owner: esc(ws.ownerName) })}</h2>
              <button type="button" class="btn btn-primary btn-block" data-action="see-owner">${icon('phone')}${t('as.seeOwner', { owner: esc(firstName(ws.ownerName)) })}</button>
              <button type="button" class="btn btn-outline btn-block" data-go="workshopHome">${t('ws.todayT')}</button></div>`;
            form.querySelector('[data-action=see-owner]').addEventListener('click', () => {
              if (ctx.signInAs(ws.ownerId)) ctx.go('garage', {}, { reset: true });
            });
          } catch (f) {
            if (!ctx.alive()) return;
            busy(btn, false);
            if (f.key === 'err.kmLower') showErrors(form, { km: f }); else ctx.toast(errText(f));
          }
          return;
        }

        // Optimistic: the cache already holds the new record, so go back now and settle the result later.
        const pending = D.addService(car, v);
        ctx.back();
        pending.then(res => {
          if (res.queued) { ctx.toast(t('as.queued')); return; }
          ctx.toast(t('as.saved'), {
            action: t('st.undo'),
            onAction: async () => {
              try { await D.deleteService(car.id, res.data.service.id); ctx.toast(t('st.undone')); ctx.refreshIf('carDetails'); }
              catch (f) { ctx.toast(errText(f)); }
            }
          });
          ctx.refreshIf('carDetails');
        }, f => {
          ctx.toast(errText(f));
          ctx.refreshIf('carDetails');
        });
      });
      }
    }
  };

  Screens.qr = {
    auth: 'owner',
    render: () => `${appBar(t('qr.title'), { back: true })}<div class="scroll qr-wrap" data-region="body"><div class="qr-loading"><span class="spinner"></span><p>${t('qr.creating')}</p></div></div>`,
    mount(el, p, ctx) {
      const body = el.querySelector('[data-region=body]');
      const create = async () => {
        body.innerHTML = `<div class="qr-loading"><span class="spinner"></span><p>${t('qr.creating')}</p></div>`;
        try {
          const tok = await D.createToken(p.carId);
          if (!ctx.alive()) return;
          body.innerHTML = `<div class="qr-card"><div class="qr-code">${qrSvg(tok.code)}</div><p class="qr-proto small">${t('qr.proto')}</p></div>
            <p class="qr-body">${t('qr.body')}</p>
            <div class="qr-meta"><div class="qr-manual"><span class="label">${t('qr.manual')}</span><strong class="num" dir="ltr">${tok.code}</strong></div>
              <div class="qr-timer"><span class="label">${t('qr.expires')}</span><strong class="num" data-region="timer">10:00</strong></div></div>
            <div class="bar bar-static"><span data-region="tbar" style="--p:1"></span></div>
            <button type="button" class="btn btn-tonal btn-block qr-switch" data-action="as-ws">${icon('store')}${t('qr.continueWs')}</button>`;
          const timer = body.querySelector('[data-region=timer]'), tbar = body.querySelector('[data-region=tbar]');
          const tick = () => {
            const left = Math.max(0, tok.expiresAt - Date.now());
            const s = Math.ceil(left / 1000);
            timer.textContent = `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`;
            tbar.style.setProperty('--p', (left / 600000).toFixed(4));
            if (left <= 0) {
              ctx.clearTimers();
              body.innerHTML = `<div class="state state-empty">${icon('clock')}<p class="state-title">${t('qr.expired')}</p><button type="button" class="btn btn-primary" data-action="new">${t('qr.new')}</button></div>`;
            }
          };
          tick();
          ctx.interval(setInterval(tick, 1000));
          body.querySelector('[data-action=as-ws]').addEventListener('click', () => {
            if (ctx.signInAs('u-hamza')) ctx.go('workshopScan', { code: tok.code }, { reset: true });
          });
        } catch (f) {
          if (ctx.alive()) body.innerHTML = errorView(f);
        }
      };
      body.addEventListener('click', e => { if (e.target.closest('[data-action=new]')) create(); });
      ctx.onRetry(create);
      create();
    }
  };

  Screens.workshopHome = {
    auth: 'workshop',
    render: (p, ctx) => `${appBar(esc(ctx.user.workshopName || ctx.user.name), { actions: `<button type="button" class="icon-btn" data-go="profile" aria-label="${t('tab.profile')}">${icon('user')}</button>` })}
      <div class="scroll"><p class="ws-badge small">${icon('check')}${t('ws.verified')}</p>
      <button type="button" class="scan-cta ws-scan" data-go="workshopScan"><span class="scan-cta-ic">${icon('scan')}</span><span><strong>${t('ws.scan')}</strong><span class="small">${t('ws.point')}</span></span></button>
      <h2 class="section-title">${t('ws.todayT')}</h2><div class="ws-today" data-region="today">${skRows(1)}</div>
      <div class="section-head"><h2 class="section-title">${t('ws.customers')}</h2><div class="seg seg-sm" role="group">${segButtons([['soon', t('ws.custSoon')], ['all', t('ws.custAll')]], S.state.wsFilter || 'soon', 'data-filter')}</div></div>
      <div class="ws-customers" data-region="customers">${skRows(3)}</div></div>`,
    mount(el, p, ctx) {
      const today = el.querySelector('[data-region=today]');
      const customers = el.querySelector('[data-region=customers]');
      ctx.load('ws-today', '/workshop/records?date=today', st => {
        if (st.status === 'loading') return;
        if (st.status === 'error') { today.innerHTML = errorView(st.failure); return; }
        today.innerHTML = st.data.length
          ? `<ul class="plain-list">${st.data.map(s => `<li class="today-row">${icon(TYPE_ICON[s.type] || 'dots')}<span><strong>${t('svc.' + s.type)} · ${esc(s.carName)}</strong><span class="muted small">${esc(s.ownerName)} · <span class="num">${km(s.km)}</span> ${t('st.km')} · ${money(s.cost)}</span></span></li>`).join('')}</ul>`
          : `<p class="muted small">${t('ws.todayEmpty')}</p>`;
      });
      const loadCustomers = () => {
        const filter = S.state.wsFilter || 'soon';
        ctx.load(`ws-customers-${filter}`, `/workshop/customers${filter === 'soon' ? '?due=soon' : ''}`, st => {
          if (st.status === 'loading') { customers.innerHTML = skRows(3); return; }
          if (st.status === 'error') { customers.innerHTML = errorView(st.failure); return; }
          customers.innerHTML = st.data.length
            ? `<ul class="plain-list">${st.data.map(r => `<li class="cust-row"><span class="car-avatar sm">${icon('car')}</span>
                <span class="cust-main"><strong>${esc(r.carName)}</strong><span class="muted small">${esc(r.ownerName)} · ${t('ws.last', { date: fmtDate(r.lastVisit) })}</span>
                ${r.status ? `<span class="small txt-${r.status.level}">${t('g.nextOil')}: ${leftText(r.status)}</span>` : ''}</span>
                <span class="cust-side">${r.status ? pill(r.status.level) : ''}<button type="button" class="icon-btn sm" data-action="call" data-name="${esc(r.ownerName)}" aria-label="${t('ws.call')}">${icon('phone')}</button></span></li>`).join('')}</ul>`
            : `<p class="muted small">${t('ws.custEmpty')}</p>`;
        });
      };
      wireSeg(el, 'data-filter', f => { S.state.wsFilter = f; loadCustomers(); });
      el.addEventListener('click', e => {
        const c = e.target.closest('[data-action=call]');
        if (c) ctx.toast(t('ws.calling', { name: esc(c.dataset.name) }));
      });
      ctx.onRetry(() => ctx.refresh());
      loadCustomers();
    }
  };

  Screens.workshopScan = {
    auth: 'workshop',
    render: p => `${appBar(t('ws.scanTitle'), { back: true })}<div class="scroll">
      <div class="viewfinder" aria-hidden="true"><span class="vf-c tl"></span><span class="vf-c tr"></span><span class="vf-c bl"></span><span class="vf-c br"></span><span class="vf-line"></span><span class="vf-hint">${t('ws.point')}</span></div>
      <button type="button" class="btn btn-primary btn-block scan-sim" data-action="simulate">${icon('scan')}${t('ws.simulate')}</button>
      <form class="scan-manual" novalidate><label class="sr-only" for="f-code">${t('qr.manual')}</label><input class="input num" id="f-code" dir="ltr" autocomplete="off" placeholder="${t('ws.manualPh')}" value="${esc(p.code || '')}"><button type="submit" class="btn btn-outline">${t('ws.check')}</button></form>
      <div class="scan-result" data-region="result" aria-live="polite"></div></div>`,
    mount(el, p, ctx) {
      const result = el.querySelector('[data-region=result]');
      const vf = el.querySelector('.viewfinder');
      const redeem = async code => {
        if (!code) { result.innerHTML = `<div class="notice notice-error">${icon('alert')}<span>${t('err.noToken')}</span></div>`; return; }
        vf.classList.add('is-reading');
        result.innerHTML = `<div class="notice">${'<span class="spinner"></span>'}<span>${t('ws.checking')}</span></div>`;
        try {
          const res = await D.redeem(code);
          if (!ctx.alive()) return;
          S.wsSession = { car: res.car, ownerName: res.owner.name, ownerId: res.owner.id, code: res.code };
          const st = res.car.latest && res.car.latest.oil ? Dom.dueStatus(res.car.latest.oil, res.car, new Date(), ctx.lead()) : null;
          result.innerHTML = `<div class="scan-ok"><p class="scan-ok-head">${icon('check')}${t('ws.ok')}</p>
            <div class="scan-car"><span class="car-avatar">${icon('car')}</span><span class="car-name"><strong>${esc(carName(res.car))}</strong><span class="car-sub">${esc(res.car.year)} · <span class="plate" dir="ltr">${esc(res.car.plate)}</span></span></span></div>
            <p class="small"><span class="muted">${t('ws.owner')}:</span> ${esc(res.owner.name)} · ≈ <span class="num">${km(Dom.estimateKm(res.car, new Date()))}</span> ${t('st.km')}</p>
            ${st ? `<p class="small txt-${st.level}">${t('g.nextOil')}: ${leftText(st)}</p>` : ''}
            <button type="button" class="btn btn-primary btn-block" data-go="addService" data-ws="1">${icon('wrench')}${t('cd.addService')}</button></div>`;
        } catch (f) {
          if (ctx.alive()) result.innerHTML = `<div class="notice notice-error">${icon('alert')}<span>${esc(errText(f))}</span></div>`;
        } finally {
          vf.classList.remove('is-reading');
        }
      };
      el.querySelector('[data-action=simulate]').addEventListener('click', () => redeem(p.code || D.latestOpenToken()));
      el.querySelector('form').addEventListener('submit', e => { e.preventDefault(); redeem(el.querySelector('#f-code').value.trim().toUpperCase()); });
    }
  };

  Screens.reminders = {
    auth: 'owner',
    render: () => `${appBar(t('r.title'), { actions: `<button type="button" class="btn-chip" data-action="preview">${icon('bell')}${t('r.preview')}</button>` })}
      <div class="scroll"><p class="rem-note small">${icon('clock')}<span>${t('r.note')}</span></p><div data-region="list">${skRows(4)}</div></div>${tabBar('reminders')}`,
    mount(el, p, ctx) {
      const list = el.querySelector('[data-region=list]');
      let items = [];
      const titleOf = r => (r.kind === 'service' ? t('svc.' + r.type) : t(r.kind === 'insurance' ? 'r.ins' : 'r.reg'));
      const detailOf = r => (r.kind === 'service' ? leftText(r.st) : r.st.daysLeft < 0 ? t('r.expiredAgo', { d: -r.st.daysLeft }) : t('r.expiresIn', { d: r.st.daysLeft }));
      const draw = cars => {
        items = Dom.reminders(cars, new Date(), ctx.lead(), ctx.snoozed());
        if (!items.length) { list.innerHTML = emptyView('check', t('r.empty'), ''); return; }
        const groups = [['overdue', 'r.overdue'], ['soon', 'r.soon'], ['ok', 'r.upcoming']];
        list.innerHTML = groups.map(([level, key]) => {
          const g = items.filter(r => r.level === level);
          if (!g.length) return '';
          return `<section class="rem-group"><h2 class="section-title">${t(key)} <span class="count">${g.length}</span></h2><ul class="plain-list">${g.map(r => `
            <li class="rem-item rem-${level}"><span class="rem-ic">${icon(TYPE_ICON[r.type] || 'dots')}</span><div class="rem-main"><strong>${titleOf(r)}</strong><span class="small muted">${esc(carName(r.car))} · ${detailOf(r)}</span>
            ${level !== 'ok' ? `<div class="rem-actions"><button type="button" class="btn-chip" data-action="done" data-rid="${esc(r.id)}">${icon('check')}${t('r.done')}</button><button type="button" class="btn-chip ghost" data-action="snooze" data-rid="${esc(r.id)}">${t('r.snooze')}</button></div>` : ''}</div></li>`).join('')}</ul></section>`;
        }).join('');
      };
      ctx.load('cars', '/cars', st => {
        if (st.status === 'loading') return;
        if (st.status === 'error') { list.innerHTML = errorView(st.failure); return; }
        draw(st.data);
      });
      ctx.onRetry(() => ctx.refresh());
      el.addEventListener('click', async e => {
        const a = e.target.closest('[data-action]');
        if (!a) return;
        const r = items.find(x => x.id === a.dataset.rid);
        if (a.dataset.action === 'preview') {
          const top = items.find(x => x.level !== 'ok') || items[0];
          if (top) ctx.push({ title: titleOf(top), body: `${esc(carName(top.car))}: ${detailOf(top)}`, onTap: () => ctx.go('carDetails', { id: top.car.id }) });
        } else if (a.dataset.action === 'snooze' && r) {
          ctx.snooze(r.id, 7);
          ctx.toast(t('r.snoozed'));
          ctx.refresh();
        } else if (a.dataset.action === 'done' && r) {
          if (r.kind === 'service') ctx.go('addService', { carId: r.car.id, type: r.type });
          else {
            busy(a, true);
            try { const res = await D.renewDoc(r.car, r.kind); ctx.toast(t(res.queued ? 'as.queued' : 'cd.renewed', { date: fmtDate(res.until) })); if (ctx.alive()) ctx.refresh(); }
            catch (f) { if (ctx.alive()) { busy(a, false); ctx.toast(errText(f)); } }
          }
        }
      });
    }
  };

  Screens.reports = {
    auth: 'owner',
    render: () => `${appBar(t('rp.title'))}<div class="scroll"><div class="rep-filters"><div class="chips-row" data-region="cars"></div>
      <div class="seg seg-sm" role="group">${segButtons([[6, t('rp.6')], [12, t('rp.12')]], S.state.repMonths || 12, 'data-months')}</div></div>
      <div data-region="body"><div class="sk sk-hero"></div><div class="sk sk-chart"></div></div></div>${tabBar('reports')}`,
    mount(el, p, ctx) {
      const body = el.querySelector('[data-region=body]');
      const carsBox = el.querySelector('[data-region=cars]');
      const cars = D.peek('cars') || [];
      if (S.state.repCar && S.state.repCar !== 'all' && !cars.some(c => c.id === S.state.repCar)) S.state.repCar = 'all';
      carsBox.innerHTML = segButtons([['all', t('rp.all')]].concat(cars.map(c => [c.id, esc(c.model)])), S.state.repCar || 'all', 'data-car');
      carsBox.querySelectorAll('[data-car]').forEach(b => b.classList.add('choice'));
      const draw = r => {
        if (!r.count) { body.innerHTML = emptyView('chart', t('rp.empty'), ''); return; }
        const max = Math.max(...r.months.map(m => m.total), 1);
        const peak = r.months.reduce((a, b) => (b.total > a.total ? b : a));
        const catMax = r.cats[0].total;
        body.innerHTML = `<div class="rep-summary">
            <div class="stat"><span class="label">${t('rp.total')}</span><strong class="num">${money(r.total)}</strong></div>
            <div class="stat"><span class="label">${t('rp.count')}</span><strong class="num">${r.count}</strong></div>
            <div class="stat"><span class="label">${t('rp.perKm')}</span><strong class="num">${r.perKm != null ? r.perKm.toFixed(2) + ' ' + t('st.lyd') : '–'}</strong></div></div>
          <section class="rep-chart"><div class="chart-head"><h2 class="section-title">${t('rp.monthly')}</h2><span class="small muted">${t('rp.peak', { month: monthLong(peak.key), amount: money(peak.total) })}</span></div>
            <div class="chart" style="--n:${r.months.length}" dir="ltr">${r.months.map((m, i) => `<div class="col" title="${monthLong(m.key)}: ${money(m.total)}"><span class="barv${m.total ? '' : ' is-zero'}${m.key === peak.key ? ' is-peak' : ''}" style="--h:${(m.total / max).toFixed(3)};--i:${i}"></span></div>`).join('')}</div>
            <div class="chart-labels" style="--n:${r.months.length}" dir="ltr">${r.months.map((m, i) => `<span>${i % (r.months.length > 6 ? 2 : 1) === 0 ? monthShort(m.key) : ''}</span>`).join('')}</div></section>
          <section class="rep-cats"><h2 class="section-title">${t('rp.byCat')}</h2><ul class="plain-list">${r.cats.map(c => `<li class="cat-row">${icon(TYPE_ICON[c.type] || 'dots')}<span class="cat-main"><span class="cat-top"><span>${t('svc.' + c.type)}</span><span class="num">${money(c.total)}</span></span><span class="bar bar-cat"><span style="--p:${(c.total / catMax).toFixed(3)}"></span></span></span></li>`).join('')}</ul></section>
          <button type="button" class="btn btn-outline btn-block rep-export" data-action="export">${icon('download')}${t('rp.export')}</button>`;
      };
      const load = () => {
        const months = S.state.repMonths || 12, car = S.state.repCar || 'all';
        ctx.load(`report:${car}:${months}`, `/reports?car=${encodeURIComponent(car)}&months=${months}`, st => {
          if (st.status === 'loading') { body.innerHTML = '<div class="sk sk-hero"></div><div class="sk sk-chart"></div>'; return; }
          if (st.status === 'error') { body.innerHTML = errorView(st.failure); return; }
          draw(st.data);
        });
      };
      wireSeg(el, 'data-months', m => { S.state.repMonths = Number(m); load(); });
      wireSeg(el, 'data-car', c => { S.state.repCar = c; load(); });
      el.addEventListener('click', e => {
        const b = e.target.closest('[data-action=export]');
        if (!b) return;
        busy(b, true);
        ctx.timer(setTimeout(() => { busy(b, false); ctx.toast(t('rp.exported')); }, 1300));
      });
      ctx.onRetry(load);
      load();
    }
  };

  Screens.profile = {
    auth: 'any',
    render(p, ctx) {
      const u = ctx.user, s = u.settings, isWs = u.role === 'workshop';
      const initials = String(u.name || '?').split(' ').map(w => w[0]).slice(0, 2).join('').toUpperCase();
      const toggle = (key, label) => `<div class="pf-row"><span>${label}</span><button type="button" class="switch" role="switch" aria-checked="${s.notify[key]}" data-action="toggle" data-key="${key}" aria-label="${label}"></button></div>`;
      return `${appBar(t('pf.title'), { back: isWs })}<div class="scroll">
        <section class="pf-head"><span class="avatar">${esc(initials)}</span><span class="pf-id"><strong>${esc(u.name)}</strong><span class="muted small" dir="ltr">${esc(u.email)}</span></span><span class="pill pill-ok">${t(isWs ? 'pf.roleWs' : 'pf.roleOwner')}</span></section>
        <section class="pf-group"><h2 class="section-title">${t('pf.prefs')}</h2>
          <div class="pf-row pf-lang"><span>${icon('globe')}${t('pf.language')}</span><div class="seg seg-sm" role="group">${segButtons([['ar', 'عربي'], ['en', 'English']], S.state.lang, 'data-lang-pick')}</div></div>
          <div class="pf-row pf-theme"><span>${icon('moon')}${t('pf.theme')}</span><div class="seg seg-sm" role="group">${segButtons([['auto', t('theme.auto')], ['light', t('theme.light')], ['dark', t('theme.dark')]], S.state.theme, 'data-theme-pick')}</div></div>
          <div class="pf-row pf-lead stack"><span>${icon('bell')}${t('pf.lead')}</span><div class="pf-lead-ctrls">
            <div class="seg seg-sm" role="group">${segButtons([[300, '300 ' + t('st.km')], [500, '500 ' + t('st.km')], [1000, '1,000 ' + t('st.km')]], s.leadKm, 'data-lead-km')}</div>
            <div class="seg seg-sm" role="group">${segButtons([[3, t('pf.leadDays', { n: 3 })], [7, t('pf.leadDays', { n: 7 })], [14, t('pf.leadDays', { n: 14 })]], s.leadDays, 'data-lead-days')}</div></div></div></section>
        <section class="pf-group pf-notif"><h2 class="section-title">${t('pf.notif')}</h2>${toggle('service', t('pf.nService'))}${toggle('insurance', t('pf.nIns'))}${toggle('registration', t('pf.nReg'))}${toggle('odometer', t('pf.nOdo'))}</section>
        <section class="pf-group pf-privacy"><h2 class="section-title">${t('pf.privacy')}</h2>
          <button type="button" class="pf-link" data-action="export">${icon('download')}${t('pf.export')}</button>
          <button type="button" class="pf-link danger" data-action="delete">${icon('trash')}${t('pf.delete')}</button>
          <button type="button" class="pf-link" data-action="signout">${icon('logout')}${t('pf.signout')}</button></section>
      </div>${isWs ? '' : tabBar('profile')}`;
    },
    mount(el, p, ctx) {
      const save = async patch => {
        try { await D.saveSettings(patch); ctx.toast(t('pf.saved')); }
        catch (f) { ctx.toast(errText(f)); ctx.refresh(); }
      };
      wireSeg(el, 'data-lang-pick', l => ctx.setLang(l));
      wireSeg(el, 'data-theme-pick', th => ctx.setTheme(th));
      wireSeg(el, 'data-lead-km', v => save({ leadKm: Number(v) }));
      wireSeg(el, 'data-lead-days', v => save({ leadDays: Number(v) }));
      el.addEventListener('click', async e => {
        const a = e.target.closest('[data-action]');
        if (!a) return;
        const act = a.dataset.action;
        if (act === 'toggle') {
          const on = a.getAttribute('aria-checked') !== 'true';
          a.setAttribute('aria-checked', String(on));
          save({ notify: { [a.dataset.key]: on } });
        } else if (act === 'export') {
          busy(a, true);
          try {
            const data = await D.exportData();
            if (!ctx.alive()) return;
            busy(a, false);
            ctx.sheet(`<h2 class="sheet-title">${t('pf.exportT')}</h2><pre class="json" dir="ltr">${esc(JSON.stringify(data, null, 2))}</pre><button type="button" class="btn btn-outline btn-block" data-close>${t('st.close')}</button>`);
          } catch (f) { if (ctx.alive()) { busy(a, false); ctx.toast(errText(f)); } }
        } else if (act === 'delete') {
          const sh = ctx.sheet(`<h2 class="sheet-title">${t('pf.delete')}</h2><p>${t('pf.deleteQ')}</p><div class="sheet-actions"><button type="button" class="btn btn-outline" data-close>${t('st.cancel')}</button><button type="button" class="btn btn-danger" data-action="confirm-delete">${t('pf.deleteYes')}</button></div>`);
          sh.el.querySelector('[data-action=confirm-delete]').addEventListener('click', async ev => {
            busy(ev.currentTarget, true);
            try { await D.deleteAccount(); sh.close(); ctx.toast(t('pf.deleted')); ctx.go('auth', {}, { reset: true }); }
            catch (f) { busy(ev.currentTarget, false); ctx.toast(errText(f)); }
          });
        } else if (act === 'signout') {
          D.signOut();
          ctx.go('auth', {}, { reset: true });
        }
      });
    }
  };

  S.Screens = Screens;
  S.UI = { icon, esc, t };
})(window.Sayarti);
