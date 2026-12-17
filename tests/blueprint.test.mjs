import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import vm from 'node:vm';

const module = { exports: {} };
vm.runInNewContext(readFileSync(new URL('../gen/blueprint.js', import.meta.url), 'utf8'), { module, TextEncoder });
const { plan, feed, layout, factory, tileCopies, encode, BUS_MAX, BUS_MAX_PHASE, PIPE_MAX_EXTERNAL } = module.exports;
const stage = (block, out, fields) => ({
  key: block, block, out, size: 2, count: 1, inputs: {}, itemOutputs: {},
  liquidInputs: {}, liquidOutputs: {}, liquidDirs: {}, craftSeconds: 1, liquidCapacity: 10,
  ...fields
});
const provider = pairs => new Map(pairs.flatMap(([s, ...outputs]) => outputs.map(k => [k, s.key])));
const at = (lay, [x, y]) => lay.tiles.find(t => t.x === x && t.y === y);

test('a single silicon smelter has three separate belt ports and no bus', () => {
  const s = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 }
  });
  const { lay, copies, phase } = factory(plan([s], { silicon: 1.5 }, provider([[s, 'silicon']])));
  assert.equal(copies, 1);
  assert.equal(phase, false);
  assert.deepEqual([lay.width, lay.height, lay.tiles.length], [4, 2, 5]);
  const { items, products, excess } = lay.ports;
  assert.equal(excess, null);
  assert.equal(products.silicon.medium, 'conveyor');
  assert.equal(products.silicon.rate, 1.5);
  assert.deepEqual([...Object.values(items).flat().map(p => p.rate)], [1.5, 3]);
  assert.equal(new Set([...Object.values(items).flat(), products.silicon].map(p => p.at.join())).size, 3);
  for (const p of [...Object.values(items).flat(), products.silicon]) {
    assert.equal(at(lay, p.at).block, 'conveyor');
    assert.equal(at(lay, p.at).config, null);
  }
});

test('a direct feed checks each belt separately and keeps the phase option for faster ports', () => {
  const s = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 4, sand: BUS_MAX }, itemOutputs: { silicon: 6 }
  });
  const p = () => plan([s], { silicon: 6 }, provider([[s, 'silicon']]));
  assert.ok(feed(p(), 1).load > BUS_MAX);
  let { lay, phase } = factory(p());
  assert.equal(phase, false);
  assert.equal(at(lay, lay.ports.items.coal[0].at).block, 'conveyor');
  assert.equal(at(lay, lay.ports.items.sand[0].at).block, 'titanium-conveyor');
  assert.equal(at(lay, lay.ports.products.silicon.at).block, 'titanium-conveyor');
  s.inputs.sand = BUS_MAX + .01;
  let copies;
  ({ lay, phase, copies } = factory(p()));
  // One copy needs a phase inlet; two smaller copies can take less room in total.
  assert.ok(phase || copies > 1);
  if (phase) assert.equal(at(lay, lay.ports.items.sand[0].at).block, 'phase-conveyor');
});

test('powered domes cover all boosted machines and have a shared inlet per fuel type', () => {
  const s = stage('silicon-smelter', 'silicon', {
    boost: 2.5, count: 2, inputs: { coal: 3.75, sand: 7.5 }, itemOutputs: { silicon: 3.75 }
  });
  const od = { block: 'overdrive-dome', size: 3, range: 25, mult: 2.5, fuel: { silicon: .2, 'phase-fabric': .2 } };
  const { lay, copies } = factory(plan([s], { silicon: 7.5 }, provider([[s, 'silicon']])), { overdrive: od });
  const { overdrive, items } = lay.ports;
  assert.equal(overdrive.at.length, 1);
  assert.equal(overdrive.targets.length * copies, 2);
  assert.equal(overdrive.mult, 2.5);
  const [x, y] = overdrive.at[0];
  assert.equal(at(lay, [x, y]).block, od.block);
  assert.ok(overdrive.targets.every(([a, b]) => Math.hypot(a + .5 - x, b + .5 - y) < od.range));
  assert.ok(lay.tiles.some(t => t.config?.links?.some(([a, b]) => t.x + a === x && t.y + b === y)));
  for (const [res, burn] of Object.entries(od.fuel)) {
    assert.equal(items[res].length, 1);
    assert.ok(items[res][0].rate >= burn);
    const port = at(lay, items[res][0].at);
    const [dx, dy] = [[1, 0], [0, 1], [-1, 0], [0, -1]][port.rot];
    assert.ok(Math.abs(port.x + dx - x) <= 1 && Math.abs(port.y + dy - y) <= 1);
  }
});

// Follow each fuel belt back from its projector to the tap gate on the product outlet.
const fuelLine = (lay, start) => {
  const dirs = [[1, 0], [0, 1], [-1, 0], [0, -1]];
  const tile = (x, y) => lay.tiles.find(t => t.size === 1 && t.x === x && t.y === y);
  const seen = [], queue = [start];
  while (queue.length) {
    const t = queue.shift();
    if (seen.includes(t)) continue;
    seen.push(t);
    if (t.block === 'underflow-gate') return seen;
    for (const [dx, dy] of dirs) {
      const q = tile(t.x + dx, t.y + dy);
      if (!q || seen.includes(q)) continue;
      const fed = q.block === 'conveyor' ? q.x + dirs[q.rot][0] === t.x && q.y + dirs[q.rot][1] === t.y
        : q.block === 'bridge-conveyor' ? !q.config?.point // an exit dumps to every side
        : /gate$/.test(q.block);
      if (fed) queue.push(q);
    }
    // A bridge exit is fed by its linked entrance, which needn't be adjacent.
    if (t.block === 'bridge-conveyor' && !t.config?.point) {
      const from = lay.tiles.find(b => b.block === 'bridge-conveyor' && b.config?.point && b.x + b.config.point[0] === t.x && b.y + b.config.point[1] === t.y);
      if (from) queue.push(from);
    }
  }
  return null;
};

test('a dome can burn silicon and phase fabric made by the factory itself', () => {
  const s = stage('silicon-smelter', 'silicon', {
    boost: 2.5, count: 2, inputs: { coal: 3.75, sand: 7.5 }, itemOutputs: { silicon: 3.75 }
  });
  const w = stage('phase-weaver', 'phase-fabric', {
    boost: 2.5, inputs: { thorium: 5, sand: 12.5 }, itemOutputs: { 'phase-fabric': 1.25 }
  });
  const fuel = { silicon: .2, 'phase-fabric': .2 };
  const od = { block: 'overdrive-dome', size: 3, range: 25, mult: 2.5, fuel, internal: fuel };
  const { lay } = factory(plan([s, w], { silicon: 7.5, 'phase-fabric': 0 },
    provider([[s, 'silicon'], [w, 'phase-fabric']])), { overdrive: od });
  const { overdrive, items, products } = lay.ports;
  assert.equal([...overdrive.internal].sort().join(), 'phase-fabric,silicon');
  for (const res of Object.keys(fuel)) assert.equal(items[res], undefined);
  assert.equal(products['phase-fabric'].spare, true);
  assert.equal(products['phase-fabric'].rate, 0);
  assert.ok(products['phase-fabric'].surplus > 0);
  assert.equal(products.silicon.atLeast, true);
  assert.ok(!products.silicon.spare);
  // Each fuel belt leads back to an underflow tap right next to its OUT belt.
  const lines = overdrive.feeds.flat().map(p => fuelLine(lay, at(lay, p)));
  assert.ok(lines.every(Boolean));
  for (const res of Object.keys(fuel)) {
    const out = at(lay, products[res].at);
    assert.ok(lines.some(l => Math.abs(l.at(-1).x - out.x) + Math.abs(l.at(-1).y - out.y) === 1));
  }
});

test('one fuel line chains through several projectors with overflow gates', () => {
  const crafters = Array.from({ length: 4 }, (_, i) => stage(`c${i}`, `x${i}`, {
    size: 3, boost: 2.25, inputs: { [i ? `x${i - 1}` : 'sand']: 1 }, itemOutputs: { [`x${i}`]: 1 }
  }));
  const w = stage('phase-weaver', 'phase-fabric', {
    boost: 2.25, inputs: { thorium: 5, sand: 12.5 }, itemOutputs: { 'phase-fabric': 1.25 }
  });
  const od = { block: 'overdrive-projector', size: 2, range: 6, mult: 2.25,
    fuel: { 'phase-fabric': .15 }, internal: { 'phase-fabric': .15 } };
  const r = factory(plan([...crafters, w], { x3: 1, 'phase-fabric': 0 },
    provider([...crafters.map((c, i) => [c, `x${i}`]), [w, 'phase-fabric']])), { overdrive: od });
  assert.equal(r.why, undefined);
  const { overdrive, items } = r.lay.ports;
  assert.ok(overdrive.at.length > 1);
  assert.equal(items['phase-fabric'], undefined);
  const feeds = overdrive.feeds.flat().map(p => at(r.lay, p));
  assert.equal(feeds.filter(t => t.block === 'overflow-gate').length, overdrive.at.length - 1);
  assert.equal(feeds.filter(t => t.block === 'conveyor').length, 1);
});

test('tiled copies share their inputs, phase projector and power grid', () => {
  const s = stage('silicon-smelter', 'silicon', {
    boost: 2.25, inputs: { coal: 3.375, sand: 6.75 }, itemOutputs: { silicon: 3.375 }
  });
  const od = { block: 'overdrive-projector', size: 2, range: 12.5, mult: 2.25, fuel: { 'phase-fabric': .15 } };
  const { lay } = factory(plan([s], { silicon: 3.375 }, provider([[s, 'silicon']])), { overdrive: od });
  for (const copies of [2, 3, 4]) {
    const tiled = tileCopies(lay, copies);
    assert.ok(tiled, `missing ${copies}-copy tiling`);
    assert.equal(tiled.ports.overdrive.at.length, 1);
    assert.equal(tiled.ports.overdrive.targets.length, copies);
    assert.equal(tiled.ports.items['phase-fabric'].length, 1);
    assert.equal(tiled.ports.products.silicon.rate, copies * 3.375);
    const tiles = new Set();
    for (const t of tiled.tiles) {
      const off = Math.floor((t.size - 1) / 2);
      for (let x = t.x - off; x < t.x - off + t.size; x++) for (let y = t.y - off; y < t.y - off + t.size; y++) {
        const k = `${x},${y}`;
        assert.ok(!tiles.has(k));
        tiles.add(k);
      }
    }
    for (const [res, rate] of [['coal', 3.375], ['sand', 6.75]]) {
      const [p] = tiled.ports.items[res];
      assert.equal(tiled.ports.items[res].length, 1);
      assert.equal(p.rate, copies * rate);
      assert.match(at(tiled, p.at).block, /^(router|distributor)$/);
    }
    const nodes = new Set();
    const visit = p => {
      const t = at(tiled, p);
      if (t.block !== 'power-node' || nodes.has(t)) return;
      nodes.add(t);
      for (const [dx, dy] of t.config.links) visit([t.x + dx, t.y + dy]);
    };
    visit(tiled.ports.node);
    assert.equal(nodes.size, tiled.tiles.filter(t => t.block === 'power-node').length);
  }
});

test('a tiled item feed over 30/s uses a full inlet and just one remainder', () => {
  const s = stage('silicon-smelter', 'silicon', {
    inputs: { sand: 10.5, coal: 3.5 }, itemOutputs: { silicon: 3.5 }
  });
  const { lay } = factory(plan([s], { silicon: 3.5 }, provider([[s, s.out]])));
  const tiled = tileCopies(lay, 3);
  assert.ok(tiled);
  assert.deepEqual([...tiled.ports.items.sand.map(p => p.rate)], [30, 1.5]);
  assert.deepEqual([...tiled.ports.items.coal.map(p => p.rate)], [10.5]);
  const sandStarts = tiled.ports.items.sand.map(p => at(tiled, p.at));
  assert.equal(sandStarts[0].block, 'distributor');
  const prev = [[-1, 0], [0, -1], [1, 0], [0, 1]][sandStarts[1].rot];
  assert.notEqual(at(tiled, [sandStarts[1].x + prev[0], sandStarts[1].y + prev[1]])?.block, 'distributor');
  assert.equal(tiled.ports.products.silicon.rate, 10.5);
});

test('separate item inlets link inward; a multi-output last stage filters OUT', () => {
  const s = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5, graphite: 1 }
  });
  const f = feed(plan([s], { silicon: 1.5 }, provider([[s, 'silicon']])), 1);
  const bp = layout(f.stages, f);
  const { items, products, byproducts } = bp.ports;
  assert.equal(items.coal[0].rate, 1.5);
  assert.equal(items.sand[0].rate, 3);
  assert.notDeepEqual(items.coal[0].at, items.sand[0].at);
  for (const { at: [x, y] } of Object.values(items).flat()) {
    assert.ok(bp.tiles.find(t => t.x === x && t.y === y)?.config?.point);
    assert.ok(!bp.tiles.some(t => t.config?.point && t.x + t.config.point[0] === x && t.y + t.config.point[1] === y));
  }
  assert.ok(bp.tiles.some(t => t.block === 'sorter' && t.config.item === 'silicon'));
  assert.equal(byproducts[0].resources.join(), 'graphite');
  assert.notDeepEqual(products.silicon.at, byproducts[0].at);
});

test('size one set of crafters to satisfy three simultaneous outputs', () => {
  const s = stage('separator', 'copper', {
    liquidInputs: { slag: 4 }, itemOutputs: { copper: 5/7, lead: 3/7, titanium: 2/7 }
  });
  const p = stage('surge-smelter', 'surge-alloy', {
    size: 3, inputs: { copper: 2.4, lead: 3.2, titanium: 1.6, silicon: 2.4 }, itemOutputs: { 'surge-alloy': 0.8 }
  });
  const order = plan([p, s], { [p.out]: 0.8 }, provider([[s, 'copper', 'lead', 'titanium'], [p, p.out]]));
  const f = feed(order, 1);
  assert.equal(f.stages[0].block, 'separator');
  assert.equal(f.stages[0].count, 8); // lead controls the count
  assert.equal(f.raw.silicon, 2.4);
  assert.ok(!Object.hasOwn(f.raw, 'titanium'));
});

test('a material-balanced item loop has a return and a starter amount', () => {
  const a = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 1.5, graphite: 1.5 }, itemOutputs: { silicon: 3 }
  });
  const b = stage('graphite-press', 'graphite', {
    inputs: { silicon: 4/3 }, itemOutputs: { graphite: 4/3 }, craftSeconds: 1.5
  });
  const p = stage('pyratite-mixer', 'pyratite', {
    inputs: { silicon: .75, coal: .75, lead: 1.5 }, itemOutputs: { pyratite: .75 }
  });
  const providers = provider([[a, a.out], [b, b.out], [p, p.out]]);
  const order = plan([p, a, b], { [p.out]: .75 }, providers);
  const f = feed(order, 1);
  const bp = layout(f.stages, f);
  assert.equal(f.stages.find(s => s.block === a.block).returnItems, true);
  assert.equal(bp.ports.seeds[0].res, 'silicon');
  assert.equal(bp.ports.seeds[0].amount, 2);
  assert.ok(!Object.hasOwn(bp.ports.items, 'silicon'));
  a.itemOutputs.silicon = .1;
  assert.match(feed(plan([p, a, b], { [p.out]: .75 }, providers), 1).why, /cannot sustain/);
});

test('two external liquids enter independently and feed both crafters', () => {
  const s = stage('cryofluid-mixer', 'cryofluid', {
    inputs: { titanium: .5 }, liquidInputs: { water: 12, oil: 6 },
    liquidOutputs: { cryofluid: 12 }
  });
  const f = feed(plan([s], { [s.out]: 24 }, provider([[s, s.out]])), 1);
  const bp = layout(f.stages, f);
  assert.equal(f.stages[0].count, 2);
  assert.equal(bp.ports.liquids.water[0].rate, 24);
  assert.equal(bp.ports.liquids.oil[0].rate, 12);
  assert.notDeepEqual(bp.ports.liquids.water[0].at, bp.ports.liquids.oil[0].at);
});

test('a dedicated maker supplies only the shortfall after upstream byproduct reuse', () => {
  const a = stage('disassembler', 'thorium', {
    size: 3, count: 2, inputs: { scrap: 4 }, liquidInputs: { slag: 7.2 },
    itemOutputs: { thorium: .8, sand: 1.6, graphite: .8 }
  });
  const b = stage('pulverizer', 'sand', {
    size: 1, count: .8 / 1.5, inputs: { scrap: 1.5 }, itemOutputs: { sand: 1.5 }
  });
  const p = stage('phase-weaver', 'phase-fabric', {
    size: 2, count: .8, inputs: { thorium: 2, sand: 5 }, itemOutputs: { 'phase-fabric': .5 }
  });
  const f = feed(plan([p, a, b], { [p.out]: .4 }, provider([[a, a.out], [b, b.out], [p, p.out]]), new Set(['sand'])), 1);
  assert.equal(f.stages.find(s => s.block === b.block).count, 1);
  assert.ok(!f.stages.find(s => s.block === a.block).sortOutput);
});

test('a regular-bridge terminal collection doubles as its outlet', () => {
  const si = stage('silicon-smelter', 'silicon', {
    count: 1.6, inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 }
  });
  const surge = stage('surge-smelter', 'surge-alloy', {
    size: 3, inputs: { silicon: 2.4, copper: 2.4, lead: 3.2, titanium: 1.6 },
    itemOutputs: { 'surge-alloy': .8 }
  });
  const p = plan([si, surge], { 'surge-alloy': .8 }, provider([[si, si.out], [surge, surge.out]]));
  // The factory may pick a smaller layout; check the bus layout directly.
  const best = factory(p);
  assert.equal(best.copies, 1);
  const fed = feed(p, 1);
  const lay = layout(fed.stages, fed);
  assert.ok(best.lay.width * best.lay.height <= lay.width * lay.height);
  assert.ok(lay.tiles.length <= 31);
  const out = at(lay, lay.ports.products['surge-alloy'].at);
  const pickup = lay.tiles.find(t => t.block === 'bridge-conveyor' && t.y === out.y && t.config?.point &&
    t.x + t.config.point[0] === out.x && t.config.point[1] === 0);
  const crafter = lay.tiles.find(t => t.block === surge.block);
  assert.ok(pickup && pickup.y === crafter.y + 2 && Math.abs(pickup.x - crafter.x) <= 1);
  assert.equal(out.config, null);
});

test('a directional liquid byproduct has a different exit from the product', () => {
  const s = stage('electrolyzer', 'hydrogen', {
    size: 3, liquidInputs: { water: 10 }, liquidOutputs: { hydrogen: 6, ozone: 4 },
    liquidDirs: { hydrogen: 3, ozone: 1 }
  });
  const f = feed(plan([s], { [s.out]: 6 }, provider([[s, s.out]])), 1);
  const bp = layout(f.stages, f);
  assert.equal(bp.ports.byproducts[0].resources.join(), 'ozone');
  assert.equal(bp.ports.byproducts[0].liquid, true);
  assert.notDeepEqual(bp.ports.byproducts[0].at, bp.ports.products.hydrogen.at);
});

test('a shared product feeds the downstream crafter before either pure outlet', () => {
  const si = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 }
  });
  const surge = stage('surge-smelter', 'surge-alloy', {
    size: 3, inputs: { silicon: 2.4, copper: 2.4, lead: 3.2, titanium: 1.6 }, itemOutputs: { 'surge-alloy': .8 }
  });
  const target = { silicon: 2, 'surge-alloy': 1 };
  const f = feed(plan([surge, si], target, provider([[si, si.out], [surge, surge.out]])), 2);
  assert.deepEqual([...f.stages.map(s => s.block)], [si.block, surge.block]);
  assert.equal(f.stages[0].count, 2);
  assert.equal(f.raw.coal, 2.5);
  assert.ok(!Object.hasOwn(f.raw, 'silicon'));
  const { tiles, ports } = layout(f.stages, f);
  const cutters = tiles.filter(t => t.block === 'sorter');
  assert.deepEqual([...cutters.map(t => t.config.item)], ['silicon', 'surge-alloy']);
  assert.equal(ports.products.silicon.rate, 1);
  assert.equal(ports.products['surge-alloy'].rate, .5);
  assert.equal(new Set([...Object.values(ports.products).map(p => p.at.join()), ports.excess.join()]).size, 3);
});

test('joining raw inputs on their first row gives two surge factories instead of three', () => {
  const si = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 }
  });
  const surge = stage('surge-smelter', 'surge-alloy', {
    size: 3, count: 5, inputs: { silicon: 2.4, copper: 2.4, lead: 3.2, titanium: 1.6 },
    itemOutputs: { 'surge-alloy': .8 }
  });
  const p = plan([surge, { ...si, count: 8 }], { 'surge-alloy': 4 },
    provider([[si, si.out], [surge, surge.out]]));
  assert.ok(feed(p, 1).stagedLoad > BUS_MAX_PHASE);
  assert.ok(feed(p, 2).load > BUS_MAX_PHASE);
  const { lay, copies, fed } = factory(p);
  assert.equal(copies, 2);
  assert.ok(fed.stagedLoad <= BUS_MAX_PHASE);
  assert.equal(lay.ports.products['surge-alloy'].rate, 2);
  assert.equal(lay.ports.items.sand[0].from, 'west');
  assert.equal(lay.ports.items.copper[0].from, 'east');
  assert.equal(lay.ports.items.copper[0].rate, 6);
  assert.equal(at(lay, lay.ports.items.sand[0].at).block, 'phase-conveyor');
  assert.equal(at(lay, lay.ports.items.copper[0].at).block, 'titanium-conveyor');
  for (const { at: [x, y] } of Object.values(lay.ports.items).flat()) {
    const t = at(lay, [x, y]);
    assert.ok(t.config?.point || ['conveyor', 'titanium-conveyor'].includes(t.block));
    assert.ok(!lay.tiles.some(t => t.config?.point && t.x + t.config.point[0] === x && t.y + t.config.point[1] === y));
  }
});

test('an earlier rounded consumer keeps its full shared-item budget unless metered', () => {
  const si = stage('silicon-smelter', 'silicon', {
    count: .25, inputs: { sand: 3 }, itemOutputs: { silicon: 1 }
  });
  const surge = stage('surge-smelter', 'surge-alloy', {
    count: .25, inputs: { silicon: 1, sand: 2 }, itemOutputs: { 'surge-alloy': 1 }
  });
  const p = () => plan([surge, si], { 'surge-alloy': .25 }, provider([[si, si.out], [surge, surge.out]]));
  assert.equal(feed(p(), 1).raw.sand, 3.5);
  si.liquidInputs.oil = 8;
  const paced = feed(p(), 1);
  assert.equal(paced.liquids.oil, 2);
  assert.equal(paced.raw.sand, 1.25);
});

test('three products share raw inlets without rounding up a paced consumer', () => {
  const si = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 }
  });
  const graphite = stage('graphite-press', 'graphite', {
    inputs: { coal: 4/3 }, itemOutputs: { graphite: 2/3 }
  });
  const glass = stage('kiln', 'metaglass', { inputs: { sand: 2, lead: 2 }, itemOutputs: { metaglass: 2 } });
  const f = feed(plan([si, graphite, glass], { silicon: 2, graphite: 2, metaglass: 2 },
    provider([[si, si.out], [graphite, graphite.out], [glass, glass.out]])), 1);
  assert.equal(f.stages[0].block, 'kiln'); // lead paces the kiln; remaining sand paces silicon
  assert.equal(f.raw.sand, 6);
  assert.equal(f.raw.coal, 6);
  assert.equal(Object.keys(layout(f.stages, f).ports.products).length, 3);
});

test('two products from one directional liquid producer have independent outlets', () => {
  const s = stage('electrolyzer', 'hydrogen', {
    size: 3, liquidInputs: { water: 10 }, liquidOutputs: { hydrogen: 6, ozone: 4 },
    liquidDirs: { hydrogen: 3, ozone: 1 }
  });
  const f = feed(plan([s], { hydrogen: 6, ozone: 4 }, provider([[s, 'hydrogen', 'ozone']])), 1);
  const { ports, tiles } = layout(f.stages, f);
  assert.equal(tiles.filter(t => t.block === s.block).length, 1);
  assert.equal(ports.products.hydrogen.rate, 6);
  assert.equal(ports.products.ozone.rate, 4);
  assert.notDeepEqual(ports.products.hydrogen.at, ports.products.ozone.at);
  assert.equal(ports.byproducts.length, 0);
});

test('a cooled unit lane scales every tier, encodes the unit plan, and shares item production', async () => {
  const s = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 1, sand: 2 }, itemOutputs: { silicon: 1 }
  });
  const u = stage('ground-factory', 'dagger', {
    unit: true, unitConfig: 'dagger', unitRate: .1, size: 3, inputs: { silicon: 1, lead: 1 }
  });
  const m = stage('multiplicative-reconstructor', 'fortress', {
    unit: true, unitInput: 'dagger', unitRate: .05, size: 5, inputs: { silicon: 2, graphite: 1 },
    liquidInputs: { cryofluid: 60 }
  });
  const p = plan([s, u, m], { fortress: .06, silicon: 2 }, provider([[s, s.out], [u, u.out], [m, m.out]]));
  assert.equal(feed(p, 1).unitFits, false);
  const f = feed(p, 3);
  assert.equal(f.unitFits, true);
  assert.ok(Math.abs(f.raw.lead - .2) < 1e-9);
  assert.ok(Math.abs(f.raw.graphite - .4) < 1e-9);
  assert.ok(Math.abs(f.liquids.cryofluid - 24) < 1e-9);
  const bp = layout(f.stages, f);
  const a = bp.tiles.find(t => t.block === u.block), b = bp.tiles.find(t => t.block === m.block);
  assert.equal(a.config.unit, 'dagger');
  assert.equal(b.config, null);
  assert.equal(a.rot, b.rot);
  assert.equal(b.x - a.x, (a.rot === 0 ? 1 : -1) * (a.size + b.size) / 2);
  assert.ok(Math.abs(b.y - a.y) <= (b.size - 1) / 2);
  assert.equal(bp.ports.products.fortress.kind, 'unit');
  assert.equal(bp.ports.products.fortress.rate, .02);
  assert.equal(bp.ports.products.silicon.kind, 'item');

  const bytes = await encode(bp, { name: 'Test', description: '' }, { dagger: 19, silicon: 4 }, x => x);
  // First matching TypeIO content tag must use the UnitType ordinal and ID.
  assert.ok(Buffer.from(bytes).includes(Buffer.from([5, 6, 0, 19, a.rot])));
});

test('an upgrade cannot be wired if its unit arrives from outside', () => {
  const m = stage('additive-reconstructor', 'mace', {
    unit: true, unitInput: 'dagger', unitRate: .1, inputs: { silicon: 4, graphite: 4 }
  });
  assert.match(plan([m], { mace: .05 }, provider([[m, m.out]])).why, /no in-factory unit factory/);
});

test('two requested tiers make distinct payload lanes but share crafters', () => {
  const s = stage('silicon-smelter', 'silicon', { inputs: { coal: 1, sand: 2 }, itemOutputs: { silicon: 1 } });
  const u = stage('ground-factory', 'dagger', {
    unit: true, unitConfig: 'dagger', unitRate: .1, size: 3, inputs: { silicon: 1, lead: 1 }
  });
  const m = stage('additive-reconstructor', 'mace', {
    unit: true, unitInput: 'dagger', unitRate: .1, size: 3, inputs: { silicon: 2, graphite: 1 }
  });
  const f = feed(plan([s, u, m], { dagger: .025, mace: .025 }, provider([[s, s.out], [u, u.out], [m, m.out]])), 1);
  const { ports, tiles } = layout(f.stages, f);
  assert.deepEqual([...f.stages.filter(s => s.lane).map(s => s.out)], ['mace', 'dagger']);
  assert.equal(tiles.filter(t => t.block === u.block).length, 2);
  assert.equal(tiles.filter(t => t.block === s.block).length, 1);
  assert.notDeepEqual(ports.products.dagger.at, ports.products.mace.at);
});

test('an unmetered priority unit lane cannot take the next lane’s titanium budget', () => {
  const glass = stage('kiln', 'metaglass', {
    count: .5, inputs: { sand: 2, lead: 2 }, itemOutputs: { metaglass: 2 }
  });
  const silicon = stage('silicon-smelter', 'silicon', {
    inputs: { sand: 2, coal: 1 }, itemOutputs: { silicon: 1 }
  });
  const quasar = stage('ground-factory', 'quasar', {
    size: 3, unit: true, unitConfig: 'quasar', unitRate: 1/30, inputs: { titanium: 2, lead: 1, silicon: 1 }
  });
  const zenith = stage('air-factory', 'zenith', {
    size: 3, unit: true, unitConfig: 'zenith', unitRate: 1/30, inputs: { titanium: 2, silicon: 1 }
  });
  const stages = [glass, silicon, quasar, zenith];
  const p = plan(stages, { zenith: 1/60, quasar: 1/60, metaglass: 1 }, provider(stages.map(s => [s, s.out])));
  const f = feed(p, 1);
  assert.deepEqual([...f.stages.filter(s => s.lane).map(s => s.out)], ['quasar', 'zenith']);
  assert.equal(f.raw.titanium, 3); // 2/s for Quasar at full speed, 1/s for Zenith
  assert.equal(f.products.quasar.atLeast, true);
  assert.equal(f.products.zenith.atLeast, true);
});

test('nominal factory and reconstructor rates leave no time for payload movement', () => {
  const u = stage('ground-factory', 'dagger', {
    size: 3, unit: true, unitConfig: 'dagger', unitRate: 4/60, inputs: { lead: 10 * 4/60 }
  });
  const m = stage('multiplicative-reconstructor', 'fortress', {
    size: 5, unit: true, unitInput: 'dagger', unitRate: 2/60, inputs: { titanium: 80 * 2/60 }
  });
  const stages = [u, m], primary = provider([[u, u.out], [m, m.out]]);
  for (const [res, nominal, below] of [['dagger', 4, 3.9], ['fortress', 2, 1.93]]) {
    assert.equal(factory(plan(stages, { [res]: nominal/60 }, primary)).copies, 2);
    assert.equal(factory(plan(stages, { [res]: below/60 }, primary)).copies, 1);
  }
});

test('the Flare lane gets first refusal on silicon before the pure silicon outlet', () => {
  const silicon = stage('silicon-smelter', 'silicon', {
    count: 7/6, inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 }
  });
  const air = stage('air-factory', 'flare', {
    size: 3, unit: true, unitConfig: 'flare', unitRate: 4/60, inputs: { silicon: 1 }
  });
  const { fed, lay, copies } = factory(plan([silicon, air], { flare: 3/60, silicon: 1 },
    provider([[silicon, silicon.out], [air, air.out]])));
  assert.equal(copies, 1);
  assert.equal(fed.raw.coal, 2); // 1/s for export + 1/s for the air factory
  assert.equal(lay.ports.products.silicon.rate, 1);
  assert.equal(lay.ports.products.flare.atLeast, true);
  assert.ok(lay.tiles.some(t => t.block === 'sorter' && t.config.item === 'silicon'));
});

test('a liquid exported as well as consumed has two separately sized producer groups', () => {
  const press = stage('spore-press', 'oil', {
    count: 20/18, inputs: { 'spore-pod': 3 }, liquidOutputs: { oil: 18 }
  });
  const compressor = stage('plastanium-compressor', 'plastanium', {
    inputs: { titanium: 2 }, liquidInputs: { oil: 15 }, itemOutputs: { plastanium: 1 }
  });
  const { fed, lay } = factory(plan([press, compressor], { oil: 5, plastanium: 1 },
    provider([[press, press.out], [compressor, compressor.out]])));
  assert.deepEqual([...fed.stages.filter(s => s.block === press.block).map(s => s.run)], [15/18, 5/18]);
  assert.ok(Math.abs(fed.raw['spore-pod'] - 20/6) < 1e-9);
  assert.equal(fed.liquidRates.oil, 18); // no conduit carries both groups
  assert.equal(lay.ports.products.oil.rate, 5);
  assert.equal(lay.ports.products.plastanium.rate, 1);
  assert.equal(lay.tiles.filter(t => t.block === press.block).length, 2);
  assert.ok(!lay.ports.liquids.oil);
});

test('dual gas production can export and consume hydrogen without sharing the water feed', () => {
  const el = stage('electrolyzer', 'hydrogen', {
    size: 3, count: 1.5, liquidInputs: { water: 10 }, liquidOutputs: { hydrogen: 6, ozone: 4 }, liquidDirs: { hydrogen: 3, ozone: 1 }
  });
  const tank = stage('tank-fabricator', 'stell', {
    size: 3, unit: true, unitConfig: 'stell', unitRate: .1, inputs: { beryllium: 1 }
  });
  const ref = stage('tank-refabricator', 'locus', {
    size: 3, unit: true, unitInput: 'stell', unitRate: .05, inputs: { tungsten: 1 }, liquidInputs: { hydrogen: 3 }
  });
  const p = plan([el, tank, ref], { hydrogen: 6, locus: .02 }, provider([[el, el.out, 'ozone'], [tank, tank.out], [ref, ref.out]]));
  const { lay } = factory(p, { erekir: true });
  assert.equal(lay.ports.products.hydrogen.rate, 6);
  assert.equal(lay.ports.liquids.water.length, 2);
  assert.ok(!lay.ports.liquids.hydrogen);
  assert.ok(lay.ports.byproducts.some(p => p.liquid && p.resources.includes('ozone')));
});

test('minimum-rate labels distinguish rounded priority products from metered ones', () => {
  const si = stage('silicon-smelter', 'silicon', {
    count: 2/3, inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 }
  });
  const glass = stage('kiln', 'metaglass', { count: .5, inputs: { sand: 2, lead: 2 }, itemOutputs: { metaglass: 2 } });
  const pyra = stage('pyratite-mixer', 'pyratite', {
    count: 4/3, inputs: { coal: .75, lead: 1.5, sand: 1.5 }, itemOutputs: { pyratite: .75 }
  });
  const stages = [si, glass, pyra], primary = provider(stages.map(s => [s, s.out]));
  const { lay } = factory(plan(stages, { silicon: 1, metaglass: 1, pyratite: 1 }, primary));
  assert.equal(lay.ports.products.silicon.atLeast, true);
  assert.equal(lay.ports.products.metaglass.atLeast, true);
  const metered = factory(plan([si], { silicon: 1 }, primary));
  assert.equal(metered.lay.ports.products.silicon.atLeast, false);
});

test('a single Erekir furnace uses separate armored inlets and one unconfigured beam node', () => {
  const si = stage('silicon-arc-furnace', 'silicon', {
    size: 3, count: 3 / 4.8, inputs: { graphite: 1.2, sand: 4.8 }, itemOutputs: { silicon: 4.8 }
  });
  const p = plan([si], { silicon: 3 }, provider([[si, si.out]]));
  const { lay, copies, phase } = factory(p, { erekir: true });
  assert.equal(copies, 1);
  assert.equal(phase, false);
  const { tiles, ports } = lay;
  const allowed = new Set([si.block, 'duct', 'armored-duct', 'beam-node']);
  assert.ok(tiles.every(t => allowed.has(t.block) && t.config === null));
  assert.deepEqual([lay.width, lay.height, tiles.length], [5, 3, 5]);
  assert.equal(ports.planet, 'erekir');
  const at = ([x, y]) => tiles.find(t => t.x === x && t.y === y);
  assert.equal(at(ports.node).block, 'beam-node');
  assert.ok(!at(ports.powerFeed));
  assert.equal(ports.items.graphite[0].rate, .75);
  assert.equal(ports.items.sand[0].rate, 3);
  assert.notDeepEqual(ports.items.graphite[0].at, ports.items.sand[0].at);
  for (const input of Object.values(ports.items).flat()) assert.equal(at(input.at).block, 'armored-duct');
  const crafter = tiles.find(t => t.block === si.block);
  for (const p of Object.values(ports.items).flat()) {
    const feeder = at(p.at);
    assert.equal(feeder.rot, 0);
    assert.equal(feeder.x + 2, crafter.x); // inlet touches the 3x3 crafter
  }
  assert.equal(at(ports.products.silicon.at).block, 'duct');
  assert.equal(ports.excess, null);
});

test('Erekir furnaces share one duct inlet per item, including in tiled exports', () => {
  for (const wanted of [9.6, 14]) {
    const si = stage('silicon-arc-furnace', 'silicon', {
      size: 3, count: wanted / 4.8, inputs: { graphite: 1.2, sand: 4.8 }, itemOutputs: { silicon: 4.8 }
    });
    const p = plan([si], { silicon: wanted }, provider([[si, si.out]]));
    const { copies, lay } = factory(p, { erekir: true });
    const combined = copies === 1 ? lay : tileCopies(lay, copies);
    assert.ok(combined, `could not combine ${copies} copies at ${wanted}/s`);
    assert.equal(combined.ports.planet, 'erekir');
    assert.equal(combined.ports.items.sand.length, 1);
    assert.equal(combined.ports.items.graphite.length, 1);
    assert.ok(Math.abs(combined.ports.items.sand[0].rate - wanted) < 1e-9);
    assert.ok(Math.abs(combined.ports.products.silicon.rate - wanted) < 1e-9);
    assert.ok(combined.tiles.every(t => t.block !== 'phase-conveyor' && t.block !== 'router'));
  }
});

test('extra external pipes feed separate groups only above the inlet budget', () => {
  const make = n => {
    const s = stage('cultivator', 'spore-pod', { count: n, liquidInputs: { water: 18 }, itemOutputs: { 'spore-pod': .1 } });
    return factory(plan([s], { [s.out]: n * .1 }, provider([[s, s.out]])));
  };
  assert.equal(PIPE_MAX_EXTERNAL, 600);
  assert.equal(make(33).lay.ports.liquids.water.length, 1);
  const { copies, lay } = make(36);
  assert.equal(copies, 1);
  const water = lay.ports.liquids.water;
  assert.deepEqual([...water.map(p => p.rate)], [594, 54]);
  assert.notDeepEqual(water[0].at, water[1].at);
});

test('a machine that drinks more than one pipe carries gets several separate inlets', () => {
  const s = stage('big-mixer', 'cryofluid', {
    size: 3, liquidInputs: { water: 1500 }, liquidOutputs: { cryofluid: 1 }, liquidCapacity: 3000
  });
  const { copies, lay } = factory(plan([s], { cryofluid: 1 }, provider([[s, s.out]])));
  assert.equal(copies, 1);
  const water = lay.ports.liquids.water;
  assert.deepEqual([...water.map(p => p.rate)], [500, 500, 500]);
  assert.equal(new Set(water.map(p => p.at.join())).size, 3);
  // Each inlet is its own pipe network: the routes never join before the machine.
  const pipes = new Map(lay.tiles.filter(t => /conduit|liquid-router/.test(t.block)).map(t => [`${t.x},${t.y}`, t]));
  const network = ([x, y]) => {
    const seen = new Set(), todo = [`${x},${y}`];
    while (todo.length) {
      const k = todo.pop();
      if (seen.has(k) || !pipes.has(k)) continue;
      seen.add(k);
      const t = pipes.get(k);
      for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) todo.push(`${t.x + dx},${t.y + dy}`);
    }
    return seen;
  };
  const nets = water.map(p => network(p.at));
  assert.ok(nets.every(n => n.size > 0));
  for (let i = 0; i < nets.length; i++) for (let j = i + 1; j < nets.length; j++) {
    assert.ok([...nets[i]].every(k => !nets[j].has(k)), `inlets ${i} and ${j} share a pipe network`);
  }
});

test('a shared raw item uses one inlet even when that needs a phase bus', () => {
  const mixer = stage('pyratite-mixer', 'pyratite', {
    count: 1, inputs: { coal: .75, lead: 1.5, sand: 1.5 }, itemOutputs: { pyratite: .75 }
  });
  const crucible = stage('silicon-crucible', 'silicon', {
    size: 3, count: 1.125, inputs: { coal: 8/3, sand: 4, pyratite: 2/3 }, itemOutputs: { silicon: 16/3 }
  });
  const p = plan([mixer, crucible], { silicon: 6 }, provider([[mixer, mixer.out], [crucible, crucible.out]]));
  const { lay, fed, phase } = factory(p);
  assert.ok(fed.stagedLoad > 10);
  assert.equal(phase, true);
  assert.equal(lay.ports.items.lead.length, 1);
  assert.equal(lay.ports.items.sand.length, 1);
  assert.equal(lay.ports.items.sand.reduce((r, p) => r + p.rate, 0), 6);
});

test('Erekir independent item and liquid products use direct outlets', () => {
  const si = stage('silicon-arc-furnace', 'silicon', {
    size: 3, count: 3 / 4.8, inputs: { graphite: 1.2, sand: 4.8 }, itemOutputs: { silicon: 4.8 }
  });
  const el = stage('electrolyzer', 'hydrogen', {
    size: 3, liquidInputs: { water: 10 }, liquidOutputs: { hydrogen: 6, ozone: 4 }, liquidDirs: { hydrogen: 3, ozone: 1 }
  });
  const p = plan([si, el], { silicon: 3, hydrogen: 6, ozone: 4 }, provider([[si, si.out], [el, 'hydrogen', 'ozone']]));
  const { lay } = factory(p, { erekir: true });
  const { products, liquids } = lay.ports;
  assert.ok(lay.tiles.every(t => t.block !== 'duct-router'));
  assert.match(lay.tiles.find(t => t.x === products.silicon.at[0] && t.y === products.silicon.at[1]).block, /^(?:armored-)?duct$/);
  const furnace = lay.tiles.find(t => t.block === 'silicon-arc-furnace');
  const [x, y] = products.silicon.at;
  assert.equal(Math.abs(furnace.x - x) + Math.abs(furnace.y - y), 2);
  const at = ([x, y]) => lay.tiles.find(t => t.x === x && t.y === y);
  const ports = [products.hydrogen.at, products.ozone.at, liquids.water[0].at];
  assert.equal(new Set(ports.map(xy => xy.join())).size, 3);
  for (const port of ports) assert.equal(at(port).block, 'reinforced-conduit');
  assert.equal(liquids.water[0].rate, 10);
});

test('Erekir oxide has a native pipe circuit and a separate hydrogen byproduct outlet', () => {
  const el = stage('electrolyzer', 'ozone', {
    size: 3, liquidInputs: { water: 10 }, liquidOutputs: { hydrogen: 6, ozone: 4 }, liquidDirs: { hydrogen: 3, ozone: 1 }
  });
  const ox = stage('oxidation-chamber', 'oxide', {
    size: 3, count: 2, inputs: { beryllium: .5 }, liquidInputs: { ozone: 2 }, itemOutputs: { oxide: .5 }
  });
  const p = plan([el, ox], { oxide: 1 }, provider([[el, 'ozone'], [ox, ox.out]]));
  const { lay } = factory(p, { erekir: true });
  assert.equal(lay.ports.items.beryllium[0].rate, 1);
  assert.equal(lay.ports.liquids.water[0].rate, 10);
  assert.ok(!lay.ports.liquids.ozone);
  assert.equal(lay.ports.byproducts[0].resources.join(), 'hydrogen');
  assert.ok(lay.ports.byproducts[0].liquid);
  assert.ok(lay.tiles.some(t => t.block === 'reinforced-bridge-conduit' && !t.config));
  assert.ok(lay.tiles.some(t => t.block === 'reinforced-liquid-router'));
  assert.ok(lay.tiles.every(t => t.block !== 'pulse-conduit' && t.block !== 'liquid-router'));
});

test('Erekir reserves the first electrolyzer’s south face when an item bus crosses below it', () => {
  const el = stage('electrolyzer', 'hydrogen', {
    size: 3, liquidInputs: { water: 10 }, liquidOutputs: { hydrogen: 6, ozone: 4 }, liquidDirs: { hydrogen: 3, ozone: 1 }
  });
  const ox = stage('oxidation-chamber', 'oxide', {
    size: 3, count: 2, inputs: { beryllium: .5 }, liquidInputs: { ozone: 2 }, itemOutputs: { oxide: .5 }
  });
  const p = plan([el, ox], { hydrogen: 6, oxide: 1 }, provider([[el, 'hydrogen', 'ozone'], [ox, ox.out]]));
  const { lay, copies } = factory(p, { erekir: true });
  assert.equal(copies, 1);
  const producer = lay.tiles.find(t => t.block === el.block);
  const at = ([x, y]) => lay.tiles.find(t => t.x === x && t.y === y);
  assert.match(at([producer.x, producer.y - 2]).block, /^reinforced-.*conduit$/);
  assert.equal(at(lay.ports.products.hydrogen.at).block, 'reinforced-conduit');
  assert.equal(lay.ports.products.hydrogen.rate, 6);
  assert.equal(lay.ports.products.oxide.rate, 1);
  assert.equal(lay.ports.liquids.water[0].rate, 10);
});

const erekirUnitStages = () => [
  stage('silicon-arc-furnace', 'silicon', {
    size: 3, count: 0, inputs: { graphite: 1.2, sand: 4.8 }, itemOutputs: { silicon: 4.8 }
  }),
  stage('tank-fabricator', 'stell', {
    size: 3, unit: true, unitConfig: 'stell', unitRate: 1/35,
    inputs: { silicon: 50/35, beryllium: 40/35 }
  }),
  stage('tank-refabricator', 'locus', {
    size: 3, unit: true, unitInput: 'stell', unitRate: 1/30,
    inputs: { silicon: 40/30, tungsten: 1 }, liquidInputs: { hydrogen: 3 }
  }),
  stage('mech-fabricator', 'merui', {
    size: 3, unit: true, unitConfig: 'merui', unitRate: 1/40,
    inputs: { silicon: 70/40, beryllium: 50/40 }
  }),
  stage('mech-refabricator', 'cleroi', {
    size: 3, unit: true, unitInput: 'merui', unitRate: 1/45,
    inputs: { silicon: 50/45, tungsten: 40/45 }, liquidInputs: { hydrogen: 3 }
  })
];

test('Erekir includes refabricator intake in the exact Locus and silicon export budget', () => {
  const stages = erekirUnitStages().slice(0, 3);
  const p = plan(stages, { silicon: 1/60, locus: 1.2/60 }, provider(stages.map(s => [s, s.out])));
  const { fed, lay, copies } = factory(p, { erekir: true });
  assert.equal(copies, 1);
  assert.ok(Math.abs(fed.liquids.hydrogen - 1.818) < 1e-9);
  assert.equal(lay.ports.products.locus.atLeast, false);
  assert.equal(lay.ports.products.silicon.atLeast, false);
  assert.equal(lay.ports.products.silicon.rate, 1/60);
  assert.equal(feed(p, 1).liquids.hydrogen, 1.8); // unchanged Serpulo planning
});

test('Erekir unpaced lanes budget shared items at each tier’s speed in either priority order', () => {
  const stages = erekirUnitStages();
  const primary = provider(stages.map(s => [s, s.out]));
  const targets = [['locus', 1.5/60], ['cleroi', 1.25/60]];
  for (const entries of [targets, [...targets].reverse()]) {
    const p = plan(stages, Object.fromEntries(entries), primary);
    const { fed, lay, copies } = factory(p, { erekir: true });
    assert.equal(copies, 1);
    assert.deepEqual([...fed.stages.filter(s => s.lane).map(s => s.out)], entries.map(([res]) => res));
    const expected = k => stages.slice(1).reduce((sum, s) => sum + (s.inputs[k] ?? 0), 0);
    assert.ok(Math.abs(fed.raw.sand - expected('silicon')) < 1e-9);
    assert.ok(Math.abs(fed.raw.beryllium - expected('beryllium')) < 1e-9);
    assert.ok(Math.abs(fed.raw.tungsten - expected('tungsten')) < 1e-9);
    assert.ok(fed.load <= module.exports.DUCT_MAX);
    assert.deepEqual([...Object.keys(lay.ports.liquids)], ['hydrogen']);
    for (const [res, rate] of entries) {
      assert.equal(lay.ports.products[res].rate, rate);
      assert.equal(lay.ports.products[res].atLeast, true);
    }
  }
});

// Follow every item from its inlet or producer through bridges, gates and belts,
// using the game's acceptance rules, and report any tile that two items can reach.
function itemPaths(lay) {
  const dirs = [[1, 0], [0, 1], [-1, 0], [0, -1]];
  const cells = new Map();
  for (const t of lay.tiles) {
    const lo = Math.floor((t.size - 1) / 2);
    for (let x = t.x - lo; x < t.x - lo + t.size; x++) for (let y = t.y - lo; y < t.y - lo + t.size; y++) cells.set(`${x},${y}`, t);
  }
  const bridge = t => t?.block === 'bridge-conveyor' || t?.block === 'phase-conveyor';
  const linkOf = t => t.config?.point && cells.get(`${t.x + t.config.point[0]},${t.y + t.config.point[1]}`);
  const sideOf = (t, o) => dirs.findIndex(([dx, dy]) => cells.get(`${t.x + dx},${t.y + dy}`) === o);
  const neighbours = t => {
    const lo = Math.floor((t.size - 1) / 2), out = new Set();
    for (let x = t.x - lo - 1; x <= t.x - lo + t.size; x++) for (let y = t.y - lo - 1; y <= t.y - lo + t.size; y++) {
      const o = cells.get(`${x},${y}`);
      if (o && o !== t && (x < t.x - lo || x >= t.x - lo + t.size) !== (y < t.y - lo || y >= t.y - lo + t.size)) out.add(o);
    }
    return [...out];
  };
  const accepts = (to, from) => {
    if (bridge(to)) {
      if (linkOf(from) === to) return true;
      // Like the game, compare the link with the side the source touches.
      const link = linkOf(to), side = sideOf(to, from);
      return !!link && side >= 0 && (dirs[side][0] !== Math.sign(link.x - to.x) || dirs[side][1] !== Math.sign(link.y - to.y));
    }
    if (/conveyor$/.test(to.block)) return sideOf(to, from) !== to.rot;
    return /gate|sorter|^router$/.test(to.block) || to.size > 1;
  };
  const reach = new Map();
  const visit = (start, item) => {
    const queue = [[start, null]];
    for (const [t, from] of queue) {
      if (t.size > 1 && t.block !== 'distributor' && from) continue; // a machine takes it
      const seen = reach.get(t) ?? new Set();
      if (from && seen.has(item)) continue;
      seen.add(item); reach.set(t, seen);
      let next;
      if (t.size > 1) next = neighbours(t).filter(o => accepts(o, t));
      else if (bridge(t) && linkOf(t)) next = [linkOf(t)];
      else if (bridge(t)) next = neighbours(t).filter(o => !(bridge(o) && linkOf(o) === t) && o !== from && accepts(o, t));
      else if (/conveyor$/.test(t.block)) next = [cells.get(`${t.x + dirs[t.rot][0]},${t.y + dirs[t.rot][1]}`)].filter(Boolean);
      else next = neighbours(t).filter(o => o !== from && !/gate|sorter/.test(o.block) && accepts(o, t));
      for (const o of next) if (accepts(o, t) || linkOf(t) === o) queue.push([o, t]);
    }
  };
  for (const [item, ps] of Object.entries(lay.ports.items)) for (const p of ps) visit(cells.get(p.at.join()), item);
  for (const t of lay.tiles) if (t.size > 1 && !/reconstructor|factory|distributor/.test(t.block)) visit(t, `${t.block} output`);
  return [...reach].filter(([t, items]) => t.size === 1 && items.size > 1).map(([t, items]) => `${t.block}@${t.x},${t.y}: ${[...items]}`);
}

test('no excess: a two-stage chain gives each item its own lane and no EXCESS exit', () => {
  const si = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 }
  });
  const surge = stage('surge-smelter', 'surge-alloy', {
    size: 3, inputs: { silicon: 2.4, copper: 2.4, lead: 3.2, titanium: 1.6 }, itemOutputs: { 'surge-alloy': .8 }
  });
  const p = () => plan([surge, si], { 'surge-alloy': .8 }, provider([[si, si.out], [surge, surge.out]]));
  assert.ok(factory(p()).lay.ports.excess);
  const { lay } = factory(p(), { noExcess: true });
  assert.equal(lay.ports.excess, null);
  // Compaction keeps the separate-lane layout within a bounded footprint.
  assert.ok(lay.width * lay.height <= 210, `${lay.width}×${lay.height}`);
  assert.ok(!lay.tiles.some(t => /sorter/.test(t.block)));
  assert.deepEqual(Object.keys(lay.ports.items).sort(), ['coal', 'copper', 'lead', 'sand', 'titanium']);
  assert.ok(Object.values(lay.ports.items).every(ps => ps.length === 1));
  assert.ok(lay.tiles.filter(t => t.block === 'underflow-gate').length >= 6);
  assert.deepEqual(itemPaths(lay), []);
});

test('no excess: adjacent unit tiers keep separate lanes and share one oversized raw feed', () => {
  const si = stage('silicon-smelter', 'silicon', {
    count: 4, inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 }
  });
  const dagger = stage('ground-factory', 'dagger', {
    size: 3, unit: true, unitRate: 1 / 15, unitConfig: 'dagger', inputs: { silicon: 10 / 15, lead: 10 / 15 }
  });
  const mace = stage('additive-reconstructor', 'mace', {
    size: 3, unit: true, unitRate: 1 / 10, unitInput: 'dagger', inputs: { silicon: 4, graphite: 4 }
  });
  const p = plan([si, dagger, mace], { mace: 1 / 60 }, provider([[si, si.out], [dagger, 'dagger'], [mace, 'mace']]));
  const { lay } = factory(p, { noExcess: true });
  assert.equal(lay.ports.excess, null);
  assert.deepEqual(itemPaths(lay), []);
  const sand = lay.ports.items.sand.map(p => p.rate);
  assert.deepEqual([...sand], [12]);
});

test('no excess: a very large request still finds a copy count above 64', () => {
  const si = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 }
  });
  const surge = stage('surge-smelter', 'surge-alloy', {
    size: 3, inputs: { silicon: 2.4, copper: 2.4, lead: 3.2, titanium: 1.6 }, itemOutputs: { 'surge-alloy': .8 }
  });
  const p = plan([surge, si], { 'surge-alloy': 500 }, provider([[si, si.out], [surge, surge.out]]));
  const { lay, copies } = factory(p, { noExcess: true });
  assert.ok(copies > 64);
  assert.equal(lay.ports.excess, null);
  assert.ok(Math.abs(lay.ports.products['surge-alloy'].rate * copies - 500) < 1e-9);
  for (const ps of Object.values(lay.ports.items)) {
    assert.ok(ps.filter(p => Math.abs(p.rate - BUS_MAX_PHASE) > 1e-9).length <= 1);
  }
});

test('links lists bridge links, power lasers and the beams and duct bridges the game finds itself', () => {
  const { links } = module.exports;
  const t = (block, x, y, fields) => ({ block, x, y, rot: 0, size: 1, config: null, ...fields });
  const bridgeA = t('bridge-conveyor', 0, 0, { config: { point: [3, 0] } }), bridgeB = t('bridge-conveyor', 3, 0);
  const smelter = t('silicon-smelter', 6, 1, { size: 2 });
  const node = t('power-node', 4, 3, { config: { links: [[2, -2]] } });
  // a duct bridge links to the nearest one of its kind ahead, within 4 tiles
  const ducts = [t('duct-bridge', 0, 5), t('duct', 1, 5), t('duct-bridge', 3, 5), t('duct-bridge', 4, 5), t('duct-bridge', 9, 5)];
  // the beam passes the duct and stops at the furnace's west edge (it covers 10..11, 8..9), not its center;
  // the furnace right below the node gets no drawn beam, like in game
  const beam = t('beam-node', 0, 9), furnace = t('silicon-arc-furnace', 10, 8, { size: 2 }), belt = t('duct', 4, 9);
  const below = t('silicon-arc-furnace', 0, 7, { size: 2 });
  const lay = { tiles: [bridgeA, bridgeB, smelter, node, ...ducts, beam, belt, furnace, below] };
  const found = JSON.parse(JSON.stringify(links(lay, b => /smelter|furnace/.test(b)).map(([kind, a, b]) => [kind, a.x, a.y, b.x, b.y])));
  assert.deepEqual(found, [
    ['bridge', 0, 0, 3, 0],
    ['power', 4, 3, 6, 1],
    ['bridge', 0, 5, 3, 5],
    ['bridge', 3, 5, 4, 5],
    ['beam', 0, 9, 10, 9]
  ]);
});

test('bridge previews omit disconnected and invalid explicit links', () => {
  const t = (block, x, y, point) => ({ block, x, y, size: 1, rot: 0, config: point ? { point } : null });
  const tiles = [
    t('bridge-conveyor', 0, 0, [-1, -1]), // disconnected sentinel
    t('bridge-conveyor', 4, 0, [2, 0]), // empty target
    t('bridge-conveyor', 8, 0, [2, 0]), t('conveyor', 10, 0), // wrong block
    t('bridge-conveyor', 12, 0, [1, 1]), t('bridge-conveyor', 13, 1), // diagonal
    t('bridge-conveyor', 16, 0, [5, 0]), t('bridge-conveyor', 21, 0), // out of range
    t('bridge-conveyor', 24, 0, [0, 0]), // self
    t('bridge-conveyor', 27, 0, [0, 4]), t('bridge-conveyor', 27, 4),
    t('bridge-conduit', 30, 0, [-4, 0]), t('bridge-conduit', 26, 0),
    t('phase-conveyor', 33, 0, [12, 0]), t('phase-conveyor', 45, 0),
    t('phase-conduit', 48, 0, [0, 12]), t('phase-conduit', 48, 12)
  ];
  const found = module.exports.links({ tiles }, () => false)
    .map(([kind, a, b]) => [kind, a.x, a.y, b.x, b.y]);
  assert.deepEqual(JSON.parse(JSON.stringify(found)), [
    ['bridge', 27, 0, 27, 4], ['bridge', 30, 0, 26, 0],
    ['bridge', 33, 0, 45, 0], ['bridge', 48, 0, 48, 12]
  ]);
});

test('two west-fed surge factories share all five item inlets', () => {
  const si = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 }
  });
  const surge = stage('surge-smelter', 'surge-alloy', {
    size: 3, inputs: { silicon: 2.4, copper: 2.4, lead: 3.2, titanium: 1.6 },
    itemOutputs: { 'surge-alloy': .8 }
  });
  const { lay, copies } = factory(plan([si, surge], { 'surge-alloy': 3.2 }, provider([[si, si.out], [surge, surge.out]])));
  assert.equal(copies, 2);
  const tiled = tileCopies(lay, copies);
  assert.ok(tiled);
  assert.ok(tiled.tiles.some(t => t.block === 'junction'));
  for (const [res, ps] of Object.entries(lay.ports.items)) {
    assert.equal(tiled.ports.items[res].length, 1);
    assert.equal(tiled.ports.items[res][0].rate, 2 * ps[0].rate);
  }
  assert.equal(tiled.ports.products['surge-alloy'].outlets.length, 2);
});

test('banked lanes split a raw supply at phase capacity and preserve its route to a later stage', () => {
  const si = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 4, sand: 7 }, itemOutputs: { silicon: 2 }
  });
  const surge = stage('surge-smelter', 'surge-alloy', {
    size: 3, inputs: { silicon: 10, sand: .5 }, itemOutputs: { 'surge-alloy': 1 }
  });
  const p = plan([surge, si], { 'surge-alloy': 1 }, provider([[si, si.out], [surge, surge.out]]));
  const f = feed(p, 1);
  const lay = layout(f.stages, { ...f, bankedLanes: true, compact: true });
  const sand = lay.ports.items.sand;
  assert.deepEqual([...sand.map(p => p.rate)], [BUS_MAX_PHASE, f.raw.sand - BUS_MAX_PHASE]);
  for (const p of sand) {
    const inlet = at(lay, p.at);
    assert.equal(inlet.block, 'phase-conveyor');
    const [dx, dy] = inlet.config.point;
    assert.equal(at(lay, [inlet.x + dx, inlet.y + dy]).block, 'phase-conveyor');
  }
  assert.deepEqual(Object.keys(lay.ports.items).sort(), ['coal', 'sand']);
  assert.equal(lay.tiles.filter(t => t.block === 'silicon-smelter').length, 5);
  assert.equal(lay.ports.excess, null);
  assert.deepEqual(itemPaths(lay), []);
  const tiled = tileCopies(lay, 2);
  if (tiled) {
    assert.equal(tiled.ports.products['surge-alloy'].rate, 2);
    for (const ps of Object.values(tiled.ports.items)) {
      assert.ok(ps.filter(p => Math.abs(p.rate - BUS_MAX_PHASE) > 1e-9).length <= 1);
    }
  }
});

test('parallel raw trunks supply twenty smelters without sharing their 30/s collector', () => {
  const s = stage('silicon-smelter', 'silicon', {
    count: 20, inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 }
  });
  const { lay, copies } = factory(plan([s], { silicon: 30 }, provider([[s, s.out]])));
  assert.equal(copies, 1);
  assert.ok(lay.width * lay.height < 300);
  assert.equal(lay.ports.excess, null);
  assert.deepEqual(Array.from(lay.ports.items.sand, p => p.rate), [30, 30]);
  assert.equal(lay.ports.items.coal[0].rate, 30);
  assert.equal(lay.ports.products.silicon.rate, 30);
  for (const p of Object.values(lay.ports.items).flat()) {
    const t = at(lay, p.at);
    assert.equal(t.block, 'phase-conveyor');
    assert.ok(t.config.point);
  }
  assert.deepEqual(itemPaths(lay), []);
});

test('turned phase flush keeps the unit-only inputs and the unit share of a crafter raw', () => {
  const silicon = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 1, sand: 2 }, itemOutputs: { silicon: 1 }
  });
  const lane = [3, 3, 5].map((size, i) => stage('tier-' + i, 'unit-' + i, {
    size, unit: true, unitConfig: i ? null : 'unit-0', inputs: i ? { silicon: 1 } : { coal: 1, lead: 1 },
    run: 1, unitRate: 1
  }));
  const units = { ...lane[2], lane };
  const options = { flush: 12, flushMode: 4, flushPhase: true, raw: { coal: 2, sand: 2, lead: 1 },
    products: { 'unit-2': { kind: 'unit', rate: 1 } } };
  const lay = layout([silicon, units], options);
  for (const [k, r] of Object.entries(options.raw)) {
    assert.equal(lay.ports.items[k].reduce((sum, p) => sum + p.rate, 0), r);
  }
  assert.equal(lay.ports.excessSide, 'east');
  assert.equal(lay.phase, true);
  assert.throws(() => layout([units], options), /no room for flush crafters/);
  assert.throws(() => layout([silicon, units], { ...options, raw: { coal: 2, sand: 2, lead: 30 } }), /no room|capacity/);
});

test('Erekir unit shelves keep directional gas ports and a native turn into the third tier', () => {
  const [furnace, tank, ref] = erekirUnitStages();
  const gas = stage('electrolyzer', 'hydrogen', {
    size: 3, count: 0, liquidInputs: { water: 10 }, liquidOutputs: { hydrogen: 6, ozone: 4 },
    liquidDirs: { hydrogen: 3, ozone: 1 }
  });
  const prime = stage('prime-refabricator', 'precept', {
    size: 5, unit: true, unitInput: 'locus', unitRate: 1/60,
    inputs: { thorium: 80/60, silicon: 100/60 }, liquidInputs: { nitrogen: 10 }
  });
  const stages = [furnace, gas, tank, ref, prime];
  const p = plan(stages, { precept: .8/60 }, provider(stages.map(s => [s, s.out])));
  const { lay, copies } = factory(p, { erekir: true });
  assert.equal(copies, 1);
  assert.ok(lay.width * lay.height <= 210);
  assert.equal(lay.ports.products.precept.side, 'north');
  assert.ok(lay.tiles.some(t => t.block === 'beam-node'));
  assert.ok(lay.tiles.every(t => !t.block.includes('conveyor')));
  const el = lay.tiles.find(t => t.block === gas.block);
  for (const dy of [-2, 2]) assert.match(at(lay, [el.x, el.y + dy]).block, /^reinforced-.*conduit$/);
  assert.equal(lay.ports.byproducts[0].resources[0], 'ozone');
});

test('stock T4 and T5 panels pack around the turned payload lane, with a wet T5 bay', () => {
  const craft = (block, out, inputs, rate, size = 2, liquidInputs = {}) =>
    stage(block, out, { count: 0, size, inputs, itemOutputs: { [out]: rate }, liquidInputs });
  const supplies = [
    craft('silicon-smelter', 'silicon', { coal: 1.5, sand: 3 }, 1.5),
    craft('graphite-press', 'graphite', { coal: 4/3 }, 2/3),
    craft('kiln', 'metaglass', { lead: 2, sand: 2 }, 2),
    craft('plastanium-compressor', 'plastanium', { titanium: 2 }, 1, 2, { oil: 15 }),
    craft('surge-smelter', 'surge-alloy', { copper: 2.4, lead: 3.2, titanium: 1.6, silicon: 2.4 }, .8, 3),
    craft('phase-weaver', 'phase-fabric', { thorium: 2, sand: 5 }, .5)
  ];
  const unit = (block, out, unitInput, size, seconds, cost, coolant) =>
    stage(block, out, { size, unit: true, unitInput, unitConfig: unitInput ? null : out, unitRate: 1 / seconds,
      inputs: Object.fromEntries(Object.entries(cost).map(([k, n]) => [k, n / seconds])),
      liquidInputs: coolant ? { cryofluid: coolant } : {} });
  const tiers = [
    unit('ground-factory', 'dagger', null, 3, 15, { silicon: 10, lead: 10 }),
    unit('additive-reconstructor', 'mace', 'dagger', 3, 10, { silicon: 40, graphite: 40 }),
    unit('multiplicative-reconstructor', 'fortress', 'mace', 5, 30, { silicon: 130, titanium: 80, metaglass: 40 }),
    unit('exponential-reconstructor', 'scepter', 'fortress', 7, 90, { silicon: 850, titanium: 750, plastanium: 650 }, 60),
    unit('tetrative-reconstructor', 'reign', 'scepter', 9, 240,
      { silicon: 1000, plastanium: 600, 'surge-alloy': 500, 'phase-fabric': 350 }, 180)
  ];
  for (const [n, area] of [[4, 3375], [5, 5425]]) {
    const stages = [...supplies.slice(0, n === 4 ? 4 : 6), ...tiers.slice(0, n)];
    const { out, unitRate } = tiers[n - 1];
    const p = plan(stages, { [out]: unitRate * 4 }, provider(stages.map(s => [s, s.out])));
    const { lay, copies } = factory(p, { gameVersion: '160.8' });
    assert.equal(copies, 5);
    assert.ok(lay.foldedLanes);
    assert.ok(lay.width * lay.height * copies <= area);
    if (n === 5) {
      const t = at(lay, lay.ports.products.reign.at);
      const wet = lay.tiles.filter(m => m.block === 'plastanium-compressor');
      assert.equal(wet.length, 5);
      assert.ok(wet.every(m => m.y + 1 < t.y - 4));
      assert.equal(lay.ports.items.sand.length, 2);
    }
    const combined = factory(p, { gameVersion: '160.8', combine: true });
    assert.equal(combined.copies, 1);
    const { width, height, tiles, ports } = combined.lay;
    assert.ok(width <= 64 && height <= 64 && width * height < lay.width * lay.height * copies);
    const count = block => tiles.filter(t => t.block === block).length;
    assert.ok(count('phase-conveyor') < copies * lay.tiles.filter(t => t.block === 'phase-conveyor').length);
    assert.ok(count('payload-router') > 0);
    assert.equal(count('ground-factory'), 1);
    assert.equal(count('additive-reconstructor'), 1);
    assert.equal(count('multiplicative-reconstructor'), n === 5 ? 1 : 2);
    assert.equal(count(tiers[n - 1].block), 5);
    if (n === 5) assert.ok(count('exponential-reconstructor') < 5);
    const { outlets, rate } = ports.products[out];
    assert.equal(rate, unitRate * 4);
    assert.equal(outlets.length, 5);
    assert.ok(outlets.every(o => o.rate === rate / 5 && o.side === 'north' && o.mark[1] === height - 1));
  }
});

test('jam-free oil and plastanium share a two-bank extractor manifold, not an oil outlet', () => {
  const stages = [
    stage('water-extractor', 'water', { count: 0, liquidOutputs: { water: 6.6 } }),
    stage('cultivator', 'spore-pod', { count: 0, liquidInputs: { water: 18 }, itemOutputs: { 'spore-pod': .6 } }),
    stage('spore-press', 'oil', { count: 20/18, inputs: { 'spore-pod': 3 }, liquidOutputs: { oil: 18 } }),
    stage('plastanium-compressor', 'plastanium', {
      inputs: { titanium: 2 }, liquidInputs: { oil: 15 }, itemOutputs: { plastanium: 1 }
    })
  ];
  const p = plan(stages, { oil: 5, plastanium: 1 }, provider(stages.map(s => [s, s.out])));
  const { lay, copies } = factory(p, { noExcess: true });
  assert.ok(lay.width * lay.height * copies <= 616);
  assert.equal(lay.ports.excess, null);
  assert.ok(!lay.ports.liquids.water && !lay.ports.liquids.oil);
  const pumps = lay.tiles.filter(t => t.block === 'water-extractor');
  assert.equal(pumps.length * copies, 16);
  assert.equal(new Set(pumps.map(t => t.y)).size, 2);
  assert.equal(lay.tiles.filter(t => t.block === 'spore-press').length, 2);
  assert.equal(lay.ports.products.oil.rate * copies, 5);
  assert.equal(lay.ports.products.plastanium.rate * copies, 1);
});

test('shared non-silicon raw ingredients across unit tiers disable turned phase flush', () => {
  const si = stage('silicon-smelter', 'silicon', { count: 0, inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 } });
  const gr = stage('graphite-press', 'graphite', { count: 0, inputs: { coal: 4/3 }, itemOutputs: { graphite: 2/3 } });
  const kl = stage('kiln', 'metaglass', { count: 0, inputs: { lead: 2, sand: 2 }, itemOutputs: { metaglass: 2 } });
  const t1 = stage('ground-factory', 'nova', { size: 3, unit: true, unitConfig: 'nova', unitRate: 1/40,
    inputs: { silicon: .75, lead: .5, titanium: .5 } });
  const t2 = stage('additive-reconstructor', 'pulsar', { size: 3, unit: true, unitInput: 'nova', unitRate: .1,
    inputs: { silicon: 4, graphite: 4 } });
  const t3 = stage('multiplicative-reconstructor', 'quasar', { size: 5, unit: true, unitInput: 'pulsar', unitRate: 1/30,
    inputs: { silicon: 130/30, titanium: 80/30, metaglass: 40/30 } });
  const stages = [si, gr, kl, t1, t2, t3];
  const { lay } = factory(plan(stages, { quasar: 1/60 }, provider(stages.map(s => [s, s.out]))), { gameVersion: '160.8' });
  const gf = lay.tiles.find(t => t.block === 'ground-factory');
  const mr = lay.tiles.find(t => t.block === 'multiplicative-reconstructor');
  assert.ok(gf.x < mr.x, 'early unit tier should precede the shared-titanium reconstructor');
});

test('naval flush keeps shoreline water clear and tiled copies preserve excessSides', () => {
  const si = stage('silicon-smelter', 'silicon', { count: 0, inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 } });
  const gr = stage('graphite-press', 'graphite', { count: 0, inputs: { coal: 4/3 }, itemOutputs: { graphite: 2/3 } });
  const kl = stage('kiln', 'metaglass', { count: 0, inputs: { lead: 2, sand: 2 }, itemOutputs: { metaglass: 2 } });
  const t1 = stage('naval-factory', 'risso', { size: 3, naval: true, unit: true, unitConfig: 'risso', unitRate: 1/45,
    inputs: { silicon: 20/45, metaglass: 35/45 } });
  const t2 = stage('additive-reconstructor', 'minke', { size: 3, naval: true, unit: true, unitInput: 'risso', unitRate: .1,
    inputs: { silicon: 4, graphite: 4 } });
  const t3 = stage('multiplicative-reconstructor', 'bryde', { size: 5, naval: true, unit: true, unitInput: 'minke', unitRate: 1/30,
    inputs: { silicon: 130/30, titanium: 80/30, metaglass: 40/30 } });
  const stages = [si, gr, kl, t1, t2, t3];
  const res = factory(plan(stages, { bryde: 1/30 }, provider(stages.map(s => [s, s.out]))), { gameVersion: '160.8' });
  const { lay, tileFallback } = res;
  const port = lay.ports.products.bryde;
  const [fx, fy] = port.mark;
  const [dx, dy] = ({ east: [1, 0], north: [0, 1], west: [-1, 0], south: [0, -1] })[port.side];
  for (const t of lay.tiles) {
    const rx = (t.x - fx) * dx + (t.y - fy) * dy;
    const ry = (t.x - fx) * (-dy) + (t.y - fy) * dx;
    assert.ok(!(rx >= 1 && rx <= 5 && Math.abs(ry) <= 4), `${t.block} overlaps naval water clearance`);
  }
  const fb = typeof tileFallback === 'function' ? tileFallback() : tileFallback;
  const tiled = tileCopies(lay, res.copies) ?? (fb && tileCopies(fb.lay, fb.copies));
  assert.ok(tiled);
  assert.equal(tiled.ports.excessSides.length, tiled.ports.excesses.length);
});

test('silicon=30 consolidates to single-copy full-phase I/O and vault=1 routes via input vault', () => {
  const si = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 }
  });
  const p = plan([si], { silicon: 30 }, provider([[si, 'silicon']]));
  const res = factory(p);
  assert.equal(res.copies, 1);
  assert.equal(res.lay.ports.items.coal.length, 1);
  assert.equal(res.lay.ports.items.coal[0].rate, 30);
  assert.equal(res.lay.ports.items.sand.length, 2);
  assert.equal(res.lay.ports.products.silicon.outlets?.length ?? 1, 1);
  assert.equal(res.lay.ports.products.silicon.rate, 30);

  const v = factory(p, { inputVault: true });
  assert.equal(v.copies, 1);
  assert.equal(Object.keys(v.lay.ports.items).length, 0);
  assert.ok(v.lay.ports.inputVaults.length >= 1);
  assert.ok(v.lay.tiles.some(t => t.block === 'vault'));
  assert.ok(v.lay.tiles.some(t => t.block === 'unloader' && (t.config?.item === 'coal' || t.config?.item === 'sand')));
});

test('unit-chain cryofluid-mixer sizing preserves +0.25 mixer headroom across balance passes', () => {
  const mixer = stage('cryofluid-mixer', 'cryofluid', {
    inputs: { titanium: 0.5 },
    liquidInputs: { water: 12 },
    liquidOutputs: { cryofluid: 12 }
  });
  const dag = stage('ground-factory', 'dagger', {
    size: 3, unit: true, unitConfig: 'dagger', unitRate: 1 / 15,
    inputs: { silicon: 10 / 15, lead: 10 / 15 }
  });
  const exp = stage('exponential-reconstructor', 'scepter', {
    size: 7, unit: true, unitInput: 'dagger', unitRate: 1 / 90,
    inputs: { silicon: 850 / 90 },
    liquidInputs: { cryofluid: 33.75 }
  });
  const p = plan([mixer, dag, exp], { scepter: 1 / 90 }, provider([[mixer, 'cryofluid'], [dag, 'dagger'], [exp, 'scepter']]));
  // Set fractional cryofluid demand equal to 2.8125 mixers/copy at copies=1 -> +0.25 forces 4 mixers (vs 3 without headroom).
  const f = feed(p, 1);
  assert.equal(f.stages.find(s => s.block === 'cryofluid-mixer').n, 4);
});

test('overdriven internal cryofluid circuits above 400 units/s do not abort factory layout', () => {
  const eff = (60 * 2.25 + 1) / 61;
  const mixer = stage('cryofluid-mixer', 'cryofluid', {
    boost: 2.25,
    inputs: { titanium: 0.5 * eff },
    liquidInputs: { water: 12 * eff },
    liquidOutputs: { cryofluid: 12 * eff }
  });
  const fac = stage('ground-factory', 'dagger', {
    size: 3, boost: 2.25, unit: true, unitConfig: 'dagger', unitRate: (1 / 15) * eff,
    inputs: { silicon: (10 / 15) * eff, lead: (10 / 15) * eff }
  });
  const tet = stage('tetrative-reconstructor', 'reign', {
    size: 9, boost: 2.25, unit: true, unitInput: 'dagger', unitRate: (1 / 240) * eff,
    inputs: { silicon: (1000 / 240) * eff },
    liquidInputs: { cryofluid: 180 * eff }
  });
  const od = { block: 'overdrive-projector', size: 2, range: 12.5, mult: 2.25, fuel: { 'phase-fabric': 0.15 } };
  const res = factory(
    plan([mixer, fac, tet], { reign: 1 / 60 }, provider([[mixer, 'cryofluid'], [fac, 'dagger'], [tet, 'reign']])),
    { overdrive: od }
  );
  assert.equal(res.why, undefined);
  assert.ok(res.lay);
  assert.ok(!res.lay.ports.liquids.cryofluid);
  assert.ok(res.lay.tiles.some(t => t.block === 'cryofluid-mixer'));
});

test('high-flow internal Serpulo liquid producer banks partition into isolated sub-circuits', () => {
  const mixer = stage('cryofluid-mixer', 'cryofluid', {
    count: 18,
    inputs: { titanium: 0.5 },
    liquidInputs: { water: 30 },
    liquidOutputs: { cryofluid: 30 }
  });
  const sink = stage('big-user', 'silicon', {
    size: 3, count: 6,
    inputs: { coal: 0.5 },
    liquidInputs: { cryofluid: 80 },
    itemOutputs: { silicon: 0.5 }
  });
  const res = factory(
    plan([mixer, sink], { silicon: 3 }, provider([[mixer, 'cryofluid'], [sink, 'silicon']]))
  );
  assert.equal(res.why, undefined);
  assert.ok(res.lay);
  assert.ok(!res.lay.ports.liquids.cryofluid);
});

test('noExcess falls back to phase-banked lanes when overdriven collection exceeds 11 items/s', () => {
  const eff = (60 * 2.25 + 1) / 61;
  const pyra = stage('pyratite-mixer', 'pyratite', {
    boost: 2.25,
    inputs: { coal: 0.75 * eff, lead: 1.5 * eff, sand: 1.5 * eff },
    itemOutputs: { pyratite: 0.75 * eff }
  });
  const crucible = stage('silicon-crucible', 'silicon', {
    size: 3, boost: 2.25,
    inputs: { coal: (4 / 1.5) * eff, sand: (6 / 1.5) * eff, pyratite: (1 / 1.5) * eff },
    itemOutputs: { silicon: (8 / 1.5) * eff }
  });
  const od = { block: 'overdrive-projector', size: 2, range: 12.5, mult: 2.25, fuel: { 'phase-fabric': 0.15 } };
  const res = factory(
    plan([pyra, crucible], { silicon: 30 }, provider([[pyra, 'pyratite'], [crucible, 'silicon']])),
    { overdrive: od, noExcess: true }
  );
  assert.equal(res.why, undefined);
  assert.ok(res.lay);
  assert.equal(res.phase, true);
  assert.equal(res.lay.ports.excess, null);

  const dome = {
    block: 'overdrive-dome', size: 3, range: 25, mult: 2.5,
    fuel: { silicon: 0.2, 'phase-fabric': 0.2 },
    internal: { silicon: 0.2 }
  };
  const effDome = (60 * 2.5 + 1) / 61;
  const pyraDome = stage('pyratite-mixer', 'pyratite', {
    boost: 2.5,
    inputs: { coal: 0.75 * effDome, lead: 1.5 * effDome, sand: 1.5 * effDome },
    itemOutputs: { pyratite: 0.75 * effDome }
  });
  const crucibleDome = stage('silicon-crucible', 'silicon', {
    size: 3, boost: 2.5,
    inputs: { coal: (4 / 1.5) * effDome, sand: (6 / 1.5) * effDome, pyratite: (1 / 1.5) * effDome },
    itemOutputs: { silicon: (8 / 1.5) * effDome }
  });
  const resDome = factory(
    plan([pyraDome, crucibleDome], { silicon: 30 }, provider([[pyraDome, 'pyratite'], [crucibleDome, 'silicon']])),
    { overdrive: dome, noExcess: true }
  );
  assert.equal(resDome.why, undefined);
  assert.ok(resDome.lay);
  assert.equal(resDome.phase, true);
  assert.equal(resDome.lay.ports.excess, null);
});
