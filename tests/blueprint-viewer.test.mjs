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

test('library filters read Arc minimal labels and standard JSON, including quoted commas', () => {
  const { parseLabels, matchesTags } = mod.exports;
  const labels = [...parseLabels('[power,foo bar,"a,b",𐐀,a"b,a:b,@test,power]')];
  assert.deepEqual(labels, ['power', 'foo bar', 'a,b', '𐐀', 'a"b', 'a:b', '@test']);
  assert.deepEqual([...parseLabels(JSON.stringify(labels))], labels);
  assert.deepEqual([...parseLabels('{"oops":true}')], []);
  assert.deepEqual([...parseLabels('["unterminated]')], []);
  assert.equal(matchesTags(labels, ['power', 'a,b']), true);
  assert.equal(matchesTags(labels, ['power', 'other']), false);
  assert.equal(matchesTags([], ['power']), false);
  assert.equal(matchesTags([], []), true);
});
