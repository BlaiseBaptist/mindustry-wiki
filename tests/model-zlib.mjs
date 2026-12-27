// Opt-in: needs the Bend toolchain. node:zlib is the reference decoder.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync } from 'node:fs';
import { after, test } from 'node:test';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import zlib from 'node:zlib';

const BEND = process.env.BEND || 'bend';
const { Z_DEFAULT_STRATEGY, Z_FILTERED, Z_HUFFMAN_ONLY, Z_RLE, Z_FIXED, Z_FULL_FLUSH } = zlib.constants;

mkdirSync('build', { recursive: true });
const dir = mkdtempSync('build/model-zlib-');
after(() => rmSync(dir, { recursive: true, force: true }));
execFileSync(BEND, ['model/Zlib.bend', '-o', `${dir}/zlib.mjs`], { stdio: 'pipe', timeout: 120000 });
const { default: Zlib } = await import(pathToFileURL(resolve(dir, 'zlib.mjs')));

function list(bytes) {
  let out = { $: 'Nil' };
  for (let i = bytes.length - 1; i >= 0; i--) out = { $: 'Con', head: bytes[i], tail: out };
  return out;
}

function buffer(xs) {
  const out = [];
  for (; xs.$ === 'Con'; xs = xs.tail) out.push(xs.head);
  return Buffer.from(out);
}

function inflate(bytes) {
  const got = Zlib.inflate(list(bytes));
  return got.$ === 'Some' ? buffer(got.value) : null;
}

function reference(bytes) {
  try {
    return zlib.inflateSync(bytes);
  } catch {
    return null;
  }
}

function same(got, want, label) {
  assert.equal(got === null, want === null, `${label}: ${got ? 'accepted' : 'rejected'}`);
  if (want) assert.ok(got.equals(want), `${label}: different bytes`);
}

// Deterministic, so a failure can be replayed.
let seed = 75;
function random(n) {
  seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
  return Math.floor(seed / 2 ** 32 * n);
}
const noise = (n, symbols = 256) => Buffer.from(Array.from({ length: n }, () => random(symbols)));

const samples = {
  empty: Buffer.alloc(0),
  one: Buffer.from([255]),
  run: Buffer.alloc(3000, 7),
  text: Buffer.from('conveyor titanium-conveyor silicon-smelter power-node '.repeat(60)),
  noise: noise(5000),
  skewed: noise(20000, 5),
  // Far distances, and more than one stored block.
  far: ((a, b) => Buffer.concat([a, b, a, b, a]))(noise(400), noise(32000)),
  mixed: Buffer.concat([noise(3000), Buffer.alloc(3000), noise(3000, 3)])
};

for (const [name, data] of Object.entries(samples)) {
  test(`inflate matches node:zlib on ${name}`, () => {
    for (const strategy of [Z_DEFAULT_STRATEGY, Z_FILTERED, Z_HUFFMAN_ONLY, Z_RLE, Z_FIXED]) {
      for (const level of [0, 1, 6, 9]) {
        same(inflate(zlib.deflateSync(data, { level, strategy })), data, `level ${level}, strategy ${strategy}`);
      }
    }
    same(inflate(zlib.deflateSync(data, { windowBits: 9 })), data, 'small window');
  });
}

test('the samples cover every block type', () => {
  const kinds = new Set(Object.values(samples).flatMap(data => [0, 9].map(level =>
    zlib.deflateSync(data, { level })[2] >> 1 & 3)));
  assert.deepEqual([...kinds].sort(), [0, 1, 2]);
});

test('several blocks of different types', async () => {
  const deflate = zlib.createDeflate();
  const chunks = [];
  deflate.on('data', chunk => chunks.push(chunk));
  const parts = [samples.text, samples.noise, Buffer.from('x'), samples.skewed];
  for (const part of parts) {
    deflate.write(part);
    await new Promise(done => deflate.flush(Z_FULL_FLUSH, done));
  }
  await new Promise(done => deflate.on('end', done).end());
  same(inflate(Buffer.concat(chunks)), Buffer.concat(parts), 'flushed');
});

const streams = [
  zlib.deflateSync(samples.text.subarray(0, 300), { level: 0 }),
  zlib.deflateSync(samples.text.subarray(0, 300), { strategy: Z_FIXED }),
  zlib.deflateSync(samples.skewed.subarray(0, 300)),
  zlib.deflateSync(samples.text.subarray(0, 300))
];

test('every proper prefix is rejected', () => {
  for (const stream of streams) {
    for (let n = 0; n < stream.length; n++) assert.equal(inflate(stream.subarray(0, n)), null, `${n} bytes`);
  }
});

test('every single bit flip gives the verdict of node:zlib', () => {
  for (const stream of streams) {
    for (let i = 0; i < stream.length * 8; i++) {
      const bad = Buffer.from(stream);
      bad[i >> 3] ^= 1 << (i & 7);
      same(inflate(bad), reference(bad), `bit ${i}`);
    }
  }
});

// A flip rarely survives the checksum, so mend it whenever the body decodes.
test('damaged bodies with a mended checksum match node:zlib', () => {
  let accepted = 0, rejected = 0;
  const check = body => {
    let sum = Buffer.alloc(4);
    try {
      const { buffer: out, engine } = zlib.inflateRawSync(body, { info: true });
      sum = zlib.deflateSync(out).subarray(-4);
      body = body.subarray(0, engine.bytesWritten);
    } catch { /* both must reject it */ }
    const stream = Buffer.concat([Buffer.from([0x78, 0x9c]), body, sum]);
    const want = reference(stream);
    want ? accepted++ : rejected++;
    same(inflate(stream), want, stream.toString('hex'));
  };
  for (const stream of streams) {
    for (let i = 0; i < 400; i++) {
      const body = Buffer.from(stream.subarray(2, -4));
      for (let k = random(3); k >= 0; k--) body[random(Math.min(body.length, i % 2 ? 40 : body.length))] ^= 1 << random(8);
      check(body);
    }
  }
  // Mostly random dynamic headers and fixed blocks.
  for (let i = 0; i < 3000; i++) {
    const body = noise(60);
    body[0] = body[0] & 0xf8 | [3, 5][i % 2];
    check(body);
  }
  assert.ok(accepted > 100 && rejected > 100, `${accepted} accepted, ${rejected} rejected`);
});

test('trailing bytes are ignored, values past a byte are not masked', () => {
  for (const stream of streams) {
    same(inflate(Buffer.concat([stream, noise(20)])), zlib.inflateSync(stream), 'trailing');
    assert.equal(inflate([...stream, 256]), null);
    assert.equal(inflate([stream[0] + 256, ...stream.subarray(1)]), null);
  }
});

test('headers get the verdict of node:zlib', () => {
  const rest = streams[0].subarray(2);
  for (let i = 0; i < 65536; i++) {
    const cmf = i >> 8, flg = i & 255;
    // Everything else fails the header checksum, which the flips above cover.
    if (i % 31 && i % 97) continue;
    const stream = Buffer.concat([Buffer.from([cmf, flg]), rest]);
    same(inflate(stream), reference(stream), `header ${i}`);
  }
});

test('node:zlib reads what stored writes', () => {
  const large = noise(200000);
  for (const [n, blocks] of [[0, 1], [1, 1], [3000, 1], [65535, 1], [65536, 2], [131070, 2], [131071, 3], [200000, 4]]) {
    const data = large.subarray(0, n);
    const stream = buffer(Zlib.stored(list(data)));
    assert.equal(stream.length, n + 5 * blocks + 6, `${n} bytes: block count`);
    same(zlib.inflateSync(stream), data, `node, ${n} bytes`);
    same(inflate(stream), data, `round trip, ${n} bytes`);
  }
});
