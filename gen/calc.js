// Production chain calculator. State lives in the URL hash so links can be shared:
//   #silicon=2&graphite=1&p=serpulo&use.sand=pulverizer&raw=coal,sand
(async () => {
  const D = await fetch('/calc/data.json').then(r => r.json());
  const R = D.resources, B = D.blocks;
  const $ = id => document.getElementById(id);
  const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const fmt = (n, d = 2) => n >= 1000 ? Math.round(n).toLocaleString() : String(+n.toFixed(d));
  const perMin = r => R[r]?.type === 'unit' || R[r]?.type === 'payload';
  const rateTxt = (r, v) => perMin(r) ? `${fmt(v * 60)} <small>/min</small>` : `${fmt(v)} <small>${unitLbl(r)}</small>`;
  const unitLbl = r => R[r]?.type === 'heat' ? 'heat' : R[r]?.type === 'power' ? 'power/s' : R[r]?.type === 'liquid' ? 'units/s' : '/s';
  const ic = (src, cls = 'ic') => src ? `<img class="${cls}" src="${src}" alt="">` : '';
  const resChip = r => `<a class="chip" href="${R[r]?.url ?? '#'}">${ic(R[r]?.icon)}<span>${esc(R[r]?.name ?? r)}</span></a>`;

  const state = { mul: 1, planet: 'serpulo', targets: [], use: {}, raw: new Set(), boostAll: false, boost: {}, selfPower: false, scrap: false, view: 'list' };
  function readHash() {
    const h = new URLSearchParams(location.hash.slice(1));
    state.targets = []; state.use = {}; state.raw = new Set(); state.boostAll = false; state.boost = {}; state.selfPower = false; state.scrap = false; state.view = 'list';
    let planetGiven = false, unitMin = false;
    for (const [k, v] of h) {
      if (k === 'p') { state.planet = v; planetGiven = true; }
      else if (k === 'raw') v.split(',').filter(Boolean).forEach(x => state.raw.add(x));
      else if (k.startsWith('use.')) state.use[k.slice(4)] = v;
      else if (k === 'boost') state.boostAll = v === '1';
      else if (k === 'gen') state.selfPower = v === '1';
      else if (k === 'scrap') state.scrap = v === '1';
      else if (k === 'v') state.view = v === 'tree' ? 'tree' : 'list';
      else if (k === 'u') unitMin = v === 'min';
      else if (k.startsWith('b.')) state.boost[k.slice(2)] = v === '1';
      else if (R[k]) state.targets.push({ res: k, rate: +v || 1 }); // in the URL's unit; converted below
    }
    if (!state.targets.length) state.targets.push({ res: 'silicon', rate: 1 });
    state.mul = unitMin ? 60 : 1;
    if (unitMin) for (const t of state.targets) t.rate /= 60;
    if (!planetGiven) { const p = R[state.targets[0].res]?.planets ?? []; if (p.length && !p.includes(state.planet)) state.planet = p[0]; }
  }
  // Every distinct calculator setup gets its own history entry (back/forward work, and the
  // title names the setup so browser history is readable). Typing a rate replaces the entry
  // instead of piling one up per keystroke.
  let typing = false;
  function writeHash(push = true) {
    const h = new URLSearchParams();
    for (const t of state.targets) h.append(t.res, +(t.rate * state.mul).toFixed(4));
    h.set('p', state.planet);
    for (const [k, v] of Object.entries(state.use)) h.set('use.' + k, v);
    if (state.raw.size) h.set('raw', [...state.raw].join(','));
    if (state.boostAll) h.set('boost', '1');
    if (state.selfPower) h.set('gen', '1');
    if (state.scrap) h.set('scrap', '1');
    if (state.view === 'tree') h.set('v', 'tree');
    if (state.mul === 60) h.set('u', 'min');
    for (const [k, v] of Object.entries(state.boost)) if (v !== state.boostAll) h.set('b.' + k, v ? '1' : '0');
    const hash = '#' + h.toString();
    const fmtRate = t => +(t.rate * state.mul).toFixed(3) + (state.mul === 60 ? '/min' : '/s');
    document.title = state.targets.map(t => `${R[t.res]?.name ?? t.res} ${fmtRate(t)}`).join(' + ') + ' · Calculator · Mindustry Wiki';
    if (hash === location.hash) return;
    if (push && !typing) history.pushState(null, '', hash); else history.replaceState(null, '', hash);
  }

  const onPlanet = r => !state.planet || !r.planets.length || r.planets.includes(state.planet);
  const resOnPlanet = r => !state.planet || !R[r].planets.length || R[r].planets.includes(state.planet);
  // Pools of cryofluid only exist on a few maps, so default to making it instead of pumping it.
  const rarePump = (r, res) => r.kind === 'pump' && res === 'cryofluid' ? 1 : 0;
  const candidates = res => D.recipes.filter(r => r.outputs[res] > 0 && onPlanet(r)).sort((a, b) =>
    rarePump(a, res) - rarePump(b, res) ||
    (a.random ? 1 : 0) - (b.random ? 1 : 0) ||
    Object.keys(a.inputs).length - Object.keys(b.inputs).length ||
    (a.power > 0) - (b.power > 0) ||
    b.outputs[res] - a.outputs[res]);
  const POWER_DEFAULT = { serpulo: 'combustion-generator:coal', erekir: 'turbine-condenser' };
  // "From scrap": prefer the scrap chain (pulverizer, melter, separator, disassembler).
  const SCRAP_PREF = { sand: 'pulverizer', slag: 'melter', copper: 'separator', lead: 'separator', graphite: 'separator', titanium: 'separator', thorium: 'disassembler' };
  const recipeFor = res => {
    const c = candidates(res);
    const want = state.use[res] ?? (state.scrap && SCRAP_PREF[res]) ?? (res === 'power' ? POWER_DEFAULT[state.planet] : null);
    return c.find(r => r.key === want) ?? c.find(r => r.block === want) ?? c[0];
  };
  const recipeLabel = r => B[r.block].name + (r.kind === 'unit' && Object.keys(r.inputs).find(k => R[k]?.type === 'unit') ? ` (from ${R[Object.keys(r.inputs).find(k => R[k]?.type === 'unit')].name})` : '') + (r.note && r.kind === 'unit' ? ` — ${r.note}` : '') + (r.fuel ? ` — ${R[r.fuel]?.name ?? r.fuel}` : '') + (r.random ? ' (random output)' : '');

  // Byproducts (separator outputs, ozone from electrolyzers, ...) go into a shared pool that
  // later demand draws from before building anything new.
  let pool = Object.create(null);
  const snapPool = () => Object.assign(Object.create(null), pool);
  function expand(res, rate, path = []) {
    const node = { res, rate, children: [] };
    if (state.raw.has(res) || path.includes(res) || path.length > 14) { node.leaf = path.includes(res) ? 'loop' : 'supplied'; return node; }
    const avail = res === 'power' ? 0 : pool[res] ?? 0;
    if (avail > 1e-12) {
      const take = Math.min(avail, rate);
      pool[res] = avail - take;
      node.fromBy = take;
      if (rate - take <= 1e-9) { node.leaf = 'byproduct'; return node; }
      rate -= take;
    }
    const r = recipeFor(res);
    if (!r) { node.leaf = 'none'; return node; }
    node.recipe = r;
    node.boosted = !!r.boost && (state.boost[res] ?? state.boostAll);
    const mult = node.boosted ? r.boost.mult : 1;
    node.count = rate / (r.outputs[res] * mult);
    for (const [o, amt] of Object.entries(r.outputs)) if (o !== res && o !== 'power') pool[o] = (pool[o] ?? 0) + amt * node.count * mult;
    const inputs = { ...r.inputs };
    if (node.boosted) inputs[r.boost.res] = (inputs[r.boost.res] ?? 0) + r.boost.rate;
    for (const [inp, amt] of Object.entries(inputs)) node.children.push(expand(inp, amt * node.count, [...path, res]));
    return node;
  }
  function totals(nodes) {
    const t = { buildings: Object.create(null), raw: Object.create(null), power: 0, by: Object.create(null) }; // no prototype: a block is literally called "constructor"
    const walk = n => {
      if (n.leaf) { if (n.leaf !== 'byproduct') t.raw[n.res] = (t.raw[n.res] ?? 0) + n.rate; return; }
      const b = n.recipe.block;
      t.buildings[b] = (t.buildings[b] ?? 0) + n.count;
      t.power += n.recipe.power * n.count;
      for (const [o, amt] of Object.entries(n.recipe.outputs)) if (o !== n.res) t.by[o] = (t.by[o] ?? 0) + amt * n.count * (n.boosted ? n.recipe.boost.mult : 1);
      n.children.forEach(walk);
    };
    nodes.forEach(walk);
    return t;
  }

  // Base resources a chain pulls out of the ground: everything mined/pumped, plus anything supplied.
  function primitives(nodes) {
    const out = Object.create(null);
    const walk = n => {
      if (n.leaf || n.recipe.kind === 'drill' || n.recipe.kind === 'pump' || !Object.keys(n.recipe.inputs).length && n.recipe.kind !== 'power') {
        if (n.res !== 'power' && n.res !== 'heat' && n.leaf !== 'byproduct') out[n.res] = (out[n.res] ?? 0) + n.rate - (n.fromBy ?? 0);
        if (n.leaf) return;
      }
      n.children.forEach(walk);
    };
    nodes.forEach(walk);
    return out;
  }
  // ---- power source comparison ----
  // Solve a self-powered generator chain for `need` power/s with a given generator recipe.
  function solvePower(key, need) {
    const saved = state.use.power;
    state.use.power = key;
    let total = need, node = null;
    const net = state.selfPower || !state.targets.every(t => t.res === 'power');
    const mainPool = pool;
    for (let i = 0; i < 40; i++) {
      pool = Object.create(null);
      node = expand('power', total, []);
      if (!net) break; // gross: generators make exactly `need`, their chain's use is just reported
      const next = need + totals([node]).power;
      if (Math.abs(next - total) < 1e-6) break;
      total = next;
      if (total > need * 1000) { node.diverged = true; break; }
    }
    if (saved === undefined) delete state.use.power; else state.use.power = saved;
    pool = mainPool;
    const T = totals([node]);
    let area = 0, gens = 0, cost = Object.create(null), nb = 0;
    for (const [b, c] of Object.entries(T.buildings)) {
      const n = Math.ceil(c - 1e-9);
      nb += n; area += n * (B[b].size ** 2);
      for (const [it, a] of Object.entries(B[b].req ?? {})) cost[it] = (cost[it] ?? 0) + a * n;
      if (b === node.recipe?.block) gens = n;
    }
    return { key, node, T, area, gens, nb, cost, costTotal: Object.values(cost).reduce((a, b) => a + b, 0), selfUse: T.power, gross: total };
  }
  let cmpSort = { col: 'area', dir: 1 };
  function compareHtml(need) {
    const rows = candidates('power').map(r => ({ r, ...solvePower(r.key, need) })).filter(x => x.node.recipe && !x.node.diverged);
    for (const x of rows) {
      x.prim = primitives([x.node]);
      x.items = Object.entries(x.prim).filter(([k]) => R[k]?.type === 'item').reduce((t, [, v]) => t + v, 0);
      x.liquids = Object.entries(x.prim).filter(([k]) => R[k]?.type === 'liquid').reduce((t, [, v]) => t + v, 0);
    }
    const val = { gens: x => x.gens, nb: x => x.nb, area: x => x.area, cost: x => x.costTotal, self: x => x.selfUse,
      fuel: x => x.items + x.liquids / 1000, liquid: x => x.liquids + x.items / 1000 };
    // "res:<name>" sorts by one raw resource; options that don't use it at all come first
    const sortVal = x => cmpSort.col.startsWith('res:') ? (x.prim[cmpSort.col.slice(4)] ?? 0) : val[cmpSort.col](x);
    rows.sort((a, b) => (sortVal(a) - sortVal(b)) * cmpSort.dir);
    const cur = recipeFor('power');
    const th = (col, label, title = '') => `<th data-cmp="${col}" title="${title}" class="${cmpSort.col === col ? (cmpSort.dir > 0 ? 'asc' : 'desc') : ''}">${label}</th>`;
    const topCost = c => Object.entries(c).sort((a, b) => b[1] - a[1]).map(([it, a]) => `<span class="ci" title="${esc(R[it]?.name ?? it)}">${ic(R[it]?.icon)}${fmt(a, 0)}</span>`).join('');
    return `<section class="cmp"><h2>Compare power sources <small class="muted">for ${fmt(need)} power/s</small></h2>
<p class="muted small">Every generator on ${esc(state.planet || 'any planet')} supplying ${fmt(need)} power/s${state.selfPower || !state.targets.every(t => t.res === 'power') ? ' net (generators also cover the power their fuel chain uses)' : ' gross (tick “Net power” to also cover the fuel chain’s own power use)'}, including whatever its fuel chain needs (drills, pumps, crafters). Uses your drill-boost, recipe and “supplied” choices. Click a column to sort, a row to use it.</p>
<table class="data cmptable"><thead><tr><th>Generator</th>${th('gens', 'Generators')}${th('nb', 'All buildings', 'Generators plus their whole fuel chain')}${th('area', 'Area', 'Tiles covered by all buildings')}${th('cost', 'Build cost', 'Total items to build everything')}${th('self', 'Self use', 'Power the fuel chain eats (already included)')}<th class="fuelth ${cmpSort.col === 'fuel' || cmpSort.col === 'liquid' || cmpSort.col.startsWith('res:') ? (cmpSort.dir > 0 ? 'asc' : 'desc') : ''}">Fuel (from raw)
<div class="fuelsort">sort: <a data-cmp="fuel" class="${cmpSort.col === 'fuel' ? 'on' : ''}" title="Total mined items per second">items${cmpSort.col === 'fuel' ? (cmpSort.dir > 0 ? ' ▲' : ' ▼') : ''}</a> · <a data-cmp="liquid" class="${cmpSort.col === 'liquid' ? 'on' : ''}" title="Total pumped liquid per second">liquids${cmpSort.col === 'liquid' ? (cmpSort.dir > 0 ? ' ▲' : ' ▼') : ''}</a>${cmpSort.col.startsWith('res:') ? ` · <b>${ic(R[cmpSort.col.slice(4)]?.icon)}${esc(R[cmpSort.col.slice(4)]?.name ?? '')}${cmpSort.dir > 0 ? ' ▲' : ' ▼'}</b>` : ''}<span class="muted"> · or click an icon</span></div></th><th>Notes</th></tr></thead><tbody>
${rows.map(x => `<tr data-usepower="${x.key}" class="${x.r === cur ? 'cur' : ''}"><td class="nm">${ic(B[x.r.block].icon)} ${esc(recipeLabel(x.r))}</td>
<td class="n"><b>${x.gens}</b></td><td class="n">${x.nb}</td><td class="n">${fmt(x.area, 0)}</td>
<td class="n"><b>${fmt(x.costTotal, 0)}</b><div class="costs">${topCost(x.cost)}</div></td>
<td class="n">${x.selfUse > 1e-6 ? fmt(x.selfUse) : '—'}</td>
<td>${x.items > 0 ? `<div class="fueltot"><b>${fmt(x.items)}</b> items/s${x.liquids > 0 ? ` · <b>${fmt(x.liquids)}</b> liquid/s` : ''}</div>` : x.liquids > 0 ? `<div class="fueltot"><b>${fmt(x.liquids)}</b> liquid/s</div>` : ''}${Object.entries(x.prim).filter(([, v]) => v > 1e-9).sort((a, b) => b[1] - a[1]).map(([r2, v]) => `<span class="ci sortable-res${cmpSort.col === 'res:' + r2 ? ' on' : ''}" data-cmp="res:${r2}" title="Sort by ${esc(R[r2]?.name ?? r2)}">${ic(R[r2]?.icon)}${fmt(v)}${R[r2]?.type === 'liquid' ? '' : '/s'}</span>`).join('') || '<span class="muted">free</span>'}</td>
<td class="muted small">${esc(x.r.note ?? '')}</td></tr>`).join('')}</tbody></table></section>`;
  }

  // ---- tree view: raw resources on the left flowing right into what you're making ----
  function flowHtml(roots) {
    const W = 196, H = 66, GX = 64, GY = 10, PAD = 12;
    const items = [];
    let slot = 0, maxDepth = 0;
    const depthOf = (n, d) => { maxDepth = Math.max(maxDepth, d); n.children.forEach(c => depthOf(c, d + 1)); };
    roots.forEach(r => depthOf(r, 0));
    const place = (n, d) => {
      const kids = n.children.map(c => place(c, d + 1));
      const y = kids.length ? (kids[0].y + kids.at(-1).y) / 2 : slot++ * (H + GY);
      const it = { n, d, x: PAD + (maxDepth - d) * (W + GX), y: y + PAD, kids };
      items.push(it);
      return { y, it };
    };
    const tops = roots.map(r => { const p = place(r, 0); slot += 0.6; return p; });
    const width = PAD * 2 + (maxDepth + 1) * (W + GX) - GX, height = PAD * 2 + Math.max(1, slot) * (H + GY);
    const edges = [], cards = [];
    for (const it of items) {
      for (const k of it.kids) {
        const c = k.it, x1 = c.x + W, y1 = c.y + H / 2, x2 = it.x, y2 = it.y + H / 2, mx = (x1 + x2) / 2;
        edges.push(`<path d="M${x1} ${y1}C${mx} ${y1} ${mx} ${y2} ${x2 - 6} ${y2}"/>`);
      }
      const n = it.n, res = R[n.res] ?? {};
      let bottom;
      if (n.leaf === 'supplied') bottom = '<span class="muted">supplied</span>';
      else if (n.leaf === 'byproduct') bottom = '<span class="byp">♻ byproduct</span>';
      else if (n.leaf === 'loop') bottom = '<span class="muted">loop</span>';
      else if (n.leaf === 'none') bottom = '<span class="muted">raw</span>';
      else { const b = B[n.recipe.block]; bottom = `${ic(b.icon)}<b>${Math.ceil(n.count - 1e-9)}×</b><span class="fb">${esc(b.name)}</span>${n.boosted ? `<span class="fboost" title="boosted">${ic(R[n.recipe.boost.res]?.icon)}</span>` : ''}${n.recipe.power ? `<span class="pw">⚡${fmt(n.recipe.power * n.count, 0)}</span>` : ''}`; }
      cards.push(`<div class="fcard${it.d === 0 ? ' root' : ''}${n.leaf ? ' leaf' : ''}" style="left:${it.x}px;top:${it.y}px;width:${W}px;height:${H}px">
<a class="ftop" href="${res.url ?? '#'}">${ic(res.icon)}<span>${esc(res.name ?? n.res)}</span><b>${rateTxt(n.res, n.rate)}</b></a><div class="fbot">${bottom}</div></div>`);
    }
    return `<div class="flow-wrap"><div class="flow" style="width:${width}px;height:${height}px"><svg width="${width}" height="${height}"><defs><marker id="farr" viewBox="0 0 8 8" refX="2" refY="4" markerWidth="7" markerHeight="7" orient="auto"><path d="M0 0L8 4L0 8z" fill="#6a6a74"/></marker></defs><g class="fedges">${edges.join('').replace(/"\/>/g, '" marker-end="url(#farr)"/>')}</g></svg>${cards.join('')}</div></div>
<p class="muted small">Resources flow left to right into what you're making. Switch recipes, boosts and “supplied” in the list view.</p>`;
  }

  function nodeHtml(n, depth = 0) {
    const opts = candidates(n.res);
    const rate = `<span class="rate">${rateTxt(n.res, n.rate)}</span>`;
    let right;
    if (n.leaf === 'loop') right = '<span class="muted">(loop — supplied by the chain above)</span>';
    else if (n.leaf === 'none') right = '<span class="muted">raw / no recipe on this planet</span>';
    else if (n.leaf === 'supplied') right = `<span class="muted">supplied</span>`;
    else if (n.leaf === 'byproduct') right = `<span class="byp" title="Made as a side output elsewhere in this chain">♻ covered by byproducts</span>`;
    else {
      const b = B[n.recipe.block];
      right = `<span class="bld">${ic(b.icon)}<b>${Math.ceil(n.count - 1e-9)}×</b> <span class="muted">(${fmt(n.count)})</span></span>
${opts.length > 1 ? `<select class="pick" data-res="${n.res}">${opts.map(o => `<option value="${o.key}"${o === n.recipe ? ' selected' : ''}>${esc(recipeLabel(o))}</option>`).join('')}</select>` : `<a href="${b.url}">${esc(b.name)}</a>`}
${n.recipe.boost ? `<label class="boost${n.boosted ? ' on' : ''}" title="Boost with ${esc(R[n.recipe.boost.res]?.name ?? '')}: ${fmt(n.recipe.boost.mult)}× speed for ${fmt(n.recipe.boost.rate)} ${unitLbl(n.recipe.boost.res)} per drill"><input type="checkbox" data-boost="${n.res}"${n.boosted ? ' checked' : ''}>${ic(R[n.recipe.boost.res]?.icon)} ${fmt(n.recipe.boost.mult)}×</label>` : ''}
${n.fromBy ? `<span class="byp" title="Made as a side output elsewhere in this chain">♻ ${fmt(perMin(n.res) ? n.fromBy * 60 : n.fromBy)} from byproducts</span>` : ''}
${n.recipe.power ? `<span class="pw">⚡ ${fmt(n.recipe.power * n.count)}/s</span>` : ''}${n.recipe.note ? `<span class="muted note">${esc(n.recipe.note)}</span>` : ''}`;
    }
    const sup = n.leaf === 'loop' || n.leaf === 'none' || n.leaf === 'byproduct' || depth === 0 ? '' : `<label class="sup" title="I'll supply this myself"><input type="checkbox" data-raw="${n.res}"${state.raw.has(n.res) ? ' checked' : ''}> supplied</label>`;
    return `<li><div class="row">${resChip(n.res)}${rate}<span class="arrow">←</span>${right}${sup}</div>${n.children.length ? `<ul>${n.children.map(c => nodeHtml(c, depth + 1)).join('')}</ul>` : ''}</li>`;
  }

  function render(push = true) {
    writeHash(push);
    renderSetup();
    renderOut();
  }
  const GROUPS = [['item', 'Items'], ['liquid', 'Liquids'], ['unit', 'Units'], ['payload', 'Payload blocks'], ['power', 'Power'], ['heat', 'Heat']];
  const makeable = () => Object.entries(R).filter(([k]) => resOnPlanet(k) && D.recipes.some(r => r.outputs[k] && onPlanet(r)));
  const typeLabel = k => ({ item: 'Item', liquid: 'Liquid', unit: 'Unit', payload: 'Payload block', power: 'Power', heat: 'Heat' })[R[k]?.type] ?? '';
  function renderSetup() {
    document.querySelectorAll('#c-planet-seg button').forEach(b => b.classList.toggle('on', b.dataset.planet === state.planet));
    document.querySelectorAll('#c-unit-seg button').forEach(b => b.classList.toggle('on', +b.dataset.mul === state.mul));
    $('c-boost').checked = state.boostAll;
    $('c-scrap').checked = state.scrap;
    $('c-scrap-wrap').hidden = state.planet === 'erekir';
    // When we're only making power, the same toggle means "net": generators also power
    // their own fuel chain. Unticked, the target is gross generator output.
    const onlyPower = state.targets.every(t => t.res === 'power');
    $('c-selfpower-label').textContent = onlyPower ? 'Net power' : 'Make our own power';
    $('c-selfpower-hint').textContent = onlyPower ? 'generators also power their own fuel chain' : 'add generators';
    $('c-selfpower').checked = state.selfPower;
    $('c-targets').innerHTML = state.targets.map((t, i) => {
      return `<div class="target">
<button type="button" class="tpick" data-ti="${i}" aria-haspopup="listbox">${ic(R[t.res]?.icon, 'tpic')}<span class="tname"><b>${esc(R[t.res]?.name ?? t.res)}</b><small>${typeLabel(t.res)}</small></span><span class="caret">▾</span></button>
<div class="rate-box"><button type="button" class="step" data-ti="${i}" data-step="-1" aria-label="less">−</button><input class="t-rate" data-ti="${i}" type="number" min="0" step="any" inputmode="decimal" value="${+(t.rate * state.mul).toFixed(4)}" aria-label="rate"><button type="button" class="step" data-ti="${i}" data-step="1" aria-label="more">+</button><span class="unit">${state.mul === 60 ? 'per min' : (R[t.res]?.type === 'liquid' ? 'units/s' : R[t.res]?.type === 'power' ? 'power/s' : R[t.res]?.type === 'heat' ? 'heat' : 'per sec')}</span></div>
${i > 0 ? `<button type="button" class="t-del" data-ti="${i}" aria-label="remove" title="Remove">✕</button>` : ''}</div>`;
    }).join('');
  }
  // ---- custom target picker ----
  let popFor = null;
  function openPicker(ti, btn) {
    popFor = ti;
    const pop = $('c-pop'), box = $('calc').getBoundingClientRect(), r = btn.getBoundingClientRect();
    pop.hidden = false;
    pop.style.left = `${Math.max(0, Math.min(r.left - box.left, box.width - pop.offsetWidth))}px`;
    pop.style.top = `${r.bottom - box.top + 6}px`;
    $('c-pop-q').value = '';
    fillPicker('');
    $('c-pop-q').focus();
  }
  function closePicker() { $('c-pop').hidden = true; popFor = null; }
  function fillPicker(q) {
    const t = q.trim().toLowerCase();
    const cur = state.targets[popFor]?.res;
    const list = makeable().filter(([k, v]) => !t || v.name.toLowerCase().includes(t) || k.includes(t));
    $('c-pop-list').innerHTML = GROUPS.map(([g, label]) => {
      const o = list.filter(([, v]) => v.type === g);
      return o.length ? `<div class="pop-group"><div class="pop-h">${label}</div><div class="pop-grid">${o.map(([k, v]) => `<button type="button" class="pop-item${k === cur ? ' cur' : ''}" data-res="${k}" title="${esc(v.name)}">${ic(v.icon)}<span>${esc(v.name)}</span></button>`).join('')}</div></div>` : '';
    }).join('') || '<p class="muted pop-empty">Nothing matches.</p>';
    $('c-pop-list').querySelector('.pop-item')?.classList.add('first');
  }
  function pickTarget(res) {
    const t = state.targets[popFor];
    if (!t) return;
    const wasUnit = perMin(t.res);
    t.res = res;
    if (perMin(res) && !wasUnit && state.mul === 1 && state.targets.length === 1) { state.mul = 60; t.rate = 1 / 60; }
    closePicker();
    render();
  }
  function renderOut() {
    pool = Object.create(null);
    const onlyPower = state.targets.every(t => t.res === 'power');
    // A power target is net output: gross it up until it also covers its own fuel chain's power.
    const expandTarget = t => {
      if (t.res !== 'power' || !state.selfPower) return expand(t.res, t.rate);
      let need = t.rate, node = null;
      const snap = snapPool();
      for (let i = 0; i < 40; i++) {
        pool = Object.assign(Object.create(null), snap);
        node = expand('power', need, []);
        const next = t.rate + totals([node]).power;
        if (Math.abs(next - need) < 1e-6 || next > t.rate * 1000) break;
        need = next;
      }
      return node;
    };
    const nodes = state.targets.map(expandTarget);
    let T = totals(nodes);
    let genNode = null;
    if (state.selfPower && !onlyPower && T.power > 0) {
      // generators may need power themselves (pumps, impact reactor...), so iterate to a fixed point
      const base = T.power;
      let need = base;
      const snap = snapPool();
      for (let i = 0; i < 40; i++) {
        pool = Object.assign(Object.create(null), snap);
        genNode = expand('power', need, []);
        const extra = totals([genNode]).power;
        const next = base + extra;
        if (Math.abs(next - need) < 1e-6) break;
        need = next;
        if (need > base * 1000) break;
      }
      genNode.selfPower = true;
      nodes.push(genNode);
      T = totals(nodes);
    }
    const produced = nodes.filter(n => n.res === 'power').reduce((t, n) => t + n.rate, 0);
    const powerTarget = state.targets.filter(t => t.res === 'power').reduce((a, t) => a + t.rate, 0);
    const cmpNeed = powerTarget || (state.selfPower && !onlyPower ? T.power - (genNode ? totals([genNode]).power : 0) : 0);
    $('c-compare').innerHTML = cmpNeed > 0 ? compareHtml(cmpNeed) : '';
    const bl = Object.entries(T.buildings).sort((a, b) => b[1] - a[1]);
    const raws = Object.entries(primitives(nodes)).filter(([, v]) => v > 1e-9).sort((a, b) => b[1] - a[1]);
    const by = Object.entries(pool).filter(([, v]) => v > 1e-9); // byproducts nobody used
    $('c-out').innerHTML = `<div class="calc-sum">
<div class="sumcard"><h3>Buildings</h3>${bl.map(([b, c]) => `<div class="sline"><a href="${B[b].url}">${ic(B[b].icon)}${esc(B[b].name)}</a><b>${Math.ceil(c - 1e-9)}</b></div>`).join('') || '<p class="muted">none</p>'}</div>
<div class="sumcard"><h3>Power</h3><div class="big">⚡ ${fmt(T.power)}<small> power/s used</small></div>
${produced ? `<div class="muted">${fmt(produced)} power/s generated${genNode ? ' by the generators below' : ''}${produced - T.power > 1e-6 ? ` · <b class="yes">${fmt(produced - T.power)}/s ${powerTarget && state.selfPower ? 'net output' : 'spare'}</b>` : ''}</div>` : ''}
${raws.length ? `<h3>Raw inputs</h3>${raws.map(([r, v]) => `<div class="sline">${resChip(r)}<b>${rateTxt(r, v)}</b></div>`).join('')}` : ''}
${by.length ? `<h3>Byproducts</h3>${by.map(([r, v]) => `<div class="sline">${resChip(r)}<b>${rateTxt(r, v)}</b></div>`).join('')}` : ''}</div></div>
<div class="chain-head"><h2>Production chain</h2><div class="seg" id="c-view-seg"><button type="button" data-view="list" class="${state.view === 'tree' ? '' : 'on'}">☰ List</button><button type="button" data-view="tree" class="${state.view === 'tree' ? 'on' : ''}">⑂ Tree</button></div></div>
${state.view === 'tree' ? flowHtml(nodes) : `<ul class="ctree">${nodes.map(n => n.selfPower ? `<li class="gen-head muted">Power for everything above:</li>${nodeHtml(n)}` : nodeHtml(n)).join('')}</ul>`}
<p class="muted small">Drills assume fully covered ore; boosts only where ticked. Fractional numbers in brackets show exact need; build the rounded-up count.</p>`;
  }

  // events
  const typed = () => { const was = typing; typing = true; return !was; };
  document.addEventListener('focusout', e => { if (e.target.classList?.contains('t-rate')) typing = false; });
  $('c-planet-seg').addEventListener('click', e => { const b = e.target.closest('button'); if (!b) return; state.planet = b.dataset.planet; state.targets = state.targets.filter(t => resOnPlanet(t.res)); if (!state.targets.length) state.targets.push({ res: 'silicon', rate: 1 }); render(); });
  $('c-unit-seg').addEventListener('click', e => { const b = e.target.closest('button'); if (!b) return; state.mul = +b.dataset.mul; render(); });
  $('c-add').addEventListener('click', () => { const used = new Set(state.targets.map(t => t.res)); const next = ['graphite', 'silicon', 'metaglass', 'titanium'].find(r => !used.has(r) && resOnPlanet(r)) ?? 'silicon'; state.targets.push({ res: next, rate: 1 / state.mul }); render(); });
  $('c-targets').addEventListener('click', e => {
    const pick = e.target.closest('.tpick');
    if (pick) { e.stopPropagation(); if (popFor === +pick.dataset.ti && !$('c-pop').hidden) closePicker(); else openPicker(+pick.dataset.ti, pick); return; }
    const st = e.target.closest('.step');
    if (st) {
      const t = state.targets[+st.dataset.ti], v = t.rate * state.mul, d = +st.dataset.step;
      const nv = v < 1 || (v === 1 && d < 0) ? (d > 0 ? v * 2 : v / 2) : Math.max(0, Math.round(v) + d);
      t.rate = +nv.toFixed(4) / state.mul; render(); return;
    }
    const del = e.target.closest('.t-del');
    if (del) { state.targets.splice(+del.dataset.ti, 1); render(); }
  });
  $('c-targets').addEventListener('input', e => {
    const t = e.target; if (!t.classList.contains('t-rate') || !(+t.value >= 0) || t.value === '') return;
    state.targets[+t.dataset.ti].rate = +t.value / state.mul;
    const first = typed(); typing = !first; writeHash(first); typing = true; renderOut();
  });
  $('c-pop-q').addEventListener('input', e => fillPicker(e.target.value));
  $('c-pop-q').addEventListener('keydown', e => {
    if (e.key === 'Escape') closePicker();
    else if (e.key === 'Enter') { const f = $('c-pop-list').querySelector('.pop-item'); if (f) pickTarget(f.dataset.res); }
  });
  $('c-pop-list').addEventListener('click', e => { const b = e.target.closest('.pop-item'); if (b) pickTarget(b.dataset.res); });
  document.addEventListener('click', e => { if (!$('c-pop').hidden && !e.target.closest('#c-pop') && !e.target.closest('.tpick')) closePicker(); });
  document.addEventListener('keydown', e => { if (e.key === 'Escape' && !$('c-pop').hidden) closePicker(); });
  document.addEventListener('change', e => {
    const t = e.target;
    if (t.classList.contains('pick')) { state.use[t.dataset.res] = t.value; render(); }
    else if (t.dataset.boost) { state.boost[t.dataset.boost] = t.checked; render(); }
    else if (t.id === 'c-scrap') { state.scrap = t.checked; render(); }
    else if (t.id === 'c-selfpower') { state.selfPower = t.checked; render(); }
    else if (t.id === 'c-boost') { state.boostAll = t.checked; state.boost = {}; render(); }
    else if (t.dataset.raw) { t.checked ? state.raw.add(t.dataset.raw) : state.raw.delete(t.dataset.raw); render(); }
  });
  document.addEventListener('click', e => {
    const vb = e.target.closest('#c-view-seg button');
    if (vb) { state.view = vb.dataset.view; render(); return; }
    const th = e.target.closest('[data-cmp]');
    if (th) { e.stopPropagation(); cmpSort = { col: th.dataset.cmp, dir: cmpSort.col === th.dataset.cmp ? -cmpSort.dir : 1 }; render(); return; }
    const tr = e.target.closest('tr[data-usepower]');
    if (tr && !e.target.closest('a')) { state.use.power = tr.dataset.usepower; render(); document.querySelector('#c-out h2')?.scrollIntoView({ behavior: 'smooth' }); }
  });
  const fromUrl = () => { typing = false; readHash(); render(false); };
  window.addEventListener('popstate', fromUrl);
  window.addEventListener('hashchange', fromUrl);
  readHash(); render(false);
})();
