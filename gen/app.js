// search, sortable tables, planet filter
(() => {
  let index = null;
  const load = () => index ? Promise.resolve(index) : fetch('/search.json').then(r => r.json()).then(j => (index = j));
  const q = document.getElementById('q'), box = document.getElementById('results'), big = document.getElementById('bigq');
  let sel = 0, hits = [];
  const norm = s => s.toLowerCase().replace(/[\s_-]+/g, '');
  function score(e, t) {
    const n = norm(e.n), i = norm(e.i);
    let s = n === t || i === t ? 100 : n.startsWith(t) ? 80 : i.startsWith(t) ? 70 : n.includes(t) ? 50 : i.includes(t) ? 40 : 0;
    if (!s) { // subsequence fuzzy
      let k = 0; for (const c of n) if (c === t[k]) k++;
      if (k === t.length) s = 15;
    }
    return s ? s - e.h * 30 - n.length * 0.1 : 0;
  }
  function render() {
    box.innerHTML = hits.map((e, k) => `<a href="${e.u}" class="${k === sel ? 'sel' : ''} ${e.h ? 'hid' : ''}">${e.ic ? `<img src="${e.ic}" alt="">` : '<span style="width:24px"></span>'}<span>${e.n.replace(/[&<>]/g, '')}</span><span class="t">${e.t}</span></a>`).join('');
    box.classList.toggle('open', hits.length > 0);
  }
  async function search(v) {
    const t = norm(v);
    if (!t) { hits = []; return render(); }
    const idx = await load();
    hits = idx.map(e => [score(e, t), e]).filter(x => x[0] > 0).sort((a, b) => b[0] - a[0]).slice(0, 14).map(x => x[1]);
    sel = 0; render();
  }
  function keys(ev) {
    if (ev.key === 'ArrowDown') { sel = Math.min(sel + 1, hits.length - 1); render(); ev.preventDefault(); }
    else if (ev.key === 'ArrowUp') { sel = Math.max(sel - 1, 0); render(); ev.preventDefault(); }
    else if (ev.key === 'Enter' && hits[sel]) location.href = hits[sel].u;
    else if (ev.key === 'Escape') { hits = []; render(); ev.target.blur(); }
  }
  q.addEventListener('input', () => search(q.value));
  q.addEventListener('keydown', keys);
  q.addEventListener('focus', load);
  if (big) { big.addEventListener('input', () => { q.value = big.value; search(big.value); }); big.addEventListener('keydown', keys); }
  document.addEventListener('click', ev => { if (!ev.target.closest('.search') && ev.target !== big) box.classList.remove('open'); });
  document.addEventListener('keydown', ev => { if (ev.key === '/' && !/INPUT|TEXTAREA/.test(document.activeElement.tagName)) { ev.preventDefault(); q.focus(); } });

  for (const table of document.querySelectorAll('table.sortable')) {
    table.querySelectorAll('th').forEach((th, col) => th.addEventListener('click', () => {
      const num = th.hasAttribute('data-num');
      const dir = th.classList.contains('asc') ? -1 : 1;
      table.querySelectorAll('th').forEach(h => h.classList.remove('asc', 'desc'));
      table.querySelectorAll('.da.on').forEach(d => d.classList.remove('on'));
      delete table.dataset.ammo;
      th.classList.add(dir === 1 ? 'asc' : 'desc');
      const body = table.tBodies[0];
      const rows = [...body.rows];
      const val = r => { const c = r.cells[col]; if (num) { const v = c.dataset.v; return v === '' ? -Infinity : +v; } return c.textContent.trim().toLowerCase(); };
      rows.sort((a, b) => { const x = val(a), y = val(b); return (x > y ? 1 : x < y ? -1 : 0) * dir; });
      rows.forEach(r => body.appendChild(r));
    }));
  }
  // turret table: click an ammo chip to sort by damage per item or DPS with that ammo (again to flip)
  for (const table of document.querySelectorAll('table.sortable')) {
    const sortAmmo = key => {
      const desc = table.dataset.ammo !== key || table.dataset.ammoDir !== 'desc';
      table.dataset.ammo = key; table.dataset.ammoDir = desc ? 'desc' : 'asc';
      const th = table.querySelector(`.da[data-ammo="${key}"]`)?.closest('td').cellIndex;
      table.querySelectorAll('th').forEach((h, i) => { h.classList.remove('asc', 'desc'); if (i === th) h.classList.add(desc ? 'desc' : 'asc'); });
      table.querySelectorAll('.da').forEach(d => d.classList.toggle('on', d.dataset.ammo === key));
      const body = table.tBodies[0], rows = [...body.rows];
      const v = r => { const d = r.querySelector(`.da[data-ammo="${key}"]`); return d ? +(d.dataset.dmg ?? d.dataset.dps) : null; };
      rows.sort((a, b) => { const x = v(a), y = v(b); if (x === null || y === null) return (x === null) - (y === null); return desc ? y - x : x - y; });
      rows.forEach(r => body.appendChild(r));
    };
    table.addEventListener('click', ev => { const d = ev.target.closest('.da[data-ammo]'); if (d) sortAmmo(d.dataset.ammo); });
    table.addEventListener('keydown', ev => { const d = ev.target.closest('.da[data-ammo]'); if (d && (ev.key === 'Enter' || ev.key === ' ')) { ev.preventDefault(); sortAmmo(d.dataset.ammo); } });
  }
  // turret table: coolant and overdrive buttons rescale fire rate and DPS
  for (const bar of document.querySelectorAll('.tboost')) {
    const table = bar.nextElementSibling;
    if (!table?.matches('table.turrets')) continue;
    const fmt = (n, d = 2) => Math.abs(n) >= 1000 ? n.toLocaleString('en-US', { maximumFractionDigits: 0 }) : String(+n.toFixed(d));
    const rows = [...table.tBodies[0].rows].map(r => ({ r, b: JSON.parse(r.dataset.boost || '{}'), fr: r.querySelector('.tfr'), best: r.querySelector('.tbest'), da: [...r.querySelectorAll('.da[data-base]')] }));
    for (const x of rows) { x.fr0 = x.fr?.dataset.v === '' ? null : +x.fr?.dataset.v; x.best0 = x.best?.dataset.v === '' ? null : +x.best?.dataset.v; }
    let st = { cool: '', od: 1 };
    try { st = { ...st, ...JSON.parse(localStorage.getItem('turretBoost') || '{}') }; } catch {}
    const setCell = (td, v, d) => { if (!td || v === null || isNaN(v)) return; td.dataset.v = v; td.textContent = fmt(v, d); };
    const apply = () => {
      bar.querySelectorAll('[data-cool]').forEach(b => b.classList.toggle('on', b.dataset.cool === st.cool));
      bar.querySelectorAll('[data-od]').forEach(b => b.classList.toggle('on', +b.dataset.od === st.od));
      for (const x of rows) {
        if (x.b.laser) {
          // meltdown: its chips are already per coolant; pick the matching one for best DPS
          const pick = st.cool && x.da.find(d => d.dataset.ammo === st.cool);
          setCell(x.best, pick ? +pick.dataset.base : x.best0);
          continue;
        }
        const liq = st.cool && (x.b.cool?.[st.cool] !== undefined ? st.cool : x.b.cool?.water !== undefined ? 'water' : '');
        const m = (1 + (liq ? x.b.cool[liq] : 0)) * (x.b.od ? st.od : 1);
        const why = [liq && `${liq === 'cryofluid' ? 'cryofluid' : 'water'} cooled`, x.b.od && st.od > 1 && `${st.od}× overdrive`].filter(Boolean).join(', ');
        x.r.title = why ? `${fmt(m)}× fire rate (${why})` : '';
        if (x.fr0 !== null) setCell(x.fr, x.fr0 * m);
        if (x.best0 !== null) setCell(x.best, x.best0 * m);
        for (const d of x.da) {
          const v = +d.dataset.base * m;
          d.dataset.dps = v; d.querySelector('b').textContent = fmt(v, 0);
          d.title = d.title.replace(/: [\d,.]+ damage\/s/, `: ${fmt(v, 0)} damage/s`);
        }
      }
      // keep the current order key, now with the new numbers
      const th = table.querySelector('th.asc, th.desc');
      if (table.dataset.ammo) { const k = table.dataset.ammo; table.dataset.ammoDir = table.dataset.ammoDir === 'desc' ? 'asc' : 'desc'; table.querySelector(`.da[data-ammo="${k}"]`)?.click(); }
      else if (th) { th.classList.toggle('asc'); th.classList.toggle('desc'); th.click(); }
    };
    bar.addEventListener('click', ev => {
      const b = ev.target.closest('button'); if (!b) return;
      if ('cool' in b.dataset) st.cool = b.dataset.cool; else st.od = +b.dataset.od;
      localStorage.setItem('turretBoost', JSON.stringify(st)); apply();
    });
    apply();
  }
  for (const f of document.querySelectorAll('.filter')) {
    const saved = localStorage.getItem('planet') ?? '';
    const apply = p => {
      f.querySelectorAll('button').forEach(b => b.classList.toggle('on', b.dataset.p === p));
      document.querySelectorAll('[data-planets]').forEach(el => el.classList.toggle('hidden-row', !!p && el.dataset.planets && !el.dataset.planets.split(' ').includes(p)));
      localStorage.setItem('planet', p);
    };
    f.querySelectorAll('button').forEach(b => b.addEventListener('click', () => apply(b.dataset.p)));
    apply(saved);
  }
  // sector tree: highlight prerequisites on hover
  for (const tree of document.querySelectorAll('.stree')) {
    const cards = new Map([...tree.querySelectorAll('.scard')].map(c => [c.dataset.name, c]));
    const chain = (name, acc = new Set()) => { const c = cards.get(name); if (!c || acc.has(name)) return acc; acc.add(name); for (const r of c.dataset.req.split(' ').filter(Boolean)) chain(r, acc); return acc; };
    for (const c of cards.values()) {
      c.addEventListener('mouseenter', () => {
        const need = chain(c.dataset.name);
        tree.classList.add('hovering');
        for (const [n, o] of cards) { o.classList.toggle('req', need.has(n) && o !== c); o.classList.toggle('dim', !need.has(n)); }
        tree.querySelectorAll('.xlinks path').forEach(p => p.classList.toggle('hl', p.dataset.to === c.dataset.name));
      });
      c.addEventListener('mouseleave', () => { tree.classList.remove('hovering'); for (const o of cards.values()) o.classList.remove('req', 'dim'); tree.querySelectorAll('.xlinks path').forEach(p => p.classList.remove('hl')); });
    }
  }
})();
