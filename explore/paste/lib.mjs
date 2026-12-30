// Shared by the scripts here: layouts for Bend, files, and pastes in the real game (PasteMore.java).
// Needs $BEND, Java, vendor/server-release.jar (v160.9) and vendor/assets/bundles.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, statSync, writeFileSync } from 'node:fs';
import { delimiter, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const BEND = process.env.BEND || 'bend', dir = 'build/paste', jar = resolve('vendor/server-release.jar');
mkdirSync(`${dir}/classes`, { recursive: true });
const newer = (a, ...bs) => existsSync(a) && bs.every(b => statSync(a).mtimeMs > statSync(b).mtimeMs);
writeFileSync(`${dir}/game.bend`, `import Base
import ../../model/Blocks.bend as B
import ../../model/BlockFile.bend as F
import ../../model/BlockPlace.bend as Pl
import ../../model/PasteGame.bend as G
import ../../model/Machine.bend as M

def encode(l: B.Layout) -> +List<U32>:
  F.encode(l)

def built(l: B.Layout) -> B.Layout:
  Pl.built(l)

def stands(order: +List<Nat>, ties: +List<Nat>, l: B.Layout) -> B.Layout:
  G.stands(order, ties, l)

def queued(l: B.Layout) -> +List<Nat>:
  G.queued(Pl.tiles(Pl.built(l)))

def wired_at(+ts: +List<B.Tile>) -> +List<B.Row>:
  B.wire(ts, 0n, ts, B.no_rows(ts))

# The links that the law's own reading of a layout gives.
def wired(l: B.Layout) -> +List<B.Row>:
  wired_at(Pl.tiles(l))
`);
if (!newer(`${dir}/game.mjs`, 'model/PasteGame.bend', 'explore/paste/lib.mjs'))
  execFileSync(BEND, [`${dir}/game.bend`, '-o', `${dir}/game.mjs`], { stdio: ['ignore', 'ignore', 'inherit'] });
const { default: F } = await import(pathToFileURL(resolve(dir, 'game.mjs')).href);
if (!newer(`${dir}/classes/PasteMore.class`, 'explore/paste/PasteMore.java'))
  execFileSync('javac', ['-nowarn', '-cp', jar, '-d', `${dir}/classes`, 'explore/paste/PasteMore.java'], { stdio: 'ignore' });

const names = {
  Smelter: 'silicon-smelter', Node: 'power-node', Conveyor: 'conveyor', Titanium: 'titanium-conveyor',
  Armored: 'armored-conveyor', Plastanium: 'plastanium-conveyor', Junction: 'junction', Bridge: 'bridge-conveyor',
  Phase: 'phase-conveyor', Sorter: 'sorter', Inverted: 'inverted-sorter', Router: 'router', Distributor: 'distributor',
  Overflow: 'overflow-gate', Underflow: 'underflow-gate', Unloader: 'unloader', Driver: 'mass-driver'
};
const ctor = Object.fromEntries(Object.entries(names).map(([k, v]) => [v, k]));
const rots = ['East', 'North', 'West', 'South'];
export const size = b => ({ 'silicon-smelter': 2, distributor: 2, 'mass-driver': 3 })[b] || 1;
export const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });
export const array = xs => { const out = []; for (; xs.$ === 'Con'; xs = xs.tail) out.push(xs.head); return out; };
const some = v => v == null ? { $: 'None' } : { $: 'Some', value: v };
const link = ([x, y]) => ({ $: 'Link', x, y });
export const layout = tiles => ({
  $: 'Layout', width: Math.max(...tiles.map(t => t.x + size(t.block))), height: Math.max(...tiles.map(t => t.y + size(t.block))),
  tiles: list(tiles.map(t => ({ $: 'Tile', block: { $: ctor[t.block] }, x: t.x, y: t.y, rot: { $: rots[t.rot || 0] },
    item: some(t.item && { $: t.item[0].toUpperCase() + t.item.slice(1) }), to: some(t.to && link(t.to)),
    links: list((t.links || []).map(link)) })))
});
export const plain = l => array(l.tiles).map(t => ({
  block: names[t.block.$], x: t.x, y: t.y, rot: rots.indexOf(t.rot.$),
  item: t.item.$ === 'Some' ? t.item.value.$.toLowerCase() : null,
  to: t.to.$ === 'Some' ? [t.to.value.x, t.to.value.y] : null, links: array(t.links).map(k => [k.x, k.y])
}));
export const built = tiles => F.built(layout(tiles));
export const stands = (order, ties, tiles) => plain(F.stands(list(order), list(ties), layout(tiles)));
export const queued = tiles => array(F.queued(layout(tiles)));
export const wired = l => array(F.wired(l)).map(r => array(r.xs).sort((a, b) => a - b));
export const file = tiles => Buffer.from(array(F.encode(layout(tiles)))).toString('base64');

// jobs: { tiles, order (of the queue), before: [[block, x, y]], again: [dx, dy], helper, how: turn, flipx or flipy }
export function paste(jobs) {
  const at = `${dir}/jobs-${process.pid}.txt`;
  writeFileSync(at, jobs.map(j => [file(j.tiles), j.order ? j.order.join(',') : '-',
    j.before && j.before.length ? j.before.map(b => b.join(',')).join(';') : '-', j.again ? j.again.join(',') : '-', j.helper ? 'helper' : 'player', ...j.how ? [j.how] : []].join('\t')).join('\n'));
  const out = execFileSync('java', ['-cp', `${dir}/classes${delimiter}${jar}`, 'PasteMore', at],
    { encoding: 'utf8', maxBuffer: 1 << 28, stdio: ['ignore', 'pipe', 'ignore'] });
  const got = out.split('\n').filter(l => l.startsWith('PASTE ')).map(l => JSON.parse(l.slice(6)));
  if (got.length !== jobs.length) throw new Error(`${got.length} of ${jobs.length} pasted: ${out.slice(-2000)}`);
  return got;
}
export const at = b => `${b.block}@${b.x},${b.y}`;
export function random(seed) { // mulberry32
  return n => { seed = seed + 0x6D2B79F5 | 0; let t = Math.imul(seed ^ seed >>> 15, 1 | seed); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) % n; };
}
export const shuffled = (xs, r) => { xs = [...xs]; for (let i = xs.length; i > 1;) { const j = r(i--); [xs[i], xs[j]] = [xs[j], xs[i]]; } return xs; };
