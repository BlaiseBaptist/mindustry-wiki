import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import vm from 'node:vm';

const module = { exports: {} };
vm.runInNewContext(readFileSync(new URL('../gen/blueprint.js', import.meta.url), 'utf8'), { module, TextEncoder });
const { plan, feed, layout, factory, encode, BUS_MAX_PHASE } = module.exports;
const stage = (block, out, fields) => ({
  key: block, block, out, size: 2, count: 1, inputs: {}, itemOutputs: {},
  liquidInputs: {}, liquidOutputs: {}, liquidDirs: {}, craftSeconds: 1, liquidCapacity: 10,
  ...fields
});
const provider = pairs => new Map(pairs.flatMap(([s, ...outputs]) => outputs.map(k => [k, s.key])));

test('separate item inlets link inward; a multi-output last stage filters OUT', () => {
  const s = stage('silicon-smelter', 'silicon', {
    inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5, graphite: 1 }
  });
  const f = feed(plan([s], { silicon: 1.5 }, provider([[s, 'silicon']])), 1);
  const bp = layout(f.stages, f);
  const { items, products, byproducts } = bp.ports;
  assert.equal(items.coal.rate, 1.5);
  assert.equal(items.sand.rate, 3);
  assert.notDeepEqual(items.coal.at, items.sand.at);
  for (const { at: [x, y] } of Object.values(items)) {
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
  assert.equal(bp.ports.liquids.water.rate, 24);
  assert.equal(bp.ports.liquids.oil.rate, 12);
  assert.notDeepEqual(bp.ports.liquids.water.at, bp.ports.liquids.oil.at);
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
  assert.equal(fed.stagedLoad, BUS_MAX_PHASE);
  assert.equal(lay.ports.products['surge-alloy'].rate, 2);
  assert.equal(lay.ports.items.sand.from, 'west');
  assert.equal(lay.ports.items.copper.from, 'east');
  assert.equal(lay.ports.items.copper.rate, 6);
  for (const { at: [x, y] } of Object.values(lay.ports.items)) {
    assert.ok(lay.tiles.find(t => t.x === x && t.y === y)?.config?.point);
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
