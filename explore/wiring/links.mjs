// Counts the files that leave a bridge end open to a link the game adds, over every request of explore/baseline (all
// recipes at all sizes, all chains), for a checkout: node explore/wiring/links.mjs CHECKOUT DATA SHARD SHARDS
import { readFileSync } from 'node:fs';
import { added, tilesOf } from '../../tests/helpers/bridge-links.mjs';
const [checkout, dataFile, shard, shards] = process.argv.slice(2);
const { calculator } = await import(`${checkout}/tests/blueprint-calculator.mjs`);
const { recipes, chains } = JSON.parse(readFileSync(new URL('../baseline/results.json', import.meta.url), 'utf8'));
const data = JSON.parse(readFileSync(dataFile, 'utf8'));
process.chdir(checkout);
const make = calculator(data, undefined, undefined, { backend: 'wasm' });
const hashes = [...recipes, ...chains].flatMap(r => r.rows ?? [r]).map(r => r.hash).filter(Boolean).filter((_, i) => i % shards === +shard);
let files = 0, open = 0, relinked = 0;
for (const hash of hashes) {
  const bp = await make(hash);
  for (const bytes of [bp.bytes, bp.tiled?.bytes]) if (bytes) {
    const tiles = tilesOf(bytes);
    files++;
    if (tiles.some(t => /^(bridge|phase)-con/.test(t.block) && !t.to)) open++;
    if (added(tiles).length) relinked++;
  }
}
console.log(JSON.stringify({ requests: hashes.length, files, 'with an open end': open, 'linked by the game within one print': relinked }));
