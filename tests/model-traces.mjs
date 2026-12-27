// Opt-in, like general-proofs.mjs: node --test tests/model-traces.mjs
// Checks the recorded game traces that model/Machine.bend must reproduce. With Java and
// server-release.jar (in vendor/, or in the folder MINDUSTRY_VENDOR names) it records them again
// and compares; without them that part is skipped. To record new fixtures:
//   node tests/model-traces.mjs --record > tests/fixtures/traces/silicon.json
//
// One fixture per case:
//   builds  [role, block, x, y, rotation, neighbors, links, power graph], in placement order. Other
//           fields name a building by its index here. x, y is the lower left tile. Role "tile" is
//           part of the print; the feeds, the item void ("out") and the power source are the trial's.
//   group   the update order before tick 1
//   hashes  base64, four bytes a tick (big-endian): FNV-1a of that tick's core line
//   states  { tick: [totals so far, core, rest, core with decimal floats] }
//   digest  SHA-256 of every tick's core + ' # ' + rest + '\n'
//   totals  [ticks between entries, then silicon,coal,sand so far]
// A core line is what the model must reproduce. Floats are their raw 32 bits in hex.
//   silicon delivered, coal taken and sand taken this tick; then in placement order
//   B<items>/<minitem>/<ticks asleep>   belt: front item first, c coal, a sand, s silicon, then y
//   S<coal>/<sand>/<silicon>/<progress>/<next neighbor to unload to>/<ticks since the unload timer>
//   o<indices>                          the update order after the tick; sleeping belts are absent
// rest is what the model may leave out: v<who updated> f<feed counters>, then per belt
// x<x offsets>/<mid>/<clogHeat> and per smelter e<efficiency>/<power status>/<satisfaction>.
import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { delimiter, resolve } from 'node:path';
import { test } from 'node:test';
import { deflateSync, inflateSync } from 'node:zlib';
import { siliconPrint } from './helpers/silicon-print.mjs';

const FIXTURE = new URL('fixtures/traces/silicon.json', import.meta.url);

// Rows from the top. > ^ < v conveyors, r u l D titanium, S a smelter's lower left tile with s
// for its others, N the node. links are tiles; order permutes the tile list.
function print({ rows, links = [], order = 0 }) {
  const h = rows.length, w = rows[0].length, tiles = [];
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const c = rows[h - 1 - y][x], slow = '>^<v'.indexOf(c), fast = 'rulD'.indexOf(c);
    if (slow >= 0) tiles.push({ block: 'conveyor', x, y, rot: slow });
    else if (fast >= 0) tiles.push({ block: 'titanium-conveyor', x, y, rot: fast });
    else if (c === 'S') tiles.push({ block: 'silicon-smelter', x, y, rot: 0 });
    else if (c === 'N') tiles.push({ block: 'power-node', x, y, rot: 0, links: links.map(([a, b]) => [a - x, b - y]) });
  }
  let seed = order;
  if (order) for (let i = tiles.length - 1; i > 0; i--) {
    seed = Math.imul(seed, 1103515245) + 12345 >>> 0;
    const j = (seed >>> 8) % (i + 1);
    [tiles[i], tiles[j]] = [tiles[j], tiles[i]];
  }
  const out = [], u8 = v => out.push(v & 255), u16 = v => { u8(v >> 8); u8(v); }, i32 = v => { u16(v >> 16); u16(v); };
  const names = [...new Set(tiles.map(t => t.block))];
  u16(w); u16(h); u8(0); u8(names.length);
  for (const n of names) { u16(n.length); for (const c of n) u8(c.charCodeAt()); }
  i32(tiles.length);
  for (const t of tiles) {
    u8(names.indexOf(t.block)); u16(t.x); u16(t.y);
    if (t.links) { u8(8); u8(t.links.length); for (const [a, b] of t.links) { u16(a); u16(b); } } else u8(0);
    u8(t.rot);
  }
  return Buffer.concat([Buffer.from('msch\x01', 'latin1'), deflateSync(Buffer.from(out))]);
}

// The print's tiles as listed: [block, x, y, rotation, linked tiles].
function listed(bytes) {
  const d = inflateSync(bytes.subarray(5));
  let p = 0;
  const u8 = () => d[p++], u16 = () => (p += 2, d.readInt16BE(p - 2)), i32 = () => (p += 4, d.readInt32BE(p - 4));
  const utf = () => { const n = u16(); p += n; return d.toString('utf8', p - n, p); };
  const width = u16(), height = u16();
  for (let i = u8(); i > 0; i--) { utf(); utf(); }
  const names = Array.from({ length: u8() }, utf);
  const tiles = Array.from({ length: i32() }, () => {
    const block = names[u8()], x = u16(), y = u16(), type = u8(), links = [];
    assert.ok(type === 0 || type === 8, `config type ${type}`);
    if (type === 8) for (let i = u8(); i > 0; i--) links.push([x + u16(), y + u16()]);
    return [block, x, y, u8(), links];
  });
  return { width, height, tiles };
}

// The tiles in placement order: the planner moves nodes last and keeps the rest as listed.
function placed(bytes) {
  const tiles = listed(bytes).tiles.map(t => t.slice(0, 4)), node = t => t[0] === 'power-node';
  return [...tiles.filter(t => !node(t)), ...tiles.filter(node)];
}

const long = { rows: ['.>>vN...', '>^.ssv..', '>>>Ss>>>'], links: [[3, 0]] };
const laser = { rows: ['N...', '....', '>ss.', '>Ss>'], links: [[1, 0]] };
const mixing = { rows: ['v.<>.', 'D>ssD', '>>Ssv', '>u.N>'], links: [[2, 1]] };
// Unless a case says otherwise its feeds are counted exactly, as the model does. feed: 'float'
// is Sim.java's own feed.
const CASES = {
  good: { variant: 'good' },
  'good, float feed': { variant: 'good', feed: 'float' },
  costly: { variant: 'costly' },
  broken: { variant: 'broken' },
  blocked: { variant: 'blocked', ticks: 1200 },
  bad: { variant: 'bad' },
  long,
  'long, float feed': { ...long, feed: 'float' },
  'long, order 1': { ...long, order: 1 },
  'long, order 2': { ...long, order: 2 },
  'mixed belts': { rows: ['.>rvN...', '>u.ssD..', 'r>>Ssr>r'], links: [[3, 0]] },
  // A belt has one exit and there is one coal inlet, so a second smelter never gets coal.
  'two smelters, one idle': { rows: ['.ss.', '.Ss.', '>ssN', '>Ss>'], links: [[1, 0], [1, 2]] },
  'two smelters, split inputs': { rows: ['.ss..', '.SsN.', '>^ss.', '>>Ss>'], links: [[1, 2], [2, 0]], ticks: 900 },
  laser,
  'laser missing': { ...laser, links: [], ticks: 800 },
  'laser missing, auto-linked': { ...laser, links: [], auto: true },
  // Every entry toggles the link, so the second removes it.
  'laser duplicated': { ...laser, links: [[1, 0], [1, 0]], ticks: 800 },
  // The trial puts its power source beside the smelter, which powers it without any link.
  'powered by the source': { rows: ['..N.', '....', '>ss.', '>Ss>'] },
  // Coal and sand share a belt: the tile order decides whether it jams.
  'shared belt': { ...mixing, ticks: 900 },
  'shared belt, order 1': { ...mixing, order: 1, ticks: 900 },
  'shared belt, order 2': { ...mixing, order: 2, ticks: 900 },
  'shared belt, order 3': { ...mixing, order: 3, ticks: 900 }
};
const ticksOf = c => c.ticks || 400;
const bytesOf = async c => Buffer.from(c.variant ? await siliconPrint(c.variant) : print(c));

function fnv(text) {
  let h = 0x811c9dc5;
  for (let i = 0; i < text.length; i++) h = Math.imul(h ^ text.charCodeAt(i), 0x01000193);
  return h >>> 0;
}

/** First tick whose core line differs from the recording, or 0. */
function firstDifference(trace, cores) {
  const hashes = Buffer.from(trace.hashes, 'base64');
  assert.equal(cores.length, hashes.length / 4, 'one core line per tick');
  return cores.findIndex((core, i) => fnv(core) !== hashes.readUInt32BE(i * 4)) + 1;
}

// Prints one line a tick: silicon coal sand cells order fault. Cells end in ';'.
const BEND_SIDE = `import Base
import ../../model/Game.bend as G
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Service.bend as V

def request() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

def item(i: M.Item, p: U32) -> String:
  match i:
    case M.Coal{}:
      "c" ++ U32.show(p)
    case M.Sand{}:
      "a" ++ U32.show(p)
    case M.Silicon{}:
      "s" ++ U32.show(p)

def load(l: M.Load) -> String:
  match l:
    case M.Empty{}:
      ""
    case M.One{a, p}:
      item(a, p)
    case M.Two{a, p, b, q}:
      item(a, p) ++ "," ++ item(b, q)
    case M.Three{a, p, b, q, c, r}:
      item(a, p) ++ "," ++ item(b, q) ++ "," ++ item(c, r)

def exits(es: +List<M.Exit>) -> String:
  match es:
    case Nil{}:
      ""
    case Con{M.Into{i, side}, t}:
      Nat.show(i) ++ "," ++ exits(t)
    case Con{e, t}:
      exits(t)

def cells(ps: +List<M.Part>, cs: +List<M.Cell>, +clock: Nat) -> String:
  match ps cs:
    case Con{p, pt} Con{M.Belt{l, low, nap}, t}:
      "B" ++ load(l) ++ "/" ++ U32.show(low) ++ "/" ++ Nat.show(nap) ++ ";" ++ cells(pt, t, clock)
    case Con{M.Oven{on, gain, full, outs}, pt} Con{M.Smelt{c, s, m, p, turn}, t}:
      "S" ++ Nat.show(c) ++ "/" ++ Nat.show(s) ++ "/" ++ Nat.show(m) ++ "/" ++ U32.show(p) ++ "/" ++
        Nat.show(turn) ++ "/" ++ Nat.show(clock) ++ "/" ++ exits(outs) ++ ";" ++ cells(pt, t, clock)
    case Con{p, pt} Con{c, t}:
      "-;" ++ cells(pt, t, clock)
    case ps cs:
      ""

def indices(o: +List<Nat>) -> String:
  match o:
    case Nil{}:
      ""
    case Con{h, t}:
      Nat.show(h) ++ "," ++ indices(t)

def state(x: M.Live) -> String:
  match x:
    case M.Live{M.Machine{ps, cf, sf}, M.State{cs, o, a, b, clock, fault}}:
      cells(ps, cs, clock) ++ " " ++ indices(o) ++ " " ++ Nat.show(M.ones(fault))

def line(t: V.Tally<M.Live>) -> String:
  match t:
    case V.Tally{a, b, c, x}:
      Nat.show(a) ++ " " ++ Nat.show(b) ++ " " ++ Nat.show(c) ++ " " ++ state(x)

def trace(n: Nat, x: M.Live) -> IO(Unit):
  match n:
    case 0n:
      IO.pure(Unit, Unit{})
    case 1n+p:
      +t = M.beat(x)
      do IO<Unit>:
        IO.print(line(t))
        trace(p, V.state_of(M.Live, t))

def main() -> IO(Unit):
  do IO<Unit>:
`;

const vendor = resolve(process.env.MINDUSTRY_VENDOR || 'vendor');
const jar = vendor + '/server-release.jar';
function missing() {
  if (!existsSync(jar)) return `no ${jar}; set MINDUSTRY_VENDOR to the folder that has it`;
  if (spawnSync('javac', ['-version']).status !== 0 || spawnSync('java', ['-version']).status !== 0) return 'no working java and javac on PATH';
  return false;
}

/** Runs dumper/Trace.java on the cases and returns the fixtures. */
async function record(extra = '') {
  mkdirSync('build', { recursive: true });
  const dir = mkdtempSync('build/traces-');
  try {
    const run = { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'], timeout: 300000, maxBuffer: 1 << 28 };
    execFileSync('javac', ['-nowarn', '-cp', jar, '-d', dir, 'dumper/Sim.java', 'dumper/Trace.java'], run);
    let list = '';
    for (const [name, c] of Object.entries(CASES)) {
      const n = ticksOf(c), options = [`show=41,120,${n}`, `feed=${c.feed || 'exact'}`, c.auto ? 'auto' : '', extra];
      list += [name, (await bytesOf(c)).toString('base64'), n, options.join(' ')].join('\t') + '\n';
    }
    writeFileSync(dir + '/cases.txt', list);
    const out = execFileSync('java', ['--enable-native-access=ALL-UNNAMED', `-Dbundle=${vendor}/assets/bundles/bundle`,
      '-cp', [dir, jar].join(delimiter), 'Trace', dir + '/cases.txt'], run);
    const traces = {};
    let t;
    for (const line of out.split('\n')) {
      const [kind, ...f] = line.split(' '), rest = f.join(' ');
      if (kind === 'CASE') t = traces[rest] = {};
      else if (kind === 'REJECTED') t.rejected = rest;
      else if (kind === 'BUILD') (t.builds ||= []).push([f[1], f[2], +f[3], +f[4], +f[5], ...f.slice(6).map(s => s.slice(s.indexOf('=') + 1))]);
      else if (kind === 'GROUP') t.group = rest;
      else if (kind === 'T') (t.states ||= {})[f[0]] = [f[1], ...f.slice(2).join(' ').split(' # ')];
      else if (kind === 'FAULT') t.fault = +rest;
      else if (kind === 'HASHES' || kind === 'DIGEST' || kind === 'TOTALS') t[kind.toLowerCase()] = rest;
      else assert.ok(kind === '' || kind === 'SILICON', `unexpected output: ${line}`);
    }
    return { version: readFileSync(vendor + '/VERSION', 'utf8').trim(), traces };
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

if (process.argv.includes('--record')) {
  const { version, traces } = await record();
  const lines = Object.entries(traces).map(([name, t]) => `${JSON.stringify(name)}: ${JSON.stringify(t)}`);
  process.stdout.write(`{"version": ${JSON.stringify(version)}, "traces": {\n${lines.join(',\n')}\n}}\n`);
} else {
  const fixture = JSON.parse(readFileSync(FIXTURE, 'utf8'));
  const { traces } = fixture;
  const sold = (name, at = -1) => +traces[name].totals.split(' ').at(at).split(',')[0];

  test('the trace fixtures are intact and match their prints', async () => {
    assert.deepEqual(Object.keys(traces), Object.keys(CASES));
    for (const [name, c] of Object.entries(CASES)) {
      const t = traces[name];
      if (name === 'broken') { assert.match(t.rejected, /directed silicon ports/); continue; }
      const own = t.builds.filter(b => b[0] === 'tile').map(b => b.slice(1, 5));
      const spots = placed(await bytesOf(c));
      assert.deepEqual(own, spots, name);
      assert.deepEqual(t.builds.slice(own.length).map(b => b[0]), ['feed-coal', 'feed-sand', 'out', 'source'], name);
      const hashes = Buffer.from(t.hashes, 'base64');
      assert.equal(hashes.length, 4 * ticksOf(c), name);
      assert.match(t.digest, /^[0-9a-f]{64}$/);
      assert.equal(t.fault, undefined, name);
      for (const [tick, [totals, core, rest, decimal]] of Object.entries(t.states)) {
        assert.equal(fnv(core), hashes.readUInt32BE((tick - 1) * 4), `${name} tick ${tick}`);
        assert.match(rest, /^v[\d,]* f/);
        // Same floats in both notations.
        const bits = decimal.replace(/\d+\.\d+(E-?\d+)?/g, s => {
          const b = Buffer.alloc(4); b.writeFloatBE(+s); return b.toString('hex');
        });
        assert.equal(bits, core, `${name} tick ${tick}`);
        if (+tick === ticksOf(c)) assert.equal(t.totals.split(' ').at(-1), totals, name);
      }
    }
  });

  test('the traces show the behavior their names claim', () => {
    for (const name of ['good', 'costly', 'bad', 'long', 'mixed belts', 'two smelters, one idle', 'laser', 'powered by the source']) {
      // 1.5 a second is one every 40 ticks, the step between these totals.
      assert.equal(sold(name) - sold(name, -4), 3, name);
    }
    for (const name of ['blocked', 'two smelters, split inputs', 'laser missing', 'laser duplicated']) assert.equal(sold(name), 0, name);
    assert.equal(traces['laser missing, auto-linked'].hashes, traces.laser.hashes);
    assert.equal(traces['laser duplicated'].hashes, traces['laser missing'].hashes);
    assert.equal(sold('long, order 1'), sold('long'));
    // The same tiles run or jam for good, depending on their order in the print.
    assert.deepEqual(['shared belt', 'shared belt, order 1', 'shared belt, order 2', 'shared belt, order 3'].map(n => sold(n)), [15, 4, 15, 4]);
  });

  test('a changed tick is found', () => {
    const { hashes, states } = traces.good, core = states[41][1];
    const one = { hashes: Buffer.from(hashes, 'base64').subarray(160, 164).toString('base64') };
    assert.equal(firstDifference(one, [core]), 0);
    assert.equal(firstDifference(one, [core.replace('B', 'b')]), 1);
  });

  const skip = missing();
  test('the game reproduces every trace', { skip }, async () => {
    assert.deepEqual(await record(), fixture);
  });
  test('the order the game updates power in changes nothing here', { skip }, async () => {
    const other = (await record('power=first')).traces;
    for (const name of Object.keys(traces)) assert.equal(other[name].hashes, traces[name].hashes, name);
  });

  // Differences between the model and the trial, by case. See model/MACHINE.md.
  const DIFFERENT = {
    // The model's grid reaches a smelter only through the print's node.
    'powered by the source': 'the trial\'s power source touches the smelter'
  };
  const modeled = Object.keys(CASES).filter(n => n !== 'broken' && !CASES[n].auto && !CASES[n].feed);

  test('model/Machine.bend reproduces the traces', async () => {
    const runs = await bendRuns(modeled);
    for (const name of modeled) {
      const t = traces[name], cores = coreLines(t, listed(await bytesOf(CASES[name])).tiles, runs[name]);
      const tick = firstDifference(t, cores);
      if (name in DIFFERENT) {
        assert.ok(tick > 0, `${name} no longer differs`);
        assert.ok(cores.every(c => c.startsWith('0 ')), `${name} must not deliver`);
      } else assert.equal(tick, 0, `${name} first differs at tick ${tick}\n  model ${cores[tick - 1]}\n  game  ${t.states[tick]?.[1] ?? '(record it with show=' + tick + ')'}`);
    }
  });

  test('the model rejects the print the trial rejects', async () => {
    const { broken } = await bendRuns(['broken']);
    assert.ok(broken.every(l => l.startsWith('0 ') && l.endsWith(' 1')));
  });
}

const NAMES = { 'silicon-smelter': 'Smelter', conveyor: 'Conveyor', 'titanium-conveyor': 'Titanium', 'power-node': 'Node' };

/** Compiles the model and steps it on each case; returns one raw line a tick. */
async function bendRuns(cases) {
  const jobs = [];
  for (const name of cases) {
    const { width, height, tiles } = listed(await bytesOf(CASES[name]));
    const list = tiles.map(([b, x, y, r, links]) => `G.Tile{G.${NAMES[b]}{}, ${x}n, ${y}n, G.${['East', 'North', 'West', 'South'][r & 3]}{}, [${
      links.map(([a, c]) => `G.Link{${a}n, ${c}n}`).join(', ')}]}`).join(', ');
    jobs.push(`    trace(${ticksOf(CASES[name])}n, M.init(M.Job{G.Layout{${width}n, ${height}n, [${list}]}, request(), M.Float{}}))`);
  }
  mkdirSync('build', { recursive: true });
  const dir = mkdtempSync('build/model-traces-');
  try {
    writeFileSync(dir + '/run.bend', BEND_SIDE + jobs.join('\n') + '\n');
    const out = execFileSync(process.env.BEND || 'bend', [dir + '/run.bend'],
      { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'], timeout: 300000, maxBuffer: 1 << 28 });
    const lines = out.trimEnd().split('\n'), runs = {};
    for (const name of cases) runs[name] = lines.splice(0, ticksOf(CASES[name]));
    assert.equal(lines.length, 0);
    return runs;
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

/** Rewrites the model's lines in the game's numbering and float bits. */
function coreLines(trace, tiles, lines) {
  const at = new Map(trace.builds.map((b, i) => [b[2] + ',' + b[3], i]));
  const n = tiles.length, feed = role => trace.builds.findIndex(b => b[0] === role);
  // Model index to building index: the tiles, then the two feeder belts and the void.
  const index = [...tiles.map(t => at.get(t[1] + ',' + t[2])), feed('feed-coal'), feed('feed-sand'), feed('out')];
  const bits = u => { const b = Buffer.alloc(4); b.writeFloatBE(u / 2 ** 29); return b.toString('hex'); };
  // The model turns to the exit after the last one used; the game counts every neighbor.
  const position = (building, exits, turn) => {
    const near = trace.builds[building][5].split(',');
    return turn === 0 ? 0 : (near.indexOf(String(index[exits[turn - 1]])) + 1) % near.length;
  };
  return lines.map(line => {
    const [silicon, coal, sand, cells, order, fault] = line.split(' '), parts = [];
    cells.split(';').slice(0, -1).forEach((cell, i) => {
      if (cell === '-') return;
      const f = cell.slice(1).split('/');
      parts[index[i]] = cell[0] === 'B'
        ? `B${f[0].replace(/([cas])(\d+)/g, (_, k, u) => k + bits(+u))}/${bits(+f[1])}/${f[2]}`
        : `S${f[0]}/${f[1]}/${f[2]}/${bits(+f[3])}/${position(index[i], f[6].split(',').filter(Boolean).map(Number), +f[4])}/${f[5]}`;
    });
    return `${silicon} ${coal} ${sand} ${parts.filter(Boolean).join(' ')} o${order.split(',').filter(Boolean).map(i => index[i]).join(',')}${fault === '1' ? ' fault' : ''}`;
  });
}
