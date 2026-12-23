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

test('oversized Serpulo vault layouts split without dropping vaults or output',
  { skip: !existsSync(wasm) && 'build blueprint WASM first' }, async () => {
    const bp = await calculator({ resources, blocks, recipes }, undefined, undefined, { backend: 'wasm' })(
      'silicon=120&p=serpulo&vault=1');
    assert.ok(bp.lay, JSON.stringify(bp.why));
    assert.ok(bp.lay.width <= 64 && bp.lay.height <= 64);
    assert.ok(bp.lay.ports.inputVaults.length > 0);
    assert.ok(bp.lay.tiles.some(t => t.block === 'unloader'));
    assert.equal(bp.lay.ports.products.silicon.rate * bp.copies, 120);
  });

test('high-rate melters recover when the first power grid cannot connect',
  { skip: !existsSync(wasm) && 'build blueprint WASM first' }, async () => {
    const planets = ['serpulo'];
    const data = {
      resources: { scrap: { id: 0, name: 'Scrap', type: 'item', planets },
        slag: { id: 1, name: 'Slag', type: 'liquid', planets } },
      blocks: { melter: { name: 'Melter', size: 1, power: 60 } },
      recipes: [{ key: 'melter', block: 'melter', kind: 'craft', inputs: { scrap: 6 },
        outputs: { slag: 12 }, power: 60, craftSeconds: 1 / 6, liquidCapacity: 10, planets }]
    };
    const bp = await calculator(data, undefined, undefined, { backend: 'wasm' })(
      'slag=900&p=serpulo&use.slag=melter');
    assert.ok(bp.lay, JSON.stringify(bp.why));
    assert.ok(bp.lay.ports.node);
    assert.equal(bp.lay.ports.products.slag.rate * bp.copies, 900);
  });

const calcData = new URL('../build/site/calc/data.json', import.meta.url);
test('compact T5 factories retain their payload chain, cooling choice and aggregate rate',
  { skip: !(existsSync(wasm) && existsSync(calcData)) && 'build site and blueprint WASM first' }, async () => {
    const data = JSON.parse(readFileSync(calcData, 'utf8'));
    for (const [unit, option, budget] of [
      ['corvus', '', 24000],
      ['reign', '&od=overdrive-dome', 15000],
      ['omura', '&raw=cryofluid', 16000]
    ]) {
      const bp = await calculator(data, undefined, undefined, { backend: 'wasm' })(
        unit + '=2&p=serpulo&u=min' + option);
      assert.ok(bp.lay, JSON.stringify(bp.why));
      const { tiles, ports, width, height } = bp.lay;
      assert.ok(width * height * bp.copies <= budget, unit);
      assert.ok(Math.abs(ports.products[unit].rate * bp.copies * 60 - 2) < 1e-9, unit);
      assert.equal(tiles.filter(t => t.block.endsWith('-reconstructor')).length, 4);
      assert.equal(tiles.some(t => t.block === 'cryofluid-mixer'), !option.includes('raw='));
      assert.equal(tiles.some(t => t.block === 'overdrive-dome'), option.includes('od='));
    }
  });
