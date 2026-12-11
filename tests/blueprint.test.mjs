import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import vm from 'node:vm';

const module = { exports: {} };
vm.runInNewContext(readFileSync(new URL('../gen/blueprint.js', import.meta.url), 'utf8'), { module });
const { plan, feed, layout } = module.exports;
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
  const f = feed(plan([s], 'silicon', provider([[s, 'silicon']])), 'silicon', 1.5, 1);
  const bp = layout(f.stages, f);
  const { items, product, byproducts } = bp.ports;
  assert.equal(items.coal.rate, 1.5);
  assert.equal(items.sand.rate, 3);
  assert.notDeepEqual(items.coal.at, items.sand.at);
  for (const { at: [x, y] } of Object.values(items)) {
    assert.ok(bp.tiles.find(t => t.x === x && t.y === y)?.config?.point);
    assert.ok(!bp.tiles.some(t => t.config?.point && t.x + t.config.point[0] === x && t.y + t.config.point[1] === y));
  }
  assert.ok(bp.tiles.some(t => t.block === 'sorter' && t.config.item === 'silicon'));
  assert.equal(byproducts[0].resources.join(), 'graphite');
  assert.notDeepEqual(product, byproducts[0].at);
});

test('size one set of crafters to satisfy three simultaneous outputs', () => {
  const s = stage('separator', 'copper', {
    liquidInputs: { slag: 4 }, itemOutputs: { copper: 5/7, lead: 3/7, titanium: 2/7 }
  });
  const p = stage('surge-smelter', 'surge-alloy', {
    size: 3, inputs: { copper: 2.4, lead: 3.2, titanium: 1.6, silicon: 2.4 }, itemOutputs: { 'surge-alloy': 0.8 }
  });
  const order = plan([p, s], p.out, provider([[s, 'copper', 'lead', 'titanium'], [p, p.out]]));
  const f = feed(order, p.out, 0.8, 1);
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
  const order = plan([p, a, b], p.out, providers);
  const f = feed(order, p.out, .75, 1);
  const bp = layout(f.stages, f);
  assert.equal(f.stages.find(s => s.block === a.block).returnItems, true);
  assert.equal(bp.ports.seeds[0].res, 'silicon');
  assert.equal(bp.ports.seeds[0].amount, 2);
  assert.ok(!Object.hasOwn(bp.ports.items, 'silicon'));
  a.itemOutputs.silicon = .1;
  assert.match(feed(plan([p, a, b], p.out, providers), p.out, .75, 1).why, /cannot sustain/);
});

test('two external liquids enter independently and feed both crafters', () => {
  const s = stage('cryofluid-mixer', 'cryofluid', {
    inputs: { titanium: .5 }, liquidInputs: { water: 12, oil: 6 },
    liquidOutputs: { cryofluid: 12 }
  });
  const f = feed(plan([s], s.out, provider([[s, s.out]])), s.out, 24, 1);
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
  const f = feed(plan([p, a, b], p.out, provider([[a, a.out], [b, b.out], [p, p.out]]), new Set(['sand'])), p.out, .4, 1);
  assert.equal(f.stages.find(s => s.block === b.block).count, 1);
  assert.ok(!f.stages.find(s => s.block === a.block).sortOutput);
});

test('a directional liquid byproduct has a different exit from the product', () => {
  const s = stage('electrolyzer', 'hydrogen', {
    size: 3, liquidInputs: { water: 10 }, liquidOutputs: { hydrogen: 6, ozone: 4 },
    liquidDirs: { hydrogen: 3, ozone: 1 }
  });
  const f = feed(plan([s], s.out, provider([[s, s.out]])), s.out, 6, 1);
  const bp = layout(f.stages, f);
  assert.equal(bp.ports.byproducts[0].resources.join(), 'ozone');
  assert.equal(bp.ports.byproducts[0].liquid, true);
  assert.notDeepEqual(bp.ports.byproducts[0].at, bp.ports.product);
});
