// Shared by the scripts here: files, pastes in the real game (PasteMore.java, unchanged from claude/bend2-paste, 99a01bc)
// and GenLinks compiled. Needs $BEND, Java and server-release.jar (v160.9) with assets/ in vendor/ or in $MINDUSTRY_VENDOR.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, statSync, symlinkSync, writeFileSync } from 'node:fs';
import { delimiter, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const BEND = process.env.BEND || 'bend', dir = resolve('build/recipe-paste'), vendor = resolve(process.env.MINDUSTRY_VENDOR || 'vendor'), jar = `${vendor}/server-release.jar`;
mkdirSync(`${dir}/classes`, { recursive: true });
if (!existsSync(`${dir}/vendor`)) symlinkSync(vendor, `${dir}/vendor`);
const newer = (a, ...bs) => existsSync(a) && bs.every(b => statSync(a).mtimeMs > statSync(b).mtimeMs);
const facts = JSON.parse(readFileSync('explore/facts/facts.json', 'utf8')).crafters;
export const makers = facts.filter(c => c.name !== 'incinerator').map(c => ({ name: c.name, size: c.size, power: c.powerPerTick > 0 }));
const names = { Node: 'power-node', Large: 'power-node-large', Conveyor: 'conveyor', Bridge: 'bridge-conveyor', Phase: 'phase-conveyor', Router: 'router', Distributor: 'distributor', Driver: 'mass-driver' };
const ctor = Object.fromEntries(Object.entries(names).map(([k, v]) => [v, k]));
const sizes = { 'power-node-large': 2, distributor: 2, 'mass-driver': 3, ...Object.fromEntries(makers.map(m => [m.name, m.size])) };
export const size = b => sizes[b] || 1;
const mod = resolve('model');
writeFileSync(`${dir}/links.bend`, `import Base
import ${'../../model/GenFile.bend'} as Fl
import ${'../../model/GenLinks.bend'} as Gl
import ${'../../model/GenBlocks.bend'} as G
import ${'../../model/Game.bend'} as Game
import ${'../../model/Blocks.bend'} as B

def maker(size: Nat, power: Bool) -> G.Block:
  G.Factory{G.Maker{0n, size, 0n, power, 40n, 0, 0, 10n, 3n, Nil{}, 0n, 1n}}

def encode(l: Fl.Layout) -> +List<U32>:
  Fl.encode(l)

def pieces() -> +List<Fl.Piece>:
  Fl.blocks()

def title(k: Fl.Piece) -> String:
  Fl.title(k)

def links(order: +List<Nat>, ties: +List<Nat>, seen: Nat, ps: +List<G.Tile>) -> +List<B.Row>:
  Gl.links_made(order, ties, seen, ps)

def queued(ps: +List<G.Tile>) -> +List<Nat>:
  Gl.queued(ps)

def lit(+ps: +List<G.Tile>, +rs: +List<B.Row>, +a: Nat) -> +List<Bool>:
  G.spread(G.members(ps), ps, rs, Gl.only(ps, 0n, a))
`);
if (!newer(`${dir}/links.mjs`, 'model/GenLinks.bend', 'model/GenBlocks.bend', 'explore/recipe/paste/lib.mjs'))
  execFileSync(BEND, [`${dir}/links.bend`, '-o', `${dir}/links.mjs`], { stdio: ['ignore', 'ignore', 'inherit'] });
const { default: F } = await import(pathToFileURL(`${dir}/links.mjs`).href);
const java = 'explore/recipe/paste/PasteMore.java';
if (!newer(`${dir}/classes/PasteMore.class`, java)) execFileSync('javac', ['-nowarn', '-cp', jar, '-d', `${dir}/classes`, java], { stdio: 'ignore' });

const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });
const array = xs => { const out = []; for (; xs.$ === 'Con'; xs = xs.tail) out.push(xs.head); return out; };
const pieces = Object.fromEntries(array(F.pieces()).map(k => [F.title(k), k.$]));
const rots = ['East', 'North', 'West', 'South'], link = ([x, y]) => ({ $: 'Link', x, y }), some = v => v == null ? { $: 'None' } : { $: 'Some', value: v };
export const file = tiles => Buffer.from(array(F.encode({
  $: 'Layout', width: Math.max(...tiles.map(t => t.x + size(t.block))), height: Math.max(...tiles.map(t => t.y + size(t.block))),
  tiles: list(tiles.map(t => ({ $: 'Tile', piece: { $: pieces[t.block] }, x: t.x, y: t.y, rot: { $: rots[t.rot || 0] }, item: some(null), to: some(t.to && link(t.to)), links: list((t.links || []).map(link)) })))
}))).toString('base64');
const OFF = 30; // the model has no negative places
const block = b => { const m = makers.find(m => m.name === b); return m ? F.maker(m.size, m.power) : { $: ctor[b] }; };
export const tiles = ts => list(ts.map(t => ({ $: 'Tile', block: block(t.block), x: t.x + OFF, y: t.y + OFF, rot: { $: rots[t.rot || 0] }, item: some(null), to: some(t.to && link(t.to)), links: list((t.links || []).map(([x, y]) => link([x + OFF, y + OFF]))) })));
export const mid = t => { const m = size(t.block) - 1 >> 1; return [t.x + m, t.y + m]; };
export const linksOf = rows => array(rows).map(r => array(r.xs));
export const model = (order, ties, seen, ts) => F.links(list(order), list(ties), seen, tiles(ts));
export const queued = ts => array(F.queued(tiles(ts)));
export const lit = (ts, rows, a) => array(F.lit(tiles(ts), rows, a)).map(Boolean);

// jobs: { tiles, order (of the queue), before: [[block, x, y]], again: [dx, dy], helper }
export function paste(jobs) {
  const at = `${dir}/jobs-${process.pid}.txt`;
  writeFileSync(at, jobs.map(j => [file(j.tiles), j.order ? j.order.join(',') : '-', j.before && j.before.length ? j.before.map(b => b.join(',')).join(';') : '-', j.again ? j.again.join(',') : '-', j.helper ? 'helper' : 'player'].join('\t')).join('\n'));
  const out = execFileSync('java', ['-cp', `${dir}/classes${delimiter}${jar}`, 'PasteMore', at], { cwd: dir, encoding: 'utf8', maxBuffer: 1 << 28, stdio: ['ignore', 'pipe', 'ignore'] });
  const got = out.split('\n').filter(l => l.startsWith('PASTE ')).map(l => JSON.parse(l.slice(6)));
  if (got.length !== jobs.length) throw new Error(`${got.length} of ${jobs.length} pasted: ${out.slice(-2000)}`);
  return got;
}
export const at = b => `${b.block}@${b.x},${b.y}`;
export function random(seed) { // mulberry32
  return n => { seed = seed + 0x6D2B79F5 | 0; let t = Math.imul(seed ^ seed >>> 15, 1 | seed); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) % n; };
}
export const shuffled = (xs, r) => { xs = [...xs]; for (let i = xs.length; i > 1;) { const j = r(i--); [xs[i], xs[j]] = [xs[j], xs[i]]; } return xs; };
