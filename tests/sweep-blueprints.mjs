// CHECK=1 SITE=build/site node tests/sweep-blueprints.mjs [output JSON] [generator git ref]
// NX=1 sweeps the jam-free (no excess) option instead.
import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { calculator } from './blueprint-calculator.mjs';

const [out = 'build/blueprint-sweep.json', ref] = process.argv.slice(2);
const data = JSON.parse(readFileSync(join(process.env.SITE ?? 'build/site', 'calc/data.json')));
const layout = calculator(data, ref, 'factoryBlueprint(nodes)');
const rows = [];
const allowed = (planets = [], planet) => !planet || !planets.length || planets.includes(planet);
for (const planet of ['serpulo', 'erekir', '']) {
  const targets = new Set();
  const cases = [];
  for (const r of data.recipes.filter(r => allowed(r.planets, planet))) for (const res of Object.keys(r.outputs)) {
    const resource = data.resources[res];
    if (!resource || !allowed(resource.planets, planet)) continue;
    if (!targets.has(res)) {
      targets.add(res);
      const rate = resource.type === 'unit' ? 1 / 60 : 1;
      cases.push({ res, rate, choice: 'default', hash: new URLSearchParams({ [res]: rate, p: planet }) });
    }
    const rate = r.outputs[res];
    cases.push({ res, rate, choice: r.key, hash: new URLSearchParams({ [res]: rate, p: planet, [`use.${res}`]: r.key }) });
    if (r.kind === 'craft' || r.kind === 'unit') cases.push({ res, rate: rate * 4, choice: r.key,
      hash: new URLSearchParams({ [res]: rate * 4, p: planet, [`use.${res}`]: r.key }) });
  }
  for (const { res, rate, choice, hash } of cases) {
    if (process.env.NX === '1') hash.set('nx', '1');
    let bp;
    try {
      bp = await layout(hash.toString());
    } catch (err) {
      bp = { why: [String(err)] };
    }
    rows.push({ planet: planet || 'any', res, choice, rate, hash: hash.toString(),
      ...(bp.lay ? { copies: bp.copies, area: bp.lay.width * bp.lay.height * bp.copies, tiled: !!bp.tiled } : { why: bp.why, ...(bp.powerLimit ? { powerLimit: true } : {}) }) });
  }
}
writeFileSync(out, JSON.stringify({ version: data.version, rows }, null, 2) + '\n');
const failed = rows.filter(r => r.why);
console.log(`${rows.length - failed.length}/${rows.length} wired · ${failed.length} blocked (details in ${out})`);
const counts = new Map();
for (const r of failed) for (const reason of r.why) counts.set(reason, (counts.get(reason) ?? 0) + 1);
console.table([...counts].sort((a, b) => b[1] - a[1]).map(([reason, cases]) => ({ reason, cases })));
if (process.env.CHECK === '1') {
  const outOfScope = [
    / needs map-specific placement or sector supply; extraction\/import isn't a factory output$/,
    / requires a generator\/grid design; the factory planner only wires production lines$/,
    / needs \d+(\.\d+)? heat per building; this planner doesn't route directional heat$/,
    / makes Heat, which the factory cannot route$/,
    / needs block-payload logistics, which this planner doesn't route$/,
    / needs separately delivered unit and block payloads(?: and \d+ assembler modules?)?$/,
    /^the recipe loop goes through Reinforced Pump, which must be supplied from outside$/
  ];
  const regressions = failed.filter(r => !(r.res === 'power' && r.powerLimit) &&
    (!r.why.length || r.why.some(why => !outOfScope.some(p => p.test(why)))));
  if (regressions.length) {
    console.error('Unexpected failures in production layouts:', regressions);
    process.exitCode = 1;
  }
}
