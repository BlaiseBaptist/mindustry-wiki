// Writes the tables of states for the one-separator prints (model/Rand*Table*.bend).
//   bend model/RandPeek.bend -o /tmp/peek.mjs
//   node explore/random/table/table.mjs /tmp/peek.mjs model
// Only a help to find the tables: the Bend files prove every line of them.
import {writeFileSync} from 'node:fs';
import {pathToFileURL} from 'node:url';
const Z = (await import(pathToFileURL(process.argv[2]))).default, dir = process.argv[3];
const J = JSON.stringify;
const list = (...r) => r.reduceRight((t, h) => ({$: 'Con', head: h, tail: t}), {$: 'Nil'});
const arr = l => { const r = []; while (l.$ === 'Con') { r.push(l.head); l = l.tail; } return r; };
const nat = n => `${n}n`, nats = l => `[${arr(l).map(nat).join(', ')}]`;
const bool = b => b ? 'True{}' : 'False{}';

function load(l) {
  if (l.$ === 'Empty') return 'G.Empty{}';
  if (l.$ === 'One') return `G.One{${l.a}n, ${l.p}}`;
  if (l.$ === 'Two') return `G.Two{${l.a}n, ${l.p}, ${l.b}n, ${l.q}}`;
  return `G.Three{${l.a}n, ${l.p}, ${l.b}n, ${l.q}, ${l.c}n, ${l.r}}`;
}
function cell(c) {
  if (c.$ === 'Craft') {
    if (c.maker.name === 12) return `O.craft(${nats(c.held)}, ${c.progress}, ${c.turn}n)`;
    if (c.maker.name !== 30 || arr(c.held).some(Boolean)) throw Error('jar');
    return 'O.empty()';
  }
  if (c.$ === 'Belt') return `G.Belt{${load(c.load)}, ${c.low}, ${c.nap}n}`;
  if (c.$ === 'Flips') { if (c.e || c.n || c.w || c.s) throw Error('flips'); return 'O.flips()'; }
  if (c.$ === 'Still') return 'G.Still{}';
  throw Error(c.$);
}
const inside = x => { // the items on their way
  const r = [0, 0, 0, 0];
  for (const c of arr(x.state.cells)) {
    if (c.$ === 'Craft' && c.maker.name === 12) arr(c.held).forEach((n, i) => r[i] += n);
    if (c.$ === 'Belt') for (const [k, p] of [['a', 'p'], ['b', 'q'], ['c', 'r']]) if (p in c.load) r[c.load[k]]++;
  }
  return r;
};

function table(name, sorted, goal, timing, order) {
  const sorts = sorted ? list({$: 'Only', item: goal}, {$: 'Rest', item: goal}) : list({$: 'Any'});
  const start = Z.first({$: timing}, {$: order}, sorted, goal);
  const s0 = Z.once(sorts, start);
  if (!s0.calm) throw Error('first tick');
  const seen = new Map([[J(s0.live), 0]]), states = [s0.live], rows = [];
  for (let i = 0; i < states.length; i++) {
    const quiet = Z.quiet(sorts, states[i]);
    rows.push([0, 5, 8, 10].map(r => {
      const o = Z.tour(sorts, r, quiet), key = J(o.live);
      if (!o.calm || o.tally.work !== 35 || !o.tally.clean) throw Error(`${name} state ${i}: ${J(o.tally)}`);
      if (!seen.has(key)) { seen.set(key, states.length); states.push(o.live); }
      return `T.Step{${seen.get(key)}n, ${nats(o.tally.made)}, ${nats(o.tally.gave)}}`;
    }));
  }
  const n = states.length, by = (f, last) => states.map((_, i) => `    case ${i}n:\n      ${f(i)}\n`).join('') + `    case ${n}n+j:\n      ${last}\n`;
  const plant = sorted ? `O.sorted_plant(M.${timing}{}, O.ways(F.${order}{}, Game.West{}), O.four_of(), ${goal}n, Some{5n}, Some{6n})`
    : `O.mixed_plant(M.${timing}{}, O.ways(F.${order}{}, Game.East{}), Some{3n})`;
  const more = sorted ? '[[], [], [], [], [], []]' : '[[], [], []]';
  const live = x => `at([${arr(x.state.cells).map(cell).join(', ')}], ${nats(x.state.order)}, ${x.state.clock}n, [${arr(x.got).map(nats).join(', ')}])`;
  const args = '~st, ~pend, ~steps, draws(), O.rolls(), sorts(), ' + `${n}n, 34n, 35n, 9n`;
  let s = `import Base
import ./FourRuns.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandBlocks.bend as X
import ./RandCycle.bend as C
import ./RandLaw.bend as L
import ./RandOne.bend as O
import ./RandTable.bend as T
import ./Rate.bend as R

# Written by explore/random/table/table.mjs. The states in which the ${sorted ? 'sorted' : 'mixed'} print for one separator${sorted ? `, set to\n# item ${goal},` : ''} can be one tick after a craft has ended, and where each draw takes it 35 ticks later.
# Timing ${timing}, neighbour order ${order}.

def draws() -> +List<+List<Nat>>:
  O.draws(${more})

def among(+rs: +List<Nat>) -> T.Among(draws(), X.dealt(draws(), rs), O.rolls()):
  O.one_of_four(${more}, {==}, rs)

def at(cells: +List<G.Cell>, order: +List<Nat>, clock: Nat, got: +List<+List<Nat>>) -> X.Live:
  X.Live{draws(), ${plant}, O.state(cells, order, clock, True{}), got}

def sorts() -> +List<L.Sort>:
  ${sorted ? `[L.Only{${goal}n}, L.Rest{${goal}n}]` : '[L.Any{}]'}

def st(k: Nat) -> X.Live:
  match k:
${by(i => live(states[i]), live(states[0]))}
# What is on its way in each state.
def pend(k: Nat) -> +List<Nat>:
  match k:
${by(i => `[${inside(states[i]).map(nat).join(', ')}]`, '[]')}
def steps(k: Nat) -> +List<T.Step>:
  match k:
${by(i => `[${rows[i].join(', ')}]`, '[]')}
`;
  const sound = '(({==}, ({==}, {==})), '.repeat(4) + 'Unit{}' + ')'.repeat(4);
  // All in one definition: a proof of each line by itself would have the kernel compute it three times.
  s += `# The last line first. Each is one computation without unknowns.\ndef lines() -> T.Lines(${args}, ${n}n):\n${states.map(() => `  (({==}, (${sound}, ({==}, {==}))),\n`).join('')}  Unit{}${')'.repeat(n)}\n\n`;
  s += `def start() -> X.Live:
  O.${sorted ? 'sorted' : 'mixed'}_start(M.${timing}{}, F.${order}{}${sorted ? `, ${goal}n` : ''})

def dawn(+v: C.Days(1n)) -> C.Dawn(st, pend, ${n}n, 1n, 9n, sorts(), start(), v):
  T.dawn_of(~st, ~pend, ${n}n, 1n, 9n, sorts(), start(), v, 0n, 0n, [0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n], {==}, {==}, {==}, {==})

# For every arrival and every sequence of draws, at every rate r that n copies can do.
law runs:
  for +r: R.Rate
  for +n: Nat
  for +can: O.Can(r, n)
  for +w: +List<L.Day>
  L.Behind(r, n, O.late(r), w, L.total(w, start(), sorts()))

def runs(r, n, can, w):
  T.steady(~st, ~pend, ~steps, ~draws(), ~O.rolls(), ~among, sorts(), ${n}n, 34n, 35n, 9n, lines(), 1n, start(), +v => dawn(v), r, n, can, w)
`;
  writeFileSync(`${dir}/${name}.bend`, s);
  console.log(name, n);
}
for (const timing of ['Float', 'Nominal']) for (const order of ['T12', 'T21']) {
  const tag = timing[0] + (order === 'T12' ? '1' : '2');
  table(`RandMixed${tag}`, false, 0, timing, order);
  for (let g = 0; g < 4; g++) table(`RandSorted${g}${tag}`, true, g, timing, order);
}
