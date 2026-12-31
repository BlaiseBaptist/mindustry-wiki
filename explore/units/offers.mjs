// What the calculator offers for units: node explore/units/offers.mjs OUT.json [UNIT...]
// Needs build/site and the blueprint WASM (./build.sh). Rates are units a minute. Two kinds of request:
// tree (sand, coal, lead ... from outside) and parts (silicon, graphite, metaglass from outside as well).
import { readFileSync, writeFileSync } from 'node:fs';
import { fork } from 'node:child_process';
import { calculator } from '../../tests/blueprint-calculator.mjs';

const tiers = {
  1: ['dagger', 'crawler', 'nova', 'flare', 'mono', 'risso', 'retusa'],
  2: ['mace', 'atrax', 'pulsar', 'horizon', 'poly', 'minke', 'oxynoe'],
  3: ['fortress', 'spiroct', 'quasar', 'zenith', 'mega', 'bryde', 'cyerce'],
  4: ['scepter', 'arkyid', 'vela', 'antumbra', 'quad', 'sei', 'aegires'],
  5: ['reign', 'toxopid', 'corvus', 'eclipse', 'oct', 'omura', 'navanax'],
};
const rates = { 1: [0.5, 1, 1.4, 2, 3, 3.9, 5.8, 7.8, 11.7], 2: [0.5, 1, 1.4, 2, 3, 3.9, 5.8, 7.8], 3: [0.5, 1, 1.5, 1.9, 3, 4], 4: [0.1, 0.25, 0.5, 1], 5: [0.1, 0.2, 0.25, 0.5] };
const parts = 'raw=silicon,graphite,metaglass';

async function work(jobs, send) {
  const data = JSON.parse(readFileSync('build/site/calc/data.json', 'utf8'));
  const { blocks } = JSON.parse(readFileSync('build/site/blueprints/data.json', 'utf8'));
  const plan = calculator(data, undefined, undefined, { backend: 'wasm' });
  for (const j of jobs) {
    let bp, why;
    try { bp = await plan(`${j.unit}=${j.rate}&p=serpulo&u=min` + (j.kind === 'parts' ? '&' + parts : '')); why = bp?.why?.join('; '); } catch (e) { why = String(e); }
    if (!bp?.lay) { send({ ...j, why: why ?? 'none' }); continue; }
    const { lay, copies } = bp;
    const cost = lay.tiles.reduce((n, t) => n + Object.values(blocks[t.block].req).reduce((a, b) => a + b, 0), 0);
    send({ ...j, w: lay.width, h: lay.height, copies, score: +(lay.width * lay.height * copies * 1.2 ** (copies - 1)).toFixed(2), cost,
      inlets: Object.values(lay.ports.items).flat().length, tiles: lay.tiles, ports: lay.ports });
  }
}

if (process.send) {
  process.on('message', async jobs => { await work(jobs, r => process.send(r)); process.send('end'); });
} else {
  const [out, ...only] = process.argv.slice(2);
  const jobs = [];
  for (const [tier, units] of Object.entries(tiers)) for (const unit of units) {
    if (only.length && !only.includes(unit) && !only.includes('t' + tier)) continue;
    for (const rate of rates[tier]) for (const kind of ['tree', 'parts']) jobs.push({ tier: +tier, unit, rate, kind });
  }
  const all = []; const n = 4;
  await Promise.all(Array.from({ length: n }, (_, k) => new Promise(done => {
    const p = fork(process.argv[1], [], { execArgv: [] });
    p.on('message', r => { if (r === 'end') { p.kill(); done(); } else all.push(r); });
    p.send(jobs.filter((_, i) => i % n === k));
  })));
  const at = r => jobs.findIndex(j => j.unit === r.unit && j.rate === r.rate && j.kind === r.kind);
  all.sort((a, b) => at(a) - at(b));
  writeFileSync(out, JSON.stringify(all));
  for (const r of all) console.log([r.tier, r.unit, r.kind, r.rate, r.why ?? `${r.w}x${r.h} x${r.copies} score ${r.score} cost ${r.cost} inlets ${r.inlets}`].join('\t'));
}
