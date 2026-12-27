// Replays the recorded game traces through the Rust simulator (target/release/banks trace)
// and compares every tick's core line hash, as tests/model-traces.mjs does for the Bend model.
// Usage, from the repo root: node explore/validate.mjs
// The functions below are copied from tests/model-traces.mjs.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { deflateSync, inflateSync } from 'node:zlib';
import { siliconPrint } from '../tests/helpers/silicon-print.mjs';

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

function firstDifference(trace, cores) {
  const hashes = Buffer.from(trace.hashes, 'base64');
  assert.equal(cores.length, hashes.length / 4, 'one core line per tick');
  return cores.findIndex((core, i) => fnv(core) !== hashes.readUInt32BE(i * 4)) + 1;
}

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

const { traces } = JSON.parse(readFileSync(new URL('../tests/fixtures/traces/silicon.json', import.meta.url), 'utf8'));
const modeled = Object.keys(CASES).filter(n => n !== 'broken' && !CASES[n].auto && !CASES[n].feed);
let input = '';
const listedOf = {};
for (const name of modeled) {
  const l = listed(await bytesOf(CASES[name]));
  listedOf[name] = l.tiles;
  input += `CASE ${ticksOf(CASES[name])}\n` + l.tiles.map(([b, x, y, r, links]) => [b, x, y, r, ...links.map(p => p.join(','))].join(' ')).join('\n') + '\n';
}
const out = execFileSync(new URL('target/release/banks', import.meta.url).pathname, ['trace'], { input, encoding: 'utf8', maxBuffer: 1 << 28 }).trimEnd().split('\n');
let ok = 0, bad = 0;
for (const name of modeled) {
  const lines = out.splice(0, ticksOf(CASES[name]));
  const cores = coreLines(traces[name], listedOf[name], lines);
  const tick = firstDifference(traces[name], cores);
  const expectDiff = name === 'powered by the source';
  if ((tick === 0) !== expectDiff) { ok++; console.log(`ok   ${name}${tick ? ' (differs at ' + tick + ', expected: the trial source powers it)' : ''}`); }
  else { bad++; console.log(`FAIL ${name} first differs at tick ${tick}\n  sim  ${cores[tick - 1]}\n  game ${traces[name].states[tick]?.[1] ?? '(not recorded)'}`); }
}
console.log(`${ok} as expected, ${bad} not`);
process.exit(bad ? 1 : 0);
