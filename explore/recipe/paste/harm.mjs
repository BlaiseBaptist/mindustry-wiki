// The cases of tests/model/gen-paste.bend in the real game: a node that is full (small and large, first and last), two
// nodes that have only each other in the file, and two networks joined by a node. node explore/recipe/paste/harm.mjs
import { execFileSync } from 'node:child_process';
import { delimiter, resolve } from 'node:path';
import { paste, model, linksOf, queued, lit, at, mid } from './lib.mjs';

const t = (block, x, y, more) => ({ block, x, y, rot: 0, links: [], ...more }), N = 'power-node', L = 'power-node-large', K = 'kiln';
const phases = (n, rows) => rows.flatMap(([w, x, y]) => Array.from({ length: w }, (_, i) => t('phase-conveyor', x + i, y, { to: [90, 90] }))).slice(0, n);
const crowd = (node, n) => [t(K, 10, 9), t(node, 10, 12, { links: [[10, 9]] }), ...phases(n, [[8, 7, 15], [8, 7, 17]])];
const ids = ts => ts.map((_, k) => k), first = ts => [1, ...ids(ts).slice(2), 0], last = ts => [0, ...ids(ts).slice(2), 1];
const pair = n => [t(K, 10, 6), t(N, 12, 6, { links: [[18, 6]] }), t(N, 18, 6, { links: [[12, 6]] }), ...phases(n, [[5, 7, 4], [5, 7, 9]])];
const cases = [];
for (const [node, n] of [[N, 9], [N, 10], [L, 14], [L, 15]]) for (const [how, order] of [['first', first], ['last', last]])
  cases.push({ name: `${node} built ${how} among ${n} phase conveyors`, tiles: crowd(node, n), order: order(crowd(node, n)), from: 1, on: how === 'last' || n % 5 === 4 });
for (const n of [9, 10]) cases.push({ name: `two nodes with only each other in the file, ${n} phase conveyors near the first`, tiles: pair(n), order: null, from: 2, on: n === 9 });
// the queue as numbers of the game's own queue
const jobs = cases.map(c => { const own = queued(c.tiles); return { ...c, built: c.order || own, order: c.order && c.order.map(k => own.indexOf(k)) }; });
const got = paste([{ tiles: [t(L, 0, 0)] }, ...jobs]).slice(1);
let bad = 0;
jobs.forEach((j, i) => {
  const tile = b => got[i].tiles.find(g => at(g) === at(b)), game = tile(j.tiles[0]).graph === tile(j.tiles[j.from]).graph;
  const rows = model(j.built, ids(j.tiles), 15, j.tiles), bend = lit(j.tiles, rows, j.from)[0], own = linksOf(rows)[1].length;
  const ok = game === j.on && bend === j.on && own === tile(j.tiles[1]).links.length;
  if (!ok) bad++;
  console.log(`${ok ? 'as said' : 'DIFFERS'}: ${j.name}: ${tile(j.tiles[1]).links.length} links, the kiln ${game ? 'has' : 'lacks'} power in the game, ${bend ? 'has' : 'lacks'} it in the model`);
});
const dir = resolve('build/recipe-paste'), jar = `${resolve(process.env.MINDUSTRY_VENDOR || 'vendor')}/server-release.jar`;
execFileSync('javac', ['-nowarn', '-cp', jar, '-d', `${dir}/classes`, 'explore/recipe/paste/Shared.java'], { stdio: ['ignore', 'ignore', 'inherit'] });
console.log(execFileSync('java', ['-cp', `${dir}/classes${delimiter}${jar}`, 'Shared'], { cwd: dir, encoding: 'utf8', stdio: ['ignore', 'pipe', 'inherit'] }).split('\n').filter(l => l.startsWith('CASE')).join('\n'));
process.exitCode = bad ? 1 : 0;
