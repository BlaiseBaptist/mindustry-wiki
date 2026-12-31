// Compares PasteGame.stands with the real game on random files.
//   node explore/paste/links.mjs [files] [seed]
// Half the files are built in the queue's own order, half in a random one.
import { paste, stands, queued, size, random, shuffled, at } from './lib.mjs';

const N = +process.argv[2] || 400, seed = +process.argv[3] || 1, r = random(seed);
function make() {
  const side = 5 + r(11), tiles = [], clear = (x, y, s) => tiles.every(t => x + s <= t.x || t.x + size(t.block) <= x || y + s <= t.y || t.y + size(t.block) <= y);
  const put = (block, n) => { for (let i = 0; i < n; i++) for (let k = 0; k < 9; k++) { const x = r(side), y = r(side); if (clear(x, y, size(block))) { tiles.push({ block, x, y, rot: 0, links: [] }); break; } } };
  put('power-node', 1 + r(5)); put('silicon-smelter', r(6)); put('phase-conveyor', r(3) ? r(4) : r(16)); put('router', r(4)); put('mass-driver', r(8) ? 0 : 1);
  const nodes = tiles.filter(t => t.block === 'power-node'), style = r(4);
  const place = t => t.block === 'mass-driver' ? [t.x + 1, t.y + 1] : [t.x, t.y];
  for (const n of nodes) for (const t of tiles) if (t !== n && style && r(3) === 0) {
    n.links.push(place(t));
    if (t.block === 'power-node' && r(3)) t.links.push(place(n));
    if (!r(12)) n.links.push(place(t));                                   // named twice
    if (!r(12)) n.links.push([r(side), r(side)]);                         // anywhere
    if (!r(12) && t.block === 'silicon-smelter') n.links.push([t.x + r(2), t.y + r(2)]);
  }
  return shuffled(tiles, r);
}
const jobs = Array.from({ length: N }, (_, i) => {
  const tiles = make(), own = queued(tiles), q = i % 2 ? shuffled(own.map((_, k) => k), r) : null;
  return { tiles, order: q, built: q ? q.map(k => own[k]) : own };
});
const got = paste(jobs), key = ts => JSON.stringify(ts.filter(t => t.block === 'power-node').map(t => [at(t), t.links.map(String).sort()]).sort());
let same = 0, tied = 0, bad = 0, auto = 0;
jobs.forEach((j, i) => {
  const game = key(got[i].tiles), ids = j.tiles.map((_, k) => k);
  if (key(stands(j.built, ids, j.tiles)) === game) { same++; return; }
  for (let k = 0; k < 60; k++) if (key(stands(j.built, shuffled(ids, r), j.tiles)) === game) { tied++; return; }
  if (bad++ < 4) console.log('DIFFERS', JSON.stringify({ tiles: j.tiles.map(t => [at(t), t.links]), order: j.built }), '\n game ', game, '\n model', key(stands(j.built, ids, j.tiles)));
});
console.log(`${N} files, seed ${seed}: ${same} the same, ${tied} the same with another order of equally near ones, ${bad} differ`);
