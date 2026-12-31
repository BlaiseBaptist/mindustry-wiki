// Compares size, copies and building counts with explore/baseline/results.json (on t3/finish-bend-proof), and the
// bytes where that file has them (apart from links to nowhere, which the encoder of that time left out):
//   node explore/wiring/baseline.mjs RESULTS.json NEW_DATA.json SHARD SHARDS
import { readFileSync } from 'node:fs';
import { calculator } from '../../tests/blueprint-calculator.mjs';
import { withoutNowhere } from '../../tests/helpers/bridge-links.mjs';
const [results, dataFile, shard, shards] = process.argv.slice(2);
const make = calculator(JSON.parse(readFileSync(dataFile, 'utf8')), undefined, 'blueprint(nodes)', { backend: 'wasm' });
const rows = JSON.parse(readFileSync(results, 'utf8')).recipes.flatMap(r => r.rows);
const sorted = o => JSON.stringify(Object.entries(o).sort());
const counts = bp => {
  const n = {};
  for (const t of bp.lay.tiles) n[t.block] = (n[t.block] ?? 0) + 1;
  return sorted(n);
};
let same = 0;
const known = [], other = [];
for (const row of rows.filter((_, i) => i % shards === +shard)) {
  const bp = await make(row.hash), now = bp.why ? bp.why.join() : `${bp.copies} x ${bp.width}x${bp.height}`;
  const was = row.ok ? `${row.copies} x ${row.width}x${row.height}` : 'none';
  if (bp.known) known.push([row.id, row.machines, was, now]);
  else if (row.ok ? now === was && counts(bp) === sorted(row.buildings) && (!row.b64 || withoutNowhere(bp.bytes).equals(withoutNowhere(Buffer.from(row.b64, 'base64')))) : !!bp.why) same++;
  else other.push([row.id, row.machines, was, now]);
}
console.log(JSON.stringify({ same, known, other }));
if (other.length) process.exitCode = 1;
