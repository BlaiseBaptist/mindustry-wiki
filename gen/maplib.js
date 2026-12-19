// Map library (/map-library/): upload a .msav map, list everyone's maps, and open one with the same
// interactive map and drill planner as sector pages (map.js). The server (serve.py, /api/maps) loads
// each upload with the game and keeps the files; this browser keeps delete tokens for what it added.
(() => {
  const app = document.getElementById('ml');
  if (!app) return;
  const $ = id => document.getElementById(id);
  const TOK_KEY = 'mapLibTokens';
  const tokens = () => { try { return JSON.parse(localStorage.getItem(TOK_KEY) ?? '{}'); } catch { return {}; } };
  const setToken = (id, t) => { try { const m = tokens(); if (t) m[id] = t; else delete m[id]; localStorage.setItem(TOK_KEY, JSON.stringify(m)); } catch {} };
  const el = (tag, props = {}, ...kids) => { const e = Object.assign(document.createElement(tag), props); e.append(...kids.filter(k => k != null && k !== false)); return e; };
  const json = url => fetch(url).then(r => r.ok ? r.json() : Promise.reject(new Error(r.status)));
  const PLANETS = { serpulo: 'Serpulo', erekir: 'Erekir' };

  const sessionP = json('/api/session').catch(() => ({ admin: false }));
  const namesP = json(app.dataset.drills).catch(() => ({ items: {}, liquids: {} }));
  let maps = [];

  // ---- one map, opened at ?id=<id> ----
  // Resource toggles, most tiles first; floor and wall ore of an item share one, as on sector pages.
  function resources(m, names) {
    const res = new Map();
    for (const [obj, type] of [[m.ores, 'item'], [m.wallOres, 'item'], [m.liquids, 'liquid']]) for (const [k, n] of Object.entries(obj ?? {})) {
      const key = `${type}:${k}`;
      res.set(key, { type, k, n: (res.get(key)?.n ?? 0) + n });
    }
    return [...res].sort((a, b) => b[1].n - a[1].n).map(([key, { type, k, n }]) => {
      const e = (type === 'item' ? names.items : names.liquids)[k];
      const b = el('button', { type: 'button', title: `${n.toLocaleString()} tiles` },
        e?.icon ? el('img', { src: e.icon, alt: '' }) : null, e?.name ?? k);
      b.dataset.res = key; b.setAttribute('aria-pressed', 'false');
      return b;
    });
  }

  async function show(id) {
    const view = $('ml-view');
    let m;
    try { m = await json(`/api/maps/${encodeURIComponent(id)}`); } catch {
      view.hidden = false;
      view.replaceChildren(el('p', { className: 'ml-status bad', textContent: 'That map is no longer in the library.' }));
      return;
    }
    const names = await namesP, base = `/api/maps/${m.id}/map`;
    document.title = `${m.name} · Map library · Mindustry Wiki`;
    const crumb = document.querySelector('.crumbs');
    if (crumb) crumb.replaceChildren(el('a', { href: '/', textContent: 'Home' }), ' › ', el('a', { href: '/map-library/', textContent: 'Map library' }), ' › ', el('span', { textContent: m.name }));

    const fig = el('figure', { className: 'sector-map' });
    Object.assign(fig.dataset, { map: base, blocks: app.dataset.blocks, label: m.name, planet: m.planet, drills: app.dataset.drills, encoder: app.dataset.encoder });
    const stage = el('div', { className: 'smap-stage' },
      el('a', { className: 'sector-map-link', href: base + '.png' }, el('img', { src: base + '.png', alt: `Map of ${m.name}`, width: m.w, height: m.h })));
    stage.firstChild.setAttribute('aria-label', `Open full-size map of ${m.name}`);
    const res = el('div', { className: 'smap-res' }, el('span', { className: 'muted', textContent: 'Highlight' }), ...resources(m, names));
    res.setAttribute('role', 'group'); res.setAttribute('aria-label', 'Highlight resources');
    const legend = el('ul', { className: 'sector-map-legend' });
    legend.innerHTML = '<li><span class="map-marker" aria-hidden="true"></span>Player core</li><li><span class="map-marker enemy" aria-hidden="true"></span>Enemy core</li><li><span class="map-marker spawn" aria-hidden="true">×</span>Enemy drop zone</li>';
    fig.append(stage, el('figcaption', {},
      el('div', { className: 'sector-map-caption' }, el('span', { textContent: `${m.w} × ${m.h} tiles` }),
        el('span', { className: 'smap-hint', textContent: 'Drag to pan · pinch or Ctrl/⌘ + scroll to zoom · hover or tap a tile to inspect it · click an ore patch to plan drills for it' }),
        el('a', { className: 'smap-full', href: base + '.png', textContent: 'Open full-size image ↗' })),
      res, legend));

    const mine = tokens()[m.id], { admin } = await sessionP;
    const actions = el('div', { className: 'bp-actions' },
      el('a', { href: base + '.msav', download: '', textContent: 'Download .msav' }));
    if (mine || admin) {
      const del = el('button', { type: 'button', textContent: 'Remove from the library', title: mine ? 'You shared this one' : 'Admin' });
      del.onclick = () => remove(m, () => { location.href = '/map-library/'; });
      actions.append(del);
    }
    const mode = [m.pvp && 'PvP', m.attack && 'attack', m.waves && 'waves'].filter(Boolean).join(' · ');
    const meta = el('div', { className: 'meta' }, el('span', { className: `badge p-${m.planet}`, textContent: PLANETS[m.planet] ?? m.planet }),
      m.author ? ` by ${m.author}` : '', mode ? ` · ${mode}` : '');
    view.replaceChildren(el('h2', { textContent: m.name }), meta, m.description ? el('p', { className: 'ml-desc', textContent: m.description }) : null, actions, fig);
    view.hidden = false;
    $('ml-add').querySelector('h2').textContent = 'Add another map';
    window.SectorMaps?.mount(fig);
  }

  async function remove(m, done) {
    if (!confirm(`Remove "${m.name}" from the library for everyone?`)) return;
    const r = await fetch(`/api/maps/${m.id}`, { method: 'DELETE', headers: { 'X-Delete-Token': tokens()[m.id] ?? '' } }).catch(() => null);
    if (r?.ok) { setToken(m.id, null); done(); }
    else alert((await r?.json().catch(() => null))?.error ?? 'Could not remove it.');
  }

  // ---- the list ----
  function render() {
    const q = $('ml-q').value.trim().toLowerCase(), box = $('ml-list'), names = render.names ?? { items: {}, liquids: {} };
    const list = maps.filter(m => !q || `${m.name} ${m.author}`.toLowerCase().includes(q));
    box.replaceChildren(...list.map(m => {
      const icons = Object.entries({ ...m.ores, ...m.wallOres }).sort((a, b) => b[1] - a[1]).map(([k]) => names.items[k]).filter(Boolean)
        .concat(Object.keys(m.liquids ?? {}).map(k => names.liquids[k]).filter(Boolean))
        .map(e => el('img', { src: e.icon, alt: e.name, title: e.name }));
      const a = el('a', { className: 'ml-card', href: `?id=${m.id}` },
        el('span', { className: 'ml-thumb' }, el('img', { src: `/api/maps/${m.id}/map.png`, alt: '', loading: 'lazy' })),
        el('b', { textContent: m.name }),
        el('span', { className: 'muted small', textContent: [m.author && `by ${m.author}`, `${m.w}×${m.h}`].filter(Boolean).join(' · ') }),
        el('span', { className: 'ml-res' }, el('span', { className: `badge p-${m.planet}`, textContent: PLANETS[m.planet] ?? m.planet }), ...icons));
      a.dataset.planets = m.planet;
      return a;
    }));
    $('ml-empty').hidden = maps.length > 0;
    // the planet filter (app.js) remembers its choice; apply it to the cards just drawn
    const p = localStorage.getItem('planet') ?? '';
    for (const c of box.children) c.classList.toggle('hidden-row', !!p && c.dataset.planets !== p);
  }
  async function refresh() {
    try { maps = await json('/api/maps'); } catch { maps = []; $('ml-status').textContent = 'Could not load the map library.'; }
    render.names = await namesP;
    render();
  }
  $('ml-q').addEventListener('input', render);

  // ---- upload ----
  async function upload(file) {
    const status = $('ml-status');
    status.classList.remove('bad');
    if (!file) return;
    if (!/\.msav$/i.test(file.name)) { status.classList.add('bad'); status.textContent = 'Pick a .msav map file.'; return; }
    if (file.size > 8 << 20) { status.classList.add('bad'); status.textContent = 'Maps can be up to 8 MB.'; return; }
    status.textContent = `Loading ${file.name} in the game… (a few seconds)`;
    const r = await fetch('/api/maps', { method: 'POST', headers: { 'Content-Type': 'application/octet-stream' }, body: file }).catch(() => null);
    const res = await r?.json().catch(() => null);
    if (!r?.ok || !res?.id) { status.classList.add('bad'); status.textContent = res?.error ?? 'Upload failed. Try again.'; return; }
    if (res.token) setToken(res.id, res.token);
    location.href = `?id=${res.id}`;
  }
  $('ml-file').onchange = e => upload(e.target.files[0]);
  document.addEventListener('dragover', e => { if (e.dataTransfer?.types.includes('Files')) { e.preventDefault(); app.classList.add('drag'); } });
  document.addEventListener('dragleave', e => { if (!e.relatedTarget) app.classList.remove('drag'); });
  document.addEventListener('drop', e => { if (!e.dataTransfer?.files.length) return; e.preventDefault(); app.classList.remove('drag'); upload(e.dataTransfer.files[0]); });

  const id = new URLSearchParams(location.search).get('id');
  if (id) show(id);
  refresh();
})();
