// Planet globes: the planet's hex terrain as the game colors it, with every sector outlined.
// Drag to turn, zoom, hover a sector to inspect it and click to open its page. "Color by"
// switches the map mode between terrain, threat and how much of one resource each sector has.
(() => {
  const THREATS = [[0.25, 'low', [110, 224, 122]], [0.5, 'medium', [242, 215, 92]], [0.75, 'high', [255, 154, 74]], [0.95, 'extreme', [255, 91, 91]], [Infinity, 'eradication', [214, 92, 255]]];
  const threatOf = t => THREATS.find(x => t < x[0]);
  const OFF = [70, 72, 82]; // sectors you can't land on, or without the picked resource
  const RAMP = [[44, 52, 92], [64, 140, 190], [120, 220, 170], [255, 236, 120]]; // few → many
  const MIN_ZOOM = 1, MAX_ZOOM = 5;
  const fmt = n => n.toLocaleString('en-US');
  const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

  // ---------- small vector helpers ----------
  const norm = v => { const l = Math.hypot(v[0], v[1], v[2]) || 1; return [v[0] / l, v[1] / l, v[2] / l]; };
  const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
  const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
  const mix = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t];
  const ramp = t => { const s = Math.min(.999, Math.max(0, t)) * (RAMP.length - 1), i = Math.floor(s); return mix(RAMP[i], RAMP[i + 1], s - i); };
  const hex = s => [parseInt(s.slice(0, 2), 16), parseInt(s.slice(2, 4), 16), parseInt(s.slice(4, 6), 16)];
  const triples = a => { const o = []; for (let i = 0; i < a.length; i += 3) o.push([a[i], a[i + 1], a[i + 2]]); return o; };
  // rotation that turns by yaw about y, then pitch about x; returns row-major 3×3
  function rotation(yaw, pitch) {
    const cy = Math.cos(yaw), sy = Math.sin(yaw), cp = Math.cos(pitch), sp = Math.sin(pitch);
    return [cy, 0, sy, sp * sy, cp, -sp * cy, -cp * sy, sp, cp * cy];
  }
  const apply = (m, v) => [m[0] * v[0] + m[1] * v[1] + m[2] * v[2], m[3] * v[0] + m[4] * v[1] + m[5] * v[2], m[6] * v[0] + m[7] * v[1] + m[8] * v[2]];
  const applyT = (m, v) => [m[0] * v[0] + m[3] * v[1] + m[6] * v[2], m[1] * v[0] + m[4] * v[1] + m[7] * v[2], m[2] * v[0] + m[5] * v[1] + m[8] * v[2]];

  const VS = `attribute vec3 pos; attribute vec3 col; attribute vec3 nrm;
uniform mat3 rot; uniform vec2 scale; varying vec3 vCol; varying float vLight;
void main() {
  vec3 p = rot * pos, n = rot * nrm;
  vLight = .62 + .38 * max(dot(n, normalize(vec3(-.45, .55, .7))), 0.);
  vCol = col;
  gl_Position = vec4(p.xy * scale, -p.z * .5, 1.);
}`;
  const FS = `precision mediump float; varying vec3 vCol; varying float vLight;
void main() { gl_FragColor = vec4(vCol * vLight, 1.); }`;

  function setup(fig, data) {
    const stage = fig.querySelector('.globe-stage');
    const sectors = data.sectors.map(s => ({ ...s, c: s.c, o: triples(s.o) }));
    const byId = new Map(sectors.map(s => [s.id, s]));
    const corners = triples(data.corners);
    const terrain = data.colors.match(/.{6}/g).map(hex);
    const owner = data.owner;

    // ---------- DOM ----------
    stage.textContent = '';
    const view = document.createElement('div');
    view.className = 'globe-view';
    const gl3 = document.createElement('canvas'), over = document.createElement('canvas');
    over.className = 'globe-over';
    over.tabIndex = 0;
    over.setAttribute('role', 'img');
    over.setAttribute('aria-label', `Globe of ${fig.dataset.label}. Arrow keys turn, plus and minus zoom, 0 resets.`);
    const tip = document.createElement('div');
    tip.className = 'smap-tip globe-tip'; tip.hidden = true;
    const tools = document.createElement('div');
    tools.className = 'smap-tools';
    const btn = (label, title, fn) => { const b = document.createElement('button'); b.type = 'button'; b.textContent = label; b.title = title; b.setAttribute('aria-label', title); b.addEventListener('click', fn); tools.append(b); };
    btn('+', 'Zoom in', () => zoomBy(1.5));
    btn('−', 'Zoom out', () => zoomBy(1 / 1.5));
    btn('⤢', 'Reset view', () => reset());
    view.append(gl3, over, tip, tools);
    stage.append(view);
    fig.classList.add('live');

    const gl = gl3.getContext('webgl', { antialias: true, alpha: true, premultipliedAlpha: true });
    if (!gl) { stage.innerHTML = '<p class="globe-fallback muted">This browser cannot draw the globe (WebGL is off).</p>'; return; }
    const ctx = over.getContext('2d');

    // ---------- mesh: each terrain hex as a fan around its center ----------
    const pos = [], nrm = [], tileOf = [];
    data.tiles.forEach((cs, t) => {
      const ring = cs.map(i => corners[i]);
      const c = norm(ring.reduce((a, v) => [a[0] + v[0], a[1] + v[1], a[2] + v[2]], [0, 0, 0]));
      for (let k = 0; k < ring.length; k++) {
        const a = ring[k], b = ring[(k + 1) % ring.length];
        pos.push(...c, ...a, ...b); nrm.push(...c, ...c, ...c); tileOf.push(t, t, t);
      }
    });
    const vcount = tileOf.length;
    const shader = (type, src) => { const s = gl.createShader(type); gl.shaderSource(s, src); gl.compileShader(s); return s; };
    const prog = gl.createProgram();
    gl.attachShader(prog, shader(gl.VERTEX_SHADER, VS)); gl.attachShader(prog, shader(gl.FRAGMENT_SHADER, FS));
    gl.linkProgram(prog); gl.useProgram(prog);
    const attr = (name, arr) => {
      const b = gl.createBuffer(), loc = gl.getAttribLocation(prog, name);
      gl.bindBuffer(gl.ARRAY_BUFFER, b); gl.bufferData(gl.ARRAY_BUFFER, arr, gl.STATIC_DRAW);
      gl.enableVertexAttribArray(loc); gl.vertexAttribPointer(loc, 3, gl.FLOAT, false, 0, 0);
      return b;
    };
    attr('pos', new Float32Array(pos)); attr('nrm', new Float32Array(nrm));
    const colBuf = attr('col', new Float32Array(vcount * 3));
    const uRot = gl.getUniformLocation(prog, 'rot'), uScale = gl.getUniformLocation(prog, 'scale');
    gl.enable(gl.DEPTH_TEST);

    // ---------- map modes ----------
    let mode = 'terrain', resource = null;
    const resources = data.resources ?? {};
    const amount = (s, key) => (s.ores?.find(r => r[0] === key)?.[1] ?? 0) + (s.walls?.find(r => r[0] === key)?.[1] ?? 0) + (s.liquids?.find(r => r[0] === key)?.[1] ?? 0);
    function sectorTint(s) {
      if (mode === 'threat') return s.land ? threatOf(s.threat)[2] : OFF;
      if (mode === 'resource' && resource) {
        const n = s.land ? amount(s, resource) : 0;
        return n ? ramp(Math.sqrt(n / maxAmount)) : OFF;
      }
      return null;
    }
    let maxAmount = 1;
    function paint() {
      if (mode === 'resource' && resource) maxAmount = Math.max(1, ...sectors.map(s => s.land ? amount(s, resource) : 0));
      const tint = new Map(sectors.map(s => [s.id, sectorTint(s)]));
      const out = new Float32Array(vcount * 3);
      for (let v = 0; v < vcount; v++) {
        const t = tileOf[v], base = terrain[t], k = tint.get(owner[t]);
        // keep a little terrain texture under the mode color
        const c = k ? mix(k, base, .22) : base;
        out[v * 3] = c[0] / 255; out[v * 3 + 1] = c[1] / 255; out[v * 3 + 2] = c[2] / 255;
      }
      gl.bindBuffer(gl.ARRAY_BUFFER, colBuf); gl.bufferData(gl.ARRAY_BUFFER, out, gl.STATIC_DRAW);
      draw();
    }

    const modeBtns = [...fig.querySelectorAll('.globe-modes button')];
    const resBox = fig.querySelector('.globe-res'), legend = fig.querySelector('.globe-legend');
    const keys = Object.keys(resources);
    resBox.innerHTML = keys.map(k => `<button type="button" data-res="${esc(k)}" aria-pressed="false">${resources[k].icon ? `<img src="${esc(resources[k].icon)}" alt="">` : ''}${esc(resources[k].name)}</button>`).join('');
    const resBtns = [...resBox.querySelectorAll('button')];
    function setMode(m, r = resource) {
      mode = m; resource = m === 'resource' ? (r ?? keys[0] ?? null) : r;
      for (const b of modeBtns) b.setAttribute('aria-pressed', String(b.dataset.mode === mode));
      for (const b of resBtns) b.setAttribute('aria-pressed', String(mode === 'resource' && b.dataset.res === resource));
      resBox.hidden = mode !== 'resource';
      legend.hidden = mode !== 'threat';
      paint();
    }
    for (const b of modeBtns) b.addEventListener('click', () => setMode(b.dataset.mode));
    for (const b of resBtns) b.addEventListener('click', () => setMode('resource', b.dataset.res));
    if (!keys.length) modeBtns.find(b => b.dataset.mode === 'resource')?.remove();

    // ---------- camera ----------
    let yaw = 0, pitch = .35, zoom = 1, cw = 0, ch = 0, dpr = 1, R = 1, cx = 0, cy = 0, rot = rotation(yaw, pitch);
    let hover = null, picked = null;
    const icons = new Map();
    for (const s of sectors) if (s.icon) { const im = new Image(); im.src = s.icon; im.onload = () => draw(); icons.set(s.id, im); }

    function resize() {
      const r = view.getBoundingClientRect();
      dpr = Math.min(2, window.devicePixelRatio || 1);
      cw = r.width; ch = r.height;
      for (const c of [gl3, over]) { c.width = Math.round(cw * dpr); c.height = Math.round(ch * dpr); }
      draw();
    }
    const project = v => { const p = apply(rot, v); return [cx + p[0] * R, cy - p[1] * R, p[2]]; };
    let queued = false;
    function draw() { if (!queued) { queued = true; requestAnimationFrame(render); } }
    function render() {
      queued = false;
      if (!cw) return;
      rot = rotation(yaw, pitch);
      R = Math.min(cw, ch) * .42 * zoom; cx = cw / 2; cy = ch / 2;
      gl.viewport(0, 0, gl3.width, gl3.height);
      gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
      // GL wants column-major; transpose our row-major matrix
      gl.uniformMatrix3fv(uRot, false, [rot[0], rot[3], rot[6], rot[1], rot[4], rot[7], rot[2], rot[5], rot[8]]);
      gl.uniform2f(uScale, 2 * R / cw, 2 * R / ch);
      gl.drawArrays(gl.TRIANGLES, 0, vcount);
      overlay();
    }
    function polygon(s) {
      ctx.beginPath();
      s.o.forEach((v, i) => { const p = project(v); i ? ctx.lineTo(p[0], p[1]) : ctx.moveTo(p[0], p[1]); });
      ctx.closePath();
    }
    function overlay() {
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      ctx.clearRect(0, 0, cw, ch);
      // atmosphere: a soft halo just outside the limb
      if (data.atmosphere) {
        const [r, g, b] = hex(data.atmosphere);
        const grad = ctx.createRadialGradient(cx, cy, R * .96, cx, cy, R * 1.14);
        grad.addColorStop(0, `rgba(${r},${g},${b},0)`); grad.addColorStop(.25, `rgba(${r},${g},${b},.3)`); grad.addColorStop(1, `rgba(${r},${g},${b},0)`);
        ctx.fillStyle = grad;
        ctx.beginPath();
        ctx.moveTo(cx + R * 1.14, cy); ctx.arc(cx, cy, R * 1.14, 0, 2 * Math.PI);
        ctx.moveTo(cx + R * .96, cy); ctx.arc(cx, cy, R * .96, 0, 2 * Math.PI);
        ctx.fill('evenodd');
      }
      // sector borders, only where both ends face us
      ctx.lineWidth = 1; ctx.strokeStyle = mode === 'terrain' ? 'rgba(10,10,16,.38)' : 'rgba(10,10,16,.55)';
      ctx.beginPath();
      for (const s of sectors) {
        if (apply(rot, s.c)[2] < -.2) continue;
        const ps = s.o.map(project);
        for (let i = 0; i < ps.length; i++) {
          const a = ps[i], b = ps[(i + 1) % ps.length];
          if (a[2] > 0 && b[2] > 0) { ctx.moveTo(a[0], a[1]); ctx.lineTo(b[0], b[1]); }
        }
      }
      ctx.stroke();
      for (const [s, fill, stroke] of [[picked, 'rgba(255,212,90,.18)', '#ffd45a'], [hover, 'rgba(255,255,255,.16)', '#fff']]) {
        if (!s || apply(rot, s.c)[2] <= 0) continue;
        polygon(s); ctx.fillStyle = fill; ctx.fill(); ctx.lineWidth = 2; ctx.strokeStyle = stroke; ctx.stroke();
      }
      // named sectors: icon and name, fading out toward the limb
      ctx.font = '600 12px system-ui, sans-serif'; ctx.textAlign = 'center'; ctx.textBaseline = 'top';
      const size = Math.max(14, Math.min(28, R * .07));
      for (const s of sectors) {
        const im = icons.get(s.id);
        if (!im) continue;
        const p = project(s.c);
        if (p[2] < .25) continue;
        ctx.globalAlpha = Math.min(1, (p[2] - .25) * 3);
        if (im.complete && im.naturalWidth) { ctx.imageSmoothingEnabled = false; ctx.drawImage(im, p[0] - size / 2, p[1] - size / 2, size, size); }
        if (R > 260 || s === hover || s === picked) {
          ctx.lineWidth = 3; ctx.strokeStyle = 'rgba(0,0,0,.75)'; ctx.strokeText(s.name, p[0], p[1] + size / 2 + 2);
          ctx.fillStyle = '#fff'; ctx.fillText(s.name, p[0], p[1] + size / 2 + 2);
        }
      }
      ctx.globalAlpha = 1;
    }

    // ---------- picking ----------
    function sectorAt(x, y) {
      const px = (x - cx) / R, py = -(y - cy) / R, d = px * px + py * py;
      if (d > 1) return null;
      const v = applyT(rot, [px, py, Math.sqrt(1 - d)]);
      // the sector whose outline holds the point: on screen, the straight-edged polygon the
      // overlay draws; near the limb, where edges are hidden, the outline on the sphere
      // drawn polygons first, so a limb sector never claims a point inside a visible one
      let best = null, bd = -2;
      const limb = [];
      for (const s of sectors) {
        const k = dot(s.c, v);
        if (k > bd) { bd = k; best = s; }
        if (k <= 0) continue;
        const ps = s.o.map(project);
        if (!ps.every(q => q[2] > 0)) limb.push(s);
        else if (inside2d(ps, x, y)) return s;
      }
      return limb.find(s => s.o.every((a, i) => { const e = cross(a, s.o[(i + 1) % s.o.length]); return dot(e, v) * dot(e, s.c) >= 0; })) ?? best;
    }
    function inside2d(ps, x, y) {
      let odd = false;
      for (let i = 0, j = ps.length - 1; i < ps.length; j = i++) {
        const [xi, yi] = ps[i], [xj, yj] = ps[j];
        if ((yi > y) !== (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) odd = !odd;
      }
      return odd;
    }
    function tipHtml(s) {
      const th = threatOf(s.threat);
      const res = list => (list ?? []).filter(([k]) => resources[k]).map(([k, n]) => `<span class="globe-chip" title="${esc(resources[k].name)}: ${fmt(n)} tiles">${resources[k].icon ? `<img src="${esc(resources[k].icon)}" alt="">` : ''}${esc(resources[k].name)}</span>`).join('');
      let h = `<b>${esc(s.name)}</b>`;
      if (!s.land) return h + '<span>Can’t land here</span>';
      h += `<span>Threat: ${th[1]}${s.base ? ' · enemy base' : ''}${s.waves ? ` · ${s.waves === 'attack' ? 'attack map' : s.waves === 'endless' ? 'endless waves' : `${s.waves} waves`}` : ''}</span>`;
      if (mode === 'resource' && resource) h += `<small>${esc(resources[resource].name)}: ${fmt(amount(s, resource))} tiles</small>`;
      const ores = res(s.ores), walls = res(s.walls), liq = res(s.liquids);
      if (ores || liq) h += `<span class="globe-chips">${ores}${liq}</span>`;
      if (walls) h += `<span class="globe-chips"><small>In walls:</small>${walls}</span>`;
      if (s.url) h += '<small>Click to open the sector page</small>';
      return h;
    }
    function showTip(s, x, y) {
      if (!s) { tip.hidden = true; return; }
      tip.innerHTML = tipHtml(s); tip.hidden = false;
      const tw = tip.offsetWidth, th = tip.offsetHeight;
      tip.style.left = `${Math.min(cw - tw - 6, Math.max(6, x + 14))}px`;
      tip.style.top = `${y + 14 + th > ch ? Math.max(6, y - th - 10) : y + 14}px`;
    }
    function setHover(s, x, y) {
      if (s !== hover) { hover = s; draw(); }
      over.style.cursor = s?.url ? 'pointer' : drag ? 'grabbing' : 'grab';
      showTip(s, x, y);
    }

    // ---------- interaction ----------
    const clampPitch = p => Math.max(-Math.PI / 2, Math.min(Math.PI / 2, p));
    function zoomBy(f) { zoom = Math.max(MIN_ZOOM, Math.min(MAX_ZOOM, zoom * f)); draw(); }
    function reset() { yaw = 0; pitch = .35; zoom = 1; if (picked) face(picked); draw(); }
    function face(s) { yaw = Math.atan2(-s.c[0], s.c[2]); pitch = clampPitch(Math.atan2(s.c[1], Math.hypot(s.c[0], s.c[2]))); }
    const pts = new Map();
    let drag = null, pinch = null, moved = false;
    const local = e => { const r = over.getBoundingClientRect(); return [e.clientX - r.left, e.clientY - r.top]; };
    over.addEventListener('pointerdown', e => {
      if (e.button !== 0) return;
      over.setPointerCapture(e.pointerId);
      pts.set(e.pointerId, local(e));
      moved = false;
      if (pts.size === 1) drag = { p: local(e), yaw, pitch };
      else if (pts.size === 2) { const [a, b] = [...pts.values()]; pinch = { d: Math.hypot(a[0] - b[0], a[1] - b[1]), zoom }; drag = null; }
    });
    over.addEventListener('pointermove', e => {
      const p = local(e);
      if (!pts.has(e.pointerId)) { if (e.pointerType === 'mouse') setHover(sectorAt(...p), ...p); return; }
      pts.set(e.pointerId, p);
      if (pinch && pts.size === 2) {
        const [a, b] = [...pts.values()];
        zoom = Math.max(MIN_ZOOM, Math.min(MAX_ZOOM, pinch.zoom * Math.hypot(a[0] - b[0], a[1] - b[1]) / pinch.d));
        moved = true; draw(); return;
      }
      if (!drag) return;
      const dx = p[0] - drag.p[0], dy = p[1] - drag.p[1];
      if (Math.abs(dx) + Math.abs(dy) > 4) moved = true;
      if (!moved) return;
      const k = 1 / R; // a drag across the radius turns about one radian
      yaw = drag.yaw + dx * k; pitch = clampPitch(drag.pitch + dy * k);
      over.classList.add('grabbing'); tip.hidden = true; hover = null;
      draw();
    });
    const end = e => {
      const p = local(e);
      pts.delete(e.pointerId);
      over.classList.remove('grabbing');
      if (pts.size < 2) pinch = null;
      if (drag && !moved) {
        const s = sectorAt(...p);
        // touch: first tap inspects, a second tap on the same sector opens it
        if (s && e.pointerType !== 'mouse' && hover !== s) { setHover(s, ...p); drag = null; return; }
        if (s?.url && e.type === 'pointerup' && e.button === 0) location.href = s.url;
      }
      drag = null;
    };
    over.addEventListener('pointerup', end);
    over.addEventListener('pointercancel', end);
    over.addEventListener('pointerleave', e => { if (e.pointerType === 'mouse' && !pts.size) setHover(null); });
    over.addEventListener('wheel', e => {
      if (!(e.ctrlKey || e.metaKey) && !fig.classList.contains('expanded')) return;
      e.preventDefault();
      zoomBy(Math.exp(-e.deltaY * (e.deltaMode ? .05 : .002)));
    }, { passive: false });
    over.addEventListener('keydown', e => {
      const step = .25 / zoom;
      const act = { ArrowLeft: () => yaw += step, ArrowRight: () => yaw -= step, ArrowUp: () => pitch = clampPitch(pitch + step), ArrowDown: () => pitch = clampPitch(pitch - step), '+': () => zoomBy(1.5), '=': () => zoomBy(1.5), '-': () => zoomBy(1 / 1.5), '0': reset }[e.key];
      if (!act) return;
      e.preventDefault(); act(); draw();
    });
    new ResizeObserver(resize).observe(view);

    // ?sector=ID turns the globe to that sector and marks it
    const q = new URLSearchParams(location.search).get('sector'), want = q ? Number(q) : NaN;
    if (fig.closest('#globe') && byId.has(want)) { picked = byId.get(want); face(picked); zoom = 1.6; }
    setMode('terrain');
    resize();
  }

  async function start(fig) {
    if (fig.dataset.started) return;
    fig.dataset.started = '1';
    try {
      const data = await fetch(fig.dataset.globe).then(r => r.ok ? r.json() : Promise.reject(r.status));
      setup(fig, data);
    } catch (err) {
      console.error('globe failed', err);
      delete fig.dataset.started;
    }
  }

  // Tree / Globe tabs on the planets page
  for (const box of document.querySelectorAll('.sector-views')) {
    const tabs = [...box.querySelectorAll('.view-tabs [data-view]')], panes = [...box.querySelectorAll('.view-pane')];
    for (const t of tabs) t.addEventListener('click', () => {
      for (const x of tabs) x.setAttribute('aria-selected', String(x === t));
      for (const p of panes) p.hidden = p.dataset.view !== t.dataset.view;
    });
  }

  const io = 'IntersectionObserver' in window ? new IntersectionObserver(es => { for (const e of es) if (e.isIntersecting) { io.unobserve(e.target); start(e.target); } }, { rootMargin: '200px' }) : null;
  for (const fig of document.querySelectorAll('figure.globe[data-globe]')) io ? io.observe(fig) : start(fig);
})();
