import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readFileSync } from 'node:fs';
import vm from 'node:vm';
import { calculator } from './blueprint-calculator.mjs';

const wasm = new URL('../packages/blueprint/target/wasm32-unknown-unknown/release/blueprint.wasm', import.meta.url);
const resources = Object.fromEntries(['coal', 'sand', 'silicon'].map((name, id) =>
  [name, { id, name, type: 'item', planets: ['serpulo'] }]));
const blocks = { 'silicon-smelter': { name: 'Silicon Smelter', size: 2, power: 30 } };
const recipes = [{ key: 'silicon-smelter', block: 'silicon-smelter', kind: 'craft', inputs: { coal: 1.5, sand: 3 }, outputs: { silicon: 1.5 }, power: 30, planets: ['serpulo'] }];

test('WASM calculator makes and encodes a factory', { skip: !existsSync(wasm) && 'build blueprint WASM first' }, async () => {
  const bp = await calculator({ resources, blocks, recipes }, undefined, undefined, { backend: 'wasm' })('silicon=1.5&p=serpulo');
  assert.ok(bp.lay, JSON.stringify(bp.why));
  assert.ok(bp.lay.tiles.some(t => t.block === 'silicon-smelter'));
  assert.equal(Buffer.from(bp.bytes.subarray(0, 4)).toString(), 'msch');
});

const gameData = (process.env.SITE ?? 'build/site') + '/calc/data.json';
test('folded surge banks keep on-site silicon and exact raw feeds in both outlet modes', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const inputs = { coal: 3, sand: 6, copper: 3, lead: 4, titanium: 2 };
  for (const [rate, count, maxArea] of [[16, 4, 392], [24, 5, 462]]) {
    for (const mode of ['', '&nx=1']) {
      const { copies, lay } = await generate(`surge-alloy=${rate}&p=serpulo${mode}`);
      assert.equal(copies, count);
      assert.ok(lay.width * lay.height <= maxArea);
      assert.ok(lay.tiles.some(t => t.block === 'silicon-smelter'));
      const { items, products, excess } = lay.ports;
      assert.equal(excess, null);
      assert.equal(products['surge-alloy'].rate * copies, rate);
      assert.deepEqual(Object.keys(items).sort(), Object.keys(inputs).sort());
      for (const [item, factor] of Object.entries(inputs)) {
        assert.equal(items[item].length, 1);
        assert.ok(Math.abs(items[item][0].rate * copies - rate * factor) < 1e-9);
      }
    }
  }
  // The smaller three-copy bank cannot share its inlets across seams. Keep
  // the split-sand, two-copy alternative available as a tiled export.
  const fallback = await generate('surge-alloy=11&p=serpulo&nx=1');
  assert.equal(fallback.copies, 3);
  assert.equal(fallback.tiled.copies, 2);
  assert.equal(fallback.tiled.lay.ports.excess, null);
});

test('fractional ground T5 trees size banks and meter their raw inputs at the requested rate', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const [unit, perMinute, banks, branches] of [
    ['reign', 0.53, 3, 3], ['toxopid', 0.75, 4, 2], ['reign', 0.91, 5, 3]
  ]) {
    const { copies, lay } = await generate(`${unit}=${perMinute}&p=serpulo&u=min&raw=cryofluid`);
    assert.equal(copies, 1);
    assert.ok(lay.width * lay.height <= banks * 12 * 63);
    assert.equal(lay.tiles.filter(t => t.block === 'exponential-reconstructor').length, branches);
    const { products, items, liquids } = lay.ports;
    assert.deepEqual(Object.keys(items).sort(), ['coal', 'copper', 'lead', 'sand', 'thorium', 'titanium']);
    assert.deepEqual(Object.keys(liquids).sort(), ['cryofluid', 'oil']);
    const rate = perMinute / 60 / banks;
    for (const [ports, factor] of [[products[unit].outlets, 1], [items.copper, 1500], [items.thorium, 1400]]) {
      assert.equal(ports.length, banks);
      for (const port of ports) assert.ok(Math.abs(port.rate - rate * factor) < 1e-9);
    }
  }
  // Below the minimum strip width, retain the ordinary copy search.
  const fallback = await generate('reign=0.4&p=serpulo&u=min&raw=cryofluid');
  assert.ok(fallback.lay && fallback.copies > 1);
});

test('the worker renders a high-rate factory from the calculator hash without the JS generator',
  { skip: !existsSync(wasm) && 'build blueprint WASM first', timeout: 15000 }, async () => {
    const { promise, resolve } = Promise.withResolvers();
    const context = vm.createContext({
      location: { search: '?v=test' }, console, URLSearchParams, TextEncoder, TextDecoder, btoa,
      fetch: async url => {
        if (url === '/assets/blueprint.wasm?v=test') return new Response(readFileSync(wasm));
        assert.equal(url, '/calc/data.json');
        return Response.json({ resources, blocks, recipes });
      },
      postMessage: result => resolve(structuredClone(result)),
      importScripts: url => {
        const filename = new URL(url, 'https://example.org').pathname.split('/').pop();
        return vm.runInContext(readFileSync(new URL('../gen/' + filename, import.meta.url), 'utf8'), context, { filename });
      }
    });
    context.self = context;
    context.importScripts('/assets/blueprint-worker.js');
    await context.onmessage({ data: { hash: '#silicon=123.75&p=serpulo' } });
    const bp = await promise;
    assert.ok(bp.lay, JSON.stringify(bp.why ?? bp.error));
    assert.ok(bp.busMax > 0);
    // A tiny standalone smelter would need 83 placements for the same rate.
    assert.equal(bp.copies, 1);
    assert.ok(bp.width <= 64 && bp.height <= 64);
    const silicon = bp.ports.products.silicon;
    assert.equal(silicon.rate, 123.75);
    assert.deepEqual(silicon.outlets.map(p => p.rate), [30, 30, 30, 30, 3.75]);
    assert.equal(Buffer.from(bp.b64, 'base64').subarray(0, 4).toString(), 'msch');
  });

test('spore rows share extractor water across uneven banks and keep stacked copies powered', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const [rate, copies, plants, pumps, area] of [
    [1.25, 1, 3, 6, 64], [5.25, 1, 9, 24, 230], [24, 3, 14, 37, 350]
  ]) {
    const bp = await generate(`spore-pod=${rate}&p=serpulo`);
    const { lay } = bp;
    assert.equal(bp.copies, copies);
    assert.ok(lay.width * lay.height <= area);
    assert.equal(lay.tiles.filter(t => t.block === 'cultivator').length, plants);
    assert.equal(lay.tiles.filter(t => t.block === 'water-extractor').length, pumps);
    assert.equal(lay.ports.powered.length, plants + pumps);
    assert.equal(Object.keys(lay.ports.liquids).length, 0);
    assert.equal(lay.ports.products['spore-pod'].rate * copies, rate);
    if (copies > 1) {
      assert.equal(bp.tiled.copies, copies);
      const { ports, tiles } = bp.tiled.lay;
      assert.equal(ports.products['spore-pod'].outlets.length, copies);
      assert.equal(ports.powered.length, (plants + pumps) * copies);
      for (const node of tiles.filter(t => t.block === 'power-node')) {
        assert.ok(node.config.links.length <= 10);
      }
    }
  }
  const { lay } = await generate('spore-pod=3.5&raw=water&p=serpulo');
  assert.ok(!lay.tiles.some(t => t.block === 'water-extractor'));
  assert.ok(Math.abs(lay.ports.liquids.water[0].rate - 105) < 1e-9);
});
