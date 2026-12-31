// Compares every calculator result with an older checkout:
//   node explore/wiring/compare.mjs OLD_CHECKOUT OLD_DATA.json NEW_DATA.json inputs|full SHARD SHARDS [stride]
// Requests: all recipes at the rates of tests/sweep-blueprints.mjs, both request lists of
// tests/blueprint-size-cases.mjs, and silicon alone at many rates and with every option. "full" compares whole
// results (blocks, ports, texts, bytes, tiled file) from the WASM generator that the site uses, which is slow.
// "inputs" stops at the generator and compares all it is given; it is a fixed function of that, and behind it only
// the file encoder has changed. The only allowed differences are the requests that a row of the table answers, and
// that a file stores a bridge without a link as linked to nowhere: files are compared without those links. With "generators on" the first of two generator calls can be such a request, so a difference in the
// inputs is checked in full. stride n takes every nth request.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { withoutNowhere } from '../../tests/helpers/bridge-links.mjs';

const [old, oldData, newData, mode, shard, shards, stride = 1] = process.argv.slice(2);
const json = f => JSON.parse(readFileSync(f, 'utf8'));
const here = process.cwd(), datas = { old: json(oldData), new: json(newData) };
const load = async (root, data, mode) => {
  process.chdir(root); // the harness reads gen/ from the working directory
  const { calculator } = await import(pathToFileURL(resolve(root, 'tests/blueprint-calculator.mjs')));
  const make = calculator(data, undefined, `(async () => { ${mode === 'inputs' ? "Blueprint.factory = (plan, opts) => { throw JSON.stringify([plan, [...plan.source], [...plan.credits], opts]); };" : ''}
    return { bp: await blueprint(nodes), T }; })()`, { backend: 'wasm' });
  return make;
};
const before = await load(resolve(here, old), datas.old, mode);
const after = await load(here, datas.new, mode);
const full = [await load(resolve(here, old), datas.old, 'full'), await load(here, datas.new, 'full')];
process.chdir(here);
const { originalCases, sizeCases } = await import(pathToFileURL(resolve(here, 'tests/blueprint-size-cases.mjs')));

const hashes = new Set();
const D = datas.new, on = (planets = [], p) => !p || !planets.length || planets.includes(p);
for (const p of ['serpulo', 'erekir', '']) for (const r of D.recipes.filter(r => on(r.planets, p))) for (const res of Object.keys(r.outputs)) {
  if (!D.resources[res] || !on(D.resources[res].planets, p)) continue;
  hashes.add(`${res}=${D.resources[res].type === 'unit' ? 1 / 60 : 1}&p=${p}`);
  for (const n of [1, 4]) hashes.add(new URLSearchParams({ [res]: r.outputs[res] * n, p, [`use.${res}`]: r.key }).toString());
}
for (const c of [...originalCases(), ...sizeCases()]) hashes.add(c.hash);
for (const rate of [0, 0.1, 0.75, 1, 1.5, 1.6, 2, 3, 3.1, 4, 4.5, 4.51, 5, 6, 7.5, 9, 12, 15, 30])
  for (const more of ['', '&nx=1', '&vault=1', '&gen=1', '&scrap=1', '&od=overdrive-projector', '&od=overdrive-dome&odf=1', '&graphite=1', '&use.sand=pulverizer', '&boost=1'])
    for (const p of ['serpulo', 'erekir', '']) hashes.add(`silicon=${rate}${more}&p=${p}`);

const bare = v => JSON.stringify(v, (k, x) => typeof x === 'function' ? undefined : x);
const plain = v => v.why ? v : { ...v, b64: '', bytes: withoutNowhere(v.bytes).toString('hex'), tiled: v.tiled && { ...v.tiled, bytes: withoutNowhere(v.tiled.bytes).toString('hex') } };
const digest = v => createHash('sha256').update(bare(plain(v))).digest('hex');
let same = 0, unwired = 0;
const changed = [], bad = [], known = {};
const quiet = console.error; console.error = () => {};
for (const hash of [...hashes].filter((_, i) => i % stride === 0).filter((_, i) => i % shards === +shard)) {
  const [a, b] = [await before(hash), await after(hash)];
  assert.equal(bare(a.T), bare(b.T), hash); // building counts and power never change
  const row = b.bp.known;
  if (row) {
    known[row.print.name] = (known[row.print.name] ?? 0) + 1;
    const area = f => f.width * f.height * f.copies * 1.2 ** (f.copies - 1);
    changed.push([hash, a.bp.why ? mode === 'inputs' ? 'generator' : a.bp.why : `${a.bp.copies} x ${a.bp.width}x${a.bp.height}`, `${b.bp.copies} x ${b.bp.width}x${b.bp.height}`]);
    if (a.bp.known && a.bp.b64 !== b.bp.b64) bad.push(`${hash}: other file than before`);
    if (!a.bp.why && area(b.bp) > area(a.bp) + 1e-9) bad.push(`${hash}: worse score than before`);
  } else if (digest(a.bp) !== digest(b.bp) && (mode === 'full' || digest((await full[0](hash)).bp) !== digest((await full[1](hash)).bp))) bad.push(hash);
  else { same++; if (b.bp.why) unwired++; }
}
console.error = quiet;
console.log(JSON.stringify({ same, unwired, known, changed, bad }));
if (bad.length) process.exitCode = 1;
