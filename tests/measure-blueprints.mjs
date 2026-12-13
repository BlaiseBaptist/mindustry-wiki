// Run from the repo root after generating build/site (see README.md).
// node tests/measure-blueprints.mjs [output directory] [git ref for generator]
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { calculator } from './blueprint-calculator.mjs';

const [out = 'build/blueprint-measurements', ref] = process.argv.slice(2);
const read = file => readFileSync(file, 'utf8');
const site = process.env.SITE ?? 'build/site';
const data = JSON.parse(read(join(site, 'calc/data.json')));
const { blocks } = JSON.parse(read(join(site, 'blueprints/data.json')));
const cases = read('tests/blueprint-sim-cases.txt').split('\n').filter(s => s && !s.startsWith('#'));
const blueprint = calculator(data, ref);

mkdirSync(out, { recursive: true });
const rows = [];
for (const entry of cases) {
  const [name, hash, seconds, repeat, startup] = entry.split('|');
  const bp = await blueprint(hash);
  if (!bp?.lay) {
    const why = bp?.why?.join('; ') ?? 'no factory';
    if (!ref) throw new Error(`${name}: ${why}`);
    rows.push({ name, why });
    continue;
  }
  const { lay } = bp;
  const materials = {}, buildings = {};
  for (const { block: b } of lay.tiles) {
    if (!blocks[b]) throw new Error(`${name}: no build cost for ${b}`);
    buildings[b] = (buildings[b] ?? 0) + 1;
    for (const [item, n] of Object.entries(blocks[b].req)) materials[item] = (materials[item] ?? 0) + n;
  }
  const inletCounts = Object.fromEntries([...Object.entries(lay.ports.items), ...Object.entries(lay.ports.liquids)]
    .map(([res, ps]) => [res, Array.isArray(ps) ? ps.length : 1]));
  rows.push({ name, size: `${lay.width}×${lay.height}`, area: lay.width * lay.height, blocks: lay.tiles.length,
    cost: Object.values(materials).reduce((a, b) => a + b, 0), copies: bp.copies, materials, buildings, inletCounts,
    ...(bp.tiled ? { tiled: `${bp.tiled.lay.width}×${bp.tiled.lay.height}` } : {}) });
  const write = (suffix, { bytes, lay }) => {
    writeFileSync(join(out, `${name}${suffix}.b64`), Buffer.from(bytes).toString('base64') + '\n');
    writeFileSync(join(out, `${name}${suffix}.json`), JSON.stringify({ ports: lay.ports, ...(startup ? { startupSeconds: Number(startup) } : {}) }) + '\n');
    writeFileSync(join(out, `${name}${suffix}.seconds`), seconds + '\n');
  };
  write('', bp);
  if (bp.tiled) write('-tiled', bp.tiled);
  if (repeat && !ref) {
    const tiled = await calculator(data, ref, `(async () => {
      const { lay: single } = await factoryBlueprint(nodes);
      const lay = Blueprint.tileCopies(single, ${Number(repeat)});
      if (!lay) throw new Error('Expected a safe tiled layout');
      const bytes = await Blueprint.encode(lay, { name: 'Tiled simulation fixture', description: '' }, contentIds(), deflate);
      return { lay, bytes };
    })()`)(hash);
    write(`-${repeat}-tiled`, tiled);
  }
}
writeFileSync(join(out, 'metrics.json'), JSON.stringify({ version: data.version, cases: rows }, null, 2) + '\n');
console.log(`Mindustry ${data.version}; area, blocks, and material cost per schematic copy`);
console.table(rows.map(({ materials, buildings, inletCounts, ...row }) => row));
