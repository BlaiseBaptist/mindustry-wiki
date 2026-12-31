// node explore/chains/measure.mjs OUT NAME=HASH …   what the calculator builds today for a chain request.
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { calculator } from '../../tests/blueprint-calculator.mjs';
const [out, ...jobs] = process.argv.slice(2);
mkdirSync(out, { recursive: true });
const data = JSON.parse(readFileSync('build/site/calc/data.json'));
const { blocks } = JSON.parse(readFileSync('build/site/blueprints/data.json'));
const run = calculator(data, undefined, undefined, { backend: 'wasm' });
for (const job of jobs) {
  const i = job.indexOf('='), name = job.slice(0, i), hash = job.slice(i + 1);
  let bp;
  try { bp = await run(hash); } catch (e) { console.log(name, 'ERROR', String(e).slice(0, 200)); continue; }
  if (!bp?.lay) { console.log(name, 'NONE', bp?.why?.join('; ')); continue; }
  const { lay, copies } = bp;
  let cost = 0; const n = {};
  for (const t of lay.tiles) { n[t.block] = (n[t.block] ?? 0) + 1; for (const c of Object.values(blocks[t.block].req)) cost += c; }
  const area = lay.width * lay.height;
  writeFileSync(`${out}/${name}.b64`, Buffer.from(bp.bytes).toString('base64') + '\n');
  writeFileSync(`${out}/${name}.json`, JSON.stringify({ ports: lay.ports, lay }) + '\n');
  console.log([name, `${lay.width}x${lay.height}`, area, 'copies', copies, 'score', +(area * copies * 1.2 ** (copies - 1)).toFixed(1), 'cost', cost, JSON.stringify(n)].join(' '));
}
