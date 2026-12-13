// Reproduce the folded T5 layouts with stock v160.8 calculator data.
import assert from 'node:assert/strict';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { calculator } from './blueprint-calculator.mjs';

const [out = 'build/folded-unit-chain'] = process.argv.slice(2);
const data = JSON.parse(readFileSync(join(process.env.SITE ?? 'build/site', 'calc/data.json')));
const run = calculator(data);
const units = ['reign', 'toxopid', 'eclipse', 'corvus', 'oct', 'omura', 'navanax'];
const intermediates = ['silicon-smelter', 'graphite-press', 'kiln', 'plastanium-compressor', 'surge-smelter', 'phase-weaver'];
mkdirSync(out, { recursive: true });
const profiles = units.flatMap(res => [[res, 1, 5, res, 2], [res, .25, 2, `${res}-nominal`, 2]]);
for (const res of ['scepter', 'quad', 'vela']) profiles.push([res, 8 / 3, 5, res, 1]);
for (const [res, perMinute, count, id, coolantPorts] of profiles) {
  const rate = perMinute / 60;
  const tier = coolantPorts === 2 ? 'tetrative' : 'exponential';
  const hash = new URLSearchParams({ [res]: rate, p: 'serpulo' }).toString();
  const { lay, copies, bytes, why } = await run(hash);
  assert.ok(lay?.foldedLanes, `${res}: ${why ?? 'no folded layout'}`);
  assert.equal(copies, count);
  assert.equal(lay.ports.products[res].rate * copies, rate);
  assert.equal(lay.ports.overdrive, undefined);
  assert.equal(lay.ports.excess, null);
  assert.equal(lay.ports.liquids.cryofluid.length, coolantPorts);
  assert.ok(intermediates.slice(0, coolantPorts === 2 ? undefined : 4)
    .every(block => lay.tiles.some(t => t.block === block)));
  const at = new Map(lay.tiles.map(t => [`${t.x},${t.y}`, t]));
  for (const [item, ps] of Object.entries(lay.ports.items)) {
    assert.ok(ps.filter(p => p.rate < 30 - 1e-9).length <= 1, `${res}: ${item}`);
    for (const p of ps) {
      assert.ok(p.rate > 0 && p.rate <= 30 + 1e-9);
      const t = at.get(p.at.join());
      assert.equal(t.block, 'phase-conveyor');
      const [dx, dy] = t.config.point;
      assert.ok((dx === 0 || dy === 0) && Math.abs(dx) + Math.abs(dy) <= 12);
      assert.equal(at.get(`${t.x + dx},${t.y + dy}`).block, 'phase-conveyor');
    }
  }
  const pinned = await run(hash + `&use.${res}=${tier}-reconstructor%3A${res}`);
  assert.deepEqual(Buffer.from(pinned.bytes), Buffer.from(bytes));
  writeFileSync(join(out, `${id}.b64`), Buffer.from(bytes).toString('base64') + '\n');
  writeFileSync(join(out, `${id}.json`), JSON.stringify({ ports: lay.ports }) + '\n');
  console.log(`${id}: ${copies} × ${lay.width}×${lay.height} = ${copies * lay.width * lay.height} tiles`);
}
