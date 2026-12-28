// Runs silicon designs with several inlets, outlets, smelters and power nodes in the real game,
// through dumper/Sim.java. Needs Java and vendor/ (server-release.jar, assets).
//   node tests/model-banks.mjs design.json...    report (--json for one object per design)
//   node --test tests/model-banks.mjs            checks the fixtures; skips without vendor/
// SECONDS sets the run (default 1200): the first half warms up, the second half is measured.
//
// A design: {name, tiles:[{block,x,y,rot,links}], inlets:[{item,x,y,from,rate}],
// outlets:[{x,y,side}], nodes:[[x,y]], want}. Tile order is kept, and it matters. links are
// absolute. nodes[0] is the only node the test's grid connects to.
import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { delimiter, join, resolve } from 'node:path';
import { after, test } from 'node:test';
import { fileURLToPath } from 'node:url';
import vm from 'node:vm';
import { deflateSync } from 'node:zlib';

const root = fileURLToPath(new URL('..', import.meta.url));
const jar = join(root, 'vendor/server-release.jar');
const module_ = { exports: {} };
vm.runInNewContext(readFileSync(join(root, 'gen/blueprint.js'), 'utf8'), { module: module_, TextEncoder });
const { encode } = module_.exports;

const SIDES = ['east', 'north', 'west', 'south'], D = [[1, 0], [0, 1], [-1, 0], [0, -1]];
const SIZE = { 'silicon-smelter': 2, conveyor: 1, 'titanium-conveyor': 1, 'armored-conveyor': 1, 'plastanium-conveyor': 1, junction: 1,
  'bridge-conveyor': 1, 'phase-conveyor': 1, sorter: 1, 'inverted-sorter': 1, router: 1, distributor: 2, 'overflow-gate': 1,
  'underflow-gate': 1, unloader: 1, 'mass-driver': 3, 'power-node': 1 };
const ITEMS = { sand: 4, coal: 5, silicon: 9 };
const BELTS = ['conveyor', 'titanium-conveyor', 'armored-conveyor'];
const SHIFT = 8; // room for the test's blocks left of and below the design
const key = (x, y) => x + ',' + y;
const step = ([x, y], dir, n = 1) => [x + D[dir][0] * n, y + D[dir][1] * n];
const cells = t => Array.from({ length: (SIZE[t.block] || 1) ** 2 }, (_, i) =>
  [t.x + i % (SIZE[t.block] || 1), t.y + Math.floor(i / (SIZE[t.block] || 1))]);
const side = name => {
  const i = SIDES.indexOf(name);
  assert.ok(i >= 0, `unknown side ${name}`);
  return i;
};

/** The design with the test's own blocks: side feeds as extra conveyors, checked ports. */
function prepare(design) {
  const tiles = design.tiles.map(t => ({ ...t, rot: t.rot || 0 }));
  const at = new Map(), warnings = [], leaks = [];
  const occupy = t => cells(t).forEach(([x, y]) => {
    assert.ok(!at.has(key(x, y)), `overlap at ${x},${y}`);
    at.set(key(x, y), t);
  });
  for (const t of tiles) {
    assert.ok(t.block in SIZE, `unsupported block ${t.block}`);
    assert.ok(t.x >= 0 && t.y >= 0, `negative position ${t.x},${t.y}`);
    occupy(t);
  }
  assert.ok(design.nodes?.length, 'no nodes');
  for (const [x, y] of design.nodes) assert.equal(at.get(key(x, y))?.block, 'power-node', `no power node at ${x},${y}`);

  const reserved = new Map();
  const reserve = (p, what) => {
    assert.ok(!at.has(key(...p)) && !reserved.has(key(...p)), `${what} needs a free tile at ${p[0]},${p[1]}`);
    reserved.set(key(...p), what);
  };
  const inlets = design.inlets.map(inlet => {
    const tile = at.get(key(inlet.x, inlet.y)), from = side(inlet.from);
    assert.ok(BELTS.includes(tile?.block), `inlet ${inlet.x},${inlet.y} is not a conveyor`);
    assert.notEqual(from, tile.rot, `inlet ${inlet.x},${inlet.y} is fed head-on`);
    let port = [inlet.x, inlet.y];
    if (from !== (tile.rot + 2) % 4) { // Sim only feeds from behind: give it a belt that turns in.
      port = step(port, from);
      const extra = { block: tile.block, x: port[0], y: port[1], rot: (from + 2) % 4 };
      occupy(extra); tiles.push(extra);
    }
    reserve(step(port, from), 'inlet feed');
    return { ...inlet, port, feed: step(port, from) };
  });
  const voids = design.outlets.map(outlet => {
    const tile = at.get(key(outlet.x, outlet.y)), dir = side(outlet.side);
    assert.ok(BELTS.includes(tile?.block) && tile.rot === dir, `outlet ${outlet.x},${outlet.y} is not a conveyor facing ${outlet.side}`);
    const p = step([outlet.x, outlet.y], dir);
    reserve(p, 'outlet');
    return { p, tile };
  });
  // Anything else that can hand items to a test block would fake or lose output.
  for (const { p, tile } of voids) for (let d = 0; d < 4; d++) {
    const n = at.get(key(...step(p, d)));
    if (n && n !== tile && (n.block === 'silicon-smelter' || BELTS.includes(n.block) && n.rot === (d + 2) % 4))
      leaks.push(`${n.block} at ${n.x},${n.y} also delivers into the outlet void at ${p[0]},${p[1]}`);
  }
  for (const { feed } of inlets) for (let d = 0; d < 4; d++) {
    const n = at.get(key(...step(feed, d)));
    if (n?.block === 'silicon-smelter') warnings.push(`smelter at ${n.x},${n.y} touches the feed belt at ${feed[0]},${feed[1]}`);
  }
  for (const a of tiles) for (const [x, y] of a.links || []) {
    const b = at.get(key(x, y));
    if (a.block === 'power-node' && b?.block === 'power-node' && b.links && !b.links.some(([u, v]) => u === a.x && v === a.y))
      warnings.push(`node ${a.x},${a.y} links node ${x},${y} but not the reverse: the game drops it if ${x},${y} is configured later`);
  }
  return { tiles, at, reserved, inlets, warnings, leaks };
}

/** A free tile for the grid source: in reach of the node, touching no powered block. */
function sourceTile({ at, reserved }, [nx, ny]) {
  const found = [];
  for (let dx = -5; dx <= 5; dx++) for (let dy = -5; dy <= 5; dy++) {
    const p = [nx + dx, ny + dy], k = key(...p);
    if (dx * dx + dy * dy > 25 || at.has(k) || reserved.has(k)) continue;
    if (D.some((_, d) => ['silicon-smelter', 'power-node'].includes(at.get(key(...step(p, d)))?.block))) continue;
    found.push([dx * dx + dy * dy, p]);
  }
  assert.ok(found.length, 'no tile for a power source that touches nothing');
  return found.sort((a, b) => a[0] - b[0])[0][1];
}

async function schematic(design, tiles) {
  const moved = tiles.map(t => ({
    block: t.block, x: t.x + SHIFT, y: t.y + SHIFT, rot: t.rot, size: SIZE[t.block] || 1,
    config: t.item ? { item: t.item } : t.to ? { point: [t.to[0] - t.x, t.to[1] - t.y] } : t.links ? { links: t.links.map(([x, y]) => [x - t.x, y - t.y]) } : null
  }));
  const lay = {
    tiles: moved,
    width: Math.max(...moved.map(t => t.x + t.size)) + SHIFT,
    height: Math.max(...moved.map(t => t.y + t.size)) + SHIFT
  };
  return Buffer.from(await encode(lay, { name: design.name, description: '' }, ITEMS, deflateSync));
}

function ports(design, inlets, node) {
  const moved = (x, y) => [x + SHIFT, y + SHIFT], items = {};
  for (const i of inlets) (items[i.item] ||= []).push({ at: moved(...i.port), rate: i.rate, from: i.from });
  const outlets = design.outlets.map(o => ({ kind: 'item', at: moved(o.x, o.y), side: o.side, rate: 0 }));
  return { ports: { items, products: { silicon: { outlets } }, node: node && moved(...node), excess: null } };
}

let classes;
function compile() {
  if (classes) return classes;
  classes = mkdtempSync(join(tmpdir(), 'banks-'));
  execFileSync('javac', ['-nowarn', '-cp', jar, '-d', classes, 'dumper/Sim.java'], { cwd: root });
  return classes;
}

function sim(bytes, spec, seconds) {
  const dir = compile(), file = join(dir, 'print.txt'), json = join(dir, 'ports.json');
  writeFileSync(file, bytes.toString('base64'));
  writeFileSync(json, JSON.stringify(spec));
  const run = spawnSync('java', ['-Ddebug=1', '-cp', dir + delimiter + jar, 'Sim', file, json, String(seconds)],
    { cwd: root, encoding: 'utf8', timeout: 600000, maxBuffer: 1 << 26 });
  const out = run.stdout + run.stderr;
  if (run.status !== 0) {
    const foreign = out.match(/IllegalStateException: (.*(?:OUT carried|mixed input).*)/);
    assert.ok(foreign, `Sim failed:\n${out}`);
    return { foreign: foreign[1] };
  }
  const smelters = [...out.matchAll(/^ {2}silicon-smelter@(\d+),(\d+) .* pw=([\d.]+)/gm)]
    .map(m => ({ x: m[1] - SHIFT, y: m[2] - SHIFT, powered: +m[3] >= 0.99 }));
  return {
    outlets: [...out.matchAll(/^RESULT product=silicon .*measured=([\d.]+)/gm)].map(m => +m[1]),
    fed: [...out.matchAll(/^fed (\S+) ([\d.]+)\/s/gm)].map(m => +m[2]),
    smelters
  };
}

export async function measure(design, seconds = Number(process.env.SECONDS || 1200)) {
  assert.ok(seconds >= 120, 'at least 60 seconds of warm-up and as many measured');
  const made = prepare(design), node = design.nodes[0], p = sourceTile(made, node);
  const source = { block: 'power-source', x: p[0], y: p[1], rot: 0, links: [node] };
  const result = { name: design.name, want: design.want, warnings: made.warnings, problems: [...made.leaks] };

  const run = sim(await schematic(design, [...made.tiles, source]), ports(design, made.inlets, null), seconds);
  // What Sim.java alone would do: put its source on the nearest free tile, whatever it touches.
  const usual = sim(await schematic(design, made.tiles), ports(design, made.inlets, node), seconds);
  if (run.foreign) {
    result.problems.push(run.foreign);
    return { ...result, status: 'wrong item' };
  }
  const window = seconds - Math.floor(seconds / 2);
  result.outlets = design.outlets.map((o, i) => ({ x: o.x, y: o.y, side: o.side, rate: run.outlets[i] / window }));
  result.total = run.outlets.reduce((a, b) => a + b, 0) / window;
  // Sim lists inlets grouped by item, in order of first appearance.
  const order = [...new Set(made.inlets.map(i => i.item))].flatMap(item => made.inlets.filter(i => i.item === item));
  result.inlets = order.map((i, n) => ({ item: i.item, x: i.x, y: i.y, asked: i.rate, fed: run.fed[n] }));
  result.unpowered = run.smelters.filter(s => !s.powered).map(s => [s.x, s.y]);
  result.sourceOnly = (usual.smelters || []).filter(s => s.powered &&
    result.unpowered.some(([x, y]) => x === s.x && y === s.y)).map(s => [s.x, s.y]);
  for (const [x, y] of result.unpowered) result.problems.push(`smelter ${x},${y} has no power from the print's grid`);
  for (const [x, y] of result.sourceOnly)
    result.problems.push(`smelter ${x},${y} is powered in plain Sim.java only because its source touches it; not counted`);
  const jam = [...result.outlets.filter(o => !o.rate).map(o => `nothing left outlet ${o.x},${o.y}`),
    ...result.inlets.filter(i => !i.fed).map(i => `${i.item} inlet ${i.x},${i.y} took nothing`)];
  result.problems.push(...jam);
  // Two items of slack: one at each end of the window, and the game's own rounding.
  result.status = made.leaks.length ? 'leak' : result.unpowered.length ? 'unpowered' : jam.length ? 'jammed' :
    result.total < design.want - 2 / window ? 'short' : 'ok';
  return result;
}

function report(r) {
  const at = a => a.map(p => p.join(',')).join(' ');
  console.log(`${r.name}: ${r.status}` + (r.total === undefined ? '' : `, ${r.total.toFixed(4)} silicon/s (want ${r.want})`));
  for (const o of r.outlets || []) console.log(`  outlet ${o.x},${o.y} ${o.side}: ${o.rate.toFixed(4)}/s`);
  for (const i of r.inlets || []) console.log(`  inlet ${i.item} ${i.x},${i.y}: ${i.fed}/s of ${i.asked}`);
  if (r.unpowered?.length) console.log(`  unpowered smelters: ${at(r.unpowered)}`);
  for (const p of r.problems) console.log('  problem: ' + p);
  for (const w of r.warnings) console.log('  warning: ' + w);
}

const direct = process.argv[1] === fileURLToPath(import.meta.url), args = process.argv.slice(2);
if (direct && args.length) {
  try {
    assert.ok(existsSync(jar), 'vendor/server-release.jar is missing');
    let failed = false;
    for (const path of args.filter(a => a !== '--json')) {
      // One bad design must not hide the results of the others.
      try {
        const r = await measure(JSON.parse(readFileSync(resolve(path), 'utf8')));
        args.includes('--json') ? console.log(JSON.stringify(r)) : report(r);
        failed ||= r.status !== 'ok';
      } catch (error) {
        console.log(`${path}: error: ${error.message}`);
        failed = true;
      }
    }
    process.exitCode = failed ? 1 : 0;
  } finally {
    if (classes) rmSync(classes, { recursive: true, force: true });
  }
} else if (direct) {
  const skip = !existsSync(jar) && 'no vendor/server-release.jar';
  after(() => classes && rmSync(classes, { recursive: true, force: true }));
  const fixture = name => measure(JSON.parse(readFileSync(new URL(`fixtures/banks/${name}.json`, import.meta.url), 'utf8')));
  const near = (got, want) => assert.ok(Math.abs(got - want) < 0.005, `${got} is not ${want}`);
  for (const [name, rates] of [['4x2', [1.5]], ['stacked-4x4', [1.5, 1.5]], ['stacked-4x4-one-node', [1.5, 1.5]]])
    test(name, { skip }, async () => {
      const r = await fixture(name);
      assert.equal(r.status, 'ok', JSON.stringify(r));
      rates.forEach((rate, i) => near(r.outlets[i].rate, rate));
    });
  test('nodes not linked to each other', { skip }, async () => {
    const r = await fixture('unlinked-nodes');
    assert.equal(r.status, 'unpowered', JSON.stringify(r));
    assert.deepEqual(r.unpowered, [[1, 2]]);
    assert.equal(r.outlets[1].rate, 0);
  });
  test('powered only by the test source', { skip }, async () => {
    const r = await fixture('source-touch');
    assert.equal(r.status, 'unpowered', JSON.stringify(r));
    assert.deepEqual(r.sourceOnly, [[1, 0]]);
    assert.equal(r.total, 0);
  });
}
