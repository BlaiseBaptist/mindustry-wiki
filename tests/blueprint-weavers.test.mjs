import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readFileSync } from 'node:fs';
import { calculator } from './blueprint-calculator.mjs';

const wasm = new URL('../packages/blueprint/target/wasm32-unknown-unknown/release/blueprint.wasm', import.meta.url);
const gameData = (process.env.SITE ?? 'build/site') + '/calc/data.json';

test('phase weaver banks size unloaders for boost and keep full feeds plus one remainder', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  for (const [rate, boost, copies, machines, unloaders, area] of [
    [24, 'dome', 5, 4, 8, 605], [16, 'dome', 4, 4, 8, 484],
    [11, 'projector', 2, 8, 8, 264], [11, '', 3, 8, 8, 330]
  ]) {
    const bp = await generate(`phase-fabric=${rate}&p=serpulo${boost ? '&od=overdrive-' + boost : ''}`);
    const { tiles, ports, width, height } = bp.lay;
    assert.equal(bp.copies, copies);
    assert.ok(width * height * copies <= area);
    assert.equal(tiles.filter(t => t.block === 'phase-weaver').length, machines);
    assert.equal(tiles.filter(t => t.block === 'unloader').length, unloaders);
    assert.equal(ports.products['phase-fabric'].rate * copies, rate);
    for (const [item, factor] of [['thorium', 4], ['sand', 10]]) {
      const feeds = ports.items[item].map(p => p.rate);
      assert.ok(feeds.every(r => r <= 30) && feeds.filter(r => r < 30).length <= 1);
      assert.ok(Math.abs(feeds.reduce((a, b) => a + b) * copies - rate * factor) < 1e-9);
    }
    if (boost) assert.equal(ports.overdrive.targets.length, machines);
    if (boost === 'dome') {
      assert.equal(ports.overdrive.at.length, 1);
      for (const fuel of ['silicon', 'phase-fabric']) assert.ok(Math.abs(ports.items[fuel][0].rate - 0.22) < 1e-9);
    }
  }
});

test('tiled weavers isolate raw feeders and keep the no-excess alternate export', {
  skip: (!existsSync(wasm) || !existsSync(gameData)) && 'build the site and blueprint WASM first'
}, async () => {
  const generate = calculator(JSON.parse(readFileSync(gameData)), undefined, undefined, { backend: 'wasm' });
  const bp = await generate('phase-fabric=8&p=serpulo&nx=1');
  const { tiles, ports } = bp.tiled.lay;
  assert.equal(bp.tiled.copies, 2);
  assert.equal(ports.excess, null);
  // A belt immediately west of a sand inlet must not sit between the
  // neighbouring bank's weavers, where it can pick up phase fabric.
  for (const { at: [x, y], from } of ports.items.sand) {
    if (from !== 'west') continue;
    assert.ok(!tiles.some(t => t.block === 'phase-weaver' && [t.x, t.x + 1].includes(x - 1)
      && [t.y - 1, t.y + 2].includes(y)));
  }
  for (const { at: [x, y] } of ports.products['phase-fabric'].outlets) {
    assert.ok(!tiles.some(t => t.block === 'distributor' && t.x === x + 1 && [t.y, t.y + 1].includes(y)));
  }
  const fallback = await generate('phase-fabric=16&p=serpulo&nx=1');
  assert.equal(fallback.copies, 4);
  assert.equal(fallback.tiled.copies, 2);
  assert.equal(fallback.tiled.lay.ports.products['phase-fabric'].rate, 16);
});
