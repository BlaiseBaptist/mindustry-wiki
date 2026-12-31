// Pastes that go wrong, each in the real game. node explore/paste/edges.mjs
import { paste, at, size } from './lib.mjs';
import { prints } from './prints.mjs';

const t = (block, x, y, more) => ({ block, x, y, rot: 0, links: [], ...more });
const S = 'silicon-smelter', N = 'power-node', P = 'phase-conveyor';
const nowhere = prints['6x4'].map(t => t.block === P ? { ...t, to: [20, 20] } : t);
const ring = [[-2, -1], [-2, 1], [-2, 3], [-2, 5], [-2, 7], [0, 8], [2, 8], [4, 7], [4, 5], [4, 3], [4, 1]].map(([x, y]) => ['battery', x, y]);
const last = tiles => tiles.map((_, k) => k), nodeFirst = tiles => { const k = tiles.length - 1; return [k, ...last(tiles).slice(0, k)]; };
// A lists only B and B only A; ten phase conveyors near A take its ten links before B is built.
const starved = [t(N, 12, 6, { links: [[18, 6]] }), t(N, 18, 6, { links: [[12, 6]] }), t(S, 10, 6),
  ...Array.from({ length: 10 }, (_, i) => t(P, 7 + i % 5, i > 4 ? 9 : 4, { to: [40, 40] }))];
const jobs = [
  ['two 6x4 in a row, phase ends without a link in the file', { tiles: prints['6x4'], again: [6, 0] }],
  ['two 6x4 in a row, phase ends linked to nowhere in the file', { tiles: nowhere, again: [6, 0] }],
  ['2x6, ten batteries near, the queue\'s order', { tiles: prints['2x6'], before: ring }],
  ['2x6, ten batteries near, node built first', { tiles: prints['2x6'], before: ring, order: nodeFirst(prints['2x6']) }],
  ['6x3, ten batteries near, node built first', { tiles: prints['6x3'], before: ring.map(([b, x, y]) => [b, x > 3 ? x + 4 : x, y]), order: [5, 0, 1, 2, 3, 4, 6, 7] }],
  ['a file whose node A is full before node B links to it', { tiles: starved }]
];
const got = paste(jobs.map(j => j[1]));
jobs.forEach(([name, j], i) => {
  const all = got[i].tiles.filter(b => !b.before), nodes = all.filter(b => b.block === N);
  console.log(`${name}:`);
  for (const n of nodes) console.log(`  node ${n.x},${n.y} links ${n.links.map(l => l.join(',')).join(' ')}; smelters with it: ${all.filter(b => b.block === S && b.graph === n.graph).map(at).join(' ') || 'none'} of ${all.filter(b => b.block === S).length}`);
  for (const b of all) if (b.block === P && b.to && b.valid) console.log(`  ${at(b)} is linked to ${b.to}`);
});
