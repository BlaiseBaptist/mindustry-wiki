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

test('long oxide rows share one duct but meter water per chamber pair and drain each electrolyzer', options, async () => {
  for (const [rate, copies, width] of [[3.5, 1, 33], [11, 2, 51], [16, 4, 36], [24, 4, 54]]) {
    const bp = await make(`oxide=${rate}&raw=water&p=erekir`);
    assert.equal(bp.copies, copies);
    assert.ok(bp.lay.width <= width && bp.lay.height <= 6);
    const chambers = 2 * rate / copies;
    const groups = Math.ceil(chambers / 2);
    const { items, liquids, products, byproducts, powered } = bp.lay.ports;
    assert.deepEqual(Array.from(items.beryllium, p => p.rate), [rate / copies]);
    assert.equal(powered.length, groups + chambers);
    assert.equal(liquids.water.length, groups);
    assert.equal(byproducts.length, groups);
    for (const [i, water] of liquids.water.entries()) {
      const demand = 5 * Math.min(2, chambers - 2 * i);
      assert.ok(Math.abs(water.rate - demand) < 1e-5);
      const drain = byproducts[i];
      assert.deepEqual(Array.from(drain.resources), ['hydrogen']);
      assert.equal(drain.at[0], water.at[0] - 1);
      assert.equal(water.from, 'south');
      assert.equal(drain.at[1], water.at[1]);
    }
    assert.equal(products.oxide.outlets.length, chambers);
    assert.ok(products.oxide.outlets.every(p => p.rate === 0.5));
    if (rate === 11) {
      const { ports } = bp.tiled.lay;
      assert.equal(ports.products.oxide.outlets.length, chambers * copies);
      assert.equal(ports.byproducts.length, groups * copies);
      assert.equal(ports.items.beryllium[0].rate, rate);
    }
  }
});

test('a partially loaded chain falls back to balanced pairs, including tiled exports', options, async () => {
  const { copies, lay, tiled } = await make('oxide=1.75&raw=water&p=erekir');
  assert.equal(copies, 2);
  assert.equal(lay.ports.products.oxide.outlets.length, 2);
  assert.equal(tiled.lay.ports.products.oxide.outlets.length, 4);
  assert.ok(tiled.lay.ports.products.oxide.outlets.every(p => p.rate === 1.75 / 4));
});

test('fractional electrolysis divides water and both gas labels across independent machines', options, async () => {
  const { copies, lay } = await make('ozone=7.3&hydrogen=3.5&raw=water&p=erekir');
  assert.equal(copies, 1);
  assert.equal(lay.width * lay.height, 30);
  const { liquids, products, byproducts, powered } = lay.ports;
  assert.equal(powered.length, 2);
  assert.equal(byproducts.length, 0);
  assert.equal(liquids.water.length, 2);
  for (const water of liquids.water) assert.ok(Math.abs(water.rate - 9.125) < 1e-5);
  for (const [res, rate, side, minimum] of [['ozone', 7.3, 'north', false], ['hydrogen', 3.5, 'south', true]]) {
    const p = products[res];
    assert.equal(p.rate, rate);
    assert.equal(p.outlets.length, 2);
    for (const outlet of p.outlets) {
      assert.equal(outlet.rate, rate / 2);
      assert.equal(outlet.side, side);
      assert.equal(outlet.atLeast, minimum);
    }
  }
});

test('high-rate electrolysis tiles powered rows with a separate drain for every unused gas', options, async () => {
  for (const [name, rate, other, count] of [['hydrogen', 144, 'ozone', 24], ['ozone', 180, 'hydrogen', 45]]) {
    const { lay, copies, tiled } = await make(`${name}=${rate}&raw=water&p=erekir`);
    assert.equal(lay.width * lay.height * copies, 15 * count);
    assert.equal(tiled.copies, copies);
    const { liquids, products, byproducts, powered } = tiled.lay.ports;
    assert.equal(powered.length, count);
    assert.equal(liquids.water.length, count);
    assert.ok(liquids.water.every(p => Math.abs(p.rate - 10) < 1e-5));
    assert.equal(products[name].rate, rate);
    assert.equal(products[name].outlets.length, count);
    assert.equal(byproducts.length, count);
    assert.ok(byproducts.every(p => p.liquid && p.resources.length === 1 && p.resources[0] === other));
    const ports = [...liquids.water, ...products[name].outlets, ...byproducts];
    assert.equal(new Set(ports.map(p => p.at.join(','))).size, count * 3);
  }
});

test('tiled dual exports preserve per-minute targets and the fractional water budget', options, async () => {
  const { copies, tiled } = await make('hydrogen=7884&ozone=720&u=min&nx=1&use.hydrogen=electrolyzer&raw=water&p=erekir');
  assert.equal(copies, 2);
  const { liquids, products, byproducts } = tiled.lay.ports;
  assert.equal(byproducts.length, 0);
  assert.ok(Math.abs(liquids.water.reduce((sum, p) => sum + p.rate, 0) - 219) < 1e-5);
  for (const [res, rate] of [['hydrogen', 131.4], ['ozone', 12]]) {
    const { outlets } = products[res];
    assert.equal(outlets.length, 22);
    assert.ok(Math.abs(outlets.reduce((sum, p) => sum + p.rate, 0) - rate) < 1e-9);
    assert.ok(outlets.every(p => p.atLeast === (res === 'ozone')));
  }
});
