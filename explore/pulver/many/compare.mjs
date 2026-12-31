#!/usr/bin/env node
// The calculator's blueprint for 1 to N pulverizers of sand from scrap, one line of JSON each.
//   SITE=build/site node explore/pulver/many/compare.mjs FROM TO [STEP] > calculator.jsonl     (after ./build.sh)
// A line has the rate, the size and the number of copies, score = tiles * 1.2^(copies-1), and the cost of all copies.
import { readFileSync } from 'node:fs';
import { calculator } from '../../../tests/blueprint-calculator.mjs';
const site = process.env.SITE ?? 'build/site';
const data = JSON.parse(readFileSync(`${site}/calc/data.json`, 'utf8')), costs = JSON.parse(readFileSync(`${site}/blueprints/data.json`, 'utf8')).blocks;
const run = calculator(data, undefined, undefined, { backend: 'wasm' });
const [from, to, step] = [...process.argv.slice(2).map(Number), 1];
for (let n = from; n <= to; n += step) {
  let bp, why;
  try { bp = await run(`sand=${n * 1.5}&p=serpulo&use.sand=pulverizer&raw=scrap`); } catch (e) { why = String(e); }
  if (!bp?.lay) { console.log(JSON.stringify({ n, rate: n * 1.5, why: why ?? bp?.why?.join('; ') })); continue; }
  const { lay: { width, height, tiles }, copies } = bp;
  let cost = 0, machines = 0;
  for (const t of tiles) { machines += t.block === 'pulverizer'; for (const c of Object.values(costs[t.block].req)) cost += c; }
  console.log(JSON.stringify({ n, rate: n * 1.5, width, height, copies, machines, tiles: width * height * copies, score: +(width * height * copies * 1.2 ** (copies - 1)).toFixed(2), cost: cost * copies }));
}
