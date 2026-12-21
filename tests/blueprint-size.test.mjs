import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { sizeCases } from './blueprint-size-cases.mjs';

test('the 1,000-case size benchmark preserves the original simulation fixtures in order', () => {
  const cases = sizeCases();
  assert.equal(cases.length, 1000);
  assert.deepEqual(sizeCases(), cases);
  const fixtures = readFileSync(new URL('./blueprint-sim-cases.txt', import.meta.url), 'utf8')
    .split(/\r?\n/).filter(s => s && !s.startsWith('#'));
  assert.equal(fixtures.length, 99);
  assert.deepEqual(cases.slice(0, 99).map(({ name, hash, seconds, repeat, startup }) =>
    [name, hash, seconds, repeat, startup].filter(x => x !== undefined).join('|')), fixtures);
  assert.ok(cases.slice(99).every(c => !c.seconds));
});

test('additional requests are distinct and cover both planets and layout modes', () => {
  const cases = sizeCases();
  const names = new Set(), requests = new Set();
  for (const { name, hash } of cases) {
    assert.match(name, /^[\w.-]+$/);
    assert.ok(!names.has(name), name);
    names.add(name);
    const params = new URLSearchParams(hash);
    params.sort();
    // The original suite deliberately tests two reversed target orders.
    if (name.startsWith('size-')) assert.ok(!requests.has(String(params)), name);
    requests.add(String(params));
  }
  const extra = cases.slice(99).map(c => new URLSearchParams(c.hash));
  for (const [key, value] of [['p', 'serpulo'], ['p', 'erekir'], ['u', 'min'], ['nx', '1'],
    ['vault', '1'], ['odf', '1'], ['od', 'overdrive-dome'], ['power', null]]) {
    assert.ok(extra.filter(p => value === null ? p.has(key) : p.get(key) === value).length >= 10, key);
  }
});
