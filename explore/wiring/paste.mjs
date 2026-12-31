// Pastes every offered file twice, side by side, in the real game (explore/paste/PasteMore.java, unchanged from
// claude/bend2-paste 99a01bc) and compares the bridge links that stand with those in the file.
//   node explore/wiring/paste.mjs CHECKOUT DATA SHARD SHARDS
// Needs Java, vendor/server-release.jar (v160.9) and vendor/assets/bundles.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { RANGE, tilesOf } from '../../tests/helpers/bridge-links.mjs';
const [checkout, dataFile, shard, shards] = process.argv.slice(2), root = resolve(import.meta.dirname, '../..');
const { calculator } = await import(`${checkout}/tests/blueprint-calculator.mjs`);
const { recipes, chains } = JSON.parse(readFileSync(`${root}/explore/baseline/results.json`, 'utf8'));
const data = JSON.parse(readFileSync(dataFile, 'utf8'));
process.chdir(checkout);
const make = calculator(data, undefined, undefined, { backend: 'wasm' });
const jobs = [], rows = [...recipes, ...chains].flatMap(r => r.rows ?? [r]).filter(r => r.hash).filter((_, i) => i % shards === +shard);
let big = 0;
for (const r of rows) {
  const bp = await make(r.hash);
  for (const [kind, lay, bytes] of [['one', bp.lay, bp.bytes], ['tiled', bp.tiled?.lay, bp.tiled?.bytes]]) if (bytes) {
    // side by side to the right, or above where two don't fit on the 120x120 map
    const by = lay.width <= 28 ? [lay.width, 0] : [0, lay.height];
    if (lay.width > 56 || lay.height > 56 || by[1] > 28) { big++; continue; }
    jobs.push({ name: `${r.id} ${r.machines ?? ''} ${kind}`, by, tiles: tilesOf(bytes), b64: Buffer.from(bytes).toString('base64') });
  }
}
process.chdir(root);
const dir = 'build/paste', at = `${dir}/links-${process.pid}.txt`, jar = 'vendor/server-release.jar';
mkdirSync(`${dir}/classes`, { recursive: true });
if (!existsSync(`${dir}/classes/PasteMore.class`)) execFileSync('javac', ['-nowarn', '-cp', jar, '-d', `${dir}/classes`, 'explore/paste/PasteMore.java'], { stdio: 'ignore' });
writeFileSync(at, jobs.map(j => [j.b64, '-', '-', j.by.join(','), 'player'].join('\t')).join('\n'));
const out = execFileSync('java', ['-cp', `${dir}/classes:${jar}`, 'PasteMore', at], { encoding: 'utf8', maxBuffer: 1 << 28, stdio: ['ignore', 'pipe', 'inherit'] });
const got = out.split('\n').filter(l => l.startsWith('PASTE ')).map(l => JSON.parse(l.slice(6)));
if (got.length !== jobs.length) throw new Error(`${got.length} of ${jobs.length} pastes`);
const wrong = [];
jobs.forEach((j, i) => {
  const has = (x, y, block) => j.tiles.some(t => t.x === x && t.y === y && t.block === block);
  const want = new Set([[0, 0], j.by].flatMap(([dx, dy]) => j.tiles.filter(t => RANGE[t.block] && t.to && has(t.to[0], t.to[1], t.block)).map(t => `${t.x + dx},${t.y + dy}>${t.to[0] + dx},${t.to[1] + dy}`)));
  const have = new Set(got[i].tiles.filter(b => RANGE[b.block] && b.valid).map(b => `${b.x},${b.y}>${b.to}`));
  const more = [...have].filter(l => !want.has(l)), less = [...want].filter(l => !have.has(l));
  if (more.length || less.length) wrong.push(`${j.name}: added ${more.slice(0, 2)}${less.length ? ` missing ${less.slice(0, 2)}` : ''}`);
});
console.log(JSON.stringify({ pasted: jobs.length, 'too big for the map': big, bridges: jobs.reduce((n, j) => n + 2 * j.tiles.filter(t => RANGE[t.block]).length, 0), wrong: wrong.length, first: wrong.slice(0, 4) }));
