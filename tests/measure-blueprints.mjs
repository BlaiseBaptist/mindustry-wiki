// Run from the repo root after generating build/site (see README.md).
// node tests/measure-blueprints.mjs [--sim-only] [--legacy] [output directory] [git ref for legacy generator]
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { calculator } from './blueprint-calculator.mjs';
import { simulationCases, sizeCases } from './blueprint-size-cases.mjs';

const args = process.argv.slice(2);
const simOnly = args.includes('--sim-only');
const [out = 'build/blueprint-measurements', ref] = args.filter(a => a !== '--legacy' && a !== '--sim-only');
const legacy = args.includes('--legacy') || Boolean(ref);
if (legacy && !existsSync('packages/nn_packer/target/wasm32-unknown-unknown/release/nn_packer.wasm')) {
  throw new Error('Build nn_packer WASM before measuring the legacy baseline');
}
const options = { backend: legacy ? 'legacy' : 'wasm' };
const read = file => readFileSync(file, 'utf8');
const site = process.env.SITE ?? 'build/site';
const data = JSON.parse(read(join(site, 'calc/data.json')));
const { blocks } = JSON.parse(read(join(site, 'blueprints/data.json')));
const cases = simOnly ? simulationCases() : sizeCases();
mkdirSync(out, { recursive: true });
// Use a fresh VM process per case, like the one-shot browser worker. Repeated
// loads of the legacy WASM module in separate vm contexts can crash Node.
if (process.env.BP_CASE === undefined) {
  const rows = new Array(cases.length);
  const queue = cases.keys();
  const run = promisify(execFile);
  let measured = 0;
  await Promise.all(Array.from({ length: 4 }, async () => {
    for (const i of queue) {
      const { stdout } = await run(process.execPath, process.argv.slice(1), {
        env: { ...process.env, BP_CASE: String(i) }
      });
      rows[i] = JSON.parse(stdout);
      if (++measured % 100 === 0) console.error(`Measured ${measured}/${cases.length}`);
    }
  }));
  const blocked = rows.filter(r => r.why);
  const sum = value => blocked.length ? null : rows.reduce((n, r) => n + value(r), 0);
  const totalArea = sum(r => r.area * r.copies);
  const totalCopies = sum(r => r.copies);
  const placementScore = sum(r => r.area * r.copies * 1.2 ** (r.copies - 1));
  const metrics = { version: data.version, requested: rows.length, wired: rows.length - blocked.length,
    totalArea, totalCopies, placementScore, cases: rows };
  writeFileSync(join(out, 'metrics.json'), JSON.stringify(metrics, null, 2) + '\n');
  const totals = blocked.length ? 'incomplete; totals withheld' : `${totalArea} tiles, ${totalCopies} copies, score ${placementScore}`;
  console.log(`Mindustry ${data.version}; ${metrics.wired}/${metrics.requested} wired; ${totals}`);
  if (simOnly) console.table(rows.map(({ materials, buildings, inletCounts, hash, ...row }) => row));
  else if (blocked.length) console.table(blocked);
  if (blocked.length && !ref) process.exitCode = 1;
} else {
  const blueprint = calculator(data, ref, undefined, options);
  const { name, hash, seconds, repeat, startup } = cases[Number(process.env.BP_CASE)];
  const bp = await blueprint(hash);
  if (!bp?.lay) {
    const why = bp?.why?.join('; ') ?? 'no factory';
    console.log(JSON.stringify({ name, hash, why }));
    process.exit(0);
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
  const row = { name, hash, size: `${lay.width}×${lay.height}`, area: lay.width * lay.height, blocks: lay.tiles.length,
    cost: Object.values(materials).reduce((a, b) => a + b, 0), copies: bp.copies, materials, buildings, inletCounts,
    ...(bp.tiled ? { tiled: `${bp.tiled.lay.width}×${bp.tiled.lay.height}` } : {}) };
  const write = (suffix, { bytes, lay }) => {
    writeFileSync(join(out, `${name}${suffix}.b64`), Buffer.from(bytes).toString('base64') + '\n');
    writeFileSync(join(out, `${name}${suffix}.json`), JSON.stringify({ ports: lay.ports, ...(startup ? { startupSeconds: Number(startup) } : {}) }) + '\n');
    writeFileSync(join(out, `${name}${suffix}.seconds`), seconds + '\n');
  };
  if (seconds) {
    write('', bp);
    if (bp.tiled) write('-tiled', bp.tiled);
  }
  if (repeat && !ref) {
    const tiled = await calculator(data, ref, `(async () => {
      const { lay: single } = await factoryBlueprint(nodes);
      const lay = Blueprint.tileCopies(single, ${Number(repeat)});
      if (!lay) throw new Error('Expected a safe tiled layout');
      const bytes = await Blueprint.encode(lay, { name: 'Tiled simulation fixture', description: '' }, contentIds(), deflate);
      return { lay, bytes };
    })()`, options)(hash);
    write(`-${repeat}-tiled`, tiled);
  }
  console.log(JSON.stringify(row));
}
