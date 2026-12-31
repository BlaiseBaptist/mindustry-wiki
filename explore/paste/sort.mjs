// Sorts what tests/model-paste.mjs finds: does the link that differs change who has power?
//   node tests/model-paste.mjs [designs] > out.txt; node explore/paste/sort.mjs out.txt
// For every file that differs, and for each of its nodes joined to the grid in turn: the smelters
// and phase conveyors with power as the law reads the file, and in the game's plant.
import { readFileSync } from 'node:fs';
import { built, layout, plain, stands, queued, wired, size, at } from './lib.mjs';

const text = readFileSync(process.argv[2], 'utf8').split('\n');
const uses = t => ['silicon-smelter', 'phase-conveyor', 'mass-driver'].includes(t.block), node = t => t.block === 'power-node';
const touch = (a, b) => {
  const x = a.x < b.x + size(b.block) && b.x < a.x + size(a.block), y = a.y < b.y + size(b.block) && b.y < a.y + size(a.block);
  return (x && (a.y + size(a.block) === b.y || b.y + size(b.block) === a.y)) || (y && (a.x + size(a.block) === b.x || b.x + size(b.block) === a.x));
};
export function lit(tiles, rows, from) {
  const on = new Set([from]);
  for (let more = true; more;) {
    more = false;
    tiles.forEach((t, i) => { if (on.has(i) || !(uses(t) || node(t))) return;
      for (const j of on) if (rows[i].includes(j) || (touch(t, tiles[j]) && (node(t) || node(tiles[j])))) { on.add(i); more = true; break; } });
  }
  return tiles.filter((t, i) => on.has(i) && uses(t)).map(at);
}
const count = {};
for (let i = 0; i < text.length; i++) if (text[i].startsWith('## ')) {
  const name = text[i].slice(3), tiles = JSON.parse(text[i + 1].slice(5)).map(([a, rot, item, to, links]) => {
    const [block, p] = a.split('@'), [x, y] = p.split(',').map(Number); return { block, x, y, rot, item, to, links: links || [] }; });
  const l = built(tiles), ts = plain(l), a = wired(l), b = wired(layout(stands(queued(tiles), tiles.map((_, k) => k), tiles)));
  const seen = ts.flatMap((t, k) => node(t) ? [[at(t), lit(ts, a, k), lit(ts, b, k)]] : []);
  const kind = !text.slice(i + 1, i + 9).some(s => s.includes('node links')) ? 'not about power'
    : seen.every(([, p, q]) => p.join() === q.join()) ? 'other links, the same power'
      : seen.every(([, p, q]) => p.every(x => q.includes(x))) ? 'more has power' : 'something loses power';
  count[kind] = (count[kind] || 0) + 1;
  console.log(`${kind}: ${name}`);
  if (kind.includes('power') && !kind.includes('same') && !kind.startsWith('not')) for (const [n, p, q] of seen) if (p.join() !== q.join()) console.log(`    grid at ${n}: file [${p.join(' ')}], game [${q.join(' ')}]`);
}
console.log(count);
