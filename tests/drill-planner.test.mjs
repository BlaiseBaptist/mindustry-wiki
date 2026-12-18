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
    'bridge-conveyor': { req: { copper: 6, lead: 6 }, range: 4 }, conveyor: { req: { copper: 1 } }, 'titanium-conveyor': { req: { copper: 1, lead: 1, titanium: 1 } },
    'duct-bridge': { req: { beryllium: 15 }, range: 4 }, duct: { req: { beryllium: 1 } },
    'liquid-router': { req: { graphite: 4, metaglass: 2 } }, 'reinforced-liquid-router': { req: { graphite: 8, beryllium: 4 } },
    'power-node': { req: { copper: 1, lead: 3 }, laserRange: 6, maxNodes: 10 }, 'beam-node': { req: { beryllium: 8 }, range: 10 }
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
    const outs = near(t).filter(n => n.block === 'bridge-conveyor' ? !!n.config?.point : n.block === 'duct-bridge' || ['conveyor', 'titanium-conveyor', 'duct'].includes(n.block));
    assert.ok(outs.length, `drill at ${t.x},${t.y} has no output`);
    if (d.liquid) assert.ok(near(t).some(n => /liquid-router/.test(n.block)), `drill at ${t.x},${t.y} gets no ${d.liquid.res}`);
  }
  // Bridge links stay straight and in range, and end on a bridge.
  for (const t of plan.tiles) if (t.config?.point) {
    const [dx, dy] = t.config.point;
    assert.ok((dx === 0) !== (dy === 0) && Math.abs(dx + dy) <= 4, `bad bridge link ${dx},${dy}`);
    assert.equal(cells.get(key(t.x + dx, t.y + dy))?.block, 'bridge-conveyor');
  }
  // Power: every powered drill joins the grid at the marked inlet.
  if (d.power) {
    const port = plan.ports.find(p => p.kind === 'power');
    assert.ok(port, 'no power inlet');
    const graph = new Map(), edge = (a, b) => { for (const [p, q] of [[a, b], [b, a]]) { if (!graph.has(p)) graph.set(p, new Set()); graph.get(p).add(q); } };
    const nodes = plan.tiles.filter(t => /node/.test(t.block));
    for (const n of nodes) {
      for (const m of near(n)) if (m.block === drill || m.block === n.block) edge(n, m);
      if (n.block === 'power-node') {
        assert.ok(n.config.links.length <= 10);
        for (const [dx, dy] of n.config.links) {
          const m = cells.get(key(n.x + dx, n.y + dy));
          assert.ok(m, `node link to nothing at ${n.x + dx},${n.y + dy}`);
          // A node's config resets its links, so node-to-node links appear on both ends.
          if (m.block === 'power-node') assert.ok(m.config.links.some(([a, b]) => a === -dx && b === -dy), 'one-sided node link');
          edge(n, m);
        }
      } else for (const [dx, dy] of [[1, 0], [0, 1], [-1, 0], [0, -1]]) for (let i = 1; i <= 10; i++) {
        const m = cells.get(key(n.x + dx * i, n.y + dy * i));
        if (m && (m.block === drill || m.block === 'beam-node')) { edge(n, m); break; }
      }
    }
    const start = nodes.find(n => Math.abs(n.x - port.sx) + Math.abs(n.y - port.sy) === 1);
    assert.ok(start, 'power inlet is not beside a node');
    const seen = new Set([start]), q = [start];
    for (let i = 0; i < q.length; i++) for (const m of graph.get(q[i]) ?? []) if (!seen.has(m)) { seen.add(m); q.push(m); }
    for (const t of drills) assert.ok(seen.has(t), `drill at ${t.x},${t.y} is unpowered`);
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
  assert.ok(plan.drills >= 20, `${plan.drills} drills`);
  assert.equal(plan.unboosted, 0);
  assert.equal(plan.liquid.res, 'water');
  assert.ok(Math.abs(plan.liquid.rate - plan.drills * 4.8) < 1e-6);
  assert.equal(plan.power, plan.drills * 66);
  assert.ok(plan.tiles.some(t => t.block === 'liquid-router') && plan.ports.some(p => p.kind === 'liquid'));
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
