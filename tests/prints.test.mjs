import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';
import { test } from 'node:test';
import { inflateSync } from 'node:zlib';
import { write } from '../explore/wiring/row.mjs';
import { checkPrints } from '../gen/prints.mjs';
import { calculator } from './blueprint-calculator.mjs';

const dir = 'gen/prints/';
const files = readdirSync(dir).filter(f => f.endsWith('.json')).map(f => [f, JSON.parse(readFileSync(dir + f, 'utf8'))]);
const prints = files.flatMap(([, rows]) => rows);
const silicon = prints.filter(p => p.product === 'silicon');
const number = v => { const [a, b = 1] = v.split('/').map(Number); return a / b; };

const resources = Object.fromEntries([['sand', 4], ['coal', 5], ['silicon', 9], ['graphite', 3]].map(([name, id]) =>
  [name, { id, name, type: 'item', planets: ['serpulo'] }]));
const blocks = {
  'silicon-smelter': { name: 'Silicon Smelter', size: 2, power: 30 }, 'graphite-press': { name: 'Graphite Press', size: 2 },
  'combustion-generator': { name: 'Combustion Generator', size: 1 }, 'power-node-large': { name: 'Large Power Node', size: 2 }
};
const recipes = [
  { key: 'silicon-smelter', block: 'silicon-smelter', kind: 'craft', inputs: { coal: 1.5, sand: 3 }, outputs: { silicon: 1.5 }, power: 30, planets: ['serpulo'] },
  { key: 'graphite-press', block: 'graphite-press', kind: 'craft', inputs: { coal: 4 / 3 }, outputs: { graphite: 2 / 3 }, power: 0, planets: ['serpulo'] }
];
const data = { version: '160.9', resources, blocks, recipes, prints };
const make = (hash, d = data) => calculator(d)(hash);
const show = (row, d = data) => calculator({ ...d, prints: [row] }, undefined, '[proofStatus(knownPrints()[0]), proofNote(knownPrints()[0]), knownHtml()]')('silicon=1&p=serpulo');

/** A file as our own writers make it: no tags. */
function read(file) {
  assert.equal(file.toString('latin1', 0, 5), 'msch\x01');
  const b = inflateSync(file.subarray(5));
  let at = 0;
  const u8 = () => b[at++], i16 = () => (at += 2, b.readInt16BE(at - 2)), i32 = () => (at += 4, b.readInt32BE(at - 4));
  const utf = () => { const n = i16(); return b.toString('utf8', at, at += n); };
  const width = i16(), height = i16();
  for (let n = u8(); n > 0; n--) { utf(); utf(); }
  const names = Array.from({ length: u8() }, utf);
  const tiles = Array.from({ length: i32() }, () => {
    const t = { block: names[u8()], x: i16(), y: i16() }, kind = u8();
    if (kind === 5) { assert.equal(u8(), 0); t.item = i16(); }
    else if (kind === 7) t.point = [i32(), i32()];
    else if (kind === 8) t.links = Array.from({ length: u8() }, () => [i16(), i16()]);
    else assert.equal(kind, 0);
    return { ...t, rot: u8() };
  });
  assert.equal(at, b.length);
  return { width, height, tiles };
}

test('every row says what is known, and names laws that exist and assume nothing', () => {
  checkPrints(files);
  assert.deepEqual(silicon.map(p => [p.print.name, p.above, p.upTo, p.status, p.on]), [
    ['4x2', '0', '3/2', 'proved best', true], ['2x6', '3/2', '3', 'proved best', true], ['6x3', '3', '9/2', 'proved best', true],
    ['6x4', '9/2', '6', 'proved to keep the rate', true], ['7x4', '6', '15/2', 'tested', true]
  ]);
  assert.deepEqual(prints.filter(p => p.on && p.product !== 'silicon'), []); // no other recipe is switched on yet
  for (const p of prints) {
    const name = `${p.product} up to ${p.upTo}`;
    assert.ok(p.planet === 'serpulo' && p.game && p.recipes.length, name);
    for (const k of ['runs', 'best', 'cheapest']) {
      if (p[k].open) continue;
      const [file, law] = p[k].proved.split(' ');
      const text = readFileSync(file, 'utf8').split(`\nlaw ${law}:\n`)[1]?.split('\n\n')[0];
      assert.ok(text, `${name}: no law ${law} in ${file}`);
      assert.doesNotMatch(text, /\.(NoLeak|NoTight|NoCross|Last|Rooms|Run)\b/, `${name}: ${law} has an open argument`);
    }
  }
});

test('a status can’t say more than its laws, a file is about one recipe, and ranges don’t overlap', () => {
  const [one, two, , four, five] = silicon, refuses = (files, why) => assert.throws(() => checkPrints(files), why);
  checkPrints([['silicon.json', silicon], ['graphite-press.json', []], ['x.json', [{ ...one, product: 'graphite', recipes: ['graphite-press'], on: false }]]]);
  checkPrints([['x.json', [{ ...one, status: 'tested' }]]]);
  refuses([['x.json', [{ ...four, status: 'proved best' }]]], /needs a law in best/);
  refuses([['x.json', [{ ...five, status: 'proved to keep the rate' }]]], /needs a law in runs/);
  refuses([['x.json', [{ ...one, status: 'proved' }]]], /status is one of/);
  refuses([['x.json', [{ ...one, on: undefined }]]], /"on"/);
  refuses([['x.json', [one, { ...two, above: '1' }]]], /overlaps/);
  refuses([['x.json', [one, { ...two, product: 'graphite' }]]], /about one recipe/);
  refuses([['x.json', [one]], ['y.json', [two]]], /both about/);
});

test('every row’s file holds its print, with a power node of its own', () => {
  for (const p of prints) {
    const file = read(Buffer.from(p.file, 'base64')), at = `${p.product} ${p.print.name}`;
    assert.deepEqual(file.tiles.map(t => [t.block, t.rot]), p.print.tiles.map(t => [t.block, t.rot ?? 0]), at);
    assert.ok(p.print.want > 0 && p.print.want >= number(p.upTo) / p.copies - 1e-6, at);
    for (const [x, y] of p.print.nodes ?? []) assert.ok(p.print.tiles.some(t => t.x === x && t.y === y && /^power-node/.test(t.block)), at);
  }
  for (const p of silicon) {
    assert.ok(p.print.nodes.length > 0);
    const own = write(p.print, b => blocks[b]?.size ?? 1, i => resources[i].id);
    assert.equal(own.toString('base64'), p.file);
  }
});

test('the silicon files are the bytes that model/WiringBytes.bend is about', () => {
  const text = readFileSync('model/WiringBytes.bend', 'utf8');
  for (const p of silicon.filter(p => p.runs.proved)) {
    const list = text.split(`def bytes_${p.print.name}() -> +List<U32>:`)[1].split(']')[0].match(/\d+/g).map(Number);
    assert.deepEqual([...Buffer.from(p.file, 'base64')], list);
  }
});

test('silicon up to 7.5 a second gets the named print, its bytes and one copy; rates are compared exactly', async () => {
  for (const [hash, name, width, height, rate] of [
    ['silicon=1e-7', '4x2', 4, 2, 1e-7], ['silicon=1', '4x2', 4, 2, 1], ['silicon=1.5', '4x2', 4, 2, 1.5], ['silicon=90&u=min', '4x2', 4, 2, 1.5],
    ['silicon=1.5001', '2x6', 2, 6, 1.5001], ['silicon=3&nx=1', '2x6', 2, 6, 3], ['silicon=0.1&silicon=0.2&silicon=2.7', '2x6', 2, 6, 3],
    ['silicon=3.0001', '6x3', 6, 3, 3.0001], ['silicon=270&u=min', '6x3', 6, 3, 4.5],
    ['silicon=4.5001', '6x4', 6, 4, 4.5001], ['silicon=6', '6x4', 6, 4, 6], ['silicon=6.0001', '7x4', 7, 4, 6.0001], ['silicon=450&u=min', '7x4', 7, 4, 7.5]
  ]) {
    const bp = await make(hash + '&p=serpulo'), row = silicon.find(p => p.print.name === name);
    assert.equal(bp.known?.print.name, name, hash);
    assert.equal(Buffer.from(bp.bytes).toString('base64'), row.file, hash);
    assert.deepEqual([bp.copies, bp.lay.width, bp.lay.height, bp.tiled], [1, width, height, undefined], hash);
    const { items, products } = bp.lay.ports;
    assert.ok(Math.abs(items.coal[0].rate - rate) < 1e-9 && Math.abs(items.sand[0].rate - 2 * rate) < 1e-9, hash);
    assert.ok(Math.abs(products.silicon.rate - rate) < 1e-9, hash);
    assert.equal(products.silicon.outlets?.length ?? 1, row.print.outlets.length);
  }
});

test('any other request goes to the generator, as without the table', async () => {
  const plain = { ...data, prints: undefined };
  for (const hash of ['silicon=7.5001&p=serpulo', 'silicon=9&p=serpulo', 'silicon=1&graphite=1&p=serpulo', 'graphite=1&p=serpulo', 'silicon=1&p=']) {
    const [a, b] = [await make(hash), await make(hash, plain)];
    assert.equal(a.known, undefined, hash);
    assert.ok(a.lay || a.why, hash);
    assert.deepEqual(Buffer.from(a.bytes ?? []), Buffer.from(b.bytes ?? []), hash);
  }
});

test('the four statuses are told apart, each with its limits', async () => {
  const [one, , three, four, five] = silicon;
  assert.equal((await show(one))[0], 'proved');
  assert.match((await show(one))[1], /leaves out large power nodes, but one of those and a smelter already fill 8 tiles/);
  let [status, note, html] = await show(three);
  assert.equal(status, 'proved');
  assert.match(note, /Proved to keep its rate.*Proved to have the lowest score.*without large power nodes.*cost isn’t proved the lowest/);
  assert.match(html, /over 3 up to 4\.5\/s.*Proved the best.*Everything else.*Not proved/s);
  [status, note, html] = await show(four);
  assert.equal(status, 'keeps');
  assert.match(note, /^Proved to keep its rate.*Not proved to have the lowest score.*cost isn’t proved the lowest/);
  assert.match(html, /over 4\.5 up to 6\/s.*Proved to keep its rate, not proved the best/s);
  [status, note] = await show(five);
  assert.equal(status, 'tested');
  assert.match(note, /^Not proved to keep its rate.*Not proved to have the lowest score/);
  for (const row of [one, four]) {
    assert.equal((await show(row, { ...data, version: '161' }))[0], 'tested'); // a proof is about one version of the game
    assert.match((await show(row, { ...data, version: '161' }))[1], /hasn’t been checked for v161/);
  }
});

test('rows of other recipes work: several copies, liquids, links, a large node and a second product', async () => {
  const row = { ...silicon[0], product: 'graphite', recipes: ['graphite-press'], above: '0', upTo: '4', copies: 2, print: {
    name: 'made up', want: 2,
    tiles: [{ block: 'graphite-press', x: 0, y: 0 }, { block: 'power-node-large', x: 2, y: 0, links: [[0, 0]] }, { block: 'phase-conveyor', x: 4, y: 0, to: [4, 1] }, { block: 'phase-conveyor', x: 4, y: 1 }],
    inlets: [{ item: 'coal', x: 0, y: 0, from: 'west', rate: 4 }], outlets: [{ x: 4, y: 1, side: 'east' }, { x: 0, y: 1, side: 'north', item: 'sand' }], nodes: [[2, 0]]
  } };
  const bp = await make('graphite=3&p=serpulo', { ...data, prints: [row] });
  assert.equal(bp.copies, 2);
  assert.deepEqual([bp.lay.width, bp.lay.height, bp.phase], [5, 2, true]);
  assert.equal(bp.lay.ports.items.coal[0].rate, 3);
  assert.equal(bp.lay.ports.products.graphite.rate, 1.5);
  assert.deepEqual(JSON.parse(JSON.stringify(bp.lay.ports.byproducts)), [{ at: [0, 1], resources: ['sand'] }]);
  assert.deepEqual(JSON.parse(JSON.stringify(bp.lay.tiles.map(t => t.config))), [null, { links: [[-2, 0]] }, { point: [0, 1] }, null]);
});
