// model-paste.mjs for GenFiles.read and GenPlace.built: every crafter and large nodes too. The recipe here has all
// crafters and all items. Needs $BEND, Java and vendor/; links of nodes that the game adds by
// itself are known to be missing in built. node tests/gen-paste.mjs [design.json...] prints every file's difference.
import { execFileSync } from 'node:child_process';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { delimiter, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const BEND = process.env.BEND || 'bend', jar = resolve('vendor/server-release.jar'), dir = 'build/cand/gen-paste';
mkdirSync(`${dir}/classes`, { recursive: true });
const facts = JSON.parse(readFileSync('explore/facts/facts.json', 'utf8')).crafters;
const crafters = (Array.isArray(facts) ? facts.map(c => [c.name, c.size]) : Object.entries(facts).map(([k, c]) => [k, c.size]));
writeFileSync(`${dir}/built.bend`, `import Base
import ../../../model/GenBlocks.bend as B
import ../../../model/GenFile.bend as Fl
import ../../../model/GenFiles.bend as Gf
import ../../../model/GenPlace.bend as S
import ../../../model/GenRecipes.bend as Rs
import ../../../model/GenUp.bend as U
import ../../../model/KilnAny.bend as Kiln
import ../../../model/Rate.bend as R

def maker(name: Nat, size: Nat) -> B.Maker:
  B.Maker{name, size, 0n, True{}, 40n, 0, 0, 10n, 3n, Nil{}, 0n, 1n}

# Not a real recipe: every crafter, by name and size, and every item.
def all() -> B.Recipe:
  B.Recipe{[${[...Array(22).keys()].map(i => i + 'n').join(', ')}], 0n, 3n, B.Grain{30n, 10n, 3n},
    [${crafters.map(([, size], i) => `maker(${i}n, ${size}n)`).join(', ')}], Nil{}, Nil{}}

def of(m: Maybe<&2, B.Layout>) -> Maybe<&2, B.Layout>:
  match m:
    case None{}:
      None{}
    case Some{l}:
      Some{S.built(l)}

def file(bytes: +List<U32>) -> Maybe<&2, B.Layout>:
  of(Gf.read(all(), bytes))

def encode(l: Fl.Layout) -> +List<U32>:
  Fl.encode(l)

def read(bytes: +List<U32>) -> Maybe<&2, B.Layout>:
  Gf.read(all(), bytes)

# The best metaglass file of GenKiln.kiln_file.
def kiln() -> +List<U32>:
  Gf.write(Rs.metaglass(), Gf.layout(U.base_of(Kiln.chosen())))

def items() -> +List<String>:
  Fl.items()

def pieces() -> +List<Fl.Piece>:
  Fl.blocks()

def title(k: Fl.Piece) -> String:
  Fl.title(k)

def side(k: Fl.Piece) -> Nat:
  Fl.size(k)
`);
execFileSync(BEND, [`${dir}/built.bend`, '-o', `${dir}/built.mjs`], { stdio: 'pipe', timeout: 600000 });
const { default: F } = await import(pathToFileURL(resolve(dir, 'built.mjs')).href);
execFileSync('javac', ['-nowarn', '-cp', jar, '-d', `${dir}/classes`, 'dumper/Paste.java']);

const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });
const array = xs => { const out = []; for (; xs.$ === 'Con'; xs = xs.tail) out.push(xs.head); return out; };
const pieces = array(F.pieces()), items = array(F.items());
const ctor = Object.fromEntries(pieces.map(k => [F.title(k), k.$])), sizes = Object.fromEntries(pieces.map(k => [F.title(k), F.side(k)]));
const size = b => sizes[b];
const names = {
  Node: 'power-node', Large: 'power-node-large', Conveyor: 'conveyor', Titanium: 'titanium-conveyor',
  Armored: 'armored-conveyor', Plastanium: 'plastanium-conveyor', Junction: 'junction', Bridge: 'bridge-conveyor',
  Phase: 'phase-conveyor', Sorter: 'sorter', Inverted: 'inverted-sorter', Router: 'router', Distributor: 'distributor',
  Overflow: 'overflow-gate', Underflow: 'underflow-gate', Unloader: 'unloader', Driver: 'mass-driver'
};
const named = b => b.$ === 'Factory' ? crafters[b.maker.name][0] : names[b.$];
const rots = ['East', 'North', 'West', 'South'];
const some = v => v == null ? { $: 'None' } : { $: 'Some', value: v };
const link = ([x, y]) => ({ $: 'Link', x, y });
const bend = tiles => ({
  $: 'Layout', width: Math.max(...tiles.map(t => t.x + size(t.block))), height: Math.max(...tiles.map(t => t.y + size(t.block))),
  tiles: list(tiles.map(t => ({ $: 'Tile', piece: { $: ctor[t.block] }, x: t.x, y: t.y, rot: { $: rots[t.rot || 0] },
    item: some(t.item && items.indexOf(t.item)), to: some(t.to && link(t.to)),
    links: list((t.links || []).map(link)) })))
});
const plain = l => array(l.tiles).map(t => ({
  block: named(t.block), x: t.x, y: t.y, rot: rots.indexOf(t.rot.$),
  item: t.item.$ === 'Some' ? items[t.item.value] : null,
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
  // GenBlocks' own: other makers, large nodes, other items.
  ...Object.fromEntries(crafters.map(([name, side]) => [`${name} beside and over belts`, [t(C, 1, 1), t(name, 1, 1), t(name, 1 + side, 1, { rot: 1 }), t(O, 1, 1, { item: 'lead' })]])),
  ...both('large node over a node', t(N, 1, 1), t('power-node-large', 1, 1)),
  'large node over four nodes': [t(N, 1, 1), t(N, 2, 1), t(N, 1, 2), t(N, 2, 2), t('power-node-large', 1, 1)],
  'large node beside its place': [t(N, 2, 2), t('power-node-large', 1, 1), t('power-node-large', 2, 2)],
  ...both('large node/kiln', t('power-node-large', 1, 1), t('kiln', 2, 1)),
  ...both('large node/belt', t('power-node-large', 1, 1), t(C, 2, 2)),
  'large nodes linked': [t('power-node-large', 0, 0, { links: [[8, 0], [0, 9]] }), t('power-node-large', 8, 0), t('kiln', 0, 9)],
  'settings': [t(O, 0, 0, { item: 'metaglass' }), t('unloader', 1, 0, { item: 'phase-fabric' }), t('inverted-sorter', 2, 0, { item: 'pyratite' })],
  'unlinked ends linked to nowhere': [t(B, 0, 0, { to: [0, 200] }), t(B, 2, 0, { to: [2, 200] }), t(P, 4, 0, { to: [4, 200] }), t(P, 8, 0, { to: [8, 200] })],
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
{
  const bytes = Buffer.from(array(F.kiln())), path = `${dir}/kiln.txt`, read = F.read(list([...bytes])), got = F.file(list([...bytes]));
  writeFileSync(path, bytes.toString('base64'));
  files.push({ name: 'the best metaglass file', path, tiles: plain(read.value), built: plain(got.value) });
}
const out = execFileSync('java', ['-cp', `${dir}/classes${delimiter}${jar}`, 'Paste', ...files.map(f => f.path)],
  { encoding: 'utf8', maxBuffer: 1 << 26, timeout: 600000 });
const pasted = out.split('\n').filter(l => l.startsWith('PASTE ')).map(l => JSON.parse(l.slice(6)));
if (pasted.length !== files.length) throw new Error(out);

const show = a => JSON.stringify(a);
const at = b => `${b.block}@${b.x},${b.y}`;
let differing = 0, wrong = 0;
files.forEach((f, i) => {
  const game = new Map(pasted[i].tiles.map(b => [at(b), b])), diffs = [], known = []; // known: what built leaves out, power links and links that carry nothing
  for (const b of f.built) {
    const g = game.get(at(b));
    if (!g) { diffs.push(`built has ${at(b)}, game doesn't`); continue; }
    game.delete(at(b));
    for (const k of ['rot', 'item']) if (b[k] !== g[k]) diffs.push(`${at(b)} ${k}: built ${b[k]}, game ${g[k]}`);
    if (show(b.to) !== show(g.to)) (g.valid ? diffs : known).push(`${at(b)} to: built ${show(b.to)}, game ${show(g.to)} (valid ${g.valid})`);
    const want = b.links.map(show).sort(), has = g.links.map(show);
    if (show(want) !== show(has)) known.push(`${at(b)} node links: built ${show(want)}, game ${show(has)}`);
  }
  for (const g of game.keys()) diffs.push(`game has ${g}, built doesn't`);
  if (diffs.length) wrong++;
  if (diffs.length || known.length) {
    differing++;
    console.log(`## ${f.name}\n  in ${show(f.tiles.map(t => [at(t), t.rot, t.item, t.to, t.links.length ? t.links : undefined]))}`);
    console.log(`  queued ${show(pasted[i].queued)}\n  ` + [...diffs.map(d => `WRONG ${d}`), ...known].join('\n  '));
  } else console.log(`same: ${f.name}`);
});
console.log(`${files.length} files, ${differing} differ in power links or dead links, ${wrong} in anything else`);
if (wrong) process.exitCode = 1;
