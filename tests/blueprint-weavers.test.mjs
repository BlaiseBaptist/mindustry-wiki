import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readFileSync } from 'node:fs';
import { calculator } from './blueprint-calculator.mjs';

const wasm = new URL('../packages/blueprint/target/wasm32-unknown-unknown/release/blueprint.wasm', import.meta.url);
const gameData = (process.env.SITE ?? 'build/site') + '/calc/data.json';

// Whoever builds a copy connects every inlet by hand: any number of full phase links, then one part-full.
function assertPacked(items, name) {
  for (const [item, ports] of Object.entries(items)) {
    assert.ok(ports.every(p => p.rate <= 30 + 1e-9), `${name} ${item}`);
    assert.ok(ports.filter(p => p.rate < 30 - 1e-9).length <= 1, `${name} ${item}`);
  }
}

test('phase weavers have the machines, boost and feeds their rate needs, with one part-full inlet per item', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const [rate, boost, mult, maxTiles] of [
    [24, 'dome', 2.5, 440], [16, 'dome', 2.5, 352], [11, 'projector', 1.5, 220], [11, '', 1, 180], [60, '', 1, 925]
  ]) {
    const name = `phase-fabric=${rate} ${boost}`;
    const bp = await generate(`phase-fabric=${rate}&p=serpulo${boost ? '&od=overdrive-' + boost : ''}`);
    const { tiles, ports, width, height } = bp.lay;
    assert.ok(width * height * bp.copies <= maxTiles, name);
    assert.ok(Math.abs(ports.products['phase-fabric'].rate * bp.copies - rate) < 1e-9, name);
    const machines = tiles.filter(t => t.block === 'phase-weaver').length;
    assert.ok(machines * 0.5 * mult >= rate / bp.copies - 1e-9, name);
    assertPacked(ports.items, name);
    for (const [item, factor] of [['thorium', 4], ['sand', 10]]) {
      const total = ports.items[item].reduce((s, p) => s + p.rate, 0);
      assert.ok(Math.abs(total * bp.copies - rate * factor) < 1e-9, `${name} ${item}`);
    }
    if (boost) assert.equal(ports.overdrive.targets.length, machines, name);
    if (boost === 'dome') {
      assert.equal(ports.overdrive.at.length, 1);
      for (const fuel of ['silicon', 'phase-fabric']) assert.ok(Math.abs(ports.items[fuel][0].rate - 0.22) < 1e-9);
    }
  }
});

test('joined weavers isolate raw feeders and keep one part-full inlet per item', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const rate of [8, 12.5, 16]) {
    const name = `phase-fabric=${rate}`;
    const bp = await generate(`phase-fabric=${rate}&p=serpulo&nx=1`);
    const { tiles, ports } = bp.tiled.lay;
    assert.equal(ports.excess, null, name);
    assertPacked(bp.lay.ports.items, name);
    assertPacked(ports.items, `${name} joined`);
    // A belt that feeds an inlet must not stand beside a weaver, where it can pick up phase fabric.
    const beside = ([x, y]) => tiles.some(t => t.block === 'phase-weaver'
      && (([t.x - 1, t.x + 2].includes(x) && [t.y, t.y + 1].includes(y))
        || ([t.y - 1, t.y + 2].includes(y) && [t.x, t.x + 1].includes(x))));
    const step = { west: [-1, 0], east: [1, 0], south: [0, -1], north: [0, 1] };
    for (const { at: [x, y], from } of Object.values(ports.items).flat()) {
      assert.ok(!beside([x + step[from][0], y + step[from][1]]), `${name} ${x},${y}`);
    }
    for (const { at: [x, y] } of ports.products['phase-fabric'].outlets) {
      assert.ok(!tiles.some(t => t.block === 'distributor' && t.x === x + 1 && [t.y, t.y + 1].includes(y)), name);
    }
    assert.ok(Math.abs(ports.products['phase-fabric'].rate - rate) < 1e-9, name);
  }
});
