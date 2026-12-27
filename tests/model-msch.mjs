// Opt-in: needs the Bend toolchain.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync } from 'node:fs';
import { after, test } from 'node:test';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import { deflateRawSync, deflateSync, inflateSync } from 'node:zlib';
import { siliconPrint } from './helpers/silicon-print.mjs';

const BEND = process.env.BEND || 'bend';
mkdirSync('build', { recursive: true });
const dir = mkdtempSync('build/model-msch-');
after(() => rmSync(dir, { recursive: true, force: true }));
execFileSync(BEND, ['model/Msch.bend', '-o', `${dir}/msch.mjs`], { stdio: 'pipe', timeout: 120000 });
const { default: M } = await import(pathToFileURL(resolve(dir, 'msch.mjs')).href);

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

// The layout inside a Some, or null.
function read(bytes, fn = M.decode) {
  const got = fn(list([...bytes]));
  return got.$ === 'Some' ? got.value : null;
}

const write = layout => Buffer.from(array(M.encode(layout)));
const tile = (block, x, y, links = []) => ({
  $: 'Tile', block: { $: block }, x, y, rot: { $: 'East' },
  links: list(links.map(([x, y]) => ({ $: 'Link', x, y })))
});
const layout = (width, height, tiles) => ({ $: 'Layout', width, height, tiles: list(tiles) });

for (const variant of ['good', 'bad', 'broken', 'costly', 'blocked']) {
  test(`the ${variant} generated print survives decode, encode, decode`, async () => {
    const print = Buffer.from(await siliconPrint(variant));
    const got = read(print);
    assert.ok(got, 'rejected');
    const tiles = array(got.tiles);
    assert.ok(tiles.length > 0);
    assert.ok(tiles.some(t => array(t.links).length > 0), 'no links were compared');

    const again = write(got);
    assert.deepEqual(read(again), got);
    // It has no overlap, so the game builds exactly this.
    assert.deepEqual(read(print, M.seen), got);
    assert.equal(M.fits(got), true);
    assert.equal(M.valid(got), true);
  });

  test(`node:zlib reads what encode writes for the ${variant} print`, async () => {
    const print = Buffer.from(await siliconPrint(variant));
    const out = write(read(print));
    assert.equal(out.subarray(0, 5).toString('latin1'), 'msch\x01');
    const body = inflateSync(out.subarray(5));
    // The same body, packed by zlib, is the same print.
    const packed = Buffer.concat([out.subarray(0, 5), deflateSync(body)]);
    assert.deepEqual(read(packed), read(print));
  });
}

test('norm gives a normal layout that fits', async () => {
  const got = read(Buffer.from(await siliconPrint()));
  const norm = M.norm(got);
  assert.equal(M.normal(norm), true);
  assert.deepEqual(read(write(norm), M.seen), norm);
  assert.equal(array(norm.tiles).length, array(got.tiles).length);
  assert.deepEqual(M.norm(norm), norm);
});

test('damaged files are rejected', async () => {
  const print = Buffer.from(await siliconPrint());
  const at = (i, byte) => { const out = Buffer.from(print); out[i] = byte; return out; };
  for (let i = 0; i < 4; i++) assert.equal(read(at(i, print[i] ^ 1)), null, `magic byte ${i}`);
  for (const version of [2, 3, 255]) assert.equal(read(at(4, version)), null, `version ${version}`);
  for (let n = 0; n < print.length; n++) assert.equal(read(print.subarray(0, n)), null, `cut to ${n} bytes`);
  assert.equal(read(at(print.length - 1, print.at(-1) ^ 1)), null, 'checksum');
  const raw = deflateRawSync(inflateSync(print.subarray(5)));
  assert.equal(read(Buffer.concat([print.subarray(0, 5), raw])), null, 'no zlib header');
});

test('an overlapping print is judged on what gets built', () => {
  const file = write(layout(3, 3, [tile('Smelter', 0, 0), tile('Smelter', 1, 1)]));
  assert.equal(array(read(file).tiles).length, 2);
  assert.deepEqual(read(file, M.seen), layout(3, 3, [tile('Smelter', 0, 0)]));
});

test('norm drops the links that hit nothing', () => {
  const got = M.norm(layout(9, 9, [tile('Smelter', 4, 4), tile('Node', 6, 4, [[0, 0], [5, 5], [8, 8]])]));
  assert.deepEqual(got, layout(3, 2, [tile('Smelter', 0, 0), tile('Node', 2, 0, [[1, 1]])]));
});
