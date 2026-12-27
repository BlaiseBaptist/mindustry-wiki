// Opt-in: needs the Bend toolchain.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { after, test } from 'node:test';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import vm from 'node:vm';
import { Worker } from 'node:worker_threads';
import { deflateSync, inflateSync } from 'node:zlib';
import { siliconPrint } from './helpers/silicon-print.mjs';

const BEND = process.env.BEND || 'bend';
mkdirSync('build', { recursive: true });
const dir = mkdtempSync('build/model-schematic-');
after(() => rmSync(dir, { recursive: true, force: true }));
execFileSync(BEND, ['model/Schematic.bend', '-o', `${dir}/schematic.mjs`], { stdio: 'pipe', timeout: 120000 });
const url = pathToFileURL(resolve(dir, 'schematic.mjs')).href;
const { default: S } = await import(url);

function list(xs) {
  let out = { $: 'Nil' };
  for (let i = xs.length - 1; i >= 0; i--) out = { $: 'Con', head: xs[i], tail: out };
  return out;
}

function array(xs) {
  const out = [];
  for (; xs.$ === 'Con'; xs = xs.tail) out.push(xs.head);
  return out;
}

const names = {
  Smelter: 'silicon-smelter', Conveyor: 'conveyor', Titanium: 'titanium-conveyor', Node: 'power-node'
};
const constructors = Object.fromEntries(Object.entries(names).map(([k, v]) => [v, k]));
const rots = ['East', 'North', 'West', 'South'];

function plain({ width, height, tiles }) {
  return {
    width, height, tiles: array(tiles).map(t => ({
      block: names[t.block.$], x: t.x, y: t.y, rot: rots.indexOf(t.rot.$),
      links: array(t.links).map(l => [l.x, l.y])
    }))
  };
}

function bend({ width, height, tiles }) {
  return {
    $: 'Layout', width, height, tiles: list(tiles.map(t => ({
      $: 'Tile', block: { $: constructors[t.block] }, x: t.x, y: t.y, rot: { $: rots[t.rot] },
      links: list(t.links.map(([x, y]) => ({ $: 'Link', x, y })))
    })))
  };
}

function decode(bytes, fn = S.body) {
  const got = fn(list([...bytes]));
  return got.$ === 'Some' ? plain(got.value) : null;
}

// The JS build recurses once per list element, so long inputs need a deep stack.
function decodeLong(bytes) {
  const code = `
    const { parentPort, workerData } = require('node:worker_threads');
    const names = ${JSON.stringify(names)}, rots = ${JSON.stringify(rots)};
    ${list} ${array} ${plain} ${decode}
    let S;
    import(workerData.url).then(m => {
      S = m.default;
      parentPort.postMessage(decode(workerData.bytes, S.body));
    });`;
  return new Promise((done, fail) => {
    new Worker(code, { eval: true, workerData: { url, bytes }, resourceLimits: { stackSizeMb: 200 } })
      .once('message', done).once('error', fail);
  });
}

const utf = s => [s.length >> 8, s.length & 255, ...Buffer.from(s)];

// One tile at (3, 4) of a 9x9 file whose table is just its name.
function file(name, config, { rot = 0, index = 0, table = [name], tags = [] } = {}) {
  return [0, 9, 0, 9, tags.length, ...tags.flat().flatMap(utf), table.length, ...table.flatMap(utf),
    0, 0, 0, 1, index, 0, 3, 0, 4, ...config, rot];
}

const tile = (block, more = {}) => ({
  width: 9, height: 9, tiles: [{ block, x: 3, y: 4, rot: 0, links: [], ...more }]
});

test('the working silicon print decodes to the layout behind it', async () => {
  const module = { exports: {} };
  vm.runInNewContext(readFileSync('gen/blueprint.js', 'utf8'), { module, TextEncoder });
  const { plan, factory, encode } = module.exports;
  const s = {
    key: 'silicon-smelter', block: 'silicon-smelter', out: 'silicon', size: 2, count: 1,
    inputs: { coal: 1.5, sand: 3 }, itemOutputs: { silicon: 1.5 },
    liquidInputs: {}, liquidOutputs: {}, liquidDirs: {}, craftSeconds: 1, liquidCapacity: 10
  };
  const { lay } = factory(plan([s], { silicon: 1.5 }, new Map([['silicon', s.key]])));
  const print = Buffer.from(await siliconPrint());
  // The helper hides its layout, so check that this one encodes to the same file.
  assert.ok(print.equals(Buffer.from(await encode(lay, { name: 'Silicon', description: '' }, {}, deflateSync))));
  assert.equal(print.subarray(0, 5).toString('latin1'), 'msch\x01');
  const got = decode(inflateSync(print.subarray(5)));
  assert.ok(got, 'rejected');
  const want = {
    width: lay.width, height: lay.height,
    tiles: Array.from(lay.tiles, t => ({
      block: t.block, x: t.x, y: t.y, rot: t.rot,
      links: Array.from(t.config?.links ?? [], ([x, y]) => [t.x + x, t.y + y])
    }))
  };
  assert.deepEqual(got, want);
  assert.ok(got.tiles.some(t => t.links.length > 0), 'no links were compared');
  assert.deepEqual(decode(array(S.write(bend(got)))), got);
});

test('rotation is the byte modulo 4', () => {
  for (let rot = 0; rot < 256; rot++) {
    assert.deepEqual(decode(file('conveyor', [0], { rot })), tile('conveyor', { rot: rot % 4 }), `byte ${rot}`);
  }
});

// Every TypeIO type: a payload the game reads, and one it does not.
const long = (n, unit) => Array(n * unit).fill(0);
const configs = {
  0: [[]], 1: [long(1, 4)], 2: [long(1, 8)], 3: [long(1, 4)],
  4: [[0], [1, ...utf('hi')]], 5: [[17, 0, 1], [18, 0, 1]],
  6: [[0, 200, ...long(200, 4)], [0, 201, ...long(201, 4)], [255, 255]],
  7: [long(1, 8)], 8: [[0]], 9: [[0, 0, 1]], 10: [[1]], 11: [long(1, 8)], 12: [long(1, 4)],
  13: [[0, 3]], 14: [[0, 0, 156, 64, ...long(40000, 1)], [0, 0, 156, 65, ...long(40001, 1)], [255, 255, 255, 255]],
  15: [[9]], 16: [[0, 0, 0, 200, ...long(200, 1)], [0, 0, 0, 201, ...long(201, 1)]], 17: [long(1, 4)],
  18: [[0, 200, ...long(200, 8)], [0, 201, ...long(201, 8)]], 19: [long(1, 8)], 20: [[255]],
  21: [[3, 232, ...long(1000, 4)], [128, 0]],
  22: [[0, 0, 0, 3, 0, 1, ...long(1, 4), 21, 0, 1, ...long(1, 4)], [0, 0, 0, 201, ...long(201, 1)]],
  23: [[0, 1]]
};
const refused = { 5: [1], 6: [1, 2], 14: [1, 2], 16: [1], 18: [1], 21: [1], 22: [1] };

test('configs of every type are read, and matter only to nodes', async () => {
  for (const [type, payloads] of Object.entries(configs)) {
    for (const [i, payload] of payloads.entries()) {
      for (const block of Object.values(names)) {
        const world = block === 'power-node' && ['1', '12'].includes(type);
        const want = world || refused[type]?.includes(i) ? null : tile(block);
        const bytes = file(block, [+type, ...payload]);
        const got = bytes.length > 1000 ? await decodeLong(bytes) : decode(bytes);
        assert.deepEqual(got, want, `${block}, type ${type}, payload ${i}`);
      }
    }
  }
  for (let type = 24; type < 256; type++) assert.equal(decode(file('conveyor', [type])), null, `type ${type}`);
  for (const array of [6, 8, 14, 16, 18, 22]) {
    assert.equal(decode(file('conveyor', [22, 0, 0, 0, 1, array, 0, 0, 0, 0])), null, `nested ${array}`);
  }
});

test('table indices are signed bytes, and unused and duplicate names are fine', () => {
  const table = Array(200).fill('conveyor');
  table[5] = 'router';
  assert.deepEqual(decode(file('conveyor', [0], { table, index: 127 })), tile('conveyor'));
  assert.equal(decode(file('conveyor', [0], { table, index: 128 })), null);
  assert.equal(decode(file('conveyor', [0], { table, index: 5 })), null);
});

test('names the game turns into air are dropped, real blocks are refused', () => {
  const empty = { width: 9, height: 9, tiles: [] };
  for (const name of ['air', 'no-such-block', '', 'Conveyor', 'conveyor ', 'dart-mech-pad', 'command-center',
    'basic-reconstructor']) {
    assert.deepEqual(decode(file(name, [0])), empty, name);
  }
  for (const name of ['router', 'spawn', 'build2', 'alloy-smelter', 'mass-conveyor', 'craters']) {
    assert.equal(decode(file(name, [0])), null, name);
  }
});

test('every block of the game dump is classified', {
  skip: !existsSync('build/data.json') && 'build/data.json is absent; run ./build.sh to check the names against it'
}, () => {
  const dropped = ['air', 'legacy-mech-pad', 'legacy-unit-factory', 'legacy-unit-factory-air',
    'legacy-unit-factory-ground', 'command-center'];
  for (const { name } of JSON.parse(readFileSync('build/data.json', 'utf8')).content.block) {
    const want = Object.hasOwn(constructors, name) ? tile(name) : dropped.includes(name) ? { width: 9, height: 9, tiles: [] } : null;
    assert.deepEqual(decode(file(name, [0])), want, name);
  }
});

test('tags do not matter', () => {
  const tags = [['name', 'x'], ['contentMap', '{0:{sand:5}}'], ['name', 'again'], ['', '']];
  assert.deepEqual(decode(file('conveyor', [0], { tags })), tile('conveyor'));
});

test('version 0 configs are ints', () => {
  assert.deepEqual(decode(file('power-node', [0, 0, 0, 7]), S.body_v0), tile('power-node'));
  assert.equal(decode(file('power-node', [0]), S.body_v0), null);
});

// Deterministic, so a failure can be replayed.
let seed = 75;
function random(n) {
  seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
  return Math.floor(seed / 2 ** 32 * n);
}

test('random layouts survive write and body', () => {
  for (let i = 0; i < 200; i++) {
    const at = () => random(10) ? random(128) : random(4000);
    const lay = {
      width: random(129), height: random(129),
      tiles: Array.from({ length: random(30) }, () => {
        const block = Object.values(names)[random(4)];
        const [x, y] = [at(), at()];
        const near = v => Math.max(0, v + random(20) - 10);
        const links = block === 'power-node' ? Array.from({ length: random(12) }, () => [near(x), near(y)]) : [];
        return { block, x, y, rot: random(4), links };
      })
    };
    assert.deepEqual(decode(array(S.write(bend(lay)))), lay);
  }
});

const short = v => [v >> 8 & 255, v & 255];

// A file with these signed header sides and tiles; links are offsets.
function signed({ width, height, tiles }) {
  const table = Object.values(names);
  return [...short(width), ...short(height), 0, table.length, ...table.flatMap(utf),
    0, 0, ...short(tiles.length), ...tiles.flatMap(t => [
      table.indexOf(t.block), ...short(t.x), ...short(t.y),
      ...(t.links.length ? [8, t.links.length, ...t.links.flatMap(([x, y]) => [...short(x), ...short(y)])] : [0]),
      t.rot])];
}

// What signed coordinates mean in a layout without them.
function shifted({ width, height, tiles }) {
  const least = i => Math.max(0, ...tiles.flatMap(t => {
    const at = [t.x, t.y][i];
    return [-at, ...t.links.map(l => -at - l[i])];
  }));
  const [dx, dy] = [least(0), least(1)];
  return {
    width: Math.max(0, width), height: Math.max(0, height),
    tiles: tiles.map(t => ({
      ...t, x: t.x + dx, y: t.y + dy, links: t.links.map(([x, y]) => [t.x + x + dx, t.y + y + dy])
    }))
  };
}

const node = (x, y, links) => ({ block: 'power-node', x, y, rot: 0, links });
const belt = (x, y) => ({ block: 'conveyor', x, y, rot: 1, links: [] });
const twins = {
  'a negative tile': [
    { width: 5, height: 5, tiles: [belt(-3, 1), node(2, 0, [[-5, 1]])] },
    { width: 5, height: 5, tiles: [belt(0, 1), node(5, 0, [[-5, 1]])] }],
  'a link to a negative target': [
    { width: 5, height: 5, tiles: [belt(0, 0), node(1, 1, [[0, -4], [-1, -1]])] },
    { width: 5, height: 5, tiles: [belt(0, 3), node(1, 4, [[0, -4], [-1, -1]])] }],
  'a negative header side': [
    { width: -7, height: 5, tiles: [belt(1, 2)] },
    { width: 0, height: 5, tiles: [belt(1, 2)] }]
};

for (const [name, [file, twin]] of Object.entries(twins)) {
  test(`${name} reads as its shifted twin`, () => {
    const got = decode(signed(file));
    assert.deepEqual(got, shifted(file));
    assert.deepEqual(got, decode(signed(twin)));
  });
}

test('dropped tiles and ignored links do not shift anything', () => {
  const at = (index, x, config) => [index, ...short(x), 0, 4, ...config, 0];
  const bytes = [0, 9, 0, 9, 0, 2, ...utf('conveyor'), ...utf('air'), 0, 0, 0, 2,
    ...at(1, -50, [0]), ...at(0, 3, [8, 1, ...short(-90), 0, 0])];
  assert.deepEqual(decode(bytes), tile('conveyor'));
});

test('sides stop at 128, whatever the other one is', () => {
  for (const [width, height] of [[129, 5], [5, 129], [129, -1], [-1, 32767]]) {
    assert.equal(decode(signed({ width, height, tiles: [] })), null, `${width}x${height}`);
  }
  assert.deepEqual(decode(signed({ width: 128, height: -32768, tiles: [] })), { width: 128, height: 0, tiles: [] });
});

test('random signed files match the shift worked out here', () => {
  for (let i = 0; i < 200; i++) {
    const at = () => random(i % 2 ? 40 : 1500) - 20;
    const file = {
      width: random(160) - 31, height: random(160) - 31,
      tiles: Array.from({ length: random(20) }, () => {
        const block = Object.values(names)[random(4)];
        const links = block === 'power-node'
          ? Array.from({ length: random(6) }, () => [random(60) - 30, random(60) - 30]) : [];
        return { block, x: at(), y: at(), rot: random(4), links };
      })
    };
    assert.deepEqual(decode(signed(file)), shifted(file));
  }
});

test('a full 128x128 layout decodes, one more tile does not', async () => {
  const tiles = Array.from({ length: 128 * 128 }, (_, i) => (
    { block: 'conveyor', x: i % 128, y: i >> 7, rot: 0, links: [] }));
  const bytes = more => {
    const all = [...tiles, ...more];
    return [0, 128, 0, 128, 0, 1, ...utf('conveyor'), 0, 0, all.length >> 8, all.length & 255,
      ...all.flatMap(t => [0, 0, t.x, 0, t.y, 0, 0])];
  };
  assert.deepEqual(await decodeLong(bytes([])), { width: 128, height: 128, tiles });
  assert.equal(await decodeLong(bytes([tiles[0]])), null);
});

test('every cut of a file is rejected', () => {
  const bytes = file('power-node', [8, 2, 0, 1, 0, 0, 255, 255, 0, 2]);
  assert.deepEqual(decode(bytes), tile('power-node', { links: [[4, 4], [2, 6]] }));
  for (let n = 0; n < bytes.length; n++) assert.equal(decode(bytes.slice(0, n)), null, `${n} bytes`);
});
