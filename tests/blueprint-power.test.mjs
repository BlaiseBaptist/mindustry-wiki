import { test } from 'node:test';
import assert from 'node:assert/strict';
import { inflateSync } from 'node:zlib';
import { calculator } from './blueprint-calculator.mjs';

// v160.8 rates for the small subset of the calculator exercised here.
const resources = Object.fromEntries(Object.entries({
  power: 'power', water: 'liquid', coal: 'item', sand: 'item', lead: 'item', graphite: 'item',
  pyratite: 'item', 'blast-compound': 'item', 'spore-pod': 'item', silicon: 'item'
}).map(([name, type], id) => [name, { id, name, type, planets: [] }]));
const recipe = (block, kind, inputs, outputs, { power = 0, fuel, size = 1, anywhere } = {}) =>
  ({ key: fuel ? `${block}:${fuel}` : block, block, kind, inputs, outputs, power, fuel, size, anywhere, planets: ['serpulo'] });
const recipes = [
  recipe('combustion-generator', 'power', { coal: .5 }, { power: 60 }, { fuel: 'coal' }),
  recipe('combustion-generator', 'power', { pyratite: 1 / 6 }, { power: 84 }, { fuel: 'pyratite' }),
  recipe('combustion-generator', 'power', { 'blast-compound': .5 }, { power: 24 }, { fuel: 'blast-compound' }),
  recipe('steam-generator', 'power', { coal: 2 / 3, water: 6 }, { power: 330 }, { fuel: 'coal', size: 2 }),
  recipe('steam-generator', 'power', { 'spore-pod': 2 / 3, water: 6 }, { power: 379.5 }, { fuel: 'spore-pod', size: 2 }),
  recipe('graphite-press', 'craft', { coal: 4 / 3 }, { graphite: 2 / 3 }, { size: 2 }),
  recipe('blast-mixer', 'craft', { pyratite: .75, 'spore-pod': .75 }, { 'blast-compound': .75 }, { power: 24, size: 2 }),
  recipe('thermal-generator', 'power', {}, { power: 108 }, { size: 2 }),
  recipe('impact-reactor', 'power', {}, { power: 7800 }, { power: 1500, size: 4 }),
  recipe('flux-reactor', 'power', {}, { power: 18000 }, { size: 5 }),
  recipe('water-extractor', 'pump', {}, { water: 6.6 }, { power: 90, size: 2, anywhere: true }),
  recipe('silicon-smelter', 'craft', { coal: 1.5, sand: 3 }, { silicon: 1.5 }, { power: 30, size: 2 }),
  recipe('pyratite-mixer', 'craft', { coal: .25, sand: .5, lead: .5 }, { pyratite: .25 }, { power: 12, size: 2 }),
  recipe('cultivator', 'craft', { water: 18 }, { 'spore-pod': .6 }, { power: 80, size: 2 })
];
const blocks = Object.fromEntries(recipes.map(r => [r.block, { name: r.block, power: r.power, size: r.size }]));
const data = { resources, blocks, recipes };
const get = calculator(data);
const rate = ps => ps.reduce((sum, p) => sum + p.rate, 0);
const budget = bp => Object.values(bp.lay.ports.generation);

test('power only wires whole real generators, fuel and a grid, not an item output', async () => {
  const bp = await get('power=100&p=serpulo');
  const { tiles, ports } = bp.lay;
  assert.deepEqual(Object.keys(ports.products), []);
  assert.deepEqual(budget(bp), [120, 0, 120]);
  assert.equal(tiles.filter(t => t.block === 'combustion-generator').length, 2);
  assert.equal(rate(ports.items.coal), 1);
  const grid = tiles.find(t => t.x === ports.node[0] && t.y === ports.node[1]);
  assert.equal(grid.block, 'power-node');
  assert.equal(grid.config.links.length, 2);
  assert.ok(!tiles.some(t => t.block === 'power-source'));
  assert.match(bp.title, /120\/s gross/);
  assert.match(inflateSync(bp.bytes.subarray(5)).toString(), /Connect your grid to the power node/);
});

test('without a planet filter, a power request defaults to an exportable generator', async () => {
  const thermal = recipes.find(r => r.block === 'thermal-generator');
  const thermalFirst = calculator({ ...data, recipes: [thermal, ...recipes.filter(r => r !== thermal)] });
  const bp = await thermalFirst('power=100&p=');
  assert.deepEqual(budget(bp), [120, 0, 120]);
});

test('mixed exports keep the material outlet and count real placed load before promising net power', async () => {
  const bp = await get('silicon=1&power=40&gen=1&p=serpulo');
  assert.deepEqual(budget(bp), [120, 30, 90]); // no second implicit generator stack
  assert.equal(bp.lay.ports.products.silicon.rate, 1);
  assert.equal(rate(bp.lay.ports.items.coal), 2);
  assert.match(bp.title, /silicon/);
  assert.match(bp.title, /90\/s net at full load/);
  assert.equal(bp.startup, false);
  const self = await get('silicon=3&gen=1&p=serpulo');
  assert.deepEqual(budget(self), [60, 60, 0]);
});

test('net sizing rejects a fuel chain that consumes more than the generator makes', async () => {
  const bp = await get('silicon=1&power=500&use.power=steam-generator:spore-pod&p=serpulo');
  assert.match(bp.why[0], /needs at least 443.43 power\/s per generator, which only makes 379.5 power\/s/);
  assert.equal(bp.bytes, undefined);
});

test('steam net sizing brings enough fuel for all rounded generators and flags the powered coolant startup', async () => {
  const gross = await get('power=500&use.power=steam-generator:coal&p=serpulo');
  assert.deepEqual(budget(gross), [660, 180, 480]);
  const net = await get('power=500&gen=1&use.power=steam-generator:coal&p=serpulo');
  assert.deepEqual(budget(net).map(n => n * net.copies), [990, 270, 720]);
  assert.ok(Math.abs(rate(net.lay.ports.items.coal) * net.copies - 2) < 1e-9);
  assert.equal(net.lay.ports.liquids.water, undefined);
  assert.equal(net.startup, true);
  assert.match(inflateSync(net.bytes.subarray(5)).toString(), /temporary startup power/);
  const external = await get('power=500&gen=1&raw=water&use.power=steam-generator:coal&p=serpulo');
  assert.deepEqual(budget(external).map(n => n * external.copies), [660, 0, 660]);
  assert.equal(rate(external.lay.ports.liquids.water) * external.copies, 12);
  assert.equal(external.startup, false);
});

test('a burner cannot borrow a different flammable item from the mixed factory', async () => {
  const bp = await get('silicon=1&power=10&use.power=combustion-generator:pyratite&p=serpulo');
  assert.equal(bp.separatedFuel, true);
  assert.equal(bp.noExcess, true);
  assert.equal(bp.lay.ports.excess, null);
  assert.deepEqual(budget(bp), [84, 42, 42]);
  assert.equal(bp.startup, true);
});

test('unsafe or unsupported generators say why instead of exporting an unwired schematic', async () => {
  for (const [key, reason] of [
    ['thermal-generator', /hot tiles under its footprint/],
    ['impact-reactor', /1,500 power\/s of external startup power/],
    ['flux-reactor', /150 for full output/],
    ['combustion-generator:blast-compound', /blast compound can damage/]
  ]) {
    const bp = await get(`power=100&use.power=${key}&p=serpulo`);
    assert.match(bp.why[0], reason);
    assert.equal(bp.powerLimit, true);
    assert.equal(bp.bytes, undefined);
  }
});

test('tiled generators share a fuel inlet and report the merged grid budget', async () => {
  const getTiled = calculator(data, undefined, '(async () => Blueprint.tileCopies((await factoryBlueprint(nodes)).lay, 2))()');
  const lay = await getTiled('power=100&p=serpulo');
  assert.deepEqual(Object.values(lay.ports.generation), [240, 0, 240]);
  assert.deepEqual([...lay.ports.items.coal.map(p => p.rate)], [2]);
  assert.equal(lay.ports.powered.length, 4);
});

test('zero-draw factories ignore an implicit generator selection', async () => {
  const bp = await get('graphite=1&gen=1&use.power=thermal-generator&p=serpulo');
  assert.equal(bp.lay.ports.generation, undefined);
  assert.equal(bp.powerDraw, 0);
  assert.equal(bp.lay.ports.products.graphite.rate * bp.copies, 1);
});

test('shared internal extractor water is not rated as autonomous generator fuel', async () => {
  const bp = await get('blast-compound=1&power=300&use.power=steam-generator:coal&p=serpulo');
  assert.match(bp.why[0], /cannot share internally pumped water/);
  assert.equal(bp.bytes, undefined);
});
