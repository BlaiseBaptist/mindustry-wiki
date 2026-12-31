// Compares GenLinks.links_made with the real game on random files.
//   node explore/recipe/paste/links.mjs [files] [seed] [small]
// Half the files are built in the queue's own order, half in a random one. small: no large nodes, so the game looks only
// 6 tiles far for nodes; else a large one is built first and it looks 15 far.
import { paste, model, linksOf, queued, size, mid, random, shuffled, at, makers } from './lib.mjs';

const N = +process.argv[2] || 300, seed = +process.argv[3] || 1, small = process.argv[4] === 'small', r = random(seed);
const pick = xs => xs[r(xs.length)], nodes = small ? ['power-node'] : ['power-node', 'power-node-large'];
function make() {
  const side = 5 + r(small ? 11 : 24), tiles = [], clear = (x, y, s) => tiles.every(t => x + s <= t.x || t.x + size(t.block) <= x || y + s <= t.y || t.y + size(t.block) <= y);
  const put = (block, n) => { for (let i = 0; i < n; i++) for (let k = 0; k < 9; k++) { const b = block(), x = r(side), y = r(side); if (clear(x, y, size(b))) { tiles.push({ block: b, x, y, rot: 0, links: [] }); break; } } };
  put(() => pick(nodes), 1 + r(5)); put(() => pick(makers).name, r(8)); put(() => 'phase-conveyor', r(3) ? r(4) : r(18)); put(() => 'router', r(4)); put(() => 'mass-driver', r(8) ? 0 : 1);
  const style = r(4);
  for (const n of tiles.filter(t => nodes.includes(t.block))) for (const t of tiles) if (t !== n && style && r(3) === 0) {
    n.links.push(mid(t));
    if (nodes.includes(t.block) && r(3)) t.links.push(mid(n));
    if (!r(12)) n.links.push(mid(t));                                      // named twice
    if (!r(12)) n.links.push([r(side), r(side)]);                          // anywhere
    if (!r(12)) n.links.push([t.x + r(size(t.block)), t.y + r(size(t.block))]);
  }
  return shuffled(tiles, r);
}
const jobs = Array.from({ length: N }, (_, i) => {
  const tiles = make(), own = queued(tiles), q = i % 2 ? shuffled(own.map((_, k) => k), r) : null;
  return { tiles, order: q, built: q ? q.map(k => own[k]) : own };
});
const warm = small ? [] : [{ tiles: [{ block: 'power-node-large', x: 0, y: 0, links: [] }] }];
const got = paste([...warm, ...jobs]).slice(warm.length);
const inGame = p => JSON.stringify(p.tiles.filter(t => nodes.includes(t.block)).map(t => [at(t), t.links.map(String).sort()]).sort());
const inModel = (j, ties) => { const rows = linksOf(model(j.built, ties, small ? 6 : 15, j.tiles)); return JSON.stringify(j.tiles.map((t, k) => [t, k]).filter(([t]) => nodes.includes(t.block)).map(([t, k]) => [at(t), rows[k].map(b => String(mid(j.tiles[b]))).sort()]).sort()); };
let same = 0, tied = 0, bad = 0, large = 0, links = 0;
jobs.forEach((j, i) => {
  const game = inGame(got[i]), ids = j.tiles.map((_, k) => k);
  if (j.tiles.some(t => t.block === 'power-node-large')) large++;
  links += got[i].tiles.reduce((s, t) => s + t.links.length, 0);
  if (inModel(j, ids) === game) { same++; return; }
  for (let k = 0; k < 40; k++) if (inModel(j, shuffled(ids, r)) === game) { tied++; return; }
  if (bad++ < 3) console.log('DIFFERS', JSON.stringify({ tiles: j.tiles.map(t => [at(t), t.links]), order: j.built }), '\n game ', game, '\n model', inModel(j, ids));
});
console.log(`${N} files${small ? ' with small nodes only' : `, ${large} with large nodes`}, seed ${seed}, ${links} links: ${same} the same, ${tied} the same with another order of equally near ones, ${bad} differ`);
process.exitCode = bad ? 1 : 0;
