// Opt-in: node --test tests/block-traces.mjs
// Recorded game traces of small Serpulo distribution prints, to check a simulator and a Bend model
// against. With Java and server-release.jar (in vendor/, or in the folder MINDUSTRY_VENDOR names) it
// records them again and compares; without them that part is skipped. To record new fixtures:
//   node tests/block-traces.mjs --record > tests/fixtures/traces/blocks.json
//
// The fixture is {version, traces: {name: case}}. A case:
//   design  the input, in the format of tests/fixtures/banks (see tests/model-banks.mjs). x, y is a
//           block's lower left tile. One addition, "start": [{x, y, items}], fills a block before
//           tick 1. A design with no nodes has no power. rate is items a second; an inlet is a test
//           conveyor on the "from" side that hands items straight to the tile.
//   prox    order of every block's neighbors: "placed" (by placement) or "reversed"
//   builds  [role, block, x, y, rotation, neighbors, power links], in placement order. Every other
//           reference to a block is its index here. Role: tile, feed, out (item void) or source.
//   start   {order, state} before tick 1
//   ticks   one object a tick, keys omitted when empty:
//             in     [inlet, count] taken this tick
//             out    [outlet, item] in the order they left
//             order  the update order, when it changed (sleeping belts are not in it)
//             state  {building: {field: value}}, only the fields that changed
// Fields, after the tick. Floats are the game's 32-bit values, printed shortest.
//   any block with storage  items {name: count}
//   conveyors     belt [[item, y]] front first, minitem, mid, sleep (ticks asleep)
//   smelter       progress, cdump, dumpTimer (tick the dump timer last fired), efficiency
//   unloader      timer, rotations (id of the last item picked), possible: the neighbors it can use,
//                 in its current sorted order, [block, lastUsed, canLoad, canUnload, loadFactor]
//   sorter, gates flip (the game's "rotation": bit d is which side is next for input side d)
//   router, distributor  lastItem, lastInput (block), time, cycles {item: next neighbor}
//   junction      sides [east, north, west, south moving], each [[item, tick accepted]]
//   bridges       link, incoming, cdump; bridge-conveyor: buffer [[item, tick]], acceptTimer;
//                 phase: counter, dumpAccum, efficiency
//   plastanium    mode (0 move, 1 load, 2 unload), link (sender), cooldown, lastItem, cdump
//   mass driver   link, angle, reload, mode, waiting (shooters), cdump, dumpAccum, efficiency
// Left out as drawing only: belt x offsets, warmup and animation timers.
// Every tick: clock + 1, inlets in order, power, buildings, bullets, as Logic.java orders them.
import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { delimiter, resolve } from 'node:path';
import { test } from 'node:test';

const FIXTURE = new URL('fixtures/traces/blocks.json', import.meta.url);

const SIDE = ['east', 'north', 'west', 'south'];
const b = (block, x, y, rot = 0, more = {}) => ({ block, x, y, rot, ...more });
const belt = (x, y, rot = 0) => b('conveyor', x, y, rot);
const smelter = (x, y) => b('silicon-smelter', x, y);
const node = (x, y, links) => b('power-node', x, y, 0, { links });
const unloader = (x, y, item) => b('unloader', x, y, 0, item ? { item } : {});
const inlet = (item, x, y, from, rate) => ({ item, x, y, from: SIDE[from], rate });
const outlet = (x, y, side) => ({ x, y, side: SIDE[side] });
const start = (x, y, items) => ({ x, y, items });
const design = (name, tiles, more = {}) => ({
  name, tiles, inlets: [], outlets: [], nodes: tiles.filter(t => t.block === 'power-node').map(t => [t.x, t.y]).slice(0, 1), ...more
});
// The same design with its tiles listed backwards.
const backwards = d => ({ ...d, tiles: [...d.tiles].reverse() });

function armored(block) {
  return design(`${block} beside a smelter`, [
    belt(0, 0), b(block, 1, 0), b(block, 2, 0), b(block, 3, 0), b(block, 4, 0),
    smelter(1, 1), belt(4, 1, 3), node(0, 2, [[1, 1]])
  ], {
    inlets: [inlet('coal', 0, 0, 2, 3), inlet('sand', 4, 1, 1, 2)],
    outlets: [outlet(4, 0, 0)],
    start: [start(1, 1, { coal: 5, sand: 10, silicon: 10 })]
  });
}

const pair = item => design(`unloader ${item || 'unset'} between two smelters`,
  [smelter(0, 0), unloader(2, 0, item), smelter(3, 0)],
  { start: [start(0, 0, { coal: 7, sand: 9, silicon: 4 }), start(3, 0, { sand: 1 })] });

const pairFed = design('unset unloader between a fed smelter and an idle one', [
  belt(0, 0), belt(0, 1), smelter(1, 0), unloader(3, 0), smelter(4, 0), node(3, 1, [[1, 0], [4, 0]])
], { inlets: [inlet('coal', 0, 0, 2, 3), inlet('sand', 0, 1, 2, 6)] });

const toBelt = design('unloader silicon to a belt', [
  smelter(0, 0), unloader(2, 0, 'silicon'), belt(3, 0), belt(4, 0), node(0, 2, [[0, 0]])
], { outlets: [outlet(4, 0, 0)], start: [start(0, 0, { coal: 10, sand: 20, silicon: 6 })] });

// An unloader with a smelter on each side, pinwheel fashion.
function around(n, item) {
  const spots = [[0, 1], [3, 2], [1, 3], [2, 0]].slice(0, n);
  const have = item ? [{ coal: 9 }, { coal: 2 }, {}, { coal: 5 }] : [{ coal: 9, sand: 2 }, { sand: 8 }, { silicon: 5 }, { coal: 1 }];
  return design(`unloader ${item || 'unset'} touching ${n} smelters`,
    [...spots.map(([x, y]) => smelter(x, y)), unloader(2, 2, item)],
    { start: spots.map(([x, y], i) => start(x, y, have[i])) });
}

// A mixed belt enters from the west; straight, north and south all lead out.
const sorting = block => design(`${block} on a mixed belt`, [
  belt(0, 1), b(block, 1, 1, 0, { item: 'coal' }), belt(2, 1), belt(1, 2, 1), belt(1, 0, 3)
], {
  inlets: [inlet('coal', 0, 1, 2, 3), inlet('sand', 0, 1, 2, 5)],
  outlets: [outlet(2, 1, 0), outlet(1, 2, 1), outlet(1, 0, 3)]
});

// Without an exit, the silicon the smelters hand back has nowhere to go and jams the splitter.
const splitter = (block, size, exit, rates) => {
  const top = 2 + size, node_ = exit ? 4 + size : 4;
  return design(`${block} feeding two smelters${exit ? ' with an exit' : ', jams on silicon'}`, [
    belt(0, 2), belt(1, 2), b(block, 2, 2), smelter(2, top), smelter(2, 0),
    ...(exit ? [belt(2 + size, 2)] : []), node(node_, 2, [[2, top], [2, 0]])
  ], {
    inlets: [inlet('coal', 0, 2, 2, rates[0]), inlet('sand', 0, 2, 2, rates[1])],
    outlets: exit ? [outlet(2 + size, 2, 0)] : []
  });
};

const junction = open => design(`junction crossing${open ? '' : ', north blocked'}`, [
  belt(0, 1), b('junction', 1, 1), belt(2, 1), belt(1, 0, 1), belt(1, 2, 1)
], {
  inlets: [inlet('coal', 0, 1, 2, 4), inlet('sand', 1, 0, 3, 7)],
  outlets: [outlet(2, 1, 0), ...(open ? [outlet(1, 2, 1)] : [])]
});

const bridge = design('bridge over a smelter', [
  belt(0, 1), b('bridge-conveyor', 1, 1, 0, { to: [4, 1] }), smelter(2, 0), b('bridge-conveyor', 4, 1),
  belt(5, 1), belt(4, 2, 1), belt(4, 0, 3)
], {
  inlets: [inlet('coal', 0, 1, 2, 8)],
  outlets: [outlet(5, 1, 0), outlet(4, 2, 1), outlet(4, 0, 3)]
});

const phase = powered => design(`phase conveyor${powered ? '' : ' without power'}`, [
  belt(0, 0), b('phase-conveyor', 1, 0, 0, { to: [7, 0] }), smelter(3, 0), b('phase-conveyor', 7, 0),
  belt(8, 0), belt(7, 1, 1), ...(powered ? [node(4, 2, [[1, 0], [7, 0]])] : [])
], {
  inlets: [inlet('coal', 0, 0, 2, 8)],
  outlets: [outlet(8, 0, 0), outlet(7, 1, 1)]
});

// front, or the two sides, end in a belt with nowhere to go.
const gate = (block, shut) => design(`${block}, ${shut} blocked`, [
  belt(0, 1), b(block, 1, 1), belt(2, 1), belt(1, 2, 1), belt(1, 0, 3)
], {
  inlets: [inlet('coal', 0, 1, 2, 6)],
  outlets: shut === 'front' ? [outlet(1, 2, 1), outlet(1, 0, 3)] : [outlet(2, 1, 0)]
});

const plastanium = design('plastanium line', [
  belt(1, 1, 3), ...[1, 2, 3, 4].map(x => b('plastanium-conveyor', x, 0)), belt(4, 1, 1)
], { inlets: [inlet('coal', 1, 1, 1, 8)], outlets: [outlet(4, 1, 1)] });

const driver = design('mass driver pair', [
  belt(0, 1), b('mass-driver', 1, 0, 0, { to: [10, 0] }), b('mass-driver', 10, 0), belt(13, 1), node(6, 4, [[1, 0], [10, 0]])
], { inlets: [inlet('coal', 0, 1, 2, 12)], outlets: [outlet(13, 1, 0)] });

const bank = name => JSON.parse(readFileSync(new URL(`fixtures/banks/unloader/${name}.json`, import.meta.url), 'utf8'));

function cases() {
  const list = [];
  const add = (name, d, ticks, prox = 'placed') => list.push({ name, ticks, prox, design: { ...d, name } });
  const both = (d, ticks) => { add(d.name, d, ticks); add(d.name + ', tiles backwards', backwards(d), ticks); };
  for (const block of ['armored-conveyor', 'conveyor']) add(armored(block).name, armored(block), 240);
  for (const item of ['coal', 'sand', null]) both(pair(item), 300);
  add(pairFed.name, pairFed, 450);
  add(toBelt.name, toBelt, 300);
  for (const n of [3, 4]) for (const item of ['coal', null]) {
    const d = around(n, item);
    both(d, 300);
    add(d.name + ', neighbors reversed', d, 300, 'reversed');
  }
  add('unloader chain of 2', bank('chain2'), 420);
  add('unloader chain of 2, tiles backwards', backwards(bank('chain2')), 300);
  add('unloader chain of 3', bank('chain3'), 300);
  add('unloader chain of 3 with 20% extra', bank('chain3-extra'), 300);
  for (const block of ['sorter', 'inverted-sorter']) add(sorting(block).name, sorting(block), 300);
  const jammed = splitter('router', 1, false, [2, 4]), jammedBig = splitter('distributor', 2, false, [3, 6]);
  add(jammed.name, jammed, 240);
  add(jammedBig.name, jammedBig, 240);
  const open = splitter('router', 1, true, [2, 4]);
  both(open, 360);
  add(open.name + ', neighbors reversed', open, 360, 'reversed');
  both(splitter('distributor', 2, true, [3, 6]), 360);
  for (const open of [true, false]) add(junction(open).name, junction(open), 300);
  add(bridge.name, bridge, 360);
  for (const block of ['overflow-gate', 'underflow-gate']) for (const shut of ['front', 'sides']) add(gate(block, shut).name, gate(block, shut), 300);
  add(plastanium.name, plastanium, 450);
  for (const on of [true, false]) add(phase(on).name, phase(on), 300);
  add(driver.name, driver, 450);
  return list;
}

const vendor = resolve(process.env.MINDUSTRY_VENDOR || 'vendor');
const jar = vendor + '/server-release.jar';
function missing() {
  if (!existsSync(jar)) return `no ${jar}; set MINDUSTRY_VENDOR to the folder that has it`;
  if (spawnSync('javac', ['-version']).status !== 0 || spawnSync('java', ['-version']).status !== 0) return 'no working java and javac on PATH';
  return false;
}

/** Runs dumper/BlockTrace.java on every case and returns the fixture. */
function record() {
  mkdirSync('build', { recursive: true });
  const dir = mkdtempSync('build/block-traces-');
  try {
    const run = { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'], timeout: 300000, maxBuffer: 1 << 28 };
    execFileSync('javac', ['-nowarn', '-cp', jar, '-d', dir, 'dumper/BlockTrace.java'], run);
    const list = cases();
    writeFileSync(dir + '/cases.json', JSON.stringify(list));
    const out = execFileSync('java', ['--enable-native-access=ALL-UNNAMED', `-Dbundle=${vendor}/assets/bundles/bundle`,
      '-cp', [dir, jar].join(delimiter), 'BlockTrace', dir + '/cases.json'], run);
    const lines = out.split('\n').filter(l => l.startsWith('CASE '));
    assert.equal(lines.length, list.length, out.slice(-2000));
    const traces = Object.fromEntries(list.map((c, i) => [c.name, { design: c.design, prox: c.prox, ...JSON.parse(lines[i].slice(5)) }]));
    return { version: readFileSync(vendor + '/VERSION', 'utf8').trim(), traces };
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

/** The state of every building after each tick; index 0 is before tick 1. */
function replay(t) {
  let now = structuredClone(t.start.state);
  const all = [now];
  for (const tick of t.ticks) {
    now = { ...now };
    for (const [i, fields] of Object.entries(tick.state || {})) now[i] = { ...now[i], ...fields };
    all.push(now);
  }
  return all;
}

if (process.argv.includes('--record')) {
  const { version, traces } = record();
  const lines = Object.entries(traces).map(([name, t]) => `${JSON.stringify(name)}: ${JSON.stringify(t)}`);
  process.stdout.write(`{"version": ${JSON.stringify(version)}, "traces": {\n${lines.join(',\n')}\n}}\n`);
} else {
  const { traces } = JSON.parse(readFileSync(FIXTURE, 'utf8'));
  const at = (t, x, y) => String(t.builds.findIndex(build => build[2] === x && build[3] === y));
  const left = t => t.ticks.flatMap(k => k.out || []);

  test('the fixtures match their cases', () => {
    assert.deepEqual(Object.keys(traces), cases().map(c => c.name));
    for (const c of cases()) {
      const t = traces[c.name];
      assert.deepEqual(t.design, c.design, c.name);
      assert.equal(t.ticks.length, c.ticks, c.name);
      const own = t.builds.filter(build => build[0] === 'tile').map(build => build.slice(1, 4).join()).sort();
      assert.deepEqual(own, c.design.tiles.map(tile => [tile.block, tile.x, tile.y].join()).sort(), c.name);
    }
  });

  test('no unloader creates or destroys items', () => {
    for (const [name, t] of Object.entries(traces).filter(([n]) => /between two|touching/.test(n))) {
      const total = state => Object.values(state).flatMap(s => Object.values(s.items || {})).reduce((a, n) => a + n, 0);
      const states = replay(t);
      for (const state of states) assert.equal(total(state), total(states[0]), name);
    }
  });

  test('the traces show the behavior their names claim', () => {
    // Only the side conveyor's sand and the head's coal get onto an armored belt.
    const silicon = name => left(traces[name]).filter(([, item]) => item === 'silicon').length;
    assert.equal(silicon('armored-conveyor beside a smelter'), 0);
    assert.ok(silicon('conveyor beside a smelter') > 0);
    const final = name => replay(traces[name]).at(-1);
    const items = (name, x, y) => final(name)[at(traces[name], x, y)].items;
    const coal = 'unloader coal between two smelters';
    assert.equal(items(coal, 0, 0).sand, 9);
    assert.ok(items(coal, 3, 0).coal > 0);
    assert.ok(left(traces['unloader silicon to a belt']).every(([, item]) => item === 'silicon'));
    assert.ok(left(traces['unloader silicon to a belt']).length >= 6);
    const sides = name => [0, 1, 2].map(o => [...new Set(left(traces[name]).filter(e => e[0] === o).map(e => e[1]))]);
    assert.deepEqual(sides('sorter on a mixed belt'), [['coal'], ['sand'], ['sand']]);
    assert.deepEqual(sides('inverted-sorter on a mixed belt'), [['sand'], ['coal'], ['coal']]);
    // One coal too many to split evenly: it goes back and forth to the last tick.
    const moving = traces[coal].ticks.slice(-12).some(k => Object.values(k.state || {}).some(s => s.items));
    assert.ok(moving);
    assert.equal(left(traces['router feeding two smelters, jams on silicon']).length, 0);
    for (const name of ['router feeding two smelters with an exit', 'mass driver pair', 'plastanium line', 'phase conveyor'])
      assert.ok(left(traces[name]).length > 0, name);
    assert.equal(left(traces['phase conveyor without power']).length, 0);
  });

  test('the game reproduces every trace', { skip: missing() }, () => {
    assert.deepEqual(record(), JSON.parse(readFileSync(FIXTURE, 'utf8')));
  });
}
