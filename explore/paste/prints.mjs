// Pastes the named prints in the real game: any build order, other buildings around, helpers.
//   node explore/paste/prints.mjs [pastes of each] [seed]
// Checks that every smelter is in the power graph of the print's node, and that everything
// but the node's extra links stands as the file says.
import { paste, random, shuffled, size, at } from './lib.mjs';

const t = (block, x, y, more) => ({ block, x, y, rot: 0, links: [], ...more });
const S = 'silicon-smelter', N = 'power-node', T = 'titanium-conveyor', U = 'underflow-gate', C = 'conveyor', P = 'phase-conveyor';
export const prints = {
  '4x2': [t(S, 1, 0), t(C, 0, 0), t(C, 0, 1), t(C, 3, 0), t(N, 3, 1, { links: [[1, 0]] })],
  '2x6': [t(S, 0, 0), t(S, 0, 4), t('sorter', 0, 2, { item: 'sand' }), t(C, 1, 2), t('inverted-sorter', 0, 3, { item: 'sand' }), t(N, 1, 3, { links: [[0, 0]] })],
  '6x3': [t(S, 0, 0), t(U, 2, 0), t(U, 3, 0), t(S, 4, 0), t(S, 2, 1), t(N, 0, 2, { links: [[4, 0], [2, 1]] }), t(T, 1, 2, { rot: 1 }), t('inverted-sorter', 4, 2)],
  '6x4': [t(S, 0, 0), t(S, 1, 2), t(S, 4, 0), t(S, 3, 2), t(P, 2, 0), t(P, 3, 0), t(U, 2, 1), t(U, 3, 1), t(T, 0, 2, { rot: 2 }), t(T, 5, 2),
    t(N, 0, 3, { links: [[0, 0], [4, 0], [3, 2]] })]
};
if (process.argv[1].endsWith('prints.mjs')) {
  const n = +process.argv[2] || 100, r = random(+process.argv[3] || 1), jobs = [];
  for (const [name, tiles] of Object.entries(prints)) for (let i = 0; i < n; i++) {
    const order = i % 4 ? shuffled(tiles.map((_, k) => k), r) : null, before = [], all = [...tiles];
    if (i % 2) for (let k = r(30); k > 0; k--) {
      const block = [N, N, S, 'battery', P, 'combustion-generator', 'power-node-large', C][r(8)], s = { battery: 1, 'combustion-generator': 1, 'power-node-large': 2 }[block] || size(block);
      const x = r(22) - 8, y = r(20) - 8;
      if (x + s > 0 && x < 6 && y + s > 0 && y < 6) continue;
      if (all.some(o => x < o.x + (o.s || size(o.block)) && o.x < x + s && y < o.y + (o.s || size(o.block)) && o.y < y + s)) continue;
      all.push({ block, x, y, s }); before.push([block, x, y]);
    }
    jobs.push({ name, tiles, order, before, helper: i % 3 === 0 });
  }
  if (process.argv[4] === 'two') for (const j of jobs) { // a second copy beside the first
    const w = Math.max(...j.tiles.map(t => t.x + size(t.block))), h = Math.max(...j.tiles.map(t => t.y + size(t.block)));
    j.before = []; j.order = null; j.again = r(2) ? [w + r(4), 0] : [0, h + r(4)];
  }
  const got = paste(jobs), sum = {};
  jobs.forEach((j, i) => {
    const mine = got[i].tiles.filter(b => !b.before), node = mine.find(b => b.block === N), wrong = [];
    for (const t of j.tiles) {
      const b = mine.find(b => at(b) === at(t));
      if (!b) { wrong.push(`${at(t)} is missing`); continue; }
      if (b.rot !== t.rot || b.item !== (t.item || null)) wrong.push(`${at(t)} is set otherwise`);
      if (b.to) wrong.push(`${at(t)} got a link to ${b.to}`);
      if (b.block === S && b.graph !== node.graph) wrong.push(`${at(t)} has no power`);
    }
    const s = sum[j.name] ||= { pastes: 0, 'extra links': 0, 'link of the file missing': 0, full: 0, wrong: 0 };
    s.pastes++; if (node.links.length >= 10) s.full++;
    if (node.links.length > j.tiles.find(t => t.block === N).links.length) s['extra links']++;
    if (j.tiles.find(t => t.block === N).links.some(k => !node.links.some(l => String(l) === String(k)))) s['link of the file missing']++;
    if (wrong.length) { s.wrong++; if (s.wrong < 4) console.log(j.name, wrong.join('; '), JSON.stringify({ order: j.order, before: j.before, helper: j.helper, again: j.again, node: node.links })); }
  });
  console.table(sum);
}
