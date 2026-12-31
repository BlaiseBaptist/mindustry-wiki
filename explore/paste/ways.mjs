// Other ways a paste can differ, in the real game. node explore/paste/ways.mjs [pastes of each] [seed]
import { paste, random, shuffled, size, at } from './lib.mjs';
import { prints } from './prints.mjs';

const n = +process.argv[2] || 60, r = random(+process.argv[3] || 1), S = 'silicon-smelter', N = 'power-node', P = 'phase-conveyor';
const key = l => l.map(String).sort().join(' ');

// 1. The node last, anything around, everything else in any order: exactly the file's links (PasteNear).
const near = [];
for (const [name, tiles] of Object.entries(prints)) for (let i = 0; i < n; i++) {
  const k = tiles.findIndex(t => t.block === N), before = [], all = [...tiles];
  for (let left = 5 + r(40); left > 0; left--) {
    const block = [N, N, 'power-node-large', S, 'battery', P, 'combustion-generator'][r(7)], s = { battery: 1, 'combustion-generator': 1, 'power-node-large': 2 }[block] || size(block);
    const x = r(22) - 8, y = r(20) - 8;
    if (all.some(o => x < o.x + (o.s || size(o.block)) && o.x < x + s && y < o.y + (o.s || size(o.block)) && o.y < y + s)) continue;
    all.push({ block, x, y, s }); before.push([block, x, y]);
  }
  // the queue lists the nodes last
  near.push({ name, tiles, before, helper: i % 3 === 0, order: [...shuffled(tiles.slice(1).map((_, j) => j), r), tiles.length - 1], node: tiles[k] });
}
// 2. Turned and mirrored as a whole. A bridge pair and a sorter show that settings turn along.
const t = (block, x, y, more) => ({ block, x, y, rot: 0, links: [], ...more });
const pair = [t('bridge-conveyor', 0, 0, { to: [3, 0] }), t('bridge-conveyor', 3, 0), t('sorter', 1, 2, { item: 'sand' }), t('conveyor', 2, 2), t(N, 0, 3, { links: [[4, 4]] }), t(S, 4, 4)];
const whole = [];
for (const [name, tiles] of [...Object.entries(prints), ['bridge pair', pair]]) for (const how of ['turn', 'flipx', 'flipy']) whole.push({ name, tiles, how });
// 3. A sorter that stands there already, and a wall in the way.
const two = prints['2x6'], fixed = [
  ['2x6 over a sorter without an item', { tiles: two, before: [['sorter', 0, 2]] }],
  ['2x6 with a wall under a smelter', { tiles: two, before: [['titanium-wall', 0, 0]] }],
  ['2x6 over plain conveyors', { tiles: two, before: [['conveyor', 0, 2], ['conveyor', 0, 3]] }]];
const got = paste([...near, ...whole, ...fixed.map(f => f[1])]);
let bad = 0;
near.forEach((j, i) => { const b = got[i].tiles.find(b => !b.before && b.block === N && at(b) === at(j.node)); const has = key(b.links);
  if (key(j.node.links) !== has) { bad++; if (bad < 4) console.log(j.name, 'has', has, JSON.stringify(j.before)); } });
console.log(`node last among other blocks: ${near.length} pastes, ${bad} with other links than the file's`);
whole.forEach((j, i) => { const g = got[near.length + i].tiles, node = g.find(b => b.block === N), all = g.filter(b => b.block === S);
  console.log(`${j.name} ${j.how}: ${g.length} of ${j.tiles.length} built, ${all.filter(b => b.graph === node.graph).length} of ${all.length} smelters with power, items ${g.map(b => b.item).filter(Boolean).join(' ') || 'none'}, bridges ${g.filter(b => b.to).map(b => `${at(b)} to ${b.to} ${b.valid}`).join(' ') || 'none'}`); });
fixed.forEach(([name, j], i) => console.log(`${name}: ${got[near.length + whole.length + i].tiles.map(b => at(b) + (b.item ? ' ' + b.item : '')).join(', ')}`));
