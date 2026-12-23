import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { originalCases, sizeCases } from './blueprint-size-cases.mjs';

test('the historical 1,000-case size benchmark preserves the original simulation fixtures in order', () => {
  const cases = originalCases();
  assert.equal(cases.length, 1000);
  assert.deepEqual(originalCases(), cases);
  const fixtures = readFileSync(new URL('./blueprint-sim-cases.txt', import.meta.url), 'utf8')
    .split(/\r?\n/).filter(s => s && !s.startsWith('#'));
  assert.equal(fixtures.length, 99);
  assert.deepEqual(cases.slice(0, 99).map(({ name, hash, seconds, repeat, startup }) =>
    [name, hash, seconds, repeat, startup].filter(x => x !== undefined).join('|')), fixtures);
  assert.ok(cases.slice(99).every(c => !c.seconds));
});

test('additional requests are distinct and cover both planets and layout modes', () => {
  const cases = originalCases();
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

test('Serpulo stress tests cover all seven unit trees and high-load production', () => {
  const cases = sizeCases();
  assert.equal(cases.length, 1000);
  assert.deepEqual(cases, sizeCases());
  assert.equal(new Set(cases.map(c => c.name)).size, cases.length);
  const requests = cases.map(({ hash }) => new URLSearchParams(hash));
  assert.ok(requests.every(p => p.get('p') === 'serpulo'));
  assert.equal(new Set(requests.map(p => { p.sort(); return String(p); })).size, cases.length);

  const units = requests.filter(p => p.get('u') === 'min');
  assert.equal(new Set(units.flatMap(p => [...p.keys()].filter(k => !['p', 'u', 'od', 'raw'].includes(k)))).size, 35);
  for (const unit of ['reign', 'corvus', 'toxopid', 'eclipse', 'oct', 'omura', 'navanax']) {
    const high = units.filter(p => Number(p.get(unit)) >= 5);
    assert.ok(high.some(p => !p.has('raw') && !p.has('od')), unit);
    assert.ok(high.some(p => p.has('od')), unit);
    assert.ok(high.some(p => p.get('raw') === 'cryofluid'), unit);
  }
  for (const res of ['surge-alloy', 'blast-compound', 'phase-fabric', 'silicon']) {
    for (const mode of ['nx', 'odf', 'od']) {
      assert.ok(requests.some(p => Number(p.get(res)) >= 120 && p.has(mode)), res + ':' + mode);
    }
  }
  for (const [res, rate] of [['power', 18000], ['cryofluid', 900], ['water', 900], ['oil', 900]]) {
    assert.ok(requests.some(p => Number(p.get(res)) >= rate), res);
  }
});

test('Erekir keeps its own requests, excluding mixed-planet fixtures', () => {
  const cases = sizeCases('erekir');
  assert.equal(cases.length, 183);
  assert.ok(cases.every(c => new URLSearchParams(c.hash).get('p') === 'erekir'));
  assert.throws(() => sizeCases('other'), /Unknown planet/);
});
