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
