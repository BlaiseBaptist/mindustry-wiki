import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { runInNewContext } from 'node:vm';

const mod = {};
runInNewContext(readFileSync(new URL('../gen/blueprints.js', import.meta.url), 'utf8'), { module: mod });

test('the library viewer only draws connected, aligned bridge links', () => {
  const { validBridge } = mod.exports;
  const from = { block: 'bridge-conveyor', x: 1, y: 1 };
  assert.equal(validBridge(from, undefined), false);
  assert.equal(validBridge(from, { ...from, x: 0, y: 0 }), false);
  assert.equal(validBridge(from, { ...from, x: 6 }), false);
  assert.equal(validBridge(from, { ...from, x: 5, block: 'bridge-conduit' }), false);
  assert.equal(validBridge(from, { ...from, x: 5 }), true);
});
