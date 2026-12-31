// A bridge or phase conveyor (or conduit) without a link must be stored as linked to nowhere: the game saves it so, and
// links an end that has none to the next one a player builds in line and in range (ItemBridge.playerPlaced).
import assert from 'node:assert/strict';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { test } from 'node:test';
import { deflateSync } from 'node:zlib';
import { calculator } from './blueprint-calculator.mjs';
import { RANGE, added, link, tilesOf } from './helpers/bridge-links.mjs';

function check(file, name) {
  const tiles = tilesOf(file), bridges = tiles.filter(t => RANGE[t.block]);
  for (const t of bridges) {
    assert.ok(t.to, `${name}: ${t.block} at ${t.x},${t.y} is stored without a link`);
    const target = tiles.find(u => u.x === t.to[0] && u.y === t.to[1]);
    // a link that leads to no bridge must be one that is valid nowhere, whatever stands around the print
    assert.ok(target?.block === t.block && link(t, target) || !link(t, { x: t.to[0], y: t.to[1] }), `${name}: ${t.block} at ${t.x},${t.y} leads to ${t.to}`);
  }
  assert.deepEqual([added(tiles), added([...tiles].reverse())], [[], []], name);
  return bridges.length;
}

const wasm = 'packages/blueprint/target/wasm32-unknown-unknown/release/blueprint.wasm';
const site = (process.env.SITE ?? 'build/site') + '/calc/data.json';
const baseline = JSON.parse(readFileSync('explore/baseline/results.json', 'utf8')).recipes;
// Every recipe in two sizes. explore/wiring/links.mjs does all sizes and chains.
const hashes = baseline.flatMap(r => r.rows.filter(row => row.machines === 3 || row.machines === 10).map(row => [`${r.id ?? row.id} ×${row.machines}`, row.hash]));

for (const shard of [0, 1, 2]) test(`no offered file leaves a bridge open to a link the game adds (${shard + 1}/3)`, {
  skip: !(existsSync(wasm) && existsSync(site)) && 'build the site and blueprint WASM first', concurrency: true
}, async () => {
  const make = calculator(JSON.parse(readFileSync(site, 'utf8')), undefined, undefined, { backend: 'wasm' });
  let files = 0, bridges = 0;
  for (const [name, hash] of hashes.filter((_, i) => i % 3 === shard)) {
    const bp = await make(hash);
    for (const bytes of [bp.bytes, bp.tiled?.bytes]) if (bytes) { files++; bridges += check(bytes, name); }
  }
  assert.ok(files > 15 && bridges > 50, `${files} files, ${bridges} bridges`);
});

test('the files in gen/prints and what the JavaScript encoder writes (also for the drill planner) are the same', async () => {
  for (const f of readdirSync('gen/prints').filter(f => f.endsWith('.json')))
    for (const row of JSON.parse(readFileSync('gen/prints/' + f, 'utf8'))) check(Buffer.from(row.file, 'base64'), `${f} up to ${row.upTo}`);
  const resources = Object.fromEntries([['coal', 5], ['sand', 4], ['silicon', 9]].map(([name, id]) => [name, { id, name, type: 'item', planets: ['serpulo'] }]));
  const encode = await calculator({ version: '160.9', resources, blocks: {}, recipes: [] }, undefined, 'Blueprint.encode')('p=serpulo');
  const tiles = [...Object.keys(RANGE), 'duct-bridge'].flatMap((block, y) => [{ block, x: 0, y, rot: 0, size: 1, config: { point: [3, 0] } }, { block, x: 3, y, rot: 0, size: 1 }]);
  tiles.filter(t => t.block === 'duct-bridge').forEach(t => { t.config = null; });
  const file = await encode({ tiles, width: 4, height: 5 }, { name: 'bridges' }, {}, b => deflateSync(b));
  assert.equal(check(file, 'encoder'), 8);
  assert.deepEqual(tilesOf(file).filter(t => t.x === 0 && RANGE[t.block]).map(t => t.to), [[3, 0], [3, 1], [3, 2], [3, 3]]);
  assert.equal(tilesOf(file).at(-1).to, undefined); // duct bridges link by facing
});
