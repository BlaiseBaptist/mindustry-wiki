// Production chain calculator. State lives in the URL hash so links can be shared:
//   #silicon=2&graphite=1&p=serpulo&use.sand=pulverizer&raw=coal,sand
(async () => {
  const workerUrl = typeof document !== 'undefined' ? document.currentScript?.dataset.blueprintWorker : null;
  const D = await fetch('/calc/data.json').then(r => r.json());
  const R = D.resources, B = D.blocks;
  const $ = id => document.getElementById(id);
  const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  // Keep fractional feeds (including loop make-up inputs) from rounding away.
  const fmtFeed = v => v > 0 && v < 1 ? String(+v.toPrecision(4)) : fmt(v);
  const fmt = (n, d = 2) => n >= 1000 ? Math.round(n).toLocaleString() : String(+n.toFixed(d));
  const perMin = r => R[r]?.type === 'unit' || R[r]?.type === 'payload';
  const rateTxt = (r, v) => perMin(r) ? `${fmtFeed(v * 60)} <small>/min</small>` : `${fmtFeed(v)} <small>${unitLbl(r)}</small>`;
  const unitLbl = r => R[r]?.type === 'heat' ? 'heat' : R[r]?.type === 'power' ? 'power/s' : R[r]?.type === 'liquid' ? 'units/s' : '/s';
  const ic = (src, cls = 'ic') => src ? `<img class="${cls}" src="${src}" alt="">` : '';
  // Building counts: round up, but forgive float noise so an exact 11 doesn't show as 12.
  const tol = c => 1e-6 * Math.max(1, c);
  const ceilN = c => c > 0 ? Math.max(1, Math.ceil(c - tol(c))) : 0;
  const isWhole = c => Math.round(c) > 0 && Math.abs(c - Math.round(c)) <= tol(c);
  // Drills and pumps are counted by the ore or liquid tiles they cover (output scales with tiles), not by building.
  const perTile = r => (r.kind === 'drill' || r.kind === 'pump') && r.tiles > 0 ? r.tiles : 0;
  const shown = (r, count) => perTile(r) ? count * r.tiles : count;
  const countTxt = (r, count) => perTile(r) ? `${ceilN(count * r.tiles)} tiles` : `${ceilN(count)}×`;
  // URL numbers: 4 decimals normally, more when that would lose an exact building count.
  const urlNum = v => { const a = +v.toFixed(4); return Math.abs(a - v) <= 1e-9 * Math.abs(v) ? a : +v.toPrecision(10); };
  const resChip = r => `<a class="chip" href="${R[r]?.url ?? '#'}">${ic(R[r]?.icon)}<span>${esc(R[r]?.name ?? r)}</span></a>`;

  const state = { mul: 1, planet: 'serpulo', targets: [], use: {}, raw: new Set(), boostAll: false, boost: {}, selfPower: false, scrap: false, noExcess: false, vaultIn: false, view: 'list', od: '', odFuel: false, imp: new Set(), def: { drill: '', pump: '' } };
  function readHash(hash = location.hash) {
    const h = new URLSearchParams(hash.replace(/^#/, ''));
    state.targets = []; state.use = {}; state.raw = new Set(); state.boostAll = false; state.boost = {}; state.selfPower = false; state.scrap = false; state.noExcess = false; state.vaultIn = false; state.view = 'list'; state.od = ''; state.odFuel = false; state.imp = new Set(); state.def = { drill: '', pump: '' };
    let planetGiven = false, unitMin = false;
    const pins = {};
    for (const [k, v] of h) {
      if (k === 'p') { state.planet = v; planetGiven = true; }
      else if (k === 'raw') v.split(',').filter(Boolean).forEach(x => state.raw.add(x));
      else if (k.startsWith('use.')) state.use[k.slice(4)] = v;
      else if (k === 'boost') state.boostAll = v === '1';
      else if (k === 'gen') state.selfPower = v === '1';
      else if (k === 'scrap') state.scrap = v === '1';
      else if (k === 'nx') state.noExcess = v === '1';
      else if (k === 'vault') state.vaultIn = v === '1';
      else if (k === 'v') state.view = v === 'tree' ? 'tree' : 'list';
      else if (k === 'od') state.od = v;
      else if (k === 'odf') state.odFuel = v === '1';
      else if (k === 'drill' || k === 'pump') state.def[k] = v;
      else if (k === 'imp') v.split(',').filter(x => R[x]).forEach(x => state.imp.add(x));
      else if (k === 'u') unitMin = v === 'min';
      else if (k.startsWith('b.')) state.boost[k.slice(2)] = v === '1';
      else if (k.startsWith('n.')) { const n = +v; if (v.trim() && Number.isFinite(n) && n > 0) pins[k.slice(2)] = n; }
      else if (Object.hasOwn(R, k)) {
        const rate = +v;
        state.targets.push({ res: k, rate: v.trim() && Number.isFinite(rate) && rate >= 0 ? rate : 1 }); // converted below
      }
    }
    for (const t of state.targets) if (pins[t.res]) t.pin = pins[t.res];
    if (!state.targets.length) state.targets.push({ res: 'silicon', rate: 1 });
    state.mul = unitMin ? 60 : 1;
    if (unitMin) for (const t of state.targets) t.rate /= 60;
    if (!planetGiven) { const p = R[(state.targets.find(t => t.rate > 0) ?? state.targets[0]).res]?.planets ?? []; if (p.length && !p.includes(state.planet)) state.planet = p[0]; }
  }
  // Every distinct calculator setup gets its own history entry (back/forward work, and the
  // title names the setup so browser history is readable). Typing a rate replaces the entry
  // instead of piling one up per keystroke.
  let typing = false;
  function hashOf() {
    const h = new URLSearchParams();
    for (const t of state.targets) h.append(t.res, urlNum(t.rate * state.mul));
    for (const t of state.targets) if (t.pin) h.set('n.' + t.res, urlNum(t.pin));
    h.set('p', state.planet);
    for (const [k, v] of Object.entries(state.use)) h.set('use.' + k, v);
    if (state.raw.size) h.set('raw', [...state.raw].join(','));
    if (state.boostAll) h.set('boost', '1');
    if (state.selfPower) h.set('gen', '1');
    if (state.scrap) h.set('scrap', '1');
    if (state.noExcess) h.set('nx', '1');
    if (state.vaultIn) h.set('vault', '1');
    if (state.view === 'tree') h.set('v', 'tree');
    if (state.od) h.set('od', state.od);
    if (state.od && state.odFuel) h.set('odf', '1');
    for (const k of DEF_KINDS) if (state.def[k]) h.set(k, state.def[k]);
    if (state.imp.size) h.set('imp', [...state.imp].join(','));
    if (state.mul === 60) h.set('u', 'min');
    for (const [k, v] of Object.entries(state.boost)) if (v !== state.boostAll) h.set('b.' + k, v ? '1' : '0');
    return '#' + h.toString();
  }
  function writeHash(push = true) {
    const hash = hashOf();
    const fmtRate = t => urlNum(t.rate * state.mul) + (state.mul === 60 ? '/min' : '/s');
    document.title = state.targets.map(t => `${R[t.res]?.name ?? t.res} ${fmtRate(t)}`).join(' + ') + ' · Calculator · Mindustry Wiki';
    if (hash === location.hash) return;
    if (push && !typing) history.pushState(null, '', hash); else history.replaceState(null, '', hash);
  }

  const onPlanet = r => !state.planet || !r.planets.length || r.planets.includes(state.planet);
  const resOnPlanet = r => !state.planet || !R[r].planets.length || R[r].planets.includes(state.planet);
  // Pools of cryofluid only exist on a few maps, so default to making it instead of pumping it.
  const rarePump = (r, res) => r.kind === 'pump' && res === 'cryofluid' ? 1 : 0;
  // Water extractors don't need a pool.
  const floorWater = (r, res) => res === 'water' && r.kind === 'pump' && !r.anywhere ? 1 : 0;
  const candidates = res => D.recipes.filter(r => r.outputs[res] > 0 && onPlanet(r)).sort((a, b) =>
    (a.kind === 'import') - (b.kind === 'import') ||
    rarePump(a, res) - rarePump(b, res) ||
    floorWater(a, res) - floorWater(b, res) ||
    (a.random ? 1 : 0) - (b.random ? 1 : 0) ||
    Object.keys(a.inputs).length - Object.keys(b.inputs).length ||
    (a.power > 0) - (b.power > 0) ||
    b.outputs[res] - a.outputs[res]);
  // Dropdown order: keep each kind (drills, crafters, imports...) where the ranking puts it,
  // but list same-kind options in game order (Mechanical, Pneumatic, Laser, Airblast).
  const recipeIdx = new Map(D.recipes.map((r, i) => [r, i]));
  const pickOrder = opts => {
    const kindRank = new Map();
    opts.forEach(o => { if (!kindRank.has(o.kind)) kindRank.set(o.kind, kindRank.size); });
    return [...opts].sort((a, b) => kindRank.get(a.kind) - kindRank.get(b.kind) || recipeIdx.get(a) - recipeIdx.get(b));
  };
  const POWER_DEFAULT = { serpulo: 'combustion-generator:coal', erekir: 'chemical-combustion-chamber' };
  // "From scrap": prefer the scrap chain (pulverizer, melter, separator, disassembler).
  const SCRAP_PREF = { sand: 'pulverizer', slag: 'melter', copper: 'separator', lead: 'separator', graphite: 'separator', titanium: 'separator', thorium: 'disassembler' };
  // Default drill / pump: blocks that mine or pump more than one resource on this planet
  // (so not cliff crushers or water/oil extractors).
  const DEF_KINDS = ['drill', 'pump'];
  const defBlocks = kind => {
    const n = new Map();
    for (const r of D.recipes) if (r.kind === kind && onPlanet(r)) n.set(r.block, (n.get(r.block) ?? 0) + 1);
    return [...n].filter(([, c]) => c > 1).map(([b]) => b);
  };
  const recipeFor = res => {
    const c = candidates(res);
    const want = state.use[res] ?? (state.scrap ? SCRAP_PREF[res] : undefined) ?? (res === 'power' ? POWER_DEFAULT[state.planet] ?? POWER_DEFAULT.serpulo : null);
    let chosen = c.find(r => r.key === want) ?? c.find(r => r.block === want) ?? c[0];
    // Where we'd drill or pump anyway, use the default drill/pump if it can get this resource.
    // A hand-picked recipe always wins, and so do crafters, imports and scrap.
    if (chosen && state.use[res] === undefined && state.def[chosen.kind]) chosen = c.find(r => r.kind === chosen.kind && r.block === state.def[chosen.kind]) ?? chosen;
    // imported items arrive by landing pad instead (unless a recipe was picked by hand)
    if (state.imp.has(res) && state.use[res] === undefined) return c.find(r => r.kind === 'import') ?? chosen;
    return chosen;
  };
  const recipeLabel = r => B[r.block].name + (r.kind === 'unit' && Object.keys(r.inputs).find(k => R[k]?.type === 'unit') ? ` (from ${R[Object.keys(r.inputs).find(k => R[k]?.type === 'unit')].name})` : '') + (r.note && r.kind === 'unit' ? ` — ${r.note}` : '') + (r.fuel ? ` — ${R[r.fuel]?.name ?? r.fuel}` : '') + (r.random ? ' (random output)' : '');

  // Byproducts (separator outputs, ozone from electrolyzers, ...) go into a shared pool that
  // later demand draws from before building anything new.
  let pool = Object.create(null);
  // Overdrive speeds up generators too: they make more power and burn fuel faster.
  const OD_KINDS = new Set(['craft', 'drill', 'pump', 'unit', 'payload', 'power']);
  const odInfo = () => (D.overdrive ?? []).find(o => o.key === state.od && onPlanet(o));
  // Size by the sustained speed; the boost lapses one tick between pulses.
  const odMul = () => odInfo()?.effective ?? odInfo()?.mult ?? 1;
  // "Make the fuel": projector fuel comes from the chain (and the blueprint's own machines).
  const odFuel = () => state.odFuel ? Object.entries(odInfo()?.fuel ?? {}).filter(([, v]) => v > 0) : [];
  // The blueprint delivers 10% extra so projectors keep a buffer, enough even
  // before the projector speeds up the fuel's own crafters.
  const OD_MARGIN = 1.1;
  const snapPool = () => Object.assign(Object.create(null), pool);
  function expand(res, rate, path = []) {
    const node = { res, rate, children: [] };
    if (rate === 0) { node.leaf = 'inactive'; return node; }
    const supplied = state.raw.has(res), loop = path.includes(res);
    if (supplied || loop || path.length > 14) { node.leaf = !supplied && loop ? 'loop' : 'supplied'; return node; }
    // A drill picked by hand for this ore beats byproduct credit.
    const pin = state.use[res], picked = pin !== undefined && recipeFor(res);
    const pinnedDrill = picked?.kind === 'drill' && (picked.key === pin || picked.block === pin);
    const avail = res === 'power' || pinnedDrill ? 0 : pool[res] ?? 0;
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
    // overdrive speeds the whole building up: inputs, outputs and power draw
    node.od = OD_KINDS.has(r.kind) && B[r.block].canOverdrive !== false ? odMul() : 1;
    const mult = (node.boosted ? r.boost.mult : 1) * node.od;
    node.count = rate / (r.outputs[res] * mult);
    for (const [o, amt] of Object.entries(r.outputs)) if (o !== res && o !== 'power') pool[o] = (pool[o] ?? 0) + amt * node.count * mult;
    const inputs = { ...r.inputs };
    if (node.boosted) inputs[r.boost.res] = (inputs[r.boost.res] ?? 0) + r.boost.rate;
    for (const [inp, amt] of Object.entries(inputs)) node.children.push(expand(inp, amt * node.count * (inp === 'heat' ? 1 : node.od), [...path, res]));
    return node;
  }
  function totals(nodes) {
    // no prototype: a block is literally called "constructor"
    const t = { buildings: Object.create(null), lines: Object.create(null), raw: Object.create(null), power: 0 };
    const walk = n => {
      if (n.leaf) { if (n.leaf !== 'byproduct') t.raw[n.res] = (t.raw[n.res] ?? 0) + n.rate; return; }
      // One building runs one recipe (a drill mines one ore, a pump one liquid), so count per recipe.
      const l = t.lines[n.recipe.id ?? `${n.recipe.key}|${n.res}`] ??= { block: n.recipe.block, recipe: n.recipe, res: n.res, count: 0 };
      l.count += n.recipe.kind === 'import' ? ceilN(n.count) : n.count; // a landing pad takes one item type
      // Water Extractors are built whole and run at 100%; their power is added per building below.
      if (n.recipe.block !== 'water-extractor') t.power += n.recipe.power * n.count * n.od;
      l.od = n.od;
      n.children.forEach(walk);
    };
    nodes.forEach(walk);
    // A block running several recipes needs whole buildings for each of them.
    const byBlock = Object.create(null);
    for (const l of Object.values(t.lines)) (byBlock[l.block] ??= []).push(l);
    for (const [b, ls] of Object.entries(byBlock)) {
      if (b === 'water-extractor') {
        for (const l of ls) l.count = ceilN(l.count);
        t.buildings[b] = ls.reduce((a, l) => a + l.count, 0);
        t.power += ls[0].recipe.power * t.buildings[b] * ls[0].od;
        continue;
      }
      t.buildings[b] = ls.length > 1 ? ls.reduce((a, l) => a + ceilN(l.count), 0) : ls[0].count;
      if (ls.length > 1) for (const l of ls) l.split = true;
    }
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
      const n = ceilN(c);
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
<div class="fuelsort">sort: <a data-cmp="fuel" class="${cmpSort.col === 'fuel' ? 'on' : ''}" title="Total mined items per second">items<span class="arr">${cmpSort.col === 'fuel' && cmpSort.dir > 0 ? ' ▲' : ' ▼'}</span></a> · <a data-cmp="liquid" class="${cmpSort.col === 'liquid' ? 'on' : ''}" title="Total pumped liquid per second">liquids<span class="arr">${cmpSort.col === 'liquid' && cmpSort.dir > 0 ? ' ▲' : ' ▼'}</span></a><span class="muted"> · or click an icon</span></div></th><th>Notes</th></tr></thead><tbody>
${rows.map(x => `<tr data-usepower="${x.key}" class="${x.r === cur ? 'cur' : ''}"><td class="nm">${ic(B[x.r.block].icon)} ${esc(recipeLabel(x.r))}</td>
<td class="n"><b>${x.gens}</b></td><td class="n">${x.nb}</td><td class="n">${fmt(x.area, 0)}</td>
<td class="n"><b>${fmt(x.costTotal, 0)}</b><div class="costs">${topCost(x.cost)}</div></td>
<td class="n">${x.selfUse > 1e-6 ? fmt(x.selfUse) : '—'}</td>
<td>${x.items > 0 ? `<div class="fueltot"><b>${fmt(x.items)}</b> items/s${x.liquids > 0 ? ` · <b>${fmt(x.liquids)}</b> liquid/s` : ''}</div>` : x.liquids > 0 ? `<div class="fueltot"><b>${fmt(x.liquids)}</b> liquid/s</div>` : ''}${Object.entries(x.prim).filter(([, v]) => v > 1e-9).sort((a, b) => b[1] - a[1]).map(([r2, v]) => `<span class="ci sortable-res${cmpSort.col === 'res:' + r2 ? ' on' : ''}" data-cmp="res:${r2}" title="Sort by ${esc(R[r2]?.name ?? r2)}">${ic(R[r2]?.icon)}${fmt(v)}${R[r2]?.type === 'liquid' ? '' : '/s'}</span>`).join('') || '<span class="muted">free</span>'}</td>
<td class="muted small">${esc(x.r.note ?? '')}</td></tr>`).join('')}</tbody></table>
${cmpSort.col.startsWith('res:') ? `<p class="fuelsort">Sorted by <b>${ic(R[cmpSort.col.slice(4)]?.icon)}${esc(R[cmpSort.col.slice(4)]?.name ?? '')}${cmpSort.dir > 0 ? ' ▲' : ' ▼'}</b></p>` : ''}</section>`;
  }

  // ---- blueprint ----
  // Auto-wire supported production chains, or report why they can't be wired.
  const deflate = async bytes => new Uint8Array(await new Response(new Blob([bytes]).stream().pipeThrough(new CompressionStream('deflate'))).arrayBuffer());
  const contentIds = () => Object.fromEntries(Object.entries(R).filter(([, v]) => ['item', 'unit'].includes(v.type)).map(([k, v]) => [k, v.id]));
  const blueprintGenerators = new Set(['combustion-generator', 'steam-generator', 'differential-generator',
    'rtg-generator', 'chemical-combustion-chamber']);
  const generatorLimits = {
    'thermal-generator': 'output depends on the hot tiles under its footprint',
    'turbine-condenser': 'must sit over a complete steam vent, and also produces water there',
    'solar-panel': 'output depends on the map’s light level',
    'solar-panel-large': 'output depends on the map’s light level',
    'thorium-reactor': 'needs a continuous cryofluid supply before loading thorium; this planner cannot guarantee safe cooling',
    'impact-reactor': 'needs 1,500 power/s of external startup power during warm-up, as well as a continuous fuel and cryofluid supply',
    'pyrolysis-generator': 'also outputs water; this planner does not wire generator byproducts',
    'flux-reactor': 'needs directional heat (150 for full output) and a continuous cyanogen supply; this planner does not route heat',
    'neoplasia-reactor': 'needs a dedicated neoplasm outlet that cannot back up'
  };
  const generatorLimit = r => {
    if (!blueprintGenerators.has(r.block)) return generatorLimits[r.block] ?? 'this generator has no verified blueprint design';
    if (r.fuel === 'blast-compound') return 'blast compound can damage the generator when reactor explosions are enabled; choose a different fuel';
  };
  function factoryStages(nodes) {
    const stages = new Map(), primary = new Map(), reused = new Set(), credits = new Set(), why = [], drilledTargets = [];
    const external = new Set();
    // Keep upgrade coolant external except when the calculator makes hydrogen or cryofluid.
    const findLiquids = n => {
      if (n.recipe?.unitMode === 'upgrade') for (const { res, recipe } of n.children) {
        if (R[res]?.type === 'liquid' && (!['hydrogen', 'cryofluid'].includes(res) || state.raw.has(res) || recipe?.kind === 'import')) external.add(res);
      }
      n.children.forEach(findLiquids);
    };
    nodes.forEach(findLiquids);
    const walk = n => {
      if (n.fromBy || n.leaf === 'loop') reused.add(n.res);
      if (n.fromBy) credits.add(n.res);
      if (!n.recipe || n.leaf || external.has(n.res)) return;
      const r = n.recipe, name = B[r.block].name;
      // Raw items and pumped/extracted liquids are supplied from outside.
      const extractor = r.block === 'water-extractor';
      if (['drill', 'pump', 'import'].includes(r.kind) && !extractor || r.block === 'vent-condenser') {
        if (nodes.includes(n) && !n.odFuel) {
          const reason = `${name} needs map-specific placement or sector supply; extraction/import isn't a factory output`;
          if (r.kind === 'drill' && !Object.hasOwn(state.use, n.res)) drilledTargets.push({ res: n.res, reason });
          else why.push(reason);
        }
        const loopsBelow = x => x.leaf === 'loop' || x.children.some(loopsBelow);
        if (n.children.some(loopsBelow)) why.push(`the recipe loop goes through ${name}, which must be supplied from outside`);
        return;
      }
      if (r.unitMode === 'assembler') {
        why.push(`${name} needs separately delivered unit and block payloads${r.note ? ` and ${r.note.replace('needs ', '')}` : ''}`);
        return;
      }
      if (state.planet === 'erekir' && !r.planets.includes('erekir') && r.kind !== 'power') {
        why.push(`${name} isn't buildable on Erekir`);
        return;
      }
      if (r.inputs.heat > 0) {
        why.push(`${name} needs ${r.inputs.heat} heat per building; this planner doesn't route directional heat`);
        return;
      }
      const generator = r.kind === 'power';
      if (generator && generatorLimit(r)) {
        why.push(`${name}: ${generatorLimit(r)}`);
        return;
      }
      if (r.kind === 'craft' || r.unitMode || extractor || generator) {
        if (!generator) primary.set(n.res, r.key);
        let st = stages.get(r.key);
        if (!st) {
          // Key by recipe, not resource: one set of buildings can make several needed outputs.
          const mult = n.od ?? 1;
          const ofType = (rates, type) => Object.fromEntries(Object.entries(rates).filter(([k]) => R[k]?.type === type)
            .map(([k, rate]) => [k, rate * mult]));
          st = {
            key: r.key, block: r.block, size: B[r.block].size ?? 1, out: n.res, count: 0, power: generator || r.power > 0,
            ...(generator ? { generation: r.outputs.power } : {}),
            inputs: ofType(r.inputs, 'item'), liquidInputs: ofType(r.inputs, 'liquid'),
            itemOutputs: ofType(r.outputs, 'item'), liquidOutputs: ofType(r.outputs, 'liquid'),
            liquidDirs: r.liquidDirs ?? {}, random: !!r.random,
            boost: mult, craftSeconds: (r.craftSeconds ?? 2) / mult, liquidCapacity: r.liquidCapacity ?? 10,
            unit: r.kind === 'unit', naval: R[n.res].naval, unitRate: r.kind === 'unit' ? r.outputs[n.res] * mult : null,
            unitConfig: r.unitMode === 'factory' ? n.res : null,
            unitInput: Object.keys(r.inputs).find(k => R[k]?.type === 'unit'),
            needsErekir: r.planets.length > 0 && !r.planets.includes('serpulo')
          };
          stages.set(r.key, st);
        }
        st.count += n.count;
        for (const res of Object.keys(r.inputs)) {
          if (!['item', 'liquid'].includes(R[res]?.type) && res !== st.unitInput) why.push(`${name} needs ${R[res]?.name ?? res}, which the factory cannot route`);
        }
        if (!generator && !['item', 'liquid'].includes(R[n.res]?.type) && !st.unit) why.push(`${name} makes ${R[n.res]?.name ?? n.res}, which the factory cannot route`);
        const outletDirs = Object.keys(st.liquidOutputs).map(k => st.liquidDirs[k]);
        if (outletDirs.length > 1 && (outletDirs.includes(undefined) || new Set(outletDirs).size < outletDirs.length)) {
          why.push(`${name} has liquid outputs without separate outlet faces`);
        }
      } else why.push(`${name} needs block-payload logistics, which this planner doesn't route`);
      n.children.forEach(walk);
    };
    nodes.forEach(walk);
    // A requested ore can use the separator already in the chain rather
    // than a default map-specific drill. Never override an explicit recipe.
    for (const { res, reason } of drilledTargets) {
      const p = [...stages.values()].find(s => s.itemOutputs[res]);
      if (p) primary.set(res, p.key);
      else why.push(reason);
    }
    for (const k of reused) {
      if (state.raw.has(k) || external.has(k) || primary.has(k)) continue;
      const p = [...stages.values()].find(s => s.itemOutputs[k] || s.liquidOutputs[k]);
      if (p) primary.set(k, p.key);
      else if (!why.length) why.push(`no in-factory crafter supplies the reused ${R[k]?.name ?? k}`);
    }
    for (const { res, rate } of state.targets) {
      if (res !== 'power' && rate > 0 && !primary.has(res) && !why.length) why.push(`${R[res].name} has no in-factory producer`);
    }
    return { stages: [...stages.values()], primary, credits, why: [...new Set(why)] };
  }
  // ---- prints known by name ----
  // gen/prints: prints that are proved the best for a range of rates, or tested. For a request in such
  // a range the calculator hands out that file as it is; every other request goes to the generator.
  const knownPrints = () => (D.prints ?? []).filter(p => p.planet === state.planet);
  // Rates are compared exactly: "3/2", "4.5" and 1e-10 as [numerator, denominator].
  const fraction = v => {
    const [top, bottom = '1'] = String(v).split('/');
    const parts = [top, bottom].map(x => {
      const [digits, e = '0'] = x.split('e'), [whole, dec = ''] = digits.split('.');
      const up = Math.max(0, +e), down = Math.max(0, -e);
      return [BigInt(whole + dec) * 10n ** BigInt(up), 10n ** BigInt(dec.length + down)];
    });
    return [parts[0][0] * parts[1][1], parts[0][1] * parts[1][0]];
  };
  const above = ([a, b], [c, d]) => a * d > c * b;
  // What the request says, not the float it became: 90 a minute is 3/2 a second.
  const requested = res => state.targets.filter(t => t.res === res).map(t => fraction(urlNum(t.rate * state.mul)))
    .reduce(([a, b], [c, d]) => [a * d * BigInt(state.mul) + c * b, b * d * BigInt(state.mul)], [0n, 1n]);
  function knownPrint(stages, primary, targets) {
    const [product, ...more] = Object.keys(targets);
    if (more.length) return;
    const rate = requested(product), keys = stages.map(s => s.key).sort().join();
    const outside = new Set(stages.flatMap(s => Object.keys({ ...s.inputs, ...s.liquidInputs })).filter(r => !primary.has(r)));
    return knownPrints().find(p => p.product === product && [...p.recipes].sort().join() === keys &&
      above(rate, fraction(p.above)) && !above(rate, fraction(p.upTo)) &&
      p.print.inlets.every(i => outside.has(i.item ?? i.liquid)) && [...outside].every(r => p.print.inlets.some(i => (i.item ?? i.liquid) === r)));
  }
  // The status in the row's file, which the build holds against its proofs. A proof is about one version of the game.
  const isCurrent = p => p.game === D.version;
  const STATUS = { 'proved best': 'proved', 'proved to keep the rate': 'keeps', tested: 'tested' };
  const proofStatus = p => p ? isCurrent(p) ? STATUS[p.status] : 'tested' : 'neither';
  const PROOF_LABEL = { proved: 'Proved the best', keeps: 'Proved to keep its rate, not proved the best', tested: 'Tested', neither: 'Not proved' };
  const proofBadge = status => `<span class="badge proof ${status}">${PROOF_LABEL[status]}</span>`;
  const SCORE = 'tiles × copies × 1.2^(copies − 1)';
  const proofNote = p => {
    if (!p) return 'The generator made this layout. It isn’t proved to keep its rate, and a better one may exist.';
    const large = b => `${(B[b]?.name ?? b).toLowerCase()}s`;
    return [
      p.runs.proved ? 'Proved to keep its rate however unevenly the inputs arrive, as long as they don’t fall behind.' : `Not proved to keep its rate: ${p.runs.open}.`,
      p.best.proved ? `Proved to have the lowest score (${SCORE}).` : `Not proved to have the lowest score (${SCORE}): ${p.best.open}.`,
      ...Object.entries(p.without ?? {}).map(([b, why]) => why ? `That proof leaves out ${large(b)}, but ${why}.` : p.best.proved && `That proof is about blueprints without ${large(b)}; one with them could still be smaller.`),
      p.cheapest.proved ? 'None of the same score costs less.' : `The cost isn’t proved the lowest: ${p.cheapest.open}.`,
      isCurrent(p) ? '' : `This is about v${p.game}; it hasn’t been checked for v${D.version}.`
    ].filter(Boolean).join(' ');
  };
  function knownFactory(known, stages, targets) {
    const { print, copies } = known, [product] = Object.keys(targets);
    const [num, den] = requested(product), each = Number(num) / Number(den) / copies;
    const share = rate => +(rate * each / print.want).toPrecision(12);
    const size = b => B[b]?.size ?? 1, corner = b => Math.floor((size(b) - 1) / 2);
    const tiles = print.tiles.map(t => {
      const o = corner(t.block), x = t.x + o, y = t.y + o;
      const config = t.item ? { item: t.item } : t.to ? { point: [t.to[0] - t.x, t.to[1] - t.y] } :
        t.links ? { links: t.links.map(([u, v]) => [u - x, v - y]) } : null;
      return { block: t.block, x, y, rot: t.rot ?? 0, size: size(t.block), config };
    });
    const under = (x, y) => print.tiles.find(t => x >= t.x && y >= t.y && x < t.x + size(t.block) && y < t.y + size(t.block)).block;
    const ports = { items: {}, liquids: {}, products: {}, excess: null, node: print.nodes?.[0] ?? null, powered: [], byproducts: [], seeds: [] };
    for (const { item, liquid, x, y, from, rate } of print.inlets)
      ((item ? ports.items : ports.liquids)[item ?? liquid] ??= []).push({ at: [x, y], rate: share(rate), from, block: under(x, y) });
    const kind = R[product].type, outs = print.outlets.filter(o => (o.item ?? o.liquid ?? product) === product);
    const total = +each.toPrecision(12);
    const outlets = outs.map(o => ({ kind, at: [o.x, o.y], mark: [o.x, o.y], side: o.side, rate: total, atLeast: false,
      ...(outs.length > 1 ? { partOf: outs.length } : {}),
      medium: /conveyor$/.test(under(o.x, o.y)) ? 'conveyor' : `${B[under(o.x, o.y)]?.name.toLowerCase() ?? under(o.x, o.y)} (put a belt outside it that leads away)` }));
    ports.products[product] = { ...outlets[0], ...(outlets.length > 1 ? { outlets } : {}) };
    for (const o of print.outlets) {
      const res = o.item ?? o.liquid ?? product;
      if (res !== product) ports.byproducts.push({ at: [o.x, o.y], resources: [res] });
    }
    const lay = { tiles, width: Math.max(...print.tiles.map(t => t.x + size(t.block))), height: Math.max(...print.tiles.map(t => t.y + size(t.block))),
      ports, phase: tiles.some(t => t.block === 'phase-conveyor') };
    return { lay, bytes: Uint8Array.from(atob(known.file), c => c.charCodeAt(0)), tiled: undefined,
      title: `${R[product].name} ${fmtFeed(total * (kind === 'unit' ? 60 : 1))}${kind === 'unit' ? '/min' : kind === 'liquid' ? ' units/s' : '/s'}`,
      copies, powerDraw: tiles.reduce((n, t) => n + (B[t.block]?.power ?? 0), 0), power: undefined, startup: false, separatedFuel: false, ground: '',
      phase: lay.phase, erekir: false, noExcess: false, fuel: '', random: stages.some(s => s.random), logisticsNote: '', known };
  }
  const outLabel = (res, p) => `${R[res].name.toUpperCase()} ${p?.spare ? 'SPARE' : 'OUT'}`;
  const fuelNote = (od, noFuel, shared = []) => {
    if (!od) return '';
    if (noFuel) return `The overdrive fuel couldn't be made inside this layout (${noFuel}), so feed it at the marked inlets.`;
    const names = ks => ks.map(k => R[k].name).join(' and ');
    return [
      od.internal && `Its ${names(od.internal)} comes from the factory's own ${od.internal.length > 1 ? 'outputs' : 'output'}: the projectors fill first, and only the surplus leaves the factory.`,
      shared.length && `${names(shared)} is also used inside the factory, which would take it before the projectors could start, so feed that fuel at its inlet.`
    ].filter(Boolean).join(' ');
  };
  const outRate = p => `${p.partOf ? 'part of ' : ''}${p.atLeast ? 'at least ' : ''}${fmtFeed(p.rate * (p.kind === 'unit' ? 60 : 1))}${p.kind === 'unit' ? '/min' : p.kind === 'liquid' ? ' units/s' : '/s'}`;
  const outMedium = (p, erekir) => p.medium ?? (p.kind === 'unit' ? p.naval ? 'unit exit into open water' : 'unit exit' : p.kind === 'liquid' ? 'conduit' : erekir ? 'duct' : 'item bridge');
  const inputPorts = groups => Object.entries(groups).flatMap(([res, ps]) =>
    ps.map((p, i) => [res, p, R[res].name.toUpperCase() + ' IN' + (ps.length > 1 ? ` ${i + 1}/${ps.length}` : '')]));
  const vaultInputs = ports => (ports?.inputVaults ?? []).map((v, i, vs) => [
    vs.length > 1 ? `INPUT VAULT ${i + 1}/${vs.length}` : 'INPUT VAULT',
    v,
    Object.entries(v.items).map(([res, rate]) => `${fmtFeed(rate)}/s ${R[res].name}`).join(' + ')
  ]);
  const outputPorts = groups => Object.entries(groups).flatMap(([res, p]) =>
    (p.outlets ?? [p]).map((port, i, ps) => [res, port, outLabel(res, p) + (ps.length > 1 ? ` ${i + 1}/${ps.length}` : '')]));
  const inputTransport = (p, erekir, max = Blueprint.BUS_MAX) => !erekir && p.rate > max ? ' using a phase conveyor' : '';
  const inputCounts = ports => [...Object.entries(ports.items), ...Object.entries(ports.liquids)].filter(([, ps]) => ps.length > 1)
    .map(([res, ps]) => `${R[res].name}: ${ps.length} ${R[res].type === 'liquid' ? 'pipes' : ports.planet === 'erekir' ? 'ducts' : 'belts'}`).join(' · ');
  let wasmLoad;
  const ensureWasm = () => wasmLoad ??= (Blueprint.initWasm && typeof fetch === 'function'
    ? fetch('/assets/nn_packer.wasm').then(r => r.ok ? Blueprint.initWasm(r) : false).catch(() => false)
    : Promise.resolve(false));
  const powerBudget = ({ gross, draw, net }) =>
    `${fmtFeed(gross)} power/s generated at full fuel · ${fmt(draw)} power/s maximum layout draw · ${fmtFeed(Math.abs(net))} power/s ${net < 0 ? 'shortfall at full load; keep a powered grid connected' : 'net at full load'}.`;
  const powerConnection = (ports, erekir) => erekir ?
    `Connect your grid next to the marked beam node at tile ${ports.powerFeed.join(', ')}.` :
    `Connect your grid to the power node at tile ${ports.node.join(', ')}.`;
  const startupNote = 'Connect temporary startup power before feeding this layout: part of the fuel chain or its transport needs electricity.';
  // `noFuel` is why the overdrive fuel couldn't be made inside: build with outside fuel inlets instead.
  async function factoryBlueprint(nodes, noFuel = null, skipGeneration = false) {
    const targets = Object.create(null);
    for (const { res, rate } of state.targets) if (rate > 0) targets[res] = (targets[res] ?? 0) + rate;
    if (!Object.keys(targets).length) return { why: ['Set a positive target rate to make a factory'] };
    const powerTarget = targets.power ?? 0;
    delete targets.power; // a grid connection, not a material outlet
    if (!powerTarget && state.selfPower && !skipGeneration) {
      const normal = await factoryBlueprint(nodes.filter(n => !n.selfPower), noFuel, true);
      if (!normal.lay || normal.powerDraw === 0) return normal;
    }
    const makePower = powerTarget > 0 || state.selfPower && !skipGeneration;
    const generatorRecipe = makePower && !state.raw.has('power') && recipeFor('power');
    if (makePower && !generatorRecipe) return { why: ['Power has no in-factory generator; choose a power recipe and turn off “supplied”'] };
    if (makePower) {
      const limit = generatorLimit(generatorRecipe);
      if (limit) return { powerLimit: true, why: [`${B[generatorRecipe.block].name}: ${limit}`] };
      if (odInfo()) return { why: ['Turn off overdrive to make a generator blueprint; its fuel and power rates are rated without overdrive'] };
      // The tree uses fractional buildings and counts terrain extraction
      // outside the blueprint. Re-expand once for the fuel route, then size
      // whole generators against the actual layout and its placed blocks.
      nodes = compute({ blueprintPower: Math.max(powerTarget, generatorRecipe.outputs.power) }).nodes;
    }
    const fuelChain = !noFuel && nodes.some(n => n.odFuel);
    const without = async why => {
      if (!fuelChain) return { why };
      const f = await factoryBlueprint(nodes, why.join('; '), skipGeneration);
      return f.lay ? f : { why };
    };
    // A fuel other machines here also eat keeps its outside inlet: they draw it
    // off the bus first, and unboosted they can leave none for the projector to
    // start with.
    const used = new Set(factoryStages(nodes.filter(n => !n.odFuel)).stages.flatMap(s => Object.keys(s.inputs)));
    const shared = noFuel ? [] : odFuel().map(([res]) => res).filter(res => used.has(res));
    const { stages, primary, credits, why } = factoryStages(nodes.filter(n => !n.odFuel || !noFuel && !shared.includes(n.res)));
    if (why.length) return without(why);
    // Fuel made in the factory leaves through its own outlet, so plan it as an output.
    const od = odInfo(), internal = noFuel ? {} : Object.fromEntries(odFuel().filter(([res]) => primary.has(res) && !shared.includes(res)));
    for (const res of Object.keys(internal)) targets[res] ??= 0;
    const plan = Blueprint.plan(stages, targets, primary, credits);
    if (plan.why) return without([plan.why]);
    const erekir = state.planet === 'erekir';
    if (state.vaultIn && erekir) return { why: ['Input vault is only available on Serpulo'] };
    const known = !od && !makePower && !state.vaultIn && !credits.size && knownPrint(stages, primary, targets);
    if (known) return knownFactory(known, stages, targets);
    await ensureWasm();
    // Filtered burners accept more than just the selected fuel in the game.
    // Keep any other accepted items off their fuel path.
    const fuel = generatorRecipe?.fuel;
    const otherFuels = new Set(fuel ? D.recipes.filter(r => r.block === generatorRecipe.block && r.fuel !== fuel).map(r => r.fuel) : []);
    const separatedFuel = stages.some(s => [...Object.keys(s.inputs), ...Object.keys(s.itemOutputs)].some(k => otherFuels.has(k)));
    const noExcess = state.noExcess || separatedFuel; // the checkbox can change while this encodes
    const draw = block => B[block]?.power ?? 0;
    if (makePower) draw.blocks = Object.fromEntries(Object.keys(B).map(block => [block, draw(block)]));
    const net = state.selfPower || Object.keys(targets).length > 0;
    const generation = makePower ? { target: powerTarget, net, draw } : undefined;
    // Fractional fuel production provides a lower bound on the full-load
    // draw. Don't count shared byproduct producers twice or assume that a
    // credited input must be made from scratch.
    if (makePower && net && !credits.size) {
      const fuelDraw = (inputs, seen = []) => Object.entries(inputs).reduce((n, [res, rate]) => {
        const s = plan.source.get(res);
        if (!s || seen.includes(s) || Object.keys(s.itemOutputs).length + Object.keys(s.liquidOutputs).length !== 1) return n;
        const output = s.itemOutputs[res] ?? s.liquidOutputs[res];
        return n + rate / output * (draw(s.block) + fuelDraw({ ...s.inputs, ...s.liquidInputs }, [...seen, s]));
      }, 0);
      const minimumDraw = draw(generatorRecipe.block) + fuelDraw(generatorRecipe.inputs);
      const margin = generatorRecipe.outputs.power - minimumDraw;
      if (margin < -1e-9 || powerTarget > 0 && margin <= 1e-9) return { why: [
        `This fuel chain needs at least ${fmt(minimumDraw)} power/s per generator, which only makes ${fmt(generatorRecipe.outputs.power)} power/s. Supply some fuel or coolant from outside, or choose a different generator`
      ] };
    }
    // Shared extractor output can keep the other crafters full without ever
    // establishing pressure at the generator. Don't rate that grid as autonomous.
    if (generatorRecipe?.inputs?.water && plan.source.get('water')?.block === 'water-extractor' &&
        stages.some(s => !s.generation && s.liquidInputs.water)) {
      return { powerLimit: true, why: ['The generator cannot share internally pumped water with other machines in this layout. Mark water as supplied or choose a different generator.'] };
    }
    const wasmSeed = 1; // Reproduce the same layout for a shared calculator URL.
    const factory = Blueprint.factory(plan, { combine: !erekir, erekir, overdrive: od && { ...od, internal }, noExcess, inputVault: state.vaultIn, wasmSeed, generation, gameVersion: D.version });
    if (factory.why) return without([factory.why]);
    const { lay, phase, copies } = factory;
    // Overdriven buildings draw power faster too; budget for the nominal boost.
    const odAt = new Set((lay.ports.overdrive?.targets ?? []).map(at => at.join()));
    const powerDraw = lay.tiles.reduce((n, t) => n + draw(t.block) * (odAt.has(`${t.x},${t.y}`) ? lay.ports.overdrive.mult : 1), 0);
    let power;
    const fuelNeedsPower = (res, seen = new Set()) => {
      const s = plan.source.get(res);
      if (!s || seen.has(s)) return false;
      seen.add(s);
      return s.power || [...Object.keys(s.inputs), ...Object.keys(s.liquidInputs)].some(k => fuelNeedsPower(k, seen));
    };
    const needsStartup = makePower && (phase || Object.keys(generatorRecipe.inputs).some(k => fuelNeedsPower(k)));
    if (makePower) {
      const gross = lay.tiles.filter(t => t.block === generatorRecipe.block).length * generatorRecipe.outputs.power;
      power = { gross, draw: powerDraw, net: gross - powerDraw };
      lay.ports.generation = power;
    }
    const startup = needsStartup && power.net >= 0;
    const powerTitle = power && (net ? `Power ${fmtFeed(Math.max(0, power.net))}/s net at full load` : `Power ${fmtFeed(power.gross)}/s gross`);
    const title = [...Object.entries(lay.ports.products).filter(([, p]) => !p.spare).map(([res, p]) => `${R[res].name} ${outRate(p)}`),
      powerTitle].filter(Boolean).join(' + ');
    const extractors = lay.tiles.filter(t => t.block === 'water-extractor').length;
    const ground = extractors ? `${extractors} × Water Extractor rated at 100% on ordinary solid ground. Avoid terrain with a water-extraction penalty.` : '';
    const counts = inputCounts(lay.ports);
    const outputs = lay.ports.byproducts.flatMap(p => p.resources).map(k => R[k].name);
    const prime = p => `Before starting, put ${p.amount} ${p.liquid ? 'units of ' : ''}${R[p.res].name} into the loop ${p.liquid ? 'via a temporary conduit' : 'crafter'} at tile ${p.at.join(', ')}.`;
    const needsErekir = stages.some(s => s.needsErekir);
    const mixedRules = 'Uses Serpulo logistics with Erekir buildings; use a ruleset that allows both.';
    const description = [
      copies > 1 && `Build ${copies} copies for the full request. Rates below are for one copy.`,
      counts && `Multiple inlets per copy: ${counts}.`,
      ground,
      lay.ports.overdrive && `${lay.ports.overdrive.at.length} × ${od.name} supplies the ${lay.ports.overdrive.mult}× boost.`,
      fuelNote(lay.ports.overdrive, noFuel, shared),
      ...vaultInputs(lay.ports).map(([label, v, list]) =>
        `Put ${list} into ${label} (3x3 vault centered at tile ${v.at.join(', ')}).`),
      ...inputPorts(lay.ports.items).map(([, p, label]) =>
        `Feed ${fmtFeed(p.rate)}/s at ${label} from the ${p.from}${inputTransport(p, erekir)} (tile ${p.at.join(', ')} from the bottom left, starting at 0).`),
      ...inputPorts(lay.ports.liquids).map(([, p, label]) =>
        `Supply ${fmtFeed(p.rate)} units/s at ${label} from the ${p.from} (tile ${p.at.join(', ')} from the bottom left, starting at 0).`),
      ...outputPorts(lay.ports.products).map(([, p, label]) =>
        p.spare ? `Keep ${label} clear for spare overdrive fuel, about ${fmtFeed(p.surplus)}/s once the projectors are full (${outMedium(p, erekir)}, ${p.side} side, tile ${p.mark.join(', ')}).`
          : `Collect ${outRate(p)} at ${label} (${outMedium(p, erekir)}, ${p.side} side, tile ${p.mark.join(', ')}).`),
      Object.values(lay.ports.products).some(p => p.kind === 'unit') && 'Keep unit exits clear and move finished units away. The map unit cap still applies.',
      lay.ports.excess && `Route the EXCESS outlet back to your core.`,
      noExcess && 'No EXCESS exit: every item has its own path, so an oversupplied input just backs up on its own belt.',
      outputs.length && `Keep the BYPRODUCTS exits clear: ${[...new Set(outputs)].join(', ')}.`,
      ...lay.ports.seeds.map(prime),
      power && powerBudget(power),
      power && powerConnection(lay.ports, erekir),
      startup && startupNote,
      separatedFuel && 'Keep the marked fuel feeds separate so the generators cannot burn the wrong item.',
      !power && lay.ports.node && (erekir ?
        `Bring beam power next to the beam node, at tile ${lay.ports.powerFeed.join(', ')}.` :
        `Connect one power node to your grid${powerDraw ? ` (budget ${fmt(powerDraw)} power/s per copy)` : ''}.`),
      stages.some(s => s.random) && 'Random recipes reach the listed rate on average.',
      !erekir && needsErekir && mixedRules
    ].filter(Boolean).join(' ');
    const bytes = await Blueprint.encode(lay, { name: `${title} factory (wiki)`, description }, contentIds(), deflate);
    const combinedFactory = (single, count) => {
      const out = Blueprint.tileCopies(single, count);
      if (!out || !power) return out;
      const gross = out.tiles.filter(t => t.block === generatorRecipe.block).length * generatorRecipe.outputs.power;
      const draw = out.tiles.reduce((n, t) => n + (B[t.block]?.power ?? 0), 0);
      if ((net ? gross - draw : gross) + 1e-9 < powerTarget) return;
      out.ports.generation = { gross, draw, net: gross - draw };
      return out;
    };
    let combined = combinedFactory(lay, copies), combinedCopies = copies;
    if (!combined && factory.tileFallback) {
      const fallback = typeof factory.tileFallback === 'function' ? factory.tileFallback() : factory.tileFallback;
      if (fallback) {
        combined = combinedFactory(fallback.lay, fallback.copies);
        if (combined) combinedCopies = fallback.copies;
      }
    }
    if (!combined) {
      const alternative = factory.horizonTile?.();
      if (alternative) { combined = alternative.lay; combinedCopies = alternative.copies; }
    }
    let tiled;
    if (combined) {
      const ports = combined.ports;
      const direction = combined.cols === 1 ? 'stacked north–south' : combined.stacks === 1 ? 'side by side east–west' :
        `in ${combined.cols} columns and ${combined.stacks} rows`;
      const tiledDescription = [
        `${combinedCopies} copies ${direction}.${power ? "" : " Connect one grid to the merged power network, if present."}`,
        inputCounts(ports),
        ...vaultInputs(ports).map(([label, v, list]) => `Put ${list} into ${label} (tile ${v.at.join(', ')}).`),
        ...inputPorts(ports.items).map(([, p, label]) => `Feed ${fmtFeed(p.rate)}/s at ${label} from the ${p.from}${inputTransport(p, erekir)}, tile ${p.at.join(', ')}.`),
        ...inputPorts(ports.liquids).map(([, p, label]) => `Supply ${fmtFeed(p.rate)} units/s at ${label} from the ${p.from}, tile ${p.at.join(', ')}.`),
        ...outputPorts(ports.products).map(([, p, label]) => p.spare ? `Keep ${label} clear for spare overdrive fuel, ${p.side} side tile ${p.mark.join(', ')}.`
          : `Collect ${outRate(p)} at ${label}, ${p.side} side tile ${p.mark.join(', ')}.`),
        ...ports.excesses.map(p => `Route EXCESS at ${p.join(', ')} back to your core.`),
        ...ports.byproducts.map(p => `Clear byproducts at ${p.at.join(', ')}: ${p.resources.map(res => R[res].name).join(', ')}.`),
        ...ports.seeds.map(prime),
        power && powerBudget(ports.generation),
        power && powerConnection(ports, erekir),
        startup && startupNote,
        separatedFuel && 'Keep the marked fuel feeds separate so the generators cannot burn the wrong item.',
        !power && ports.powerFeed && `Bring power to the grid at tile ${ports.powerFeed.join(', ')}.`,
        ground && 'Place water extractors on ordinary solid ground.',
        'Coordinates start at 0, from the bottom left.'
      ].filter(Boolean).join(' ');
      const combinedTitle = [...Object.entries(ports.products).filter(([, p]) => !p.spare)
        .map(([res, p]) => `${R[res].name} ${outRate(p)}`),
        ports.generation && (net ? `Power ${fmtFeed(ports.generation.net)}/s net at full load` : `Power ${fmtFeed(ports.generation.gross)}/s gross`)
      ].filter(Boolean).join(' + ');
      tiled = { lay: combined, direction, copies: combinedCopies, bytes: await Blueprint.encode(combined,
        { name: `${combinedTitle} factory (wiki)`, description: tiledDescription }, contentIds(), deflate) };
    }
    return { lay, bytes, tiled, title, copies, powerDraw, power, startup, separatedFuel, ground, phase, erekir, noExcess, fuel: fuelNote(lay.ports.overdrive, noFuel, shared), random: stages.some(s => s.random), logisticsNote: !erekir && needsErekir ? mixedRules : '' };
  }
  async function blueprint(nodes) {
    try {
      const f = await factoryBlueprint(nodes);
      if (!f.lay) return { why: f.why };
      const tiles = f.lay.tiles.map(t => ({ b: t.block, x: t.x, y: t.y, sz: t.size, rot: t.rot }));
      const cell = t => ({ x: t.x, y: t.y, sz: t.size ?? 1 });
      const links = Blueprint.links(f.lay, b => (B[b]?.power ?? 0) > 0).map(([kind, a, b]) => [kind, cell(a), cell(b)]);
      let bin = ''; f.bytes.forEach(c => bin += String.fromCharCode(c));
      return { ...f, busMax: Blueprint.BUS_MAX, tiles, links, b64: btoa(bin), count: tiles.length, width: f.lay.width, height: f.lay.height, ports: f.lay.ports };
    } catch (e) {
      console.error(e);
      return { why: [String(e)] };
    }
  }
  let bpRun = 0, bpPending = false;
  async function showBlueprint() {
    const run = ++bpRun;
    bpPending = true;
    if (showBlueprint.worker) showBlueprint.worker.terminate();
    const worker = showBlueprint.worker = new Worker(workerUrl || '/assets/blueprint-worker.js');
    const bp = await new Promise(resolve => {
      worker.onmessage = ({ data }) => resolve(data.error ? { why: [data.error] } : data);
      worker.onerror = e => resolve({ why: [e.message || 'Blueprint worker failed'] });
      worker.postMessage({ hash: hashOf() });
    });
    worker.terminate();
    if (showBlueprint.worker === worker) showBlueprint.worker = null;
    if (run !== bpRun) return; // a newer request replaced this one
    bpPending = false;
    window.__bp = bp; // for automated tests
    const box = $('c-bp');
    if (bp.why) {
      box.innerHTML = `<p class="bp-how"><b>No wired schematic for this setup.</b> ${bp.why.map(esc).join('; ')}.</p>`;
      return;
    }
    const chip = (kind, label) => `<span class="port ${kind}">${esc(label)}</span>`;
    const items = inputPorts(bp.ports?.items ?? {}), liquids = inputPorts(bp.ports?.liquids ?? {});
    const products = outputPorts(bp.ports?.products ?? {}), byproducts = bp.ports?.byproducts ?? [];
    const counts = bp.ports ? inputCounts(bp.ports) : '';
    const byLabel = i => byproducts.length === 1 ? 'BYPRODUCTS' : `BYPRODUCTS ${i + 1}`;
    const ports = bp.ports ? [
      ...products.map(([, p, label]) => ['out', p.partOf ? label : `${label} · ${outRate(p)}`, p.mark, p.side]),
      ['ex', 'EXCESS', bp.ports.excess],
      [bp.power ? 'out' : 'in', bp.power ? 'POWER GRID' : 'POWER', bp.power || bp.erekir ? bp.ports.node : null],
      ...(bp.ports.overdrive?.at ?? []).map(at => ['in', 'OVERDRIVE', at]),
      ...vaultInputs(bp.ports).map(([label, v]) => ['in', label, v.at]),
      ...items.map(([, p, label]) => ['in', label, p.at, p.from]),
      ...liquids.map(([, p, label]) => ['in', label, p.at, p.from]),
      ...byproducts.map((p, i) => ['ex', byLabel(i), p.at]),
      ...bp.ports.seeds.map(p => ['in', `PRIME ${R[p.res].name.toUpperCase()}`, p.at])
    ].filter(([, , at]) => at) : [];
    const instructions = [
      counts && `<b>Multiple inlets per copy:</b> ${esc(counts)}.`,
      esc(bp.ground),
      bp.tiled && `<b>Tiled export:</b> ${bp.tiled.copies} copies ${esc(bp.tiled.direction)}, linked to one grid where power is needed. Feed the numbered ports listed in the schematic description.`,
      bp.known && 'Bring each input on its own belt that points straight into the marked tile, a titanium one if that tile isn’t a belt.',
      bp.known && bp.copies > 1 && 'Place the copies apart: what is known is about separate copies, not about a merged layout.',
      !bp.known && !bp.tiled && bp.copies > 1 && 'No combined layout fits with the marked port clearances and shared item inlets. Leave the ports and unit exits clear when placing copies.',
      ...vaultInputs(bp.ports).map(([label, v]) => `Feed raw items into ${chip('in', label)} (3×3 vault at ${v.at.join(', ')}): ${Object.entries(v.items).map(([res, rate]) => `<b>${fmtFeed(rate)}/s ${esc(R[res].name)}</b>`).join(', ')}.`),
      ...items.map(([res, p, label]) => `Feed <b>${fmtFeed(p.rate)}/s ${esc(R[res].name)}</b> into ${chip('in', label)} from the ${p.from}${inputTransport(p, bp.erekir, bp.busMax)}.`),
      ...liquids.map(([res, p, label]) => `Supply <b>${fmtFeed(p.rate)} units/s ${esc(R[res].name)}</b> at ${chip('in', label)} from the ${p.from}.`),
      esc(bp.fuel),
      ...products.map(([res, p, label]) => p.spare
        ? `Keep ${chip('out', label)} clear: once the projectors are full, it carries the spare ${esc(R[res].name)} (about ${fmtFeed(p.surplus)}/s), and a full belt would back up into the factory.`
        : `Collect <b>${outRate(p)} ${esc(R[res].name)}</b> from the ${chip('out', label)} ${outMedium(p, bp.erekir)} facing ${p.side}.`),
      products.some(([, p]) => p.kind === 'unit') && 'Keep the unit exits clear and move finished units away. The map unit cap still applies.',
      products.some(([, p]) => p.naval) && 'Place naval exits at the shore, facing open water.',
      bp.ports.excess && `Send ${chip('ex', 'EXCESS')} back to your core.`,
      bp.noExcess && 'No EXCESS exit: each item has its own path, so uneven inputs only back up on their own belts.',
      ...byproducts.map((p, i) => `Keep ${chip('ex', byLabel(i))} clear (${p.resources.map(k => esc(R[k].name)).join(', ')}).`),
      ...bp.ports.seeds.map(p => `Before starting, prime the marked loop input with ${p.amount} ${p.liquid ? 'units of ' : ''}${esc(R[p.res].name)}${p.liquid ? ' via a temporary conduit' : ' in the crafter'}.`),
      bp.power && `${chip('out', 'POWER GRID')} ${esc(powerBudget(bp.power))} ${esc(powerConnection(bp.ports, bp.erekir))}`,
      bp.startup && startupNote,
      bp.separatedFuel && 'Keep the marked fuel feeds separate so the generators cannot burn the wrong item.',
      !bp.power && bp.ports.node && (bp.erekir ? `Connect the marked ${chip('in', 'POWER')} beam node to your grid from tile ${bp.ports.powerFeed.join(', ')}.` :
        `Connect any power node to your grid${bp.powerDraw ? ` (budget ${fmt(bp.powerDraw)} power/s per copy)` : ''}.`),
      bp.random && 'Random recipes reach the listed rate on average.',
      !bp.erekir && items.some(([, p]) => p.rate > bp.busMax) && 'Use a phase conveyor link at any inlet above one item bridge’s capacity.',
      esc(bp.logisticsNote)
    ].filter(Boolean).join(' ');
    const head = `<b>Working factory: ${esc(bp.title)}</b> <span class="muted">${bp.count} blocks · ${bp.width}×${bp.height} tiles${bp.copies > 1 ? ` per copy · build <b>${bp.copies}</b> copies for the full rates` : ''}${bp.phase ? ' · bus on phase conveyors' : ''}</span> ${proofBadge(proofStatus(bp.known))}
<p class="bp-proof">${esc(proofNote(bp.known))}</p>
<p class="bp-how">${instructions}</p>`;
    const { px, spots, pad } = previewLayout(bp, ports, box.clientWidth - 32);
    box.innerHTML = `<div class="bp"><div class="bp-head">${head}</div>
<a class="bp-prev-link" id="c-bp-img" target="_blank" rel="noopener" title="Open a full-size image in a new tab"><div class="bp-prev" style="width:${bp.width * px}px;height:${bp.height * px}px;--px:${px}px${pad ? `;margin:${pad.map(v => `${v}px`).join(' ')}` : ''}">${bp.tiles.map(t => { const { x, y, s, rot } = tileBox(bp, t, px); return `<img src="${B[t.b]?.icon ?? ''}" alt="" title="${esc(B[t.b]?.name ?? t.b)}" style="left:${x}px;top:${y}px;width:${s}px;height:${s}px${rot ? `;transform:rotate(${rot}deg)` : ''}">`; }).join('')}<svg class="bp-links" width="${bp.width * px}" height="${bp.height * px}">${linkLines(bp, px)}</svg>${ports.map(([kind, label, [x, y]], i) => `${pad ? `<i class="bp-at ${kind}" style="left:${x * px}px;top:${(bp.height - y - 1) * px}px"></i>` : ''}<span class="port ${kind}${spots[i].up ? ' up' : ''}" style="left:${spots[i].x}px;top:${spots[i].y}px${pad ? `;${spots[i].up ? 'height' : 'width'}:${spots[i].long}px` : ''}">${esc(label)}</span>`).join('')}</div></a>
<textarea readonly rows="3">${bp.b64}</textarea>
<div class="bp-actions"><button type="button" id="c-bp-copy"><span class="lbl"><span class="cur">Copy</span><span>Copied ✓</span></span></button><a id="c-bp-dl" download="${esc(bp.title.replace(/[^\w.+-]+/g, '_'))}.msch">Download .msch</a><a id="c-bp-open" target="_blank" rel="noopener">Open image</a><a id="c-bp-svg" download="${esc(bp.title.replace(/[^\w.+-]+/g, '_'))}.svg">Download image</a>${bp.tiled ? `<a id="c-bp-tiled" download="factory-${bp.tiled.copies}-copies.msch">Download ${bp.tiled.copies} tiled copies</a>` : ''}<span class="muted small">In game: Schematics → Import → Import from clipboard (or file).</span></div></div>`;
    $('c-bp-dl').href = URL.createObjectURL(new Blob([bp.bytes], { type: 'application/octet-stream' }));
    if (bp.tiled) $('c-bp-tiled').href = URL.createObjectURL(new Blob([bp.tiled.bytes], { type: 'application/octet-stream' }));
    box.querySelector('textarea').addEventListener('focus', e => e.target.select());
    $('c-bp-copy').addEventListener('click', async e => { const b = e.currentTarget; await navigator.clipboard.writeText(bp.b64).catch(() => {}); b.querySelectorAll('.lbl>span').forEach((s, i) => s.classList.toggle('cur', i === 1)); });

    // Full-size vector image of the layout, labels included, for a new tab or a download.
    const imgLinks = [$('c-bp-img'), $('c-bp-open'), $('c-bp-svg')];
    imgLinks.forEach(a => a.addEventListener('click', e => { if (!a.href) e.preventDefault(); }));
    blueprintSvg(bp, ports).then(svg => {
      if (!imgLinks[0].isConnected) return; // replaced by a newer blueprint
      const url = URL.createObjectURL(new Blob([svg], { type: 'image/svg+xml' }));
      imgLinks.forEach(a => { a.href = url; });
    });
  }
  // Tile placement in a preview `px` pixels per tile (schematic y grows upward; origin is the
  // lower-left-of-center tile for even sizes). Only directional blocks get rotated.
  const PREV = 14;
  // Small prints are drawn larger, up to 48 pixels a tile, as far as `room` pixels of width allow. Their labels
  // stand outside the print, next to the side where the belt goes, so that they cover no block.
  // spots: where each label goes. pad: the space the labels need around the print; none for a print at PREV.
  function previewLayout(bp, ports, room) {
    const most = Math.min(48, Math.floor(336 / Math.max(bp.width, bp.height)));
    const place = (px, up) => {
      const W = bp.width * px, H = bp.height * px, pad = [8, 0, 8, 0], taken = [];
      const spots = ports.map(([, label, [x, y], side]) => {
        const long = Math.ceil(label.length * 7.6 + 12), beside = side === 'west' ? x === 0 : side === 'east' && x === bp.width - 1;
        const below = side === 'south' && y === 0, turn = up && beside, w = turn ? 17 : long, h = turn ? long : 17;
        const mx = (x + .5) * px, top = (bp.height - y - 1) * px;
        const spot = beside ? { x: side === 'west' ? -w - 3 : W + 3, y: top + (px - h) / 2 } : { x: mx - w / 2, y: below ? H + 3 : top - h - 3 };
        const [dx, dy] = beside ? [side === 'west' ? -w - 2 : w + 2, 0] : [0, below ? h + 2 : -h - 2];
        while (taken.some(t => spot.x < t.x + t.w && t.x < spot.x + w && spot.y < t.y + t.h && t.y < spot.y + h)) { spot.x += dx; spot.y += dy; }
        taken.push({ ...spot, w, h });
        [-spot.y, spot.x + w - W, spot.y + h - H, -spot.x].forEach((v, i) => { pad[i] = Math.max(pad[i], Math.ceil(v) + (i % 2 ? 0 : 8)); });
        return { ...spot, long, up: turn };
      });
      return { px, spots, pad, wide: W + pad[1] + pad[3] };
    };
    const largest = up => { for (let px = most; px > PREV; px--) { const p = place(px, up); if (p.wide <= room) return p; } };
    const flat = largest(false), best = flat?.px >= Math.min(most, 36) ? flat : [largest(true), flat].find(p => p && !(flat?.px >= p.px));
    return best ?? flat ?? { px: PREV, pad: null, spots: ports.map(([, , [x, y]]) => ({ x: x * PREV - 4, y: (bp.height - y - 1) * PREV - 16 })) };
  }
  const rotates = b => /(?:conveyor|conduit|factory|fabricator|reconstructor)$/.test(b) || /^(?:armored-duct|duct(?:-bridge|-router)?|underflow-duct)$/.test(b);
  function tileBox(bp, t, px) {
    const off = Math.floor((t.sz - 1) / 2);
    return { x: (t.x - off) * px, y: (bp.height - (t.y - off) - t.sz) * px, s: t.sz * px, rot: rotates(t.b) ? -90 * (t.rot ?? 0) : 0 };
  }
  // Bridge links and power node lasers, drawn center to center like the game does.
  // Beams run straight from the node's edge to the near edge of the cell they hit.
  const linkColor = { bridge: '#7fb8ff', power: '#ffd37f', beam: '#ffd37f' };
  function linkLines(bp, px) {
    const mid = t => { const { x, y, s } = tileBox(bp, t, px); return [x + s / 2, y + s / 2]; };
    return bp.links.map(([kind, a, b]) => {
      let [x1, y1] = mid(a), [x2, y2] = mid(b);
      if (kind === 'beam') {
        const dx = Math.sign(x2 - x1) * px / 2, dy = Math.sign(y2 - y1) * px / 2;
        x1 += dx; y1 += dy; x2 -= dx; y2 -= dy;
      }
      return `<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="${linkColor[kind]}"/>`;
    }).join('');
  }
  const iconData = new Map();
  const dataUrl = src => {
    if (!iconData.has(src)) iconData.set(src, fetch(src).then(r => r.ok ? r.blob() : null).then(b => b && new Promise(res => {
      const fr = new FileReader(); fr.onload = () => res(fr.result); fr.onerror = () => res(null); fr.readAsDataURL(b);
    })).catch(() => null));
    return iconData.get(src);
  };
  // A standalone SVG (icons embedded) at a size where the port labels are easy to read.
  async function blueprintSvg(bp, ports) {
    const px = 32, W = bp.width * px, H = bp.height * px, pad = 16;
    const srcs = [...new Set(bp.tiles.map(t => B[t.b]?.icon).filter(Boolean))];
    const data = new Map(await Promise.all(srcs.map(async s => [s, await dataUrl(s)])));
    const tiles = bp.tiles.map(t => {
      const { x, y, s, rot } = tileBox(bp, t, px), href = data.get(B[t.b]?.icon);
      const tf = rot ? ` transform="rotate(${rot} ${x + s / 2} ${y + s / 2})"` : '';
      const title = `<title>${esc(B[t.b]?.name ?? t.b)}</title>`;
      return href ? `<image href="${href}" x="${x}" y="${y}" width="${s}" height="${s}"${tf}>${title}</image>`
        : `<rect x="${x + 1}" y="${y + 1}" width="${s - 2}" height="${s - 2}" fill="#3a3a44">${title}</rect>`;
    }).join('');
    const fill = { in: '#7fd6ff', out: '#84f491', ex: '#ffb86b' };
    const fs = 13, ch = fs * 0.62; // bold sans-serif, rough per-character width
    // Labels sit centered above their port tile; the image grows to fit any that stick out.
    let x0 = 0, y0 = 0, x1 = W, y1 = H;
    const labels = ports.map(([kind, label, [x, y]]) => {
      const w = Math.ceil(label.length * ch + 10), h = fs + 6;
      const lx = x * px + px / 2 - w / 2, ly = (bp.height - y - 1) * px - h - 2;
      x0 = Math.min(x0, lx); y0 = Math.min(y0, ly); x1 = Math.max(x1, lx + w); y1 = Math.max(y1, ly + h);
      return `<g><rect x="${lx}" y="${ly}" width="${w}" height="${h}" rx="4" fill="${fill[kind]}" stroke="#000" stroke-opacity=".5"/>`
        + `<text x="${lx + w / 2}" y="${ly + h / 2}" text-anchor="middle" dominant-baseline="central">${esc(label)}</text>`
        + `<rect x="${x * px + 1}" y="${(bp.height - y - 1) * px + 1}" width="${px - 2}" height="${px - 2}" fill="none" stroke="${fill[kind]}" stroke-width="2"/></g>`;
    }).join('');
    x0 -= pad; y0 -= pad; x1 += pad; y1 += pad;
    const vw = Math.ceil(x1 - x0), vh = Math.ceil(y1 - y0);
    return `<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" viewBox="${x0} ${y0} ${vw} ${vh}" width="${vw}" height="${vh}">
<title>${esc(bp.title)}</title>
<defs><pattern id="grid" width="${px}" height="${px}" patternUnits="userSpaceOnUse"><path d="M ${px} 0 L 0 0 0 ${px}" fill="none" stroke="#1b1b1f"/></pattern></defs>
<rect x="${x0}" y="${y0}" width="${vw}" height="${vh}" fill="#0e0e10"/>
<rect width="${W}" height="${H}" fill="url(#grid)" stroke="#2a2a30"/>
<g style="image-rendering:pixelated">${tiles}</g>
<g stroke-width="${px / 8}" stroke-linecap="round" stroke-opacity=".75">${linkLines(bp, px)}</g>
<g font-family="system-ui, sans-serif" font-size="${fs}" font-weight="700" fill="#111">${labels}</g>
</svg>`;
  }
  // Which requests get a proved print, a tested one, or neither.
  function knownHtml() {
    const rows = knownPrints();
    if (!rows.length) return '';
    const unit = p => ({ unit: '/min', liquid: ' units/s' })[R[p.product]?.type] ?? '/s';
    const span = p => `${p.above === '0' ? '' : `over ${fmtRange(p, p.above)} `}up to ${fmtRange(p, p.upTo)}${unit(p)}`;
    const fmtRange = (p, v) => { const [a, b] = fraction(v); return fmtFeed(Number(a) / Number(b) * (R[p.product]?.type === 'unit' ? 60 : 1)); };
    const size = b => B[b]?.size ?? 1, side = (p, k) => Math.max(...p.print.tiles.map(t => t[k] + size(t.block)));
    return `<details class="bp-known"><summary>Which blueprints are proved the best?</summary>
<table class="data"><thead><tr><th>Request</th><th>Blueprint</th><th>Status</th></tr></thead><tbody>
${rows.map(p => `<tr><td>${ic(R[p.product]?.icon)} ${esc(R[p.product]?.name ?? p.product)} ${esc(span(p))}</td><td>${p.copies > 1 ? `${p.copies} × ` : ''}${side(p, 'x')}×${side(p, 'y')}</td><td>${proofBadge(proofStatus(p))}</td></tr>`).join('')}
<tr><td>Everything else</td><td>from the generator</td><td>${proofBadge('neither')}</td></tr></tbody></table>
<p class="muted small"><b>Proved the best</b>: it keeps its rate, and no blueprint has a lower score (${SCORE}). <b>Proved to keep its rate</b>: a smaller one may exist. <b>Tested</b>: it passed its tests, but isn’t proved to keep its rate. <b>Not proved</b>: a better one may exist. The table is about one product on its own, with its raw inputs supplied and no overdrive, input vault or generators.</p></details>`;
  }
  function overdriveNote() {
    const o = odInfo(); if (!o) return '';
    const fuel = Object.keys(o.fuel ?? {}).filter(k => !state.raw.has(k));
    const made = state.odFuel && fuel.length ? ` Fuel for one projector (${fuel.map(k => esc(R[k]?.name ?? k)).join(' and ')}, with a 10% buffer even before the projector speeds up its crafters) is made in the chain below, and blueprints make enough for every projector they place.` : '';
    return `<p class="odnote">⏩ Everything except landing pads is assumed to sit inside ${esc(o.name)} range (${fmt(o.range)} blocks, ${fmt(o.power)} power/s each${o.phase ? ', burning phase fabric' : ''}). Projectors aren't counted above.${made}</p>`;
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
      else if (n.leaf === 'inactive') bottom = '<span class="muted">inactive</span>';
      else { const b = B[n.recipe.block]; bottom = `${ic(b.icon)}<b>${countTxt(n.recipe, n.count)}</b><span class="fb">${esc(b.name)}</span>${n.boosted ? `<span class="fboost" title="boosted">${ic(R[n.recipe.boost.res]?.icon)}</span>` : ''}${n.recipe.power ? `<span class="pw">⚡${fmt(n.recipe.power * n.od * (n.recipe.block === 'water-extractor' ? ceilN(n.count) : n.count), 0)}</span>` : ''}`; }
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
    else if (n.leaf === 'inactive') right = '<span class="muted">inactive</span>';
    else {
      const b = B[n.recipe.block];
      const N = ceilN(n.count), extractor = n.recipe.block === 'water-extractor';
      // Drills and pumps step by tile; data-bn stays a drill count (fractional for tiles) for setBlocks.
      const tpd = perTile(n.recipe), S = ceilN(shown(n.recipe, n.count)), whole = isWhole(shown(n.recipe, n.count));
      const tile = n.recipe.kind === 'pump' ? 'liquid tile' : 'ore tile', one = tpd ? tile : esc(b.name), lbl = k => tpd ? `${k} tiles` : `${k}×`, bn = k => tpd ? k / tpd : k;
      const ti = depth === 0 && n.ti != null ? n.ti : null;
      const pinned = ti != null && state.targets[ti]?.pin ? ' class="pinned" title="Pinned: other settings keep this count until we type a new rate"' : '';
      const cnt = ti == null ? `<b>${lbl(S)}</b>`
        : whole ? `<span class="bstep${tpd ? ' tiles' : ''}"><button type="button" data-bti="${ti}" data-bn="${bn(S - 1)}"${S <= 1 ? ' disabled' : ''} title="One ${one} fewer" aria-label="one ${tpd ? 'tile' : 'block'} fewer">−</button><b${pinned}>${lbl(S)}</b><button type="button" data-bti="${ti}" data-bn="${bn(S + 1)}" title="One more ${one}" aria-label="one ${tpd ? 'tile' : 'block'} more">+</button></span>`
        : `<button type="button" class="bset" data-bti="${ti}" data-bn="${bn(S)}" title="Set the target to exactly ${tpd ? `${S} ${tile}s` : `${S} ${esc(b.name)}`}"><b>${lbl(S)}</b></button>`;
      right = `<span class="bld">${ic(b.icon)}${cnt}${ti != null && whole && !extractor ? '' : ` <span class="muted">(${extractor ? '100% on ordinary ground' : fmt(shown(n.recipe, n.count))})</span>`}</span>
${opts.length > 1 ? `<select class="pick" data-res="${n.res}">${pickOrder(opts).map(o => `<option value="${o.key}"${o === n.recipe ? ' selected' : ''}>${esc(recipeLabel(o))}</option>`).join('')}</select>` : `<a href="${b.url}">${esc(b.name)}</a>`}
${n.recipe.boost ? `<label class="boost${n.boosted ? ' on' : ''}" title="Boost with ${esc(R[n.recipe.boost.res]?.name ?? '')}: ${fmt(n.recipe.boost.mult)}× speed for ${fmt(n.recipe.boost.rate)} ${unitLbl(n.recipe.boost.res)} per drill"><input type="checkbox" data-boost="${n.res}"${n.boosted ? ' checked' : ''}>${ic(R[n.recipe.boost.res]?.icon)} ${fmt(n.recipe.boost.mult)}×</label>` : ''}
${n.recipe.kind === 'import' && n.recipe.sendRate ? `<span class="imp" title="Launch pads in other sectors have to send this much">🚀 ${fmt(n.rate / n.recipe.sendRate)} ${esc(B[n.recipe.sender]?.name ?? 'launch pad')}s sending</span>` : ''}${n.od > 1 ? `<span class="odtag" title="Overdriven: ${fmt(odInfo()?.mult ?? n.od)}× nominal, ${fmt(n.od)}× sustained">⏩ ${fmt(odInfo()?.mult ?? n.od)}×</span>` : ''}
${n.fromBy ? `<span class="byp" title="Made as a side output elsewhere in this chain">♻ ${fmt(perMin(n.res) ? n.fromBy * 60 : n.fromBy)} from byproducts</span>` : ''}
${n.recipe.power ? `<span class="pw">⚡ ${fmt(n.recipe.power * n.od * (extractor ? N : n.count))}/s</span>` : ''}${n.recipe.note ? `<span class="muted note">${esc(n.recipe.note)}</span>` : ''}`;
    }
    const canImp = depth > 0 && n.leaf !== 'loop' && n.leaf !== 'byproduct' && D.recipes.some(r => r.kind === 'import' && r.outputs[n.res] && onPlanet(r));
    const impBox = canImp ? `<label class="sup imp-t" title="Bring this in by landing pad"><input type="checkbox" data-imp="${n.res}"${state.imp.has(n.res) ? ' checked' : ''}> 🚀 import</label>` : '';
    const sup = n.leaf === 'loop' || n.leaf === 'none' || n.leaf === 'byproduct' || depth === 0 ? '' : `<label class="sup" title="I'll supply this myself"><input type="checkbox" data-raw="${n.res}"${state.raw.has(n.res) ? ' checked' : ''}> supplied</label>`;
    const main = `${resChip(n.res)}${rate}<span class="arrow">←</span>${right}`;
    return `<li>${impBox || sup ? `<div class="row has-sups"><div class="row-main">${main}</div><span class="sups">${impBox}${sup}</span></div>` : `<div class="row">${main}</div>`}${n.children.length ? `<ul>${n.children.map(c => nodeHtml(c, depth + 1)).join('')}</ul>` : ''}</li>`;
  }

  function render(push = true) {
    applyPins();
    writeHash(push);
    renderSetup();
    renderOut();
  }
  const GROUPS = [['item', 'Items'], ['liquid', 'Liquids'], ['power', 'Power'], ['unit', 'Units'], ['payload', 'Payload blocks'], ['heat', 'Heat']];
  const makeable = () => Object.entries(R).filter(([k]) => resOnPlanet(k) && D.recipes.some(r => r.outputs[k] && onPlanet(r)));
  const typeLabel = k => ({ item: 'Item', liquid: 'Liquid', unit: 'Unit', payload: 'Payload block', power: 'Power', heat: 'Heat' })[R[k]?.type] ?? '';
  function renderSetup() {
    document.querySelectorAll('#c-planet-seg button').forEach(b => b.classList.toggle('on', b.dataset.planet === state.planet));
    document.querySelectorAll('#c-unit-seg button').forEach(b => b.classList.toggle('on', +b.dataset.mul === state.mul));
    $('c-boost').checked = state.boostAll;
    for (const k of DEF_KINDS) {
      const bs = defBlocks(k);
      $(`c-def-${k}-wrap`).hidden = bs.length < 2;
      $(`c-def-${k}`).innerHTML = `<option value="">Best for each</option>` + bs.map(b => `<option value="${b}"${state.def[k] === b ? ' selected' : ''}>${esc(B[b].name)}</option>`).join('');
    }
    $('c-scrap').checked = state.scrap;
    const importable = makeable().filter(([k]) => D.recipes.some(r => r.kind === 'import' && r.outputs[k] && onPlanet(r)));
    const ores = importable.filter(([k]) => D.recipes.some(r => r.kind === 'drill' && r.outputs[k] && onPlanet(r))).map(([k]) => k);
    $('c-imp-list').innerHTML = [...state.imp].filter(k => importable.some(([x]) => x === k)).map(k => `<span class="impchip">${ic(R[k]?.icon)}${esc(R[k]?.name ?? k)}<button type="button" data-unimp="${k}" aria-label="stop importing" title="Stop importing">✕</button></span>`).join('')
      + `<button type="button" class="imp-add" id="c-imp-add">＋ item</button>`
      + (ores.some(k => !state.imp.has(k)) ? `<button type="button" class="imp-preset" data-imppreset="ores" title="${esc(ores.map(k => R[k].name).join(', '))}">all ores</button>` : '')
      + (state.imp.size ? `<button type="button" class="imp-preset" data-imppreset="clear">clear</button>` : '');
    const ods = (D.overdrive ?? []).filter(o => !state.planet || !o.planets.length || o.planets.includes(state.planet));
    $('c-od-wrap').hidden = !ods.length;
    $('c-odfuel-wrap').hidden = !Object.keys(odInfo()?.fuel ?? {}).length;
    $('c-odfuel').checked = state.odFuel;
    $('c-import-wrap').hidden = !D.recipes.some(r => r.kind === 'import' && onPlanet(r));
    $('c-od-seg').innerHTML = `<button type="button" data-od="" class="${state.od ? '' : 'on'}">None</button>` + ods.map(o => `<button type="button" data-od="${o.key}" class="${state.od === o.key ? 'on' : ''}" title="${esc(o.name)}: ${fmt(o.mult * 100, 0)}% speed, ${fmt(o.range)} block range, ${fmt(o.power)} power/s${o.phase ? ', burns phase fabric' : ''}">${ic(o.icon)}${o.phase ? `+${ic(R['phase-fabric']?.icon)}` : ''}${fmt(o.mult)}×</button>`).join('');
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
<div class="rate-box"><button type="button" class="step" data-ti="${i}" data-step="-1" aria-label="less">−</button><input class="t-rate" data-ti="${i}" type="number" min="0" step="any" inputmode="decimal" value="${urlNum(t.rate * state.mul)}" aria-label="rate"><button type="button" class="step" data-ti="${i}" data-step="1" aria-label="more">+</button><span class="unit">${state.mul === 60 ? 'per min' : (R[t.res]?.type === 'liquid' ? 'units/s' : R[t.res]?.type === 'power' ? 'power/s' : R[t.res]?.type === 'heat' ? 'heat' : 'per sec')}</span></div>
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
    const multi = popFor === 'imp';
    const cur = multi ? null : state.targets[popFor]?.res;
    const list = makeable().filter(([k, v]) => (!multi || D.recipes.some(r => r.kind === 'import' && r.outputs[k] && onPlanet(r))) && (!t || v.name.toLowerCase().includes(t) || k.includes(t)));
    $('c-pop-list').innerHTML = GROUPS.map(([g, label]) => {
      const o = list.filter(([, v]) => v.type === g);
      return o.length ? `<div class="pop-group"><div class="pop-h">${label}</div><div class="pop-grid">${o.map(([k, v]) => `<button type="button" class="pop-item${k === cur || (multi && state.imp.has(k)) ? ' cur' : ''}" data-res="${k}" title="${esc(v.name)}">${ic(v.icon)}<span>${esc(v.name)}</span></button>`).join('')}</div></div>` : '';
    }).join('') || '<p class="muted pop-empty">Nothing matches.</p>';
    $('c-pop-list').querySelector('.pop-item')?.classList.add('first');
  }
  function pickTarget(res) {
    if (popFor === 'imp') { // toggle and keep the picker open
      state.imp.has(res) ? state.imp.delete(res) : state.imp.add(res); delete state.use[res];
      render(); fillPicker($('c-pop-q').value); return;
    }
    const t = state.targets[popFor];
    if (!t) return;
    const wasUnit = perMin(t.res);
    t.res = res; delete t.pin;
    if (perMin(res) && !wasUnit && state.mul === 1 && state.targets.length === 1) { state.mul = 60; t.rate = 1 / 60; }
    closePicker();
    render();
  }
  function compute({ blueprintPower } = {}) {
    pool = Object.create(null);
    const onlyPower = state.targets.every(t => t.res === 'power' || t.rate === 0);
    // A power target is net output: gross it up until it also covers its own fuel chain's power.
    const expandTarget = t => {
      if (t.res !== 'power' || !state.selfPower || t.rate === 0) return expand(t.res, t.rate);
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
    const nodes = blueprintPower === undefined ? state.targets.map(expandTarget) :
      state.targets.filter(t => t.res !== 'power').map(expandTarget);
    nodes.forEach((n, i) => { n.ti = i; });
    // Fuel for one projector; a blueprint sizes it for every projector it places.
    // Fuel crafters inside the projector's range must keep up before it speeds them up.
    for (const [res, burn] of odFuel()) {
      const r = state.raw.has(res) ? null : recipeFor(res);
      const slowed = r && OD_KINDS.has(r.kind) && B[r.block].canOverdrive !== false;
      nodes.push(Object.assign(expand(res, burn * OD_MARGIN * (slowed ? odInfo().mult : 1)), { odFuel: true }));
    }
    if (blueprintPower !== undefined) {
      nodes.push(expand('power', blueprintPower));
      return { nodes };
    }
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
    return { nodes, T, genNode, onlyPower };
  }
  // Pick target i's rate so its top building count comes out at exactly n. The count is
  // affine in the rate (or close, with net power), so a few secant steps nail it.
  function setBlocks(i, n) {
    const t = state.targets[i];
    const countAt = r => { t.rate = r; const c = compute().nodes[i]; return c.recipe ? c.count : NaN; };
    let r0 = t.rate, c0 = countAt(r0);
    if (!(c0 > 0)) { t.rate = r0; return; }
    let r1 = r0 * n / c0;
    for (let k = 0; k < 8; k++) {
      const c1 = countAt(r1);
      if (!Number.isFinite(c1) || Math.abs(c1 - n) <= 1e-9 * n) break;
      const slope = (c1 - c0) / (r1 - r0);
      const r2 = Number.isFinite(slope) && slope > 0 ? r1 + (n - c1) / slope : r1 * n / c1;
      r0 = r1; c0 = c1; r1 = r2;
    }
    t.rate = r1;
  }
  // A count set with one block more/fewer stays pinned: whatever else changes, the target
  // rate follows from that count until we type or step a new rate (setRate unpins).
  function applyPins() { state.targets.forEach((t, i) => { if (t.pin) setBlocks(i, t.pin); }); }
  function setRate(t, rate) { t.rate = rate; delete t.pin; }
  function renderOut() {
    const { nodes, T, genNode, onlyPower } = compute();
    const produced = nodes.filter(n => n.res === 'power').reduce((t, n) => t + n.rate, 0);
    const powerTarget = state.targets.filter(t => t.res === 'power').reduce((a, t) => a + t.rate, 0);
    const cmpNeed = powerTarget || (state.selfPower && !onlyPower ? T.power - (genNode ? totals([genNode]).power : 0) : 0);
    const cmpHtml = cmpNeed > 0 ? compareHtml(cmpNeed) : '';
    // Drills and pumps always name what they extract; other blocks only when they run several recipes.
    const bl = Object.values(T.lines).sort((a, b) => T.buildings[b.block] - T.buildings[a.block] || a.block.localeCompare(b.block) || b.count - a.count); // keep a block's lines together
    const lineName = l => esc(B[l.block].name) + (l.split || l.recipe.kind === 'drill' || l.recipe.kind === 'pump' ? ` <span class="muted">(${esc(R[l.res]?.name ?? l.res)})</span>` : '');
    const raws = Object.entries(primitives(nodes)).filter(([, v]) => v > 1e-9).sort((a, b) => b[1] - a[1]);
    const by = Object.entries(pool).filter(([, v]) => v > 1e-9); // byproducts nobody used
    bpRun++; bpPending = false; // the blueprint panel is replaced below
    const keep = lastPlace && lastPlace.ev === window.event ? lastPlace : null; // not a later history/async render
    $('c-out').innerHTML = `<div class="calc-sum">
<div class="sumcard"><h3>Buildings</h3>${bl.map(l => `<div class="sline"><a href="${B[l.block].url}">${ic(B[l.block].icon)}${lineName(l)}</a><b>${perTile(l.recipe) ? countTxt(l.recipe, l.count) : ceilN(l.count)}</b></div>`).join('') || '<p class="muted">none</p>'}</div>
<div class="sumcard"><h3>Power</h3><div class="big">⚡ ${fmt(T.power)}<small> power/s used</small></div>
${produced ? `<div class="muted">${fmt(produced)} power/s generated${genNode ? ' by the generators below' : ''}${produced - T.power > 1e-6 ? ` · <b class="yes">${fmt(produced - T.power)}/s ${powerTarget && state.selfPower ? 'net output' : 'spare'}</b>` : ''}</div>` : ''}
${raws.length ? `<h3>Raw inputs</h3>${raws.map(([r, v]) => `<div class="sline">${resChip(r)}<b>${rateTxt(r, v)}</b></div>`).join('')}` : ''}
${by.length ? `<h3>Byproducts</h3>${by.map(([r, v]) => `<div class="sline">${resChip(r)}<b>${rateTxt(r, v)}</b></div>`).join('')}` : ''}</div></div>
<div class="bp-row"><button type="button" id="c-bp-btn" class="bp-btn">📐 Make a blueprint</button><label class="bp-opt" title="Give every item its own path instead of a shared bus with an EXCESS exit. Wildly uneven inputs then just back up on their own belts instead of jamming the factory."><input type="checkbox" id="c-noexcess"${state.noExcess ? ' checked' : ''}> No excess <span class="muted small">(jam-free with uneven inputs)</span></label><label class="bp-opt" title="Put all raw item inputs into a shared 3x3 vault with configured unloaders instead of separate perimeter belts."><input type="checkbox" id="c-vaultin"${state.vaultIn ? ' checked' : ''}> Input vault <span class="muted small">(single drop box)</span></label><div id="c-bp"></div>${knownHtml()}</div>${cmpHtml}${overdriveNote()}<div class="chain-head"><h2>Production chain</h2><div class="seg" id="c-view-seg"><button type="button" data-view="list" class="${state.view === 'tree' ? '' : 'on'}">☰ List</button><button type="button" data-view="tree" class="${state.view === 'tree' ? 'on' : ''}">⑂ Tree</button></div></div>
${state.view === 'tree' ? flowHtml(nodes) : `<ul class="ctree">${nodes.map((n, i) => n.selfPower ? `<li class="gen-head muted">Power for everything above:</li>${nodeHtml(n)}`
    : n.odFuel && !nodes[i - 1]?.odFuel ? `<li class="gen-head muted">Fuel for one ${esc(odInfo().name)}:</li>${nodeHtml(n)}` : nodeHtml(n)).join('')}</ul>`}
<p class="muted small">Drills and floor pumps are counted in ore or liquid tiles covered (ore wall tiles faced, for beam drills); their power and boost use assume fully covered buildings. Boosts only where ticked. Fractional numbers in brackets show exact need; build the rounded-up count.</p>`;
    restorePlace(keep);
  }

  if (typeof blueprintWorkerHash !== 'undefined') {
    try {
      readHash(blueprintWorkerHash);
      const { nodes } = compute();
      postMessage(await blueprint(nodes));
    } catch (e) { postMessage({ error: String(e) }); }
    return;
  }

  // events
  // Re-rendering the output can resize what sits above the control that was just clicked
  // (the power comparison, the summary, a blueprint), which would slide that control away
  // from the pointer. While a click or change is being handled, remember the control's row
  // and scroll that control back to where it was. It is measured before any handler runs (the
  // setup panel above can change first). History and async renders are left alone: the window's
  // own capture and bubble listeners bracket each click/change dispatch.
  let lastPlace = null;
  for (const ev of ['click', 'change']) {
    window.addEventListener(ev, e => { lastPlace = placeOf(e.target, e); }, true);
    window.addEventListener(ev, () => { lastPlace = null; });
  }
  const ANCHOR = '.row, tr, .bp-row, .chain-head, .cmp h2, .sumcard';
  const name = li => li.querySelector(':scope > .row .chip')?.textContent ?? '';
  function anchorKey(a) {
    if (a.matches('tr[data-usepower]')) return 'gen:' + a.dataset.usepower;
    if (a.matches('ul.ctree li > .row')) { // the resource path from the target down, e.g. Metaglass › Sand
      const path = [];
      for (let li = a.parentElement; li?.matches('ul.ctree li'); li = li.parentElement.closest('li')) {
        const same = [...li.parentElement.children].filter(x => x.matches('li') && name(x) === name(li));
        path.unshift(`${name(li)}#${same.indexOf(li)}`);
      }
      return 'row:' + path.join('›');
    }
    const sel = ANCHOR.split(', ').find(s => a.matches(s));
    return sel + ':' + [...$('c-out').querySelectorAll(sel)].indexOf(a);
  }
  // The control itself inside its anchor (the row can wrap differently once re-rendered):
  // same tag and data-* attributes, ignoring the stepper's changing target count.
  const ctlKey = el => el.tagName + [...el.attributes].filter(x => x.name.startsWith('data-') && x.name !== 'data-bn').map(x => `[${x.name}=${x.value}]`).join('');
  const ctlIn = (a, k, i) => [...a.querySelectorAll('button, input, select, a, th')].filter(x => ctlKey(x) === k)[i];
  const SCROLLERS = ['table.cmptable', '.flow-wrap'];
  function placeOf(el, e) {
    const a = el?.isConnected && $('c-out').contains(el) && el.closest(ANCHOR);
    if (!a) return null;
    const c = el.closest('button, input, select, a, th'), k = c && a.contains(c) ? ctlKey(c) : null;
    const i = k ? [...a.querySelectorAll('button, input, select, a, th')].filter(x => ctlKey(x) === k).indexOf(c) : -1;
    // Scrolled boxes (the comparison table on a narrow screen, the tree view) reset when replaced.
    const sx = SCROLLERS.map(sel => { const x = $('c-out').querySelector(sel); return x && [x.scrollLeft, x.scrollTop]; });
    return { ev: e, key: anchorKey(a), ctl: k, i, top: a.getBoundingClientRect().top, ctlTop: k && c.getBoundingClientRect().top, sx };
  }
  function restorePlace(p) {
    const out = $('c-out');
    out.style.minHeight = '';
    p?.sx.forEach((v, i) => { const x = v && out.querySelector(SCROLLERS[i]); if (x) [x.scrollLeft, x.scrollTop] = v; });
    const a = p && [...out.querySelectorAll(ANCHOR)].find(x => anchorKey(x) === p.key);
    if (!a) return;
    const c = p.ctl && ctlIn(a, p.ctl, p.i);
    const off = () => c ? c.getBoundingClientRect().top - p.ctlTop : a.getBoundingClientRect().top - p.top;
    // A shorter page can't scroll far enough: pad the output until the next render.
    // (Twice: a min-height stops the last child's margin collapsing out, eating some of it.)
    const doc = document.documentElement, short = () => off() - (doc.scrollHeight - doc.clientHeight - scrollY);
    for (let i = 0; i < 2 && short() > 0.5; i++) out.style.minHeight = `${out.offsetHeight + short()}px`;
    window.scrollBy(0, off());
  }

  const typed = () => { const was = typing; typing = true; return !was; };
  document.addEventListener('focusout', e => { if (e.target.classList?.contains('t-rate')) typing = false; });
  $('c-planet-seg').addEventListener('click', e => { const b = e.target.closest('button'); if (!b) return; state.planet = b.dataset.planet; state.targets = state.targets.filter(t => resOnPlanet(t.res)); if (!state.targets.length) state.targets.push({ res: 'silicon', rate: 1 }); render(); });
  $('c-od-seg').addEventListener('click', e => { const b = e.target.closest('button'); if (!b) return; state.od = b.dataset.od; render(); });
  $('c-unit-seg').addEventListener('click', e => { const b = e.target.closest('button'); if (!b) return; state.mul = +b.dataset.mul; render(); });
  $('c-add').addEventListener('click', () => { const used = new Set(state.targets.map(t => t.res)); const next = ['graphite', 'silicon', 'metaglass', 'titanium'].find(r => !used.has(r) && resOnPlanet(r)) ?? 'silicon'; state.targets.push({ res: next, rate: 1 / state.mul }); render(); });
  $('c-targets').addEventListener('click', e => {
    const pick = e.target.closest('.tpick');
    if (pick) { e.stopPropagation(); if (popFor === +pick.dataset.ti && !$('c-pop').hidden) closePicker(); else openPicker(+pick.dataset.ti, pick); return; }
    const st = e.target.closest('.step');
    if (st) {
      const t = state.targets[+st.dataset.ti], v = t.rate * state.mul, d = +st.dataset.step;
      const nv = v > 0 && (v < 1 || (v === 1 && d < 0)) ? (d > 0 ? v * 2 : v / 2) : Math.max(0, Math.round(v) + d);
      if (Number.isFinite(nv)) setRate(t, urlNum(nv) / state.mul);
      render(); return;
    }
    const del = e.target.closest('.t-del');
    if (del) { state.targets.splice(+del.dataset.ti, 1); render(); }
  });
  $('c-out').addEventListener('click', e => {
    const bb = e.target.closest('[data-bti]');
    if (bb && !bb.disabled) { const t = state.targets[+bb.dataset.bti]; if (t) { t.pin = +bb.dataset.bn; render(); } }
  });
  $('c-targets').addEventListener('input', e => {
    const t = e.target; if (!t.classList.contains('t-rate') || !Number.isFinite(+t.value) || +t.value < 0 || t.value === '') return;
    setRate(state.targets[+t.dataset.ti], +t.value / state.mul);
    const first = typed(); typing = !first; writeHash(first); typing = true; renderOut();
  });
  $('c-pop-q').addEventListener('input', e => fillPicker(e.target.value));
  $('c-pop-q').addEventListener('keydown', e => {
    if (e.key === 'Escape') closePicker();
    else if (e.key === 'Enter') { const f = $('c-pop-list').querySelector('.pop-item'); if (f) pickTarget(f.dataset.res); }
  });
  $('c-pop-list').addEventListener('click', e => { const b = e.target.closest('.pop-item'); if (b) pickTarget(b.dataset.res); });
  document.addEventListener('click', e => { if (!$('c-pop').hidden && !e.target.closest('#c-pop') && !e.target.closest('.tpick') && !e.target.closest('#c-imp-add')) closePicker(); });
  $('c-imp-list').addEventListener('click', e => {
    const add = e.target.closest('#c-imp-add');
    if (add) { if (popFor === 'imp' && !$('c-pop').hidden) closePicker(); else openPicker('imp', add); return; }
    const un = e.target.closest('[data-unimp]');
    if (un) { state.imp.delete(un.dataset.unimp); render(); return; }
    const pre = e.target.closest('[data-imppreset]');
    if (pre) {
      if (pre.dataset.imppreset === 'clear') state.imp.clear();
      else for (const r of D.recipes) if (r.kind === 'drill' && onPlanet(r)) for (const k of Object.keys(r.outputs)) if (D.recipes.some(x => x.kind === 'import' && x.outputs[k] && onPlanet(x))) state.imp.add(k);
      render();
    }
  });
  document.addEventListener('keydown', e => { if (e.key === 'Escape' && !$('c-pop').hidden) closePicker(); });
  document.addEventListener('change', e => {
    const t = e.target;
    if (t.classList.contains('pick')) { state.use[t.dataset.res] = t.value; render(); }
    else if (t.dataset.boost) { state.boost[t.dataset.boost] = t.checked; render(); }
    else if (t.dataset.imp) { t.checked ? state.imp.add(t.dataset.imp) : state.imp.delete(t.dataset.imp); delete state.use[t.dataset.imp]; render(); }
    else if (t.id === 'c-scrap') { state.scrap = t.checked; render(); }
    else if (t.id === 'c-odfuel') { state.odFuel = t.checked; render(); }
    else if (t.id === 'c-selfpower') { state.selfPower = t.checked; render(); }
    else if (t.id === 'c-noexcess') {
      // Only the blueprint depends on this; keep the chain and redo an open blueprint.
      state.noExcess = t.checked; writeHash();
      if ($('c-bp').innerHTML || bpPending) showBlueprint();
    }
    else if (t.id === 'c-vaultin') {
      state.vaultIn = t.checked; writeHash();
      if ($('c-bp').innerHTML || bpPending) showBlueprint();
    }
    else if (t.dataset.def) {
      // Setting the default resets every drill (or pump) picked by hand; other picks stay.
      const k = t.dataset.def;
      state.def[k] = t.value;
      for (const [res, key] of Object.entries(state.use)) if (candidates(res).find(r => r.key === key || r.block === key)?.kind === k) delete state.use[res];
      render();
    }
    else if (t.id === 'c-boost') { state.boostAll = t.checked; state.boost = {}; render(); }
    else if (t.dataset.raw) { t.checked ? state.raw.add(t.dataset.raw) : state.raw.delete(t.dataset.raw); render(); }
  });
  document.addEventListener('click', e => {
    if (e.target.closest('#c-bp-btn')) { showBlueprint(); return; }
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
