// Blueprint (schematic) viewer: paste a schematic string or load a .msch file, see it drawn from
// the data itself, copy it back out, and share it in the library everyone sees (stored on the server, /api/blueprints).
//
// Format (mindustry.game.Schematics): "msch" + version byte, then a zlib stream of Java
// DataOutput: width, height (short); tags (ubyte count, UTF key/value pairs); block names
// (ubyte count, UTF each); tile count (int); per tile: block index (byte), packed position (int),
// config (version 0: int, else TypeIO object), rotation (byte).
// Decoding works in node too (module.exports) so it can be checked against the game.
(function (root) {
  const CT = { 0: 'item', 1: 'block', 4: 'liquid', 5: 'status', 6: 'unit' }; // ContentType ordinals

  async function inflate(bytes) {
    const ds = new DecompressionStream('deflate');
    const buf = await new Response(new Blob([bytes]).stream().pipeThrough(ds)).arrayBuffer();
    return new Uint8Array(buf);
  }
  function b64ToBytes(s) {
    const bin = atob(s.replace(/\s+/g, ''));
    const out = new Uint8Array(bin.length);
    for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
    return out;
  }
  function bytesToB64(bytes) {
    let bin = '';
    for (let i = 0; i < bytes.length; i += 0x8000) bin += String.fromCharCode.apply(null, bytes.subarray(i, i + 0x8000));
    return btoa(bin);
  }

  function reader(u8) {
    const dv = new DataView(u8.buffer, u8.byteOffset, u8.byteLength);
    let p = 0;
    const need = n => { if (p + n > u8.length) throw new Error('blueprint data ends early'); };
    const r = {
      get pos() { return p; },
      b() { need(1); return dv.getInt8(p++); },
      ub() { need(1); return dv.getUint8(p++); },
      s() { need(2); const v = dv.getInt16(p); p += 2; return v; },
      us() { need(2); const v = dv.getUint16(p); p += 2; return v; },
      i() { need(4); const v = dv.getInt32(p); p += 4; return v; },
      l() { need(8); const v = dv.getBigInt64(p); p += 8; return Number(v); },
      f() { need(4); const v = dv.getFloat32(p); p += 4; return v; },
      d() { need(8); const v = dv.getFloat64(p); p += 8; return v; },
      bytes(n) { need(n); const v = u8.subarray(p, p + n); p += n; return v; },
      utf() { // Java modified UTF-8
        const n = r.us(), b = r.bytes(n);
        let s = '';
        for (let i = 0; i < n;) {
          const c = b[i++];
          if (c < 0x80) s += String.fromCharCode(c);
          else if ((c & 0xe0) === 0xc0) s += String.fromCharCode(((c & 0x1f) << 6) | (b[i++] & 0x3f));
          else { s += String.fromCharCode(((c & 0x0f) << 12) | ((b[i++] & 0x3f) << 6) | (b[i++] & 0x3f)); }
        }
        return s;
      },
    };
    return r;
  }
  const unpack = v => ({ x: v >> 16, y: (v << 16) >> 16 }); // Point2.pack: x << 16 | y & 0xffff

  // TypeIO.readObject, as far as schematics need it. Returns { t: kind, v: value }.
  function readObject(r, nested = false) {
    const type = r.b();
    switch (type) {
      case 0: return null;
      case 1: return { t: 'int', v: r.i() };
      case 2: return { t: 'long', v: r.l() };
      case 3: return { t: 'float', v: r.f() };
      case 4: return { t: 'string', v: r.b() !== 0 ? r.utf() : null };
      case 5: { const ct = r.b(), id = r.s(); return { t: 'content', ct: CT[ct] ?? ct, id }; }
      case 6: { const n = r.s(), v = []; for (let i = 0; i < n; i++) v.push(r.i()); return { t: 'ints', v }; }
      case 7: return { t: 'point', v: { x: r.i(), y: r.i() } };
      case 8: { const n = r.ub(), v = []; for (let i = 0; i < n; i++) v.push(unpack(r.i())); return { t: 'points', v }; }
      case 9: { const ct = r.b(), id = r.s(); return { t: 'technode', ct: CT[ct] ?? ct, id }; }
      case 10: return { t: 'bool', v: r.b() !== 0 };
      case 11: return { t: 'double', v: r.d() };
      case 12: return { t: 'building', v: r.i() };
      case 13: return { t: 'laccess', v: r.s() };
      case 14: { const n = r.i(); if (n < 0 || n > 40000) throw new Error('bad byte array'); return { t: 'bytes', v: r.bytes(n) }; }
      case 15: r.b(); return null; // old unit command
      case 16: { const n = r.i(), v = []; for (let i = 0; i < n; i++) v.push(r.b() !== 0); return { t: 'bools', v }; }
      case 17: return { t: 'unit', v: r.i() };
      case 18: { const n = r.s(), v = []; for (let i = 0; i < n; i++) v.push({ x: r.f(), y: r.f() }); return { t: 'vecs', v }; }
      case 19: return { t: 'vec', v: { x: r.f(), y: r.f() } };
      case 20: return { t: 'team', v: r.ub() };
      case 21: { const n = r.s(), v = []; for (let i = 0; i < n; i++) v.push(r.i()); return { t: 'ints', v }; }
      case 22: { if (nested) throw new Error('nested arrays'); const n = r.i(), v = []; for (let i = 0; i < n; i++) v.push(readObject(r, true)); return { t: 'objects', v }; }
      case 23: return { t: 'command', v: r.us() };
      default: throw new Error(`unknown config type ${type}`);
    }
  }

  // Arc's minimal JSON writer leaves ordinary string labels unquoted, even
  // when they contain spaces. Commas inside quoted labels are not separators.
  function parseLabels(raw = '[]') {
    const labels = new Set();
    const input = raw.trim();
    if (!input.startsWith('[') || !input.endsWith(']')) return [];
    const body = input.slice(1, -1);
    const token = /\s*("(?:\\.|[^"\\])*"|[^",\s][^,]*)\s*(?:,|$)/y;
    while (token.lastIndex < body.length) {
      const match = token.exec(body);
      if (!match) return [];
      let label = match[1].trim();
      if (label.startsWith('"')) {
        try { label = JSON.parse(label).trim(); } catch { return []; }
      }
      if (label) labels.add(label);
    }
    return [...labels];
  }

  const matchesTags = (labels, selected) => selected.every(tag => labels.includes(tag));
  const esc = s => String(s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  // Tags often hold the game's content glyphs (Private Use Area chars, mapped to content in
  // icons/icons.properties). glyphs: { codepoint: { n: name, i: icon url } } from data.json.
  const glyphOf = (ch, glyphs) => /[\uE000-\uF8FF]/.test(ch) ? glyphs?.[ch.codePointAt(0)] : null;
  const tagHtml = (tag, glyphs) => [...tag].map(ch => { const g = glyphOf(ch, glyphs); return !g ? esc(ch) : g.i ? `<img class="ic" src="${esc(g.i)}" alt="${esc(g.n)}">` : esc(g.n); }).join('');
  const tagText = (tag, glyphs) => [...tag].map(ch => { const g = glyphOf(ch, glyphs); return g ? ` ${g.n} ` : ch; }).join('').replace(/\s+/g, ' ').trim();

  // bytes: the raw .msch file. Returns { width, height, tags, labels, tiles: [{ block, x, y, config, rot }] }.
  async function decode(bytes) {
    if (bytes.length < 5 || String.fromCharCode(...bytes.subarray(0, 4)) !== 'msch') throw new Error('not a Mindustry schematic (missing "msch" header)');
    const ver = bytes[4];
    if (ver > 1) throw new Error(`unsupported schematic version ${ver}`);
    const r = reader(await inflate(bytes.subarray(5)));
    const width = r.s(), height = r.s();
    if (width > 128 || height > 128) throw new Error(`schematic too large (${width}×${height}, the game allows 128×128)`);
    const tags = {};
    for (let n = r.ub(); n > 0; n--) { const k = r.utf(); tags[k] = r.utf(); }
    const labels = parseLabels(tags.labels);
    const names = [];
    for (let n = r.ub(); n > 0; n--) names.push(r.utf());
    const total = r.i();
    if (total < 0 || total > 128 * 128) throw new Error('bad tile count');
    const tiles = [];
    for (let i = 0; i < total; i++) {
      const block = names[r.b()];
      const pos = unpack(r.i());
      const config = ver === 0 ? { t: 'int', v: r.i() } : readObject(r);
      const rot = r.b();
      if (block && block !== 'air') tiles.push({ block, x: pos.x, y: pos.y, config, rot: rot & 3 });
    }
    return { width, height, tags, labels, name: tags.name ?? 'Unnamed', description: tags.description ?? '', tiles };
  }
  async function decodeString(str) {
    const s = String(str).trim();
    if (!/^[A-Za-z0-9+/=\s]+$/.test(s)) throw new Error('that isn\'t a schematic string (expected base64 text like "bXNjaAF4…")');
    return decode(b64ToBytes(s));
  }

  function validBridge(from, to) {
    const range = { 'bridge-conveyor': 4, 'bridge-conduit': 4, 'phase-conveyor': 12, 'phase-conduit': 12 }[from.block];
    if (!range || to?.block !== from.block) return false;
    const dx = to.x - from.x, dy = to.y - from.y;
    return (dx === 0) !== (dy === 0) && Math.abs(dx + dy) <= range;
  }

  const api = { parseLabels, matchesTags, tagHtml, tagText, validBridge, decode, decodeString, b64ToBytes, bytesToB64 };
  if (typeof module !== 'undefined') { module.exports = api; return; }
  root.Schematic = api;
  if (typeof document === "undefined") return;

  // ---------------- page ----------------
  const $ = id => document.getElementById(id);
  const app = $('bpv');
  if (!app) return;
  const fmt = n => n >= 1e4 ? `${Math.round(n / 100) / 10}k` : String(n);
  let D = null;
  const dataP = fetch('/blueprints/data.json').then(r => r.json()).then(j => (D = j));
  const imgs = new Map();
  const img = src => {
    if (!imgs.has(src)) imgs.set(src, new Promise(res => { const im = new Image(); im.onload = () => res(im); im.onerror = () => res(null); im.src = src; }));
    return imgs.get(src);
  };
  const content = (ct, id) => D.content[ct]?.[id];

  // Draw a schematic onto a canvas, `px` pixels per tile. Schematic y grows upward.
  async function draw(canvas, sc, px, { links = true, overlays = true } = {}) {
    const W = sc.width * px, H = sc.height * px, dpr = Math.min(2, window.devicePixelRatio || 1);
    canvas.width = Math.max(1, Math.round(W * dpr)); canvas.height = Math.max(1, Math.round(H * dpr));
    canvas.style.width = `${W}px`; canvas.style.height = `${H}px`;
    const g = canvas.getContext('2d');
    g.setTransform(dpr, 0, 0, dpr, 0, 0);
    g.fillStyle = '#0e0e10'; g.fillRect(0, 0, W, H);
    if (px >= 6) {
      g.strokeStyle = '#1b1b1f'; g.lineWidth = 1; g.beginPath();
      for (let x = 0; x <= sc.width; x++) { g.moveTo(x * px + 0.5, 0); g.lineTo(x * px + 0.5, H); }
      for (let y = 0; y <= sc.height; y++) { g.moveTo(0, y * px + 0.5); g.lineTo(W, y * px + 0.5); }
      g.stroke();
    }
    g.imageSmoothingEnabled = px < 32;
    const cx = t => (t.x + 0.5 + ((t.sz + 1) % 2) * 0.5) * px; // even sizes sit offset up/right of their origin tile
    const cy = t => H - (t.y + 0.5 + ((t.sz + 1) % 2) * 0.5) * px;
    const loaded = await Promise.all(sc.tiles.map(t => { const b = D.blocks[t.block]; t.sz = b?.s ?? 1; return b?.i ? img(`/icons/block/${t.block}.png`) : null; }));
    sc.tiles.forEach((t, k) => {
      const b = D.blocks[t.block], im = loaded[k], s = t.sz * px;
      g.save(); g.translate(cx(t), cy(t));
      if (b?.r && t.rot) g.rotate(-t.rot * Math.PI / 2);
      if (im) g.drawImage(im, -s / 2, -s / 2, s, s);
      else { g.fillStyle = '#3a3a44'; g.fillRect(-s / 2 + 1, -s / 2 + 1, s - 2, s - 2); }
      g.restore();
    });
    if (overlays) {
      const ov = sc.tiles.map(t => { const c = t.config; const e = c?.t === 'content' ? content(c.ct, c.id) : null; return e?.i ? img(e.i) : null; });
      const ims = await Promise.all(ov);
      sc.tiles.forEach((t, k) => {
        if (!ims[k]) return;
        const s = Math.max(6, Math.min(t.sz, 1.4) * px * 0.6);
        g.fillStyle = '#000a'; g.fillRect(cx(t) - s / 2 - 1, cy(t) - s / 2 - 1, s + 2, s + 2);
        g.drawImage(ims[k], cx(t) - s / 2, cy(t) - s / 2, s, s);
      });
    }
    if (links) {
      const at = new Map(sc.tiles.map(t => [`${t.x},${t.y}`, t]));
      g.lineWidth = Math.max(1, px / 10); g.lineCap = 'round';
      for (const t of sc.tiles) {
        const c = t.config; if (!c) continue;
        const pts = c.t === 'points' ? c.v : c.t === 'point' ? [c.v] : [];
        if (!pts.length) continue;
        const power = c.t === 'points';
        g.strokeStyle = power ? '#ffd37fb0' : '#7fb8ffb0';
        g.beginPath();
        for (const p of pts) {
          const o = at.get(`${t.x + p.x},${t.y + p.y}`); // offsets point at the target's origin tile
          if (!power && !validBridge(t, o)) continue;
          g.moveTo(cx(t), cy(t)); g.lineTo(o ? cx(o) : (t.x + p.x + 0.5) * px, o ? cy(o) : H - (t.y + p.y + 0.5) * px);
        }
        g.stroke();
      }
    }
  }

  function summary(sc) {
    const req = {}, count = {};
    let power = 0;
    for (const t of sc.tiles) {
      const b = D.blocks[t.block];
      count[t.block] = (count[t.block] ?? 0) + 1;
      if (!b) continue;
      for (const [it, a] of Object.entries(b.req)) req[it] = (req[it] ?? 0) + a;
      power += b.p ?? 0;
    }
    return { req, count, power };
  }
  const itemChip = (name, amt) => { const it = D.items[name]; return `<a class="chip" href="${it?.u ?? '#'}">${it?.i ? `<img class="ic" src="${it.i}" alt="">` : ''}<span>${esc(it?.n ?? name)}</span><span class="amt">${fmt(amt)}</span></a>`; };
  const blockChip = (name, n) => { const b = D.blocks[name]; return `<a class="chip" href="${b?.u ?? '#'}" title="${esc(b?.n ?? name)}">${b?.i ? `<img class="ic" src="/icons/block/${name}.png" alt="">` : ''}<span>${esc(b?.n ?? name)}</span><span class="amt">×${n}</span></a>`; };

  // Buttons whose label changes stack every label in one grid cell and show one, so the
  // button keeps the width of its longest label instead of resizing (and shoving its
  // neighbours) when clicked.
  const labelStack = (cur, ...all) => `<span class="lbl">${all.map(t => `<span${t === cur ? ' class="cur"' : ''}>${esc(t)}</span>`).join('')}</span>`;
  const setLabel = (btn, t) => btn.querySelectorAll('.lbl>span').forEach(s => s.classList.toggle('cur', s.textContent === t));
  const COPY = ['Copied ✓', 'Copy failed'], SAVE = ['Add to the library', 'Saving…', 'In the library'];
  async function copyText(text, btn) {
    let ok = false;
    try { await navigator.clipboard.writeText(text); ok = true; } catch {
      const ta = document.createElement('textarea'); ta.value = text; ta.style.position = 'fixed'; ta.style.opacity = '0';
      document.body.append(ta); ta.select(); try { ok = document.execCommand('copy'); } catch {} ta.remove();
    }
    if (btn) { clearTimeout(btn._t); setLabel(btn, COPY[ok ? 0 : 1]); btn._t = setTimeout(() => setLabel(btn, btn.dataset.label), 1500); }
  }

  // ---- shared library (on the server; this browser keeps delete tokens for what it shared) ----
  const API = '/api/blueprints';
  const OLD_KEY = 'mw-blueprints', TOK_KEY = 'mw-blueprint-tokens';
  const tokens = () => { try { return JSON.parse(localStorage.getItem(TOK_KEY) ?? '{}'); } catch { return {}; } };
  const setToken = (id, t) => { try { const m = tokens(); if (t) m[id] = t; else delete m[id]; localStorage.setItem(TOK_KEY, JSON.stringify(m)); } catch {} };
  let LIB = [];
  // the local site and tailnet members can remove anything; public (Funnel) visitors can't
  const sessionP = fetch('/api/session', { cache: 'no-store' }).then(r => (r.ok ? r.json() : {})).catch(() => ({}));
  const lib = () => LIB;
  async function fetchLib() {
    try { const r = await fetch(API, { cache: 'no-store' }); if (r.ok) LIB = await r.json(); } catch {}
    return LIB;
  }
  async function share(str) {
    const r = await fetch(API, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ str }) });
    const j = await r.json().catch(() => ({}));
    if (!r.ok) throw new Error(j.error ?? `server said ${r.status}`);
    if (j.token) setToken(j.id, j.token);
    return j;
  }
  // blueprints saved before the library was shared lived only in this browser: upload them once
  async function migrate() {
    let old; try { old = JSON.parse(localStorage.getItem(OLD_KEY) ?? '[]'); } catch { old = []; }
    if (!old.length) return;
    const left = [];
    for (const e of old.slice().reverse()) { try { await share(e.str); } catch { left.unshift(e); } }
    try { if (left.length) localStorage.setItem(OLD_KEY, JSON.stringify(left)); else localStorage.removeItem(OLD_KEY); } catch {}
  }

  let cur = null; // { str, bytes, sc }
  function fitPx(sc, maxW, maxH = 560) { return Math.max(2, Math.min(32, Math.floor(maxW / sc.width), Math.floor(maxH / sc.height))); }

  // The library blueprint on show lives in the URL hash, like the calculator's settings:
  //   /blueprints/#id=<library id>
  // so it can be linked, and back/forward step through what was opened.
  const baseTitle = document.title;
  const idHash = id => '#' + new URLSearchParams({ id });
  const hashId = () => new URLSearchParams(location.hash.slice(1)).get('id');
  let lastHash = location.hash;
  function setUrl(e, push = true) {
    document.title = e ? `${e.name} · ${baseTitle}` : baseTitle;
    // leave other hashes (an old-style #<schematic string> link) alone unless a library entry replaces them
    if (!e && !hashId()) return;
    const hash = e ? idHash(e.id) : '';
    if (hash === location.hash) return;
    const u = location.pathname + location.search + hash;
    if (push) history.pushState(null, '', u); else history.replaceState(null, '', u);
    lastHash = location.hash;
  }

  async function attachEditor(entry, sc, head) {
    if (!entry || (!tokens()[entry.id] && !(await sessionP).admin)) return;
    const details = document.createElement('details');
    details.className = 'bpv-edit';
    details.innerHTML = `<summary>Edit blueprint</summary>
<form><label>Name<input name="title" required maxlength="200"></label>
<label>Description<textarea name="description" rows="3" maxlength="5000"></textarea></label>
<fieldset class="bpv-tagedit"><legend>Tags</legend><div class="chips"></div>
<input name="newtag" placeholder="Add a text tag (Enter)" maxlength="100" autocomplete="off">
<details class="bpv-iconpick"><summary>Add an icon tag</summary><input type="search" placeholder="Search icons" autocomplete="off"><div class="bpv-icons"></div></details></fieldset>
<div class="bp-actions"><button type="submit">Save changes</button><button type="reset">Cancel</button></div>
<span role="alert" class="bpv-err"></span></form>`;
    const form = details.querySelector('form');
    const { title, description, newtag } = form.elements;
    title.defaultValue = sc.name;
    description.defaultValue = sc.description;
    // tags are edited as chips: the game's icon tags are single glyph characters a text box can't show
    let tags = [...sc.labels];
    const chips = form.querySelector('.bpv-tagedit .chips');
    const drawTags = () => {
      chips.innerHTML = tags.map((t, i) => `<span class="badge" title="${esc(tagText(t, D.glyphs))}">${tagHtml(t, D.glyphs)}<button type="button" data-rm="${i}" aria-label="Remove tag ${esc(tagText(t, D.glyphs))}">✕</button></span>`).join('') || '<span class="muted small">No tags</span>';
    };
    const addTag = t => { t = t.trim(); if (t && !tags.includes(t)) { tags.push(t); drawTags(); } };
    chips.onclick = ev => { const b = ev.target.closest('[data-rm]'); if (b) { tags.splice(+b.dataset.rm, 1); drawTags(); } };
    newtag.onkeydown = ev => { if (ev.key === 'Enter') { ev.preventDefault(); addTag(newtag.value); newtag.value = ''; } };
    const pick = form.querySelector('.bpv-iconpick'), grid = pick.querySelector('.bpv-icons'), search = pick.querySelector('input');
    pick.ontoggle = () => {
      if (!pick.open || grid.childElementCount) return;
      const byRank = ([, a], [, b]) => { for (let k = 0; k < 3; k++) if (a.o[k] !== b.o[k]) return a.o[k] - b.o[k]; return 0; };
      // empty alt: a still-loading icon shows nothing rather than its clipped name (the button carries the name)
      grid.innerHTML = Object.entries(D.glyphs ?? {}).filter(([, g]) => g.i).sort(byRank).map(([cp, g]) =>
        `<button type="button" data-cp="${cp}" title="${esc(g.n)}" aria-label="${esc(g.n)}"><img src="${esc(g.i)}" alt="" loading="lazy"></button>`).join('');
      search.oninput();
    };
    grid.onclick = ev => { const b = ev.target.closest('[data-cp]'); if (b) addTag(String.fromCodePoint(+b.dataset.cp)); };
    search.onkeydown = ev => { if (ev.key === 'Enter') ev.preventDefault(); };
    search.oninput = () => { const q = search.value.trim().toLowerCase(); for (const b of grid.children) b.hidden = !!q && !b.title.toLowerCase().includes(q); };
    drawTags();
    form.onreset = () => { tags = [...sc.labels]; drawTags(); details.open = false; };
    form.onsubmit = async ev => {
      ev.preventDefault();
      const submit = form.querySelector('[type=submit]');
      submit.disabled = true;
      try {
        const edits = { name: title.value, description: description.value };
        if (newtag.value.trim()) { addTag(newtag.value); newtag.value = ''; }
        if (tags.join('\n') !== sc.labels.join('\n')) edits.labels = tags;
        const r = await fetch(`${API}/${encodeURIComponent(entry.id)}`, {
          method: 'PATCH',
          headers: { 'Content-Type': 'application/json', 'X-Delete-Token': tokens()[entry.id] ?? '' },
          body: JSON.stringify(edits),
        });
        const result = await r.json();
        if (!r.ok) throw new Error(result.error ?? `server said ${r.status}`);
        const current = lib().find(e => e.id === entry.id);
        if (current) Object.assign(current, result);
        renderLib();
        if (head.isConnected) {
          ta.value = '';
          await show(result.str, null, false);
        }
      } catch (err) {
        form.querySelector('[role=alert]').textContent = `Couldn't save: ${err.message}`;
      } finally { submit.disabled = false; }
    };
    // Below the action row: appearing after "Add to the library" mustn't push that button down.
    head.parentElement.querySelector(':scope > .bp-actions').after(details);
  }

  async function show(str, bytes, push = true) {
    const out = $('bpv-out'), err = $('bpv-err');
    err.textContent = '';
    let sc;
    try {
      await dataP;
      bytes ??= b64ToBytes(str.trim());
      str ??= bytesToB64(bytes);
      sc = await decode(bytes);
    } catch (e) { out.hidden = true; err.textContent = `Couldn't read that: ${e.message}`; return; }
    cur = { str: str.replace(/\s+/g, ''), bytes, sc };
    const { req, count, power } = summary(sc);
    const unknown = Object.keys(count).filter(b => !D.blocks[b]);
    const inLib = lib().find(e => e.str === cur.str);
    setUrl(inLib, push);
    out.hidden = false;
    out.innerHTML = `<div class="bp"><div class="bp-head"><b class="bpv-name">${esc(sc.name)}</b> <span class="muted">${sc.tiles.length} blocks · ${sc.width}×${sc.height} tiles${power ? ` · uses up to ${fmt(Math.round(power))} power/s` : ''}</span>
${sc.description ? `<p class="bpv-desc">${esc(sc.description)}</p>` : ''}${sc.labels.length ? `<div class="chips">${sc.labels.map(l => `<span class="badge" title="${esc(tagText(l, D.glyphs))}">${tagHtml(l, D.glyphs)}</span>`).join('')}</div>` : ''}</div>
<div class="bpv-canvas"><canvas id="bpv-cv"></canvas><div id="bpv-tip" class="bpv-tip" hidden></div></div>
<div class="bp-actions"><button type="button" id="bpv-copy" data-label="Copy to clipboard">${labelStack('Copy to clipboard', 'Copy to clipboard', ...COPY)}</button><a id="bpv-dl" download="${esc(sc.name.replace(/[^\w.+-]+/g, '_') || 'blueprint')}.msch">Download .msch</a><button type="button" id="bpv-save"${inLib ? ' disabled' : ''}>${labelStack(SAVE[inLib ? 2 : 0], ...SAVE)}</button>
<label class="bpv-chk"><input type="checkbox" id="bpv-links" checked> links</label><label class="bpv-chk"><input type="checkbox" id="bpv-ov" checked> filters</label></div>
<h3>Build cost</h3><div class="chips">${Object.entries(req).sort((a, b) => (D.items[a[0]]?.o ?? 0) - (D.items[b[0]]?.o ?? 0)).map(([k, v]) => itemChip(k, v)).join('') || '<span class="muted">nothing</span>'}</div>
<h3>Blocks</h3><div class="chips">${Object.entries(count).sort((a, b) => b[1] - a[1]).map(([k, v]) => blockChip(k, v)).join('')}</div>
${unknown.length ? `<p class="muted">Not in v${esc(D.version)}: ${unknown.map(esc).join(', ')} (from a mod or another version?)</p>` : ''}</div>`;
    const head = out.querySelector('.bp-head');
    attachEditor(inLib, sc, head);
    const cv = $('bpv-cv'), wrap = cv.parentElement;
    let px = fitPx(sc, wrap.clientWidth - 2);
    const redraw = () => draw(cv, sc, px, { links: $('bpv-links').checked, overlays: $('bpv-ov').checked });
    await redraw();
    $('bpv-links').onchange = $('bpv-ov').onchange = redraw;
    $('bpv-dl').href = URL.createObjectURL(new Blob([bytes], { type: 'application/octet-stream' }));
    $('bpv-copy').onclick = e => copyText(cur.str, e.currentTarget);
    $('bpv-save').onclick = async e => {
      const btn = e.currentTarget; btn.disabled = true; setLabel(btn, SAVE[1]);
      try { await share(cur.str); } catch (x) { btn.disabled = false; setLabel(btn, SAVE[0]); $('bpv-err').textContent = `Couldn't save: ${x.message}`; return; }
      setLabel(btn, SAVE[2]);
      await fetchLib(); renderLib();
      if (!head.isConnected) return;
      const added = lib().find(x => x.str === cur?.str);
      setUrl(added, false);
      attachEditor(added, sc, head);
    };
    // hover: name the block under the cursor
    const tip = $('bpv-tip');
    cv.onmousemove = ev => {
      const r = cv.getBoundingClientRect(), mx = (ev.clientX - r.left) / px, my = sc.height - (ev.clientY - r.top) / px;
      const t = sc.tiles.find(t => { const o = Math.floor((t.sz - 1) / 2), x0 = t.x - o, y0 = t.y - o; return mx >= x0 && mx < x0 + t.sz && my >= y0 && my < y0 + t.sz; });
      if (!t) { tip.hidden = true; return; }
      const c = t.config, ce = c?.t === 'content' ? content(c.ct, c.id) : null;
      tip.textContent = `${D.blocks[t.block]?.n ?? t.block}${ce ? ` · ${ce.n}` : ''}`;
      tip.hidden = false; tip.style.left = `${ev.clientX - wrap.getBoundingClientRect().left + 12}px`; tip.style.top = `${ev.clientY - wrap.getBoundingClientRect().top + 12}px`;
    };
    cv.onmouseleave = () => { tip.hidden = true; };
    out.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
  }

  let selectedTags = [];
  function filterLibrary(cards, labels) {
    const bar = $('bpv-tags'), empty = $('bpv-no-match');
    const tags = [...new Set(labels.flat())].sort((a, b) => tagText(a, D.glyphs).localeCompare(tagText(b, D.glyphs)));
    selectedTags = selectedTags.filter(tag => tags.includes(tag));
    bar.replaceChildren();
    bar.hidden = !tags.length;
    const buttons = tags.map(tag => {
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.innerHTML = tagHtml(tag, D.glyphs);
      btn.title = tagText(tag, D.glyphs);
      btn.onclick = () => {
        selectedTags = selectedTags.includes(tag) ? selectedTags.filter(t => t !== tag) : [...selectedTags, tag];
        apply();
      };
      bar.append(btn);
      return btn;
    });
    const clear = document.createElement('button');
    clear.type = 'button';
    clear.textContent = 'Clear filters';
    clear.onclick = () => { selectedTags = []; apply(); };
    bar.append(clear);
    function apply() {
      buttons.forEach((btn, i) => btn.setAttribute('aria-pressed', String(selectedTags.includes(tags[i]))));
      clear.disabled = !selectedTags.length;
      let count = 0;
      cards.forEach((card, i) => {
        card.hidden = !matchesTags(labels[i], selectedTags);
        if (!card.hidden) count++;
      });
      empty.hidden = !cards.length || count > 0;
    }
    apply();
  }

  async function renderLib() {
    await dataP;
    const l = lib(), box = $('bpv-lib'), mine = tokens(), { admin } = await sessionP;
    $('bpv-lib-empty').hidden = !!l.length;
    $('bpv-tags').hidden = $('bpv-no-match').hidden = true;
    box.innerHTML = l.map((e, i) => `<div class="bpv-card" data-i="${i}"><a class="bpv-thumb" href="${esc(idHash(e.id))}" title="Show"><canvas></canvas></a>
<div class="bpv-cname" title="${esc(e.name)}">${esc(e.name)}</div><div class="muted small">${e.n} blocks · ${e.w}×${e.h}</div>
<div class="bpv-cact"><button type="button" data-copy="${i}" data-label="Copy">${labelStack('Copy', 'Copy', ...COPY)}</button>${mine[e.id] || admin ? `<button type="button" data-del="${i}" title="Remove from the library (${mine[e.id] ? 'you shared this one' : 'admin'})">✕</button>` : ''}</div></div>`).join('');
    const cards = [...box.querySelectorAll('.bpv-card')], labels = cards.map(() => []);
    for (const [i, card] of cards.entries()) {
      if (!card.isConnected) return;
      try {
        const sc = await decodeString(l[i].str);
        labels[i] = sc.labels;
        if (sc.labels.length) {
          const chips = document.createElement('div');
          chips.className = 'chips';
          chips.innerHTML = sc.labels.map(tag => `<span class="badge" title="${esc(tagText(tag, D.glyphs))}">${tagHtml(tag, D.glyphs)}</span>`).join('');
          card.querySelector('.bpv-cact').before(chips);
        }
        draw(card.querySelector('canvas'), sc, fitPx(sc, 150, 110), { links: false, overlays: false })
          .catch(() => card.classList.add('bad'));
      } catch { card.classList.add('bad'); }
    }
    if (!cards.length || cards[0].isConnected) filterLibrary(cards, labels);
  }
  $('bpv-lib').addEventListener('click', ev => {
    const a = ev.target.closest('a.bpv-thumb');
    // already open: the link wouldn't navigate, so just bring it back into view
    if (a && a.hash === location.hash && !$('bpv-out').hidden && !(ev.ctrlKey || ev.metaKey || ev.shiftKey || ev.altKey || ev.button)) { ev.preventDefault(); $('bpv-out').scrollIntoView({ behavior: 'smooth', block: 'nearest' }); return; }
    const b = ev.target.closest('button'); if (!b) return;
    const l = lib();
    if (b.dataset.copy) copyText(l[+b.dataset.copy].str, b);
    else if (b.dataset.del) del(l[+b.dataset.del]);
  });
  async function del(gone) {
    if (!gone || !confirm(`Remove "${gone.name}" from the library for everyone?`)) return;
    const r = await fetch(`${API}/${encodeURIComponent(gone.id)}`, { method: 'DELETE', headers: { 'X-Delete-Token': tokens()[gone.id] ?? '' } }).catch(() => null);
    if (r?.ok || r?.status === 404) setToken(gone.id);
    await fetchLib(); renderLib();
    if (cur?.str === gone.str && !LIB.some(x => x.str === gone.str)) { $('bpv-out').querySelector('.bpv-edit')?.remove(); const s = $('bpv-save'); if (s) { s.disabled = false; setLabel(s, SAVE[0]); } setUrl(null, false); }
  }

  const ta = $('bpv-in');
  $('bpv-paste').onclick = async () => {
    try { const t = await navigator.clipboard.readText(); ta.value = t; show(t); }
    catch { $('bpv-err').textContent = 'The browser blocked clipboard access. Paste into the box instead (Ctrl/⌘+V).'; ta.focus(); }
  };
  ta.addEventListener('paste', () => setTimeout(() => ta.value.trim() && show(ta.value), 0));
  $('bpv-show').onclick = () => ta.value.trim() && show(ta.value);
  const loadFile = async f => { if (!f) return; const bytes = new Uint8Array(await f.arrayBuffer()); ta.value = ''; show(null, bytes); };
  $('bpv-file').onchange = e => loadFile(e.target.files[0]);
  app.addEventListener('dragover', e => { e.preventDefault(); app.classList.add('drag'); });
  app.addEventListener('dragleave', () => app.classList.remove('drag'));
  app.addEventListener('drop', e => { e.preventDefault(); app.classList.remove('drag'); const f = e.dataTransfer.files[0]; if (f) loadFile(f); else { const t = e.dataTransfer.getData('text'); if (t) { ta.value = t; show(t); } } });
  // Open whatever the URL names: #id=<library id>, or an old-style #<schematic string>.
  const libP = migrate().then(fetchLib);
  libP.then(renderLib);
  async function fromUrl() {
    lastHash = location.hash;
    const id = hashId();
    if (id) {
      await libP;
      if (location.hash !== lastHash) return; // moved on while the library loaded
      const e = lib().find(x => x.id === id);
      if (e) { ta.value = ''; show(e.str, null, false); }
      else { $('bpv-out').hidden = true; cur = null; document.title = baseTitle; $('bpv-err').textContent = 'That blueprint is no longer in the library.'; }
    } else if (location.hash.length > 20) {
      const s = decodeURIComponent(location.hash.slice(1)); ta.value = s;
      await libP; // so a schematic that is in the library gets its #id= link
      if (location.hash === lastHash) show(s, null, false);
    } else { $('bpv-out').hidden = true; cur = null; $('bpv-err').textContent = ''; document.title = baseTitle; }
  }
  // clicking a library card follows its #id= link (a new history entry); back/forward and edited URLs land here too
  const onNav = () => { if (location.hash !== lastHash) fromUrl(); };
  window.addEventListener('popstate', onNav);
  window.addEventListener('hashchange', onNav);
  fromUrl();
})(typeof window !== 'undefined' ? window : globalThis);
