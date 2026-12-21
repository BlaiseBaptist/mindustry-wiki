import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readFileSync } from 'node:fs';
import { calculator } from './blueprint-calculator.mjs';

const wasm = new URL('../packages/blueprint/target/wasm32-unknown-unknown/release/blueprint.wasm', import.meta.url);
const options = { skip: !existsSync(wasm) && 'build blueprint WASM first' };
const data = JSON.parse(readFileSync(new URL('./fixtures/erekir-mixed-data.json', import.meta.url)));
const make = calculator(data, undefined, undefined, { backend: 'wasm' });

test('oxide rows split fractional feeds, keep the bridge clear and isolate the gas ports', options, async () => {
  for (const [rate, area, chambers] of [[0.5, 36, 1], [0.75, 54, 2], [1, 54, 2]]) {
    const { copies, lay } = await make(`oxide=${rate}&raw=water&p=erekir`);
    assert.equal(copies, 1);
    assert.ok(lay.width * lay.height <= area);
    const { items, liquids, products, byproducts } = lay.ports;
    assert.deepEqual(Array.from(items.beryllium, p => p.rate), [rate]);
    assert.ok(Math.abs(liquids.water[0].rate - rate * 10) < 1e-5);
    assert.deepEqual(Array.from(byproducts[0].resources), ['hydrogen']);
    const outs = products.oxide.outlets ?? [products.oxide];
    assert.equal(outs.length, chambers);
    for (const out of outs) assert.equal(out.rate, rate / chambers);
    const gas = lay.tiles.find(t => t.block === 'electrolyzer');
    assert.ok(lay.tiles.some(t => t.block === 'beam-node' && t.x === gas.x && t.y === gas.y + 3));
    if (chambers === 2) {
      const sender = lay.tiles.find(t => t.block === 'duct-bridge');
      assert.equal(sender.x, gas.x - 1, 'bridge must not pick up oxide from the west chamber');
    }
  }
});

test('mixed Erekir rows keep three packed feeds and both products when tiled', options, async () => {
  const { copies, lay, tiled } = await make('silicon=3&oxide=3&raw=water&p=erekir');
  assert.equal(copies, 3);
  assert.ok(lay.width * lay.height * copies <= 216);
  assert.equal(tiled.copies, copies);
  const { items, products } = tiled.lay.ports;
  for (const [k, rate] of [['beryllium', 3], ['graphite', 0.75], ['sand', 3]]) {
    assert.deepEqual(Array.from(items[k], p => p.rate), [rate]);
  }
  for (const k of ['oxide', 'silicon']) {
    assert.equal(products[k].rate, 3);
    assert.equal(products[k].outlets.reduce((sum, p) => sum + p.rate, 0), 3);
  }
});

test('hydrogen exports replace the drain, but imported ozone still gets its own inlet', options, async () => {
  for (const raw of ['water', 'water,ozone']) {
    const { lay, copies } = await make(`hydrogen=6&oxide=1&raw=${raw}&p=erekir`);
    assert.equal(copies, 1);
    assert.equal(lay.ports.products.hydrogen.rate, 6);
    assert.equal(lay.ports.products.oxide.rate, 1);
    if (raw === 'water') {
      assert.ok(lay.width * lay.height <= 54);
      assert.equal(lay.ports.byproducts.length, 0);
    } else {
      assert.ok(lay.ports.liquids.ozone[0].rate >= 4);
      assert.deepEqual(Array.from(lay.ports.byproducts[0].resources), ['ozone']);
    }
  }
});
