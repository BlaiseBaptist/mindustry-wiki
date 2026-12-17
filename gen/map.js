// Interactive sector maps: pan, zoom, inspect tiles and highlight resources.
// The static PNG stays in place until the tile data loads, and remains the no-JS fallback.
(() => {
  const MAX_ZOOM = 40; // screen px per tile
  const TEAM = { player: ['#ffd45a', 'Your'], derelict: ['#9a9aa6', 'Derelict'], enemy: ['#ff6262', 'Enemy'] };

  async function load(base) {
    const [meta, res] = await Promise.all([
      fetch(base + '.json').then(r => r.ok ? r.json() : Promise.reject(r.status)),
      fetch(base + '.tiles').then(r => r.ok ? r : Promise.reject(r.status))
    ]);
    const bytes = new DataView(await new Response(res.body.pipeThrough(new DecompressionStream('deflate'))).arrayBuffer());
    const grid = new Uint16Array(meta.w * meta.h);
    for (let i = 0; i < grid.length; i++) grid[i] = bytes.getUint16(i * 2, true);
    return { meta, grid };
  }

  function setup(fig, { meta, grid }) {
    const { w, h, kinds, names } = meta;
    const stage = fig.querySelector('.smap-stage');
    const teamOf = t => t === meta.player ? 'player' : t === 'derelict' ? 'derelict' : 'enemy';

    // Terrain bitmaps: the plain minimap, and a copy redrawn whenever the highlight changes.
    const base = new ImageData(w, h);
    const rgb = kinds.map(k => k[4]);
    for (let i = 0; i < grid.length; i++) {
      const c = rgb[grid[i]], o = i * 4;
      base.data[o] = c >> 16 & 255; base.data[o + 1] = c >> 8 & 255; base.data[o + 2] = c & 255; base.data[o + 3] = 255;
    }
    const layer = () => { const c = document.createElement('canvas'); c.width = w; c.height = h; return c; };
    // terrain: shown map (dimmed while highlighting); glow: soft halo around matches; hits: matched tiles on top
    const terrain = layer(), glow = layer(), hits = layer();
    const tctx = terrain.getContext('2d'), gctx = glow.getContext('2d'), hctx = hits.getContext('2d');
    const PALETTE = [[255, 211, 127], [94, 224, 255], [255, 122, 217], [141, 255, 122], [255, 154, 90], [180, 155, 255]];
    const selected = new Map(); // resource key → palette colour
    const kindRes = kinds.map(k => k[5] ? k[5].split(' ') : []);
    function paintTerrain() {
      if (!selected.size) return tctx.putImageData(base, 0, 0);
      const dim = new ImageData(w, h), hit = new ImageData(w, h), halo = new ImageData(w, h);
      const s = base.data, d = dim.data, t = hit.data, g = halo.data, R = 2;
      const colourOf = kindRes.map(rs => { for (const r of rs) if (selected.has(r)) return selected.get(r); return null; });
      for (let i = 0; i < grid.length; i++) {
        const o = i * 4, l = (s[o] * .3 + s[o + 1] * .59 + s[o + 2] * .11) * .32 + 10;
        d[o] = d[o + 1] = l; d[o + 2] = l + 4; d[o + 3] = 255;
        const c = colourOf[grid[i]];
        if (!c) continue;
        t[o] = s[o]; t[o + 1] = s[o + 1]; t[o + 2] = s[o + 2]; t[o + 3] = 255;
        const x = i % w, y = (i - x) / w;
        for (let yy = Math.max(0, y - R); yy <= Math.min(h - 1, y + R); yy++) for (let xx = Math.max(0, x - R); xx <= Math.min(w - 1, x + R); xx++) {
          const q = (yy * w + xx) * 4;
          g[q] = c[0]; g[q + 1] = c[1]; g[q + 2] = c[2]; g[q + 3] = 255;
        }
      }
      tctx.putImageData(dim, 0, 0); hctx.putImageData(hit, 0, 0); gctx.putImageData(halo, 0, 0);
    }
    paintTerrain();

    // Viewer DOM
    stage.textContent = '';
    stage.classList.add('live');
    const view = document.createElement('div');
    view.className = 'smap-view';
    view.style.aspectRatio = `${w} / ${h}`;
    const canvas = document.createElement('canvas');
    canvas.tabIndex = 0;
    canvas.setAttribute('role', 'img');
    canvas.setAttribute('aria-label', `Interactive map of ${fig.dataset.label}. Arrow keys pan, plus and minus zoom, 0 resets.`);
    const tip = document.createElement('div');
    tip.className = 'smap-tip'; tip.hidden = true;
    const hint = document.createElement('div');
    hint.className = 'smap-toast'; hint.hidden = true;
    const tools = document.createElement('div');
    tools.className = 'smap-tools';
    const btn = (label, title, fn) => { const b = document.createElement('button'); b.type = 'button'; b.textContent = label; b.title = title; b.setAttribute('aria-label', title); b.addEventListener('click', fn); tools.append(b); return b; };
    btn('+', 'Zoom in', () => zoomAt(cw / 2, ch / 2, 2));
    btn('−', 'Zoom out', () => zoomAt(cw / 2, ch / 2, .5));
    btn('⤢', 'Fit map', () => fit());
    const fullBtn = btn('⛶', 'Full-size map', () => setExpanded(!fig.classList.contains('expanded')));
    view.append(canvas, tip, hint, tools);
    stage.append(view);
    const ctx = canvas.getContext('2d');

    // View state: s = CSS px per tile, (ox, oy) = CSS position of the map's top-left corner.
    let cw = 0, ch = 0, dpr = 1, s = 1, ox = 0, oy = 0, fitted = true, hover = null, raf = 0;
    const minZoom = () => Math.min(cw / w, ch / h) * .75;
    function fit() { s = Math.min(cw / w, ch / h); ox = (cw - w * s) / 2; oy = (ch - h * s) / 2; fitted = true; draw(); }
    function clamp() {
      // keep at least a third of the view covered by the map
      const mx = Math.min(cw, w * s) / 3, my = Math.min(ch, h * s) / 3;
      ox = Math.min(cw - mx, Math.max(mx - w * s, ox));
      oy = Math.min(ch - my, Math.max(my - h * s, oy));
    }
    function zoomAt(px, py, f) {
      const ns = Math.min(MAX_ZOOM, Math.max(minZoom(), s * f));
      ox = px - (px - ox) * ns / s; oy = py - (py - oy) * ns / s; s = ns; fitted = false;
      clamp(); draw();
    }
    function resize() {
      const r = view.getBoundingClientRect();
      const ncw = r.width, nch = r.height;
      if (!ncw || !nch) return;
      const cx = (cw / 2 - ox) / s, cy = (ch / 2 - oy) / s;
      cw = ncw; ch = nch; dpr = window.devicePixelRatio || 1;
      canvas.width = Math.round(cw * dpr); canvas.height = Math.round(ch * dpr);
      if (fitted) return fit();
      ox = cw / 2 - cx * s; oy = ch / 2 - cy * s; clamp(); draw();
    }
    new ResizeObserver(resize).observe(view);

    // Even-sized blocks anchor on the lower-left of their four central tiles.
    const center = (x, y, size) => {
      const offset = size % 2 ? .5 : 1;
      return { x: x + offset, y: h - y - offset };
    };
    const buildings = (meta.buildings ?? []).map(([x, y, block, size, rotation]) =>
      ({ ...center(x, y, size), block, size, rotation }));
    const sprites = new Map();
    function drawBuildings() {
      // Keep team colours at overview scale and load only visible sprites.
      if (s < 6) return;
      ctx.imageSmoothingEnabled = s * dpr < 32;
      ctx.globalAlpha = selected.size ? .25 : 1;
      for (const { x, y, block, size, rotation } of buildings) {
        const r = size / 2;
        if (ox + (x + r) * s < 0 || ox + (x - r) * s > cw ||
            oy + (y + r) * s < 0 || oy + (y - r) * s > ch) continue;
        let img = sprites.get(block);
        if (!img) {
          img = new Image();
          img.onload = draw;
          img.src = `/icons/block/${block}.png`;
          sprites.set(block, img);
        }
        if (!img.complete || !img.naturalWidth) continue;
        ctx.save();
        ctx.translate(x, y);
        ctx.rotate(-rotation * Math.PI / 2);
        ctx.drawImage(img, -r, -r, size, size);
        ctx.restore();
      }
      ctx.globalAlpha = 1;
    }

    const markers = [
      ...meta.cores.map(c => ({ kind: 'core', ...center(c.x, c.y, c.size), r: c.size / 2, team: teamOf(c.team), label: `${TEAM[teamOf(c.team)][1]} core`, sub: c.name, tx: c.x, ty: c.y })),
      ...meta.spawns.map(([x, y]) => ({ kind: 'spawn', x: x + .5, y: h - y - .5, r: .5, label: 'Enemy drop zone', sub: 'Ground waves land here', tx: x, ty: y }))
    ];
    const squareCore = m => m.kind === 'core' && m.r * s > 8;
    const markerR = m => m.kind === 'core' ? Math.max(9, m.r * s + 4) : Math.max(7, s * 1.5);

    function draw() {
      cancelAnimationFrame(raf);
      raf = requestAnimationFrame(() => {
        ctx.setTransform(1, 0, 0, 1, 0, 0);
        ctx.fillStyle = '#101012'; ctx.fillRect(0, 0, canvas.width, canvas.height);
        ctx.imageSmoothingEnabled = s < 1;
        ctx.setTransform(dpr * s, 0, 0, dpr * s, dpr * ox, dpr * oy);
        ctx.drawImage(terrain, 0, 0);
        drawBuildings();
        if (selected.size) {
          // the halo keeps small ore patches findable when zoomed out, and fades as tiles get big
          ctx.globalAlpha = Math.max(.3, Math.min(.85, (10 - s) / 8));
          ctx.imageSmoothingEnabled = true;
          ctx.drawImage(glow, 0, 0);
          ctx.globalAlpha = 1;
          ctx.imageSmoothingEnabled = s < 1;
          ctx.drawImage(hits, 0, 0);
        }
        ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
        ctx.lineCap = 'round';
        ctx.strokeStyle = 'rgba(255,255,255,.15)'; ctx.lineWidth = 1;
        ctx.strokeRect(ox - .5, oy - .5, w * s + 1, h * s + 1);
        if (hover && !hover.marker && s >= 4) {
          ctx.strokeStyle = '#fff'; ctx.lineWidth = 2;
          ctx.strokeRect(ox + hover.x * s, oy + hover.y * s, s, s);
        }
        for (const m of markers) {
          const x = ox + m.x * s, y = oy + m.y * s, r = markerR(m), on = hover?.marker === m;
          ctx.beginPath();
          if (squareCore(m)) ctx.roundRect(x - r, y - r, 2 * r, 2 * r, 6);
          else if (m.kind === 'core') ctx.arc(x, y, r, 0, Math.PI * 2);
          else { const k = r * .75; ctx.moveTo(x - k, y - k); ctx.lineTo(x + k, y + k); ctx.moveTo(x - k, y + k); ctx.lineTo(x + k, y - k); }
          ctx.strokeStyle = '#181922'; ctx.lineWidth = on ? 8 : 6; ctx.stroke();
          ctx.strokeStyle = m.kind === 'core' ? TEAM[m.team][0] : TEAM.enemy[0]; ctx.lineWidth = on ? 4 : 3; ctx.stroke();
        }
      });
    }

    // Inspect: what is under a point
    const nameOf = n => names[n] ?? n;
    function describe(tx, ty) {
      const [floor, overlay, block, team] = kinds[grid[ty * w + tx]];
      let main, sub = [];
      if (block !== 'air') {
        main = nameOf(block);
        if (team) sub.push(TEAM[teamOf(team)][1] + ' building');
        if (overlay !== 'air') sub.push(nameOf(overlay));
      } else if (overlay !== 'air' && overlay !== 'spawn') { main = nameOf(overlay); sub.push('on ' + nameOf(floor)); }
      else main = nameOf(floor);
      return { main, sub: sub.join(' · ') };
    }
    function pick(px, py) {
      let best = null, bd = Infinity;
      for (const m of markers) {
        const dx = ox + m.x * s - px, dy = oy + m.y * s - py;
        const d = squareCore(m) ? Math.max(Math.abs(dx), Math.abs(dy)) : Math.hypot(dx, dy);
        if (d <= markerR(m) + 4 && d < bd) { best = m; bd = d; }
      }
      if (best) return { marker: best };
      const x = Math.floor((px - ox) / s), y = Math.floor((py - oy) / s);
      return x >= 0 && y >= 0 && x < w && y < h ? { x, y } : null;
    }
    function showTip(px, py) {
      const p = pick(px, py);
      const same = p && hover && (p.marker ? p.marker === hover.marker : !hover.marker && p.x === hover.x && p.y === hover.y);
      hover = p;
      if (!same) draw();
      if (!p) { tip.hidden = true; return; }
      let main, sub, at;
      if (p.marker) { main = p.marker.label; sub = p.marker.sub; at = [p.marker.tx, p.marker.ty]; }
      else { ({ main, sub } = describe(p.x, p.y)); at = [p.x, h - 1 - p.y]; }
      tip.innerHTML = '';
      const b = document.createElement('b'); b.textContent = main; tip.append(b);
      if (sub) { const d = document.createElement('span'); d.textContent = sub; tip.append(d); }
      const c = document.createElement('small'); c.textContent = `x ${at[0]}, y ${at[1]}`; tip.append(c);
      tip.hidden = false;
      const tw = tip.offsetWidth, th = tip.offsetHeight;
      tip.style.left = Math.max(4, Math.min(cw - tw - 4, px + 14)) + 'px';
      tip.style.top = (py + 16 + th > ch ? Math.max(4, py - th - 12) : py + 16) + 'px';
    }
    function hideTip() { tip.hidden = true; if (hover) { hover = null; draw(); } }

    // Pointer input: drag to pan, two pointers to pinch, tap to inspect
    const pts = new Map();
    let moved = false, pinch = null, hintTimer = 0;
    const local = e => { const r = canvas.getBoundingClientRect(); return [e.clientX - r.left, e.clientY - r.top]; };
    canvas.addEventListener('pointerdown', e => {
      if (e.button !== 0) return;
      canvas.setPointerCapture(e.pointerId);
      pts.set(e.pointerId, local(e));
      moved = false;
      if (pts.size === 2) { const [a, b] = [...pts.values()]; pinch = { d: Math.hypot(a[0] - b[0], a[1] - b[1]), c: [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2] }; }
      canvas.classList.add('grabbing');
    });
    canvas.addEventListener('pointermove', e => {
      const p = local(e);
      if (!pts.has(e.pointerId)) { if (e.pointerType === 'mouse') showTip(...p); return; }
      const prev = pts.get(e.pointerId);
      pts.set(e.pointerId, p);
      if (Math.abs(p[0] - prev[0]) + Math.abs(p[1] - prev[1]) > 0) moved = moved || Math.hypot(p[0] - prev[0], p[1] - prev[1]) > 2 || pts.size > 1;
      if (pts.size === 2 && pinch) {
        const [a, b] = [...pts.values()];
        const d = Math.hypot(a[0] - b[0], a[1] - b[1]), c = [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2];
        ox += c[0] - pinch.c[0]; oy += c[1] - pinch.c[1];
        zoomAt(c[0], c[1], d / pinch.d);
        pinch = { d, c };
      } else if (pts.size === 1) {
        ox += p[0] - prev[0]; oy += p[1] - prev[1]; fitted = false; clamp(); draw();
      }
      tip.hidden = true;
    });
    const end = e => {
      if (!pts.has(e.pointerId)) return;
      const p = pts.get(e.pointerId);
      pts.delete(e.pointerId);
      if (pts.size < 2) pinch = null;
      if (!pts.size) canvas.classList.remove('grabbing');
      if (e.type === 'pointerup' && !moved && !pts.size) showTip(...p);
    };
    canvas.addEventListener('pointerup', end);
    canvas.addEventListener('pointercancel', end);
    canvas.addEventListener('pointerleave', e => { if (e.pointerType === 'mouse' && !pts.size) hideTip(); });
    canvas.addEventListener('dblclick', e => { const [x, y] = local(e); zoomAt(x, y, e.shiftKey ? .5 : 2); });
    canvas.addEventListener('wheel', e => {
      // Plain scrolling keeps scrolling the page unless the map is expanded; trackpad pinch arrives with ctrlKey.
      if (!(e.ctrlKey || e.metaKey || fig.classList.contains('expanded'))) {
        hint.textContent = `Hold ${/Mac|iPhone|iPad/.test(navigator.platform) ? '⌘' : 'Ctrl'} and scroll to zoom`;
        hint.hidden = false; clearTimeout(hintTimer); hintTimer = setTimeout(() => { hint.hidden = true; }, 1200);
        return;
      }
      e.preventDefault();
      const [x, y] = local(e);
      const dy = e.deltaMode === 1 ? e.deltaY * 16 : e.deltaY;
      zoomAt(x, y, Math.exp(-dy * (e.ctrlKey && !e.metaKey ? .01 : .002)));
    }, { passive: false });
    canvas.addEventListener('keydown', e => {
      const step = 60;
      const act = { ArrowLeft: () => { ox += step; }, ArrowRight: () => { ox -= step; }, ArrowUp: () => { oy += step; }, ArrowDown: () => { oy -= step; } }[e.key];
      if (act) { act(); fitted = false; clamp(); draw(); }
      else if (e.key === '+' || e.key === '=') zoomAt(cw / 2, ch / 2, 1.5);
      else if (e.key === '-' || e.key === '_') zoomAt(cw / 2, ch / 2, 1 / 1.5);
      else if (e.key === '0') fit();
      else return;
      e.preventDefault();
    });

    // Expanded view: the figure fills the window (works where element fullscreen does not, e.g. iOS)
    // Full-size view: the figure fills the window (works where element fullscreen does not, e.g. iOS).
    // It lives at #map, so the link can be shared or opened in a new tab and Back closes it.
    function setExpanded(on, fromHistory) {
      if (!fromHistory && on !== (location.hash === '#map')) {
        if (on) history.pushState({ smap: true }, '', '#map');
        else if (history.state?.smap) return history.back(); // popstate closes it
        else history.replaceState(null, '', location.pathname + location.search);
      }
      fig.classList.toggle('expanded', on);
      document.documentElement.classList.toggle('smap-lock', on);
      fullBtn.title = on ? 'Close full-size map' : 'Full-size map';
      fullBtn.setAttribute('aria-label', fullBtn.title);
      fullBtn.textContent = on ? '✕' : '⛶';
      const tip0 = fig.querySelector('.smap-hint');
      if (tip0) tip0.textContent = `Drag to pan · ${on ? 'scroll or pinch' : 'pinch or Ctrl/⌘ + scroll'} to zoom · hover or tap a tile to inspect it`;
      fitted = true;
      if (on) canvas.focus({ preventScroll: true });
    }
    addEventListener('popstate', () => { const on = location.hash === '#map'; if (on !== fig.classList.contains('expanded')) setExpanded(on, true); });
    // With JS, "full size" means this viewer filling the window; the PNG link is only the no-JS fallback.
    for (const a of fig.querySelectorAll('figcaption a[href^="/maps/"]')) {
      a.href = '#map';
      a.textContent = 'Open full-size map ↗';
      a.addEventListener('click', e => {
        if (e.button || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return; // new tab opens the page at #map
        e.preventDefault();
        setExpanded(true);
      });
    }
    document.addEventListener('keydown', e => { if (e.key === 'Escape' && fig.classList.contains('expanded')) setExpanded(false); });

    // Resource highlight toggles
    const resBtns = [...fig.querySelectorAll('.smap-res [data-res]')];
    for (const b of resBtns) {
      b.addEventListener('click', () => {
        const key = b.dataset.res, on = !selected.has(key);
        if (on) {
          const used = new Set([...selected.values()]);
          selected.set(key, PALETTE.find(c => !used.has(c)) ?? PALETTE[selected.size % PALETTE.length]);
        } else selected.delete(key);
        for (const x of resBtns) {
          const c = selected.get(x.dataset.res);
          x.setAttribute('aria-pressed', !!c);
          x.style.setProperty('--res', c ? `rgb(${c})` : '');
        }
        paintTerrain(); draw();
      });
    }
    fig.classList.add('live');
    resize();
    if (location.hash === '#map') setExpanded(true, true);
  }

  for (const fig of document.querySelectorAll('.sector-map[data-map]')) {
    if (!('DecompressionStream' in window) || !('ResizeObserver' in window)) break;
    const start = () => load(fig.dataset.map).then(d => setup(fig, d)).catch(err => console.warn('sector map:', err));
    if ('IntersectionObserver' in window && location.hash !== '#map') {
      const io = new IntersectionObserver(es => { if (es.some(e => e.isIntersecting)) { io.disconnect(); start(); } }, { rootMargin: '400px' });
      io.observe(fig);
    } else start();
  }
})();
