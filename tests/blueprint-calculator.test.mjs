import { test } from 'node:test';
import assert from 'node:assert/strict';
import { calculator } from './blueprint-calculator.mjs';

const resources = Object.fromEntries(['water', 'titanium', 'cryofluid'].map((name, id) =>
  [name, { id, name, type: name === 'titanium' ? 'item' : 'liquid', planets: ['serpulo'] }]));
const blocks = {
  'water-extractor': { name: 'Water Extractor', size: 2, power: 90 },
  'cryofluid-mixer': { name: 'Cryofluid Mixer', size: 2, power: 60 }
};
const recipes = [
  { block: 'water-extractor', key: 'water-extractor', kind: 'pump', inputs: {}, outputs: { water: 6.6 }, power: 90, anywhere: true, planets: ['serpulo'] },
  { block: 'cryofluid-mixer', key: 'cryofluid-mixer', kind: 'craft', inputs: { water: 12, titanium: .5 },
    outputs: { cryofluid: 12 }, power: 60, planets: ['serpulo'] }
];
const data = { resources, blocks, recipes };

test('the calculator rounds groundwater to whole powered extractors and pipes them in', async () => {
  const hash = 'cryofluid=12&use.water=water-extractor&p=serpulo';
  const { lay, powerDraw, ground } = await calculator(data)(hash);
  assert.equal(lay.tiles.filter(t => t.block === 'water-extractor').length, 2);
  assert.equal(powerDraw, 240);
  assert.match(ground, /100%/);
  assert.equal(lay.ports.liquids.water, undefined);
  const { buildings, power } = await calculator(data, undefined, 'T')(hash);
  assert.equal(buildings['water-extractor'], 2);
  assert.equal(power, 240);
});

test('an unsupported factory never offers a loose schematic', async () => {
  const bp = await calculator(data, undefined, 'blueprint(nodes)')('cryofluid=12&raw=cryofluid&p=serpulo');
  assert.ok(bp.why?.length > 0);
  assert.equal(bp.bytes, undefined);
});
