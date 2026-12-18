// Drill planner rules on synthetic maps. tests/drill-planner-sim.mjs runs real
// sector patches through the game (DrillCheck) and needs a full build.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { loadPlanner } from './helpers/drill-map.mjs';

const P = loadPlanner();
// Game values for the drills and blocks a plan can use (from data.json).
const DATA = {
  drills: {
    'mechanical-drill': { name: 'Mechanical Drill', planets: ['serpulo'], size: 2, tier: 2, drillTime: 600, hardnessMul: 50, blocked: [], multipliers: {}, power: 0, liquid: null, boost: { res: 'water', rate: 3, mult: 2.56 }, req: { copper: 12 } },
    'laser-drill': { name: 'Laser Drill', planets: ['serpulo'], size: 3, tier: 4, drillTime: 280, hardnessMul: 50, blocked: [], multipliers: {}, power: 66, liquid: null, boost: { res: 'water', rate: 4.8, mult: 2.56 }, req: { copper: 35, graphite: 30, titanium: 20, silicon: 30 } },
    'impact-drill': { name: 'Impact Drill', planets: ['erekir'], size: 4, tier: 6, drillTime: 720, hardnessMul: 0, blocked: ['thorium'], multipliers: { beryllium: 2 }, power: 160, liquid: { res: 'water', rate: 10 }, boost: { res: 'ozone', rate: 3, mult: 1.75 }, req: { graphite: 60, silicon: 70, beryllium: 90 } }
  },
  blocks: {
    'bridge-conveyor': { req: { copper: 6, lead: 6 }, range: 4 }, 'phase-conveyor': { req: { lead: 10, graphite: 10, silicon: 7, 'phase-fabric': 5 }, range: 12, power: 18 }, conveyor: { req: { copper: 1 } }, 'titanium-conveyor': { req: { copper: 1, lead: 1, titanium: 1 } },
    'duct-bridge': { req: { beryllium: 15 }, range: 4 }, duct: { req: { beryllium: 1 } },
    'liquid-router': { req: { graphite: 4, metaglass: 2 } }, 'reinforced-liquid-router': { req: { graphite: 8, beryllium: 4 } },
    'power-node': { req: { copper: 1, lead: 3 }, laserRange: 6, maxNodes: 10 }, 'power-node-large': { req: { lead: 10, titanium: 5, silicon: 3 }, laserRange: 15, maxNodes: 15, size: 2 }, 'beam-node': { req: { beryllium: 8 }, range: 10 }
  },
  items: {
    copper: { id: 0, name: 'Copper', hardness: 1, lowPriority: false }, lead: { id: 1, name: 'Lead', hardness: 1, lowPriority: false },
    sand: { id: 4, name: 'Sand', hardness: 0, lowPriority: true }, titanium: { id: 6, name: 'Titanium', hardness: 3, lowPriority: false },
    thorium: { id: 7, name: 'Thorium', hardness: 4, lowPriority: false }, beryllium: { id: 16, name: 'Beryllium', hardness: 3, lowPriority: false },
    tungsten: { id: 17, name: 'Tungsten', hardness: 5, lowPriority: false }
  },
  liquids: { water: { name: 'Water' }, ozone: { name: 'Ozone' } }
};

// rows: top row first; '.' empty ground, '#' wall, letters are ore (c copper, s sand floor, t titanium, b beryllium, w tungsten, h thorium).
const ORE = { c: 'copper', s: 'sand', t: 'titanium', b: 'beryllium', w: 'tungsten', h: 'thorium' };
function makeMap(rows) {
  const h = rows.length, w = rows[0].length;
  const at = (x, y) => rows[h - 1 - y][x];
  return { w, h, drop: (x, y) => ORE[at(x, y)] ?? '', ok: (x, y) => at(x, y) !== '#' };
}
const field = (w, h, fill, edits = () => null) => Array.from({ length: h }, (_, r) => Array.from({ length: w }, (_, x) => edits(x, h - 1 - r) ?? fill(x, h - 1 - r)).join(''));

// Checks a plan against the game rules the planner relies on.
function check(map, plan, { item, drill, planet = 'serpulo', minOre }) {
  assert.ok(!plan.error, plan.error);
  const d = DATA.drills[drill], it = DATA.items[item];
  const cells = new Map(), key = (x, y) => `${x},${y}`;
  const [ox, oy] = plan.origin;
  for (const t of plan.tiles) {
    const o = (t.size - 1) >> 1;
    for (let x = t.x - o; x < t.x - o + t.size; x++) for (let y = t.y - o; y < t.y - o + t.size; y++) {
      assert.ok(!cells.has(key(x, y)), `overlap at ${x},${y}`);
      assert.ok(x >= 0 && y >= 0 && x < plan.width && y < plan.height, `outside the schematic at ${x},${y}`);
      assert.ok(map.ok(ox + x, oy + y), `${t.block} on a wall at ${ox + x},${oy + y}`);
      cells.set(key(x, y), t);
    }
  }
  assert.ok(plan.width <= 64 && plan.height <= 64, `${plan.width}×${plan.height} is too big to select in game`);
  const drills = plan.tiles.filter(t => t.block === drill);
  assert.equal(drills.length, plan.drills);
  const near = t => {
    const o = (t.size - 1) >> 1, out = new Set();
    for (let i = 0; i < t.size; i++) for (const [x, y] of [[t.x - o + i, t.y - o - 1], [t.x - o + i, t.y - o + t.size], [t.x - o - 1, t.y - o + i], [t.x - o + t.size, t.y - o + i]]) {
      const n = cells.get(key(x, y)); if (n) out.add(n);
    }
    return [...out];
  };
  for (const t of drills) {
    // Drill.countOre: low-priority items lose, then the larger count, then the higher id.
    const counts = new Map(), o = (t.size - 1) >> 1;
    for (let x = t.x - o; x < t.x - o + t.size; x++) for (let y = t.y - o; y < t.y - o + t.size; y++) {
      const k = map.drop(ox + x, oy + y);
      if (k && DATA.items[k].hardness <= d.tier && !d.blocked.includes(k)) counts.set(k, (counts.get(k) ?? 0) + 1);
    }
    const top = [...counts].sort(([a, ca], [b, cb]) => (DATA.items[a].lowPriority - DATA.items[b].lowPriority) || (cb - ca) || (DATA.items[b].id - DATA.items[a].id))[0];
    assert.equal(top?.[0], item, `drill at ${t.x},${t.y} mines ${top?.[0]}`);
    assert.ok(top[1] >= (minOre ?? Math.ceil(t.size ** 2 / 2)), `drill at ${t.x},${t.y} covers only ${top[1]} ore`);
    // It must have somewhere to put items: a linked bridge, or a belt not facing into it.
    const outs = near(t).filter(n => /^(bridge|phase)-conveyor$/.test(n.block) ? !!n.config?.point : n.block === 'duct-bridge' || ['conveyor', 'titanium-conveyor', 'duct'].includes(n.block));
    assert.ok(outs.length, `drill at ${t.x},${t.y} has no output`);
    if (d.liquid) assert.ok(near(t).some(n => /liquid-router/.test(n.block)), `drill at ${t.x},${t.y} gets no ${d.liquid.res}`);
  }
  // Bridge links stay straight and in range, and end on a bridge of the same kind.
  for (const t of plan.tiles) if (t.config?.point) {
    const [dx, dy] = t.config.point;
    assert.ok((dx === 0) !== (dy === 0) && Math.abs(dx + dy) <= DATA.blocks[t.block].range, `bad bridge link ${dx},${dy}`);
    assert.equal(cells.get(key(t.x + dx, t.y + dy))?.block, t.block);
  }
  // Power: every powered drill and phase conveyor joins the grid at the marked inlet.
  const phase = plan.tiles.filter(t => t.block === 'phase-conveyor');
  if (d.power || phase.length) {
    const port = plan.ports.find(p => p.kind === 'power');
    assert.ok(port, 'no power inlet');
    const graph = new Map(), edge = (a, b) => { for (const [p, q] of [[a, b], [b, a]]) { if (!graph.has(p)) graph.set(p, new Set()); graph.get(p).add(q); } };
    const nodes = plan.tiles.filter(t => /node/.test(t.block));
    // Footprint of a tile (x, y is the block's origin tile) and the gap from a node's centre to it.
    const rect = t => ({ x: t.x - ((t.size - 1) >> 1), y: t.y - ((t.size - 1) >> 1), size: t.size });
    const gapTo = (n, t) => {
      const a = rect(n), b = rect(t), g = (p, q) => Math.max(0, Math.abs(p + a.size / 2 - q - b.size / 2) - b.size / 2);
      return Math.hypot(g(a.x, b.x), g(a.y, b.y));
    };
    // Buildings join a power graph when they touch, unless both only consume power.
    const conducts = m => /node/.test(m.block) || m.block === 'phase-conveyor' || (d.power && m.block === drill);
    for (const n of nodes) {
      for (const m of near(n)) if (conducts(m)) edge(n, m);
      if (/^power-node/.test(n.block)) {
        const B = DATA.blocks[n.block];
        assert.ok(n.config.links.length <= B.maxNodes, `${n.block} has ${n.config.links.length} links`);
        for (const [dx, dy] of n.config.links) {
          const m = cells.get(key(n.x + dx, n.y + dy));
          assert.ok(m, `node link to nothing at ${n.x + dx},${n.y + dy}`);
          assert.ok(m.x === n.x + dx && m.y === n.y + dy, 'node link to the middle of a block');
          assert.ok(conducts(m), `node link to ${m.block}`);
          // PowerNode.overlaps is strict: a block exactly at the range is out.
          assert.ok(gapTo(n, m) < B.laserRange - 1e-6 || (/^power-node/.test(m.block) && gapTo(m, n) < DATA.blocks[m.block].laserRange - 1e-6), `node link out of range to ${m.block}`);
          // A node's config resets its links, so node-to-node links appear on both ends.
          if (/^power-node/.test(m.block)) assert.ok(m.config.links.some(([a, b]) => a === -dx && b === -dy), 'one-sided node link');
          edge(n, m);
        }
      } else for (const [dx, dy] of [[1, 0], [0, 1], [-1, 0], [0, -1]]) for (let i = 1; i <= 10; i++) {
        const m = cells.get(key(n.x + dx * i, n.y + dy * i));
        if (m && (m.block === drill || m.block === 'beam-node')) { edge(n, m); break; }
      }
    }
    const start = nodes.find(n => { const r = rect(n); return (port.sx >= r.x && port.sx < r.x + r.size && (port.sy === r.y - 1 || port.sy === r.y + r.size)) || (port.sy >= r.y && port.sy < r.y + r.size && (port.sx === r.x - 1 || port.sx === r.x + r.size)); });
    assert.ok(start, 'power inlet is not beside a node');
    const seen = new Set([start]), q = [start];
    for (let i = 0; i < q.length; i++) for (const m of graph.get(q[i]) ?? []) if (!seen.has(m)) { seen.add(m); q.push(m); }
    if (d.power) for (const t of drills) assert.ok(seen.has(t), `drill at ${t.x},${t.y} is unpowered`);
    for (const t of phase) assert.ok(seen.has(t), `phase conveyor at ${t.x},${t.y} is unpowered`);
  }
  for (const p of plan.ports) assert.ok(!cells.has(key(p.sx, p.sy)), `${p.kind} port inside the schematic`);
  return plan;
}

const copperField = field(30, 24, (x, y) => (x > 3 && x < 26 && y > 3 && y < 20 ? 'c' : '.'));

test('a plain copper patch gets drills on bridges with one exit', () => {
  const map = makeMap(field(20, 16, (x, y) => (x > 3 && x < 15 && y > 3 && y < 12 ? 'c' : '.')));
  const patch = P.findPatch(map, 6, 6);
  assert.equal(patch.size, 11 * 8);
  const plan = check(map, P.plan(map, patch, { drill: 'mechanical-drill', planet: 'serpulo' }, DATA), { item: 'copper', drill: 'mechanical-drill' });
  assert.equal(plan.belt, 'bridge-conveyor', 'bridges by default');
  assert.ok(plan.drills >= 18, `${plan.drills} drills`);
  assert.ok(plan.merged && plan.rate < 11 && Math.abs(plan.delivered - plan.rate) < 1e-9);
  const tiles = plan.tiles.filter(t => t.block === 'mechanical-drill').reduce((s, t) => s + t.count, 0);
  assert.ok(Math.abs(plan.rate - tiles * 60 / 650) < 1e-6, 'each ore tile mines once per 600 + 50 × hardness ticks');
  assert.equal(plan.ports.filter(p => p.kind === 'out').length, 1);
});

test('walls inside a patch are hopped by bridges but never built on', () => {
  const rows = field(30, 24, (x, y) => (x > 3 && x < 26 && y > 3 && y < 20 ? 'c' : '.'), (x, y) => (x === 14 && y > 3 && y < 20) || (y === 12 && x > 6 && x < 22 && x % 3 === 0) ? '#' : null);
  const map = makeMap(rows);
  for (const belt of ['bridge-conveyor', 'conveyor']) {
    const plan = check(map, P.plan(map, P.findPatch(map, 10, 10), { drill: 'mechanical-drill', planet: 'serpulo', belt }, DATA), { item: 'copper', drill: 'mechanical-drill' });
    assert.ok(plan.drills > 20, `${belt}: ${plan.drills} drills`);
  }
});

test('a drill never sits where another ore would win the count', () => {
  // Sand is low priority: one copper tile under a sand drill makes it mine copper.
  const rows = field(24, 20, (x, y) => (x > 1 && x < 22 && y > 1 && y < 18 ? 's' : '.'), (x, y) => ((x * 7 + y * 3) % 11 === 0 && x > 1 && x < 22 && y > 1 && y < 18 ? 'c' : null));
  const map = makeMap(rows);
  const plan = check(map, P.plan(map, P.findPatch(map, 5, 6), { drill: 'mechanical-drill', planet: 'serpulo' }, DATA), { item: 'sand', drill: 'mechanical-drill' });
  assert.ok(plan.drills > 0);
});

test('powered, boosted laser drills get nodes, water and a power inlet', () => {
  const map = makeMap(field(34, 30, (x, y) => (x > 3 && x < 30 && y > 3 && y < 26 ? 't' : '.')));
  const plan = check(map, P.plan(map, P.findPatch(map, 10, 10), { drill: 'laser-drill', boost: true, planet: 'serpulo' }, DATA), { item: 'titanium', drill: 'laser-drill' });
  assert.ok(plan.delivered >= 44, `${plan.delivered}/s`); // At least four full bridge lanes.
  assert.equal(plan.unboosted, 0);
  assert.equal(plan.liquid.res, 'water');
  assert.ok(Math.abs(plan.liquid.rate - plan.drills * 4.8) < 1e-6);
  assert.equal(plan.power, plan.drills * 66);
  assert.ok(plan.tiles.some(t => t.block === 'liquid-router') && plan.ports.some(p => p.kind === 'liquid'));
});

test('without a target, a full lane retains only the drills needed to fill it', () => {
  const map = makeMap(field(34, 11, (x, y) => (x >= 4 && x < 30 && y >= 4 && y < 7 ? 't' : '.')));
  const opts = { drill: 'laser-drill', planet: 'serpulo', belt: 'bridge-conveyor', boost: true, minOre: 9, side: 0, merge: false };
  const plan = check(map, P.plan(map, P.findPatch(map, 10, 6), opts, DATA), { ...opts, item: 'titanium' });
  // Eight full drills fit, but four already fill the bridge chain.
  assert.equal(plan.lanes, 1);
  assert.equal(plan.delivered, 11);
  assert.ok(plan.rate - plan.delivered < P.drillRate(DATA.drills[opts.drill], DATA.items.titanium, 9, true));
});

test('a mechanical drill cannot mine titanium', () => {
  const map = makeMap(field(12, 12, () => 't'));
  assert.deepEqual(P.drillsFor(DATA, 'serpulo', 'titanium').map(d => d.key), ['laser-drill']);
  assert.throws(() => P.plan(map, P.findPatch(map, 5, 5), { drill: 'mechanical-drill', planet: 'serpulo' }, DATA), /cannot mine/);
});

test('Erekir impact drills use duct bridges, beam nodes and required water', () => {
  const map = makeMap(field(36, 32, (x, y) => (x > 3 && x < 32 && y > 3 && y < 28 ? 'b' : '.')));
  assert.deepEqual(P.drillsFor(DATA, 'erekir', 'thorium').map(d => d.key), [], 'impact drills cannot mine thorium');
  const plan = check(map, P.plan(map, P.findPatch(map, 10, 10), { drill: 'impact-drill', planet: 'erekir', boost: true }, DATA), { item: 'beryllium', drill: 'impact-drill', planet: 'erekir' });
  assert.equal(plan.belt, 'duct-bridge');
  assert.ok(plan.tiles.some(t => t.block === 'beam-node') && plan.tiles.some(t => t.block === 'reinforced-liquid-router'));
  assert.ok(!plan.tiles.some(t => ['bridge-conveyor', 'power-node', 'liquid-router', 'conveyor'].includes(t.block)), 'no Serpulo blocks');
  assert.equal(plan.liquid.res, 'water', 'needs water; ozone boost is not offered on top of it');
  // Beryllium mines twice as fast in impact drills.
  assert.ok(Math.abs(plan.rate - plan.tiles.filter(t => t.block === 'impact-drill').reduce((s, t) => s + t.count, 0) * 60 / 720 * 2) < 1e-6);
});

test('the exit faces the requested side, and big patches split into lanes', () => {
  const map = makeMap(copperField);
  const patch = P.findPatch(map, 10, 10);
  for (const side of [0, 1, 2, 3]) {
    const plan = check(map, P.plan(map, patch, { drill: 'mechanical-drill', planet: 'serpulo', side, merge: true }, DATA), { item: 'copper', drill: 'mechanical-drill' });
    assert.deepEqual(plan.ports.filter(p => p.kind === 'out').map(p => p.dir), [side]);
  }
  // Boosted, the patch makes more than one bridge chain carries, so 'auto' gives each lane its own exit.
  const auto = check(map, P.plan(map, patch, { drill: 'mechanical-drill', planet: 'serpulo', boost: true }, DATA), { item: 'copper', drill: 'mechanical-drill' });
  assert.ok(auto.rate > 11 && !auto.merged && auto.ports.filter(p => p.kind === 'out').length === auto.lanes);
  assert.ok(auto.delivered <= auto.rate + 1e-9);
});

test('patches are clipped near the click so the schematic stays selectable', () => {
  const map = makeMap(field(120, 120, () => 'c'));
  const patch = P.findPatch(map, 60, 60);
  assert.ok(patch.clipped && patch.x1 - patch.x0 <= 2 * P.PATCH_RADIUS);
  check(map, P.plan(map, patch, { drill: 'mechanical-drill', planet: 'serpulo', merge: false }, DATA), { item: 'copper', drill: 'mechanical-drill' });
});

test('transport tiers add blocks: phase conveyors only where a chain carries more than bridges, with power', () => {
  const map = makeMap(copperField);
  const patch = P.findPatch(map, 10, 10);
  const blocksOf = plan => new Set(plan.tiles.map(t => t.block));
  for (const merge of [true, false]) for (const drill of ['mechanical-drill', 'laser-drill']) {
    const item = drill === 'laser-drill' ? 'titanium' : 'copper';
    const m = makeMap(field(30, 24, (x, y) => (x > 3 && x < 26 && y > 3 && y < 20 ? item[0] : '.')));
    const plan = check(m, P.plan(m, P.findPatch(m, 10, 10), { drill, planet: 'serpulo', belt: 'phase-conveyor', boost: true, merge }, DATA), { item, drill });
    const phase = plan.tiles.filter(t => t.block === 'phase-conveyor');
    assert.equal(plan.belt, 'phase-conveyor');
    assert.ok(plan.drills > 10, `${drill}: ${plan.drills} drills`);
    assert.equal(plan.power, DATA.drills[drill].power * plan.drills + 18 * phase.length);
    if (phase.length || DATA.drills[drill].power) assert.equal(plan.ports.filter(p => p.kind === 'power').length, 1);
  }
  const opts = { drill: 'mechanical-drill', planet: 'serpulo', boost: true, merge: true };
  const bridged = check(map, P.plan(map, patch, opts, DATA), { item: 'copper', drill: 'mechanical-drill' });
  const titanium = check(map, P.plan(map, patch, { ...opts, belt: 'titanium-conveyor' }, DATA), { item: 'copper', drill: 'mechanical-drill' });
  const phased = check(map, P.plan(map, patch, { ...opts, belt: 'phase-conveyor' }, DATA), { item: 'copper', drill: 'mechanical-drill' });
  // Bridges only use plain conveyors; titanium adds exit belts; phase adds phase conveyors on top of bridges.
  assert.ok(![...blocksOf(bridged)].some(b => /titanium|phase/.test(b)));
  assert.ok(![...blocksOf(titanium)].some(b => /phase/.test(b)) && blocksOf(titanium).has('bridge-conveyor'));
  assert.ok(blocksOf(phased).has('phase-conveyor'));
  // Boosted mechanical drills outrun one bridge chain but not one phase collector.
  assert.ok(phased.beltRate === 30 && phased.delivered > bridged.delivered, `${phased.delivered} vs ${bridged.delivered}`);
  // A lane slow enough for bridges never gets phase conveyors.
  const slow = check(map, P.plan(map, patch, { ...opts, boost: false, merge: false, belt: 'phase-conveyor' }, DATA), { item: 'copper', drill: 'mechanical-drill' });
  assert.ok(slow.maxLane <= 11 && !blocksOf(slow).has('phase-conveyor') && !slow.power);
});

test('powered drills pack without node columns when large nodes can power them from the edges', () => {
  const map = makeMap(field(34, 30, (x, y) => (x > 3 && x < 30 && y > 3 && y < 26 ? 't' : '.')));
  // Slow the drills so lane capacity doesn't limit the packing test.
  const data = structuredClone(DATA);
  data.drills['laser-drill'].drillTime = 2500;
  for (const belt of ['bridge-conveyor', 'phase-conveyor']) {
    const plan = check(map, P.plan(map, P.findPatch(map, 10, 10), { drill: 'laser-drill', boost: true, planet: 'serpulo', belt }, data), { item: 'titanium', drill: 'laser-drill' });
    // Node columns fit 48 drills here; packed rows fit 53.
    assert.ok(plan.drills >= 53, `${belt}: ${plan.drills} drills`);
    assert.ok(plan.tiles.some(t => t.block === 'power-node-large'), `${belt}: no large nodes`);
  }
  // Without large nodes in the data, the planner still works with small ones.
  const small = { ...DATA, blocks: { ...DATA.blocks } };
  delete small.blocks['power-node-large'];
  const plan = check(map, P.plan(map, P.findPatch(map, 10, 10), { drill: 'laser-drill', planet: 'serpulo' }, small), { item: 'titanium', drill: 'laser-drill' });
  assert.ok(!plan.tiles.some(t => t.block === 'power-node-large'));
});

test('a target plans only as much of a big field as it needs, and says when the patch falls short', () => {
  const map = makeMap(field(80, 80, () => 's'));
  const patch = P.findPatch(map, 40, 40);
  const opts = { drill: 'mechanical-drill', planet: 'serpulo', belt: 'phase-conveyor', boost: true };
  const full = check(map, P.plan(map, patch, opts, DATA), { item: 'sand', drill: 'mechanical-drill' });
  const plan = check(map, P.plan(map, patch, { ...opts, target: 20 }, DATA), { item: 'sand', drill: 'mechanical-drill' });
  assert.equal(plan.target, 20);
  assert.ok(!plan.short && plan.delivered >= 20 - 1e-9, `${plan.delivered}/s`);
  assert.ok(plan.delivered < 22 && plan.drills < full.drills / 2 && plan.width * plan.height < full.width * full.height / 2,
    `${plan.drills} drills on ${plan.width}×${plan.height} for ${plan.delivered}/s; ${full.drills} on ${full.width}×${full.height} without a target`);
  // Out of reach: the whole patch, minus drills that would only back up full lanes.
  const short = check(map, P.plan(map, patch, { ...opts, belt: 'bridge-conveyor', merge: true, target: 1000 }, DATA), { item: 'sand', drill: 'mechanical-drill' });
  assert.ok(short.short && short.delivered <= 11 + 1e-9 && short.rate < 11 * 1.2, `${short.rate}/s mined for ${short.delivered}/s`);
  // No target: as much as fits.
  assert.equal(P.plan(map, patch, { ...opts, target: 0 }, DATA).drills, full.drills);
});

test('nearby patches of the same ore are planned together', () => {
  // Two copper patches with three empty tiles between them, and a third far away.
  const map = makeMap(field(40, 16, (x, y) => (y > 3 && y < 12 && ((x > 2 && x < 10) || (x > 12 && x < 20) || x > 33) ? 'c' : '.')));
  const patch = P.findPatch(map, 5, 6);
  assert.equal(patch.size, 2 * 7 * 8, 'joined across the gap, not with the far patch');
  assert.equal(P.findPatch(map, 5, 6, P.PATCH_RADIUS, 1).size, 7 * 8, 'join 1 keeps them apart');
  const plan = check(map, P.plan(map, patch, { drill: 'mechanical-drill', planet: 'serpulo' }, DATA), { item: 'copper', drill: 'mechanical-drill' });
  const xs = plan.tiles.filter(t => t.block === 'mechanical-drill').map(t => t.x + plan.origin[0]);
  assert.ok(Math.min(...xs) < 10 && Math.max(...xs) > 12, 'drills on both patches');
});

test('raising "Ore per drill" never frees better spots in a band', () => {
  // A row where a 2-ore spot at x 4 would block two 4-ore spots at x 3 and x 5 under first-fit packing.
  const rows = field(20, 12, (x, y) => (y >= 4 && y < 6 && x >= 3 && x < 7 ? 'c' : (y >= 4 && y < 6 && x === 7 ? 'c' : '.')));
  const map = makeMap(rows);
  const patch = P.findPatch(map, 4, 4);
  let prev = null;
  for (let minOre = 1; minOre <= 4; minOre++) {
    const plan = P.plan(map, patch, { drill: 'mechanical-drill', planet: 'serpulo', minOre }, DATA);
    if (plan.error) break;
    check(map, plan, { item: 'copper', drill: 'mechanical-drill', minOre });
    if (prev) assert.ok(plan.rate <= prev.rate + 1e-9, `min ${minOre}: ${plan.rate} > ${prev.rate}`);
    prev = plan;
  }
});

test('exits never land on walls', () => {
  // Copper right up to a wall border: an exit belt would push the exit into the wall.
  const map = makeMap(field(8, 9, (x, y) => (x === 0 || y === 0 || x === 7 || y === 8 ? '#' : x > 0 && x < 7 && y > 1 && y < 8 ? 'c' : '.')));
  for (const belt of ['bridge-conveyor', 'titanium-conveyor', 'phase-conveyor', 'conveyor']) for (const merge of [true, false]) {
    const plan = P.plan(map, P.findPatch(map, 3, 4), { drill: 'mechanical-drill', planet: 'serpulo', belt, merge }, DATA);
    if (plan.error) continue;
    for (const p of plan.ports) assert.ok(map.ok(p.x, p.y) && p.x >= 0 && p.y >= 0 && p.x < map.w && p.y < map.h, `${belt}: ${p.kind} port on a wall at ${p.x},${p.y}`);
  }
});

test('a spot that wiring rejects gives way to a nearby one with less ore', () => {
  // The 3-ore spot's lane would end in the wall; the 2-ore spot one tile west works.
  const map = makeMap(['.cc....', '.c.....', '...#...']);
  const plan = P.plan(map, P.findPatch(map, 1, 1), { drill: 'mechanical-drill', planet: 'serpulo', belt: 'conveyor', merge: false, side: 0, minOre: 2 }, DATA);
  check(map, plan, { item: 'copper', drill: 'mechanical-drill', minOre: 2 });
  assert.equal(plan.drills, 1);
});

test('water routers thread through the gaps on a cramped patch, from an inlet a conduit can reach', () => {
  // A copper pocket walled in on three sides, open to the south; a router lane per band would cost a row of drills.
  const rows = field(18, 18, (x, y) => (y >= 13 || x <= 2 || x >= 15 ? '#' : y >= 4 && x >= 4 && x <= 13 ? 'c' : '.'));
  const map = makeMap(rows);
  const opts = { drill: 'mechanical-drill', planet: 'serpulo', belt: 'bridge-conveyor', boost: true, minOre: 1 };
  const plan = check(map, P.plan(map, P.findPatch(map, 8, 8), opts, DATA), { item: 'copper', drill: 'mechanical-drill', minOre: 1 });
  const inlet = plan.ports.find(p => p.kind === 'liquid');
  assert.ok(inlet, 'no water inlet');
  // The inlet joins the open ground south of the pocket over buildable, empty tiles.
  const taken = new Set();
  for (const t of plan.tiles) { const o = (t.size - 1) >> 1; for (let x = t.x - o; x < t.x - o + t.size; x++) for (let y = t.y - o; y < t.y - o + t.size; y++) taken.add(`${plan.origin[0] + x},${plan.origin[1] + y}`); }
  const seen = new Set([`${inlet.x},${inlet.y}`]), q = [[inlet.x, inlet.y]];
  let out = false;
  for (let i = 0; i < q.length && !out; i++) for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
    const x = q[i][0] + dx, y = q[i][1] + dy, k = `${x},${y}`;
    if (x < 0 || y < 0 || x >= map.w || y >= map.h || seen.has(k) || !map.ok(x, y) || taken.has(k)) continue;
    if (y === 0) out = true;
    seen.add(k); q.push([x, y]);
  }
  assert.ok(out, `water inlet at ${inlet.x},${inlet.y} is walled in`);
  // Water pays here: more copper gets out than without it.
  const unboosted = P.plan(map, P.findPatch(map, 8, 8), { ...opts, boost: false }, DATA);
  assert.ok(plan.delivered > unboosted.delivered + 1, `${plan.delivered}/s boosted vs ${unboosted.delivered}/s without water`);
});
