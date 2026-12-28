// Pastes files into the real game (dumper/Paste.java) and compares what stands with BlockPlace.built.
// Needs $BEND, Java and vendor/. node tests/model-paste.mjs [design.json...] prints every file's difference.
import { execFileSync } from 'node:child_process';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { delimiter, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const BEND = process.env.BEND || 'bend', jar = resolve('vendor/server-release.jar'), dir = 'build/cand/paste';
mkdirSync(`${dir}/classes`, { recursive: true });
writeFileSync(`${dir}/built.bend`, `import Base
import ../../../model/Blocks.bend as B
import ../../../model/BlockFile.bend as F
import ../../../model/BlockPlace.bend as S

def of(m: Maybe<&2, B.Layout>) -> Maybe<&2, B.Layout>:
  match m:
    case None{}:
      None{}
    case Some{l}:
      Some{S.built(l)}

def file(bytes: +List<U32>) -> Maybe<&2, B.Layout>:
  of(F.decode(bytes))

def encode(l: B.Layout) -> +List<U32>:
  F.encode(l)

def read(bytes: +List<U32>) -> Maybe<&2, B.Layout>:
  F.decode(bytes)
`);
execFileSync(BEND, [`${dir}/built.bend`, '-o', `${dir}/built.mjs`], { stdio: 'pipe', timeout: 600000 });
const { default: F } = await import(pathToFileURL(resolve(dir, 'built.mjs')).href);
execFileSync('javac', ['-nowarn', '-cp', jar, '-d', `${dir}/classes`, 'dumper/Paste.java']);

const names = {
  Smelter: 'silicon-smelter', Node: 'power-node', Conveyor: 'conveyor', Titanium: 'titanium-conveyor',
  Armored: 'armored-conveyor', Plastanium: 'plastanium-conveyor', Junction: 'junction', Bridge: 'bridge-conveyor',
  Phase: 'phase-conveyor', Sorter: 'sorter', Inverted: 'inverted-sorter', Router: 'router', Distributor: 'distributor',
  Overflow: 'overflow-gate', Underflow: 'underflow-gate', Unloader: 'unloader', Driver: 'mass-driver'
};
const ctor = Object.fromEntries(Object.entries(names).map(([k, v]) => [v, k]));
const size = b => ({ 'silicon-smelter': 2, distributor: 2, 'mass-driver': 3 })[b] || 1;
const rots = ['East', 'North', 'West', 'South'];
const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });
const array = xs => { const out = []; for (; xs.$ === 'Con'; xs = xs.tail) out.push(xs.head); return out; };
const some = v => v == null ? { $: 'None' } : { $: 'Some', value: v };
const link = ([x, y]) => ({ $: 'Link', x, y });
const bend = tiles => ({
  $: 'Layout', width: Math.max(...tiles.map(t => t.x + size(t.block))), height: Math.max(...tiles.map(t => t.y + size(t.block))),
  tiles: list(tiles.map(t => ({ $: 'Tile', block: { $: ctor[t.block] }, x: t.x, y: t.y, rot: { $: rots[t.rot || 0] },
    item: some(t.item && { $: t.item[0].toUpperCase() + t.item.slice(1) }), to: some(t.to && link(t.to)),
    links: list((t.links || []).map(link)) })))
});
const plain = l => array(l.tiles).map(t => ({
  block: names[t.block.$], x: t.x, y: t.y, rot: rots.indexOf(t.rot.$),
  item: t.item.$ === 'Some' ? t.item.value.$.toLowerCase() : null,
  to: t.to.$ === 'Some' ? [t.to.value.x, t.to.value.y] : null, links: array(t.links).map(k => [k.x, k.y])
}));

const t = (block, x, y, more) => ({ block, x, y, ...more });
const S = 'silicon-smelter', C = 'conveyor', PL = 'plastanium-conveyor', B = 'bridge-conveyor', P = 'phase-conveyor';
const N = 'power-node', R = 'router', D = 'distributor', M = 'mass-driver', O = 'sorter';
const both = (name, a, b) => ({ [`${name}`]: [a, b], [`${name}, reversed`]: [b, a] });
const fixture = f => JSON.parse(readFileSync(`tests/fixtures/banks/${f}.json`, 'utf8')).tiles;
const cases = {
  ...both('same tile conveyor/sorter', t(C, 1, 1, { rot: 1 }), t(O, 1, 1, { item: 'coal' })),
  ...both('conveyor turned twice', t(C, 1, 1, { rot: 1 }), t(C, 1, 1, { rot: 2 })),
  'plastanium, sorter, conveyor': [t(PL, 1, 1), t(O, 1, 1), t(C, 1, 1)],
  ...both('distributor/router', t(R, 1, 1), t(D, 1, 1)),
  'distributor over two routers': [t(R, 1, 1), t(R, 2, 1), t(D, 1, 1), t(R, 4, 4), t(D, 3, 3)],
  ...both('conveyor inside smelter', t(S, 1, 1), t(C, 2, 2)),
  ...both('conveyor at smelter corner', t(S, 1, 1), t(C, 1, 1)),
  ...both('sorter and smelters', t(S, 1, 1), t(O, 2, 1)),
  ...both('driver/router', t(M, 1, 1), t(R, 1, 1)),
  ...both('driver/router at middle', t(M, 1, 1), t(R, 2, 2)),
  'skipped plan frees nothing': [t(S, 1, 1), t(D, 2, 1), t(R, 3, 1)],
  'one bridge, one phase': [t(B, 0, 0), t(P, 0, 3)],
  'bridge chain': [t(B, 0, 0), t(B, 3, 0), t(B, 6, 0)],
  'bridge chain, reversed': [t(B, 6, 0), t(B, 3, 0), t(B, 0, 0)],
  'bridge, phase, bridge': [t(B, 0, 0), t(P, 2, 0), t(B, 4, 0), t(P, 8, 0)],
  'bridge, router, bridge out of line': [t(B, 0, 0), t(B, 2, 1), t(B, 2, 0)],
  'links out of range or kind': [t(B, 0, 0, { to: [6, 0] }), t(B, 6, 0), t(B, 0, 2, { to: [2, 2] }), t(R, 2, 2),
    t(B, 0, 4, { to: [3, 4] }), t(B, 0, 6, { to: [2, 8] }), t(B, 2, 8), t(P, 4, 6, { to: [6, 6] }), t(B, 6, 6)],
  'mutual bridge links': [t(B, 0, 0, { to: [3, 0] }), t(B, 3, 0, { to: [0, 0] })],
  'link to skipped, partly covered': [t(B, 0, 0, { to: [2, 1] }), t(S, 1, 0), t(B, 2, 1)],
  'linked then unlinked bridge': [t(B, 0, 0, { to: [0, 3] }), t(B, 0, 3), t(B, 0, 6)],
  'drivers': [t(M, 0, 0, { to: [60, 0] }), t(M, 60, 0), t(M, 0, 4, { to: [3, 8] }), t(R, 3, 8), t(M, 5, 0, { to: [9, 0] }), t(M, 9, 0)],
  'node without links by smelters': [t(N, 0, 0), t(S, 2, 0), t(S, 2, 3)],
  'node without links, nodes and phases': [t(N, 0, 0), t(N, 4, 0), t(P, 0, 3), t(N, 8, 0), t(S, 4, 2)],
  'node link to nothing only': [t(N, 0, 0, { links: [[9, 9]] }), t(S, 2, 0)],
  'node link out of range': [t(N, 0, 0, { links: [[9, 0]] }), t(N, 9, 0, { links: [[0, 0]] }), t(S, 2, 2)],
  'one-way node link, linker first': [t(N, 0, 0, { links: [[3, 0]] }), t(N, 3, 0, { links: [[3, 3]] }), t(S, 3, 3)],
  'one-way node link, linker last': [t(N, 3, 0, { links: [[3, 3]] }), t(N, 0, 0, { links: [[3, 0]] }), t(S, 3, 3)],
  'mutual node links': [t(N, 0, 0, { links: [[3, 0], [0, 3]] }), t(N, 3, 0, { links: [[0, 0]] }), t(S, 0, 3)],
  'node link listed twice': [t(N, 0, 0, { links: [[3, 0], [3, 0]] }), t(S, 3, 0)],
  'node link to router': [t(N, 0, 0, { links: [[3, 0]] }), t(R, 3, 0)],
  ...both('node under smelter', t(N, 2, 2), t(S, 1, 1)),
  'node links listed both ways, unlisted smelter near the first': [t(N, 0, 0, { links: [[4, 0]] }), t(N, 4, 0, { links: [[0, 0]] }), t(S, 0, 3)],
  'node link to a far tile of a smelter': [t(N, 0, 0, { links: [[4, 1]] }), t(S, 3, 0)],
  'node link listed twice, adjacent target': [t(N, 0, 0, { links: [[1, 0], [1, 0]] }), t(S, 1, 0)],
  'node linked to itself': [t(N, 0, 0, { links: [[0, 0]] }), t(S, 2, 0)],
  'eleven node links': [t(N, 5, 5, { links: Array.from({ length: 11 }, (_, i) => [i, 3]) }),
    ...Array.from({ length: 11 }, (_, i) => t(P, i, 3))],
  'turned blocks that do not rotate': [t(O, 0, 0, { rot: 1, item: 'sand' }), t(R, 1, 0, { rot: 2 }), t(S, 2, 0, { rot: 3 }),
    t('junction', 4, 0, { rot: 1 }), t('unloader', 5, 0, { rot: 3, item: 'silicon' }), t(B, 6, 0, { rot: 2 }), t(N, 7, 0, { rot: 1 }),
    t('inverted-sorter', 0, 2, { item: 'coal' }), t('armored-conveyor', 1, 2, { rot: 3 }), t(PL, 2, 2, { rot: 2 })],
  'phase reach': [t(P, 0, 0), t(P, 12, 0), t(P, 0, 2), t(P, 13, 2)],
  ...both('armored/bridge', t('armored-conveyor', 1, 1, { rot: 1 }), t(B, 1, 1)),
  ...both('junction/overflow', t('junction', 1, 1), t('overflow-gate', 1, 1)),
  'control k2-4x3': fixture('tricks/k2-4x3'),
  'control k5-7x4': fixture('tricks/k5-7x4'),
  'control k10-10x6': fixture('tricks/k10-10x6')
};

for (const f of process.argv.slice(2)) cases[f] = JSON.parse(readFileSync(f, 'utf8')).tiles;

const files = Object.entries(cases).map(([name, tiles], i) => {
  const bytes = Buffer.from(array(F.encode(bend(tiles))));
  const path = `${dir}/${i}.txt`;
  writeFileSync(path, bytes.toString('base64'));
  const read = F.read(list([...bytes])), got = F.file(list([...bytes]));
  if (got.$ !== 'Some') throw new Error(`${name}: decode failed`);
  return { name, path, tiles: plain(read.value), built: plain(got.value) };
});
const out = execFileSync('java', ['-cp', `${dir}/classes${delimiter}${jar}`, 'Paste', ...files.map(f => f.path)],
  { encoding: 'utf8', maxBuffer: 1 << 26, timeout: 600000 });
const pasted = out.split('\n').filter(l => l.startsWith('PASTE ')).map(l => JSON.parse(l.slice(6)));
if (pasted.length !== files.length) throw new Error(out);

const show = a => JSON.stringify(a);
const at = b => `${b.block}@${b.x},${b.y}`;
let differing = 0;
files.forEach((f, i) => {
  const game = new Map(pasted[i].tiles.map(b => [at(b), b])), diffs = [];
  for (const b of f.built) {
    const g = game.get(at(b));
    if (!g) { diffs.push(`built has ${at(b)}, game doesn't`); continue; }
    game.delete(at(b));
    for (const k of ['rot', 'item']) if (b[k] !== g[k]) diffs.push(`${at(b)} ${k}: built ${b[k]}, game ${g[k]}`);
    if (show(b.to) !== show(g.to)) diffs.push(`${at(b)} to: built ${show(b.to)}, game ${show(g.to)} (valid ${g.valid})`);
    const want = b.links.map(show).sort(), has = g.links.map(show);
    if (show(want) !== show(has)) diffs.push(`${at(b)} node links: built ${show(want)}, game ${show(has)}`);
  }
  for (const g of game.keys()) diffs.push(`game has ${g}, built doesn't`);
  if (diffs.length) {
    differing++;
    console.log(`## ${f.name}\n  in ${show(f.tiles.map(t => [at(t), t.rot, t.item, t.to, t.links.length ? t.links : undefined]))}`);
    console.log(`  queued ${show(pasted[i].queued)}\n  ` + diffs.join('\n  '));
  } else console.log(`same: ${f.name}`);
});
console.log(`${files.length} files, ${differing} differ`);
