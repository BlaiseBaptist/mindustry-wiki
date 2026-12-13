import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { calculator } from './blueprint-calculator.mjs';

// v160.8 recipe data for the self-fueled extractor regression.
const data = JSON.parse(readFileSync(new URL('./fixtures/self-fuel-data.json', import.meta.url)));

test('a self-fueled dome can favor nearby fuel taps without losing output or coverage', async () => {
  const bp = await calculator(data)('cryofluid=30&use.water=water-extractor&od=overdrive-dome&odf=1&p=serpulo');
  assert.equal(bp.copies, 1);
  assert.ok(bp.lay.width * bp.lay.height <= 14 * 26); // previously 15 × 27
  assert.equal(bp.lay.ports.products.cryofluid.rate, 30);
  const od = bp.lay.ports.overdrive;
  assert.equal(od.at.length, 1);
  assert.equal(od.internal.length, 2);
  assert.ok(od.targets.length > 0);
  const [x, y] = od.at[0];
  for (const [a, b] of od.targets) assert.ok(Math.hypot(a + .5 - x, b + .5 - y) < od.range);
});
