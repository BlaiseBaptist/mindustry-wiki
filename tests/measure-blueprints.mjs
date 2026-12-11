// Run from the repo root after generating build/site (see README.md).
// node tests/measure-blueprints.mjs [output directory] [git ref for generator]
import { execFileSync } from 'node:child_process';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import vm from 'node:vm';

const [out = 'build/blueprint-measurements', ref] = process.argv.slice(2);
const read = file => readFileSync(file, 'utf8');
const source = file => ref ? execFileSync('git', ['show', `${ref}:${file}`], { encoding: 'utf8' }) : read(file);
const site = process.env.SITE ?? 'build/site';
const data = JSON.parse(read(join(site, 'calc/data.json')));
const { blocks } = JSON.parse(read(join(site, 'blueprints/data.json')));
const cases = read('tests/blueprint-sim-cases.txt').split('\n').filter(s => s && !s.startsWith('#'));
const calc = source('gen/calc.js');
const start = '  // events\n';
if (!calc.includes(start)) throw new Error('Cannot find calculator setup');
// Call the calculator's existing hash parser, planner and encoder without a DOM.
const script = new vm.Script(calc.slice(0, calc.indexOf(start)) +
  'readHash(); const { nodes, T } = compute(); return blueprint(T, nodes); })();', { filename: 'gen/calc.js' });
const generator = new vm.Script(source('gen/blueprint.js'), { filename: 'gen/blueprint.js' });

mkdirSync(out, { recursive: true });
const rows = [];
for (const entry of cases) {
  const [name, hash, seconds] = entry.split('|');
  const context = vm.createContext({
    fetch: async () => ({ json: async () => data }), location: { hash: '#' + hash },
    TextEncoder, URLSearchParams, Blob, Response, CompressionStream, btoa, console
  });
  generator.runInContext(context);
  const bp = await script.runInContext(context);
  if (!bp?.factory) throw new Error(`${name}: ${bp?.why?.join('; ') ?? 'no factory'}`);
  const materials = {}, buildings = {};
  for (const { b } of bp.tiles) {
    if (!blocks[b]) throw new Error(`${name}: no build cost for ${b}`);
    buildings[b] = (buildings[b] ?? 0) + 1;
    for (const [item, n] of Object.entries(blocks[b].req)) materials[item] = (materials[item] ?? 0) + n;
  }
  const inletCounts = Object.fromEntries([...Object.entries(bp.ports.items), ...Object.entries(bp.ports.liquids)]
    .map(([res, ps]) => [res, Array.isArray(ps) ? ps.length : 1]));
  rows.push({ name, size: `${bp.width}×${bp.height}`, area: bp.width * bp.height, blocks: bp.count,
    cost: Object.values(materials).reduce((a, b) => a + b, 0), copies: bp.copies, materials, buildings, inletCounts });
  writeFileSync(join(out, `${name}.b64`), bp.b64 + '\n');
  writeFileSync(join(out, `${name}.json`), JSON.stringify({ ports: bp.ports, raws: bp.raws }) + '\n');
  writeFileSync(join(out, `${name}.seconds`), seconds + '\n');
}
writeFileSync(join(out, 'metrics.json'), JSON.stringify({ version: data.version, cases: rows }, null, 2) + '\n');
console.log(`Mindustry ${data.version}; area, blocks, and material cost per schematic copy`);
console.table(rows.map(({ materials, buildings, inletCounts, ...row }) => row));
