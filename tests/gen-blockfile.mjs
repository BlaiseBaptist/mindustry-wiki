// model-blockfile.mjs for GenFile.bend: every block of a Serpulo recipe, all of whose names, sizes, settings
// and offsets are compared with the game's own reader. Opt-in: needs the Bend toolchain ($BEND). The tests against the real game also need Java and
// vendor/server-release.jar (v160.9, or $GAME_JAR) and are skipped without them.
import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { after, test } from 'node:test';
import { pathToFileURL } from 'node:url';
import { delimiter, join, resolve } from 'node:path';
import vm from 'node:vm';
import { deflateSync, inflateSync } from 'node:zlib';

const BEND = process.env.BEND || 'bend';
const jar = resolve(process.env.GAME_JAR || 'vendor/server-release.jar');
mkdirSync('build', { recursive: true });
const dir = mkdtempSync('build/gen-blockfile-');
after(() => rmSync(dir, { recursive: true, force: true }));
execFileSync(BEND, ['model/GenFile.bend', '-o', `${dir}/file.mjs`], { stdio: 'pipe', timeout: 120000 });
const { default: F } = await import(pathToFileURL(resolve(dir, 'file.mjs')).href);

const module = { exports: {} };
vm.runInNewContext(readFileSync('gen/blueprint.js', 'utf8'), { module, TextEncoder });
const calculator = module.exports.encode;

const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });
function array(xs) {
  const out = [];
  for (; xs.$ === 'Con'; xs = xs.tail) out.push(xs.head);
  return out;
}

// Names, sizes and items are the model's; the first test against the game says that they are the game's too.
const pieces = array(F.blocks());
const names = Object.fromEntries(pieces.map(k => [k.$, F.title(k)])), sizes = Object.fromEntries(pieces.map(k => [F.title(k), F.size(k)]));
const blocks = Object.values(names), items = array(F.items());
const constructors = Object.fromEntries(Object.entries(names).map(([k, v]) => [v, k]));
const sifts = ['sorter', 'inverted-sorter', 'unloader'], nodes = ['power-node', 'power-node-large'];
const jumps = ['bridge-conveyor', 'phase-conveyor', 'mass-driver', 'bridge-conduit', 'phase-conduit'];
const rots = ['East', 'North', 'West', 'South'];
const low = block => sizes[block] === 3 ? 1 : 0; // from the lower left tile to the one a file names

const some = value => value == null ? { $: 'None' } : { $: 'Some', value };
const link = ([x, y]) => ({ $: 'Link', x, y });

const plain = ({ width, height, tiles }) => ({
  width, height, tiles: array(tiles).map(t => ({
    block: names[t.piece.$], x: t.x, y: t.y, rot: rots.indexOf(t.rot.$),
    item: t.item.$ === 'Some' ? items[t.item.value] : null,
    to: t.to.$ === 'Some' ? [t.to.value.x, t.to.value.y] : null,
    links: array(t.links).map(l => [l.x, l.y])
  }))
});
const bend = ({ width, height, tiles }) => ({
  $: 'Layout', width, height, tiles: list(tiles.map(t => ({
    $: 'Tile', piece: { $: constructors[t.block] }, x: t.x, y: t.y, rot: { $: rots[t.rot] },
    item: some(t.item && items.indexOf(t.item)), to: some(t.to && link(t.to)), links: list(t.links.map(link))
  })))
});
const decode = bytes => {
  const got = F.decode(list([...bytes]));
  return got.$ === 'Some' ? plain(got.value) : null;
};
const encode = lay => Buffer.from(array(F.encode(bend(lay))));
const tile = (block, x, y, more = {}) => ({ block, x, y, rot: 0, item: null, to: null, links: [], ...more });

// A fixture as a layout, and as the calculator's encoder writes it.
function fixture(path) {
  const design = JSON.parse(readFileSync(path, 'utf8'));
  const tiles = design.tiles.filter(t => !t.outside).map(t => tile(t.block, t.x, t.y,
    { rot: t.rot || 0, item: t.item ?? null, to: t.to ?? null, links: t.links ?? [] }));
  const size = t => sizes[t.block];
  return {
    width: Math.max(...tiles.map(t => t.x + size(t))), height: Math.max(...tiles.map(t => t.y + size(t))), tiles
  };
}
const written = (lay, name = 'print') => calculator({
  width: lay.width, height: lay.height, tiles: lay.tiles.map(t => {
    const x = t.x + low(t.block), y = t.y + low(t.block);
    return { block: t.block, x, y, rot: t.rot,
      config: t.item ? { item: t.item } : t.to ? { point: [t.to[0] - x, t.to[1] - y] }
        : t.links.length ? { links: t.links.map(([u, v]) => [u - x, v - y]) } : null };
  })
}, { name, description: '' }, Object.fromEntries(items.map((name, id) => [name, id])), deflateSync).then(b => Buffer.from(b));

const banks = readdirSync('tests/fixtures/banks', { recursive: true }).filter(f => f.endsWith('.json')).sort();

test('every bank fixture decodes to its tiles, and survives encode', async () => {
  assert.ok(banks.length >= 30);
  for (const f of banks) {
    const lay = fixture(join('tests/fixtures/banks', f));
    assert.deepEqual(decode(await written(lay, f)), lay, f);
    assert.deepEqual(decode(encode(lay)), lay, f);
  }
});

// Raw files
// ---------
const short = v => [v >> 8 & 255, v & 255], int = v => [...short(v >> 16), ...short(v)];
const utf = s => [...short(Buffer.byteLength(s)), ...Buffer.from(s)];
const pack = (body, version = 1) => Buffer.concat([Buffer.from([109, 115, 99, 104, version]), deflateSync(Buffer.from(body))]);
// tiles: [name, x, y, config bytes, rotation byte], x and y as in the file.
function file(tiles, { tags = [], width = 9, height = 9, version = 1, table = [...new Set(tiles.map(t => t[0]))] } = {}) {
  return pack([...short(width), ...short(height), tags.length, ...tags.flat().flatMap(utf), table.length, ...table.flatMap(utf),
    ...int(tiles.length), ...tiles.flatMap(([name, x, y, config, rot = 0]) =>
      [table.indexOf(name), ...short(x), ...short(y), ...config, rot & 255])], version);
}
const one = (block, more) => ({ width: 9, height: 9, tiles: [tile(block, 3 - low(block), 4 - low(block), more)] });
const lone = (block, config, options) => decode(file([[block, 3, 4, config]], options));

// Every TypeIO type but the four that mean something to one of our blocks.
const inert = {
  0: [], 2: int(0).concat(int(5)), 3: int(5), 4: [1, ...utf('coal')], 6: [0, 1, ...int(5)], 9: [0, 0, 5], 10: [1],
  11: int(0).concat(int(5)), 13: [0, 3], 14: [...int(2), 1, 2], 15: [9], 16: [...int(1), 1], 17: int(5),
  18: [0, 1, ...int(0), ...int(0)], 19: int(0).concat(int(0)), 20: [5], 21: [0, 1, ...int(5)], 22: [...int(1), 5, 0, 0, 5], 23: [0, 1]
};

test('settings of another type, and missing ones, leave a block unset', () => {
  for (const block of blocks) {
    for (const [type, payload] of Object.entries(inert)) {
      assert.deepEqual(lone(block, [+type, ...payload]), one(block), `${block}, type ${type}`);
    }
    const point = [7, ...int(2), ...int(-1)], points = [8, 2, ...short(2), ...short(-1), ...short(0), ...short(1)];
    assert.deepEqual(lone(block, point), one(block, jumps.includes(block) ? { to: [5, 3] } : {}), `${block}, Point2`);
    assert.deepEqual(lone(block, points), one(block, nodes.includes(block) ? { links: [[5, 3], [3, 5]] } : {}), `${block}, Point2[]`);
    const absolute = [...jumps, ...nodes].includes(block);
    assert.deepEqual(lone(block, [1, ...int(5)]), absolute ? null : one(block), `${block}, Integer`);
    assert.deepEqual(lone(block, [12, ...int(5)]), absolute || sifts.includes(block) ? null : one(block), `${block}, Building`);
    for (let type = 24; type < 256; type += 33) assert.equal(lone(block, [type]), null, `${block}, type ${type}`);
  }
});

test('item ids', () => {
  for (const block of sifts) {
    for (const id of [...Array(24).keys(), 32767, 65535]) {
      const want = items[id] ? one(block, { item: items[id] }) : one(block);
      assert.deepEqual(lone(block, [5, 0, ...short(id)]), want, `${block}, item ${id}`);
    }
    assert.deepEqual(lone(block, [5, 1, 0, 5]), one(block), 'a block, not an item');
    assert.equal(lone(block, [5, 18, 0, 5]), null, 'no such content type');
  }
});

test('a contentMap names the ids', () => {
  const at = (map, id, block = 'unloader') => lone(block, [5, 0, ...short(id)], { tags: [['name', 'x'], ['contentMap', map]] });
  for (const map of ['{0:{coal:7,sand:4}}', '{"0":{"coal":7,"sand":4}}', ' { 0 : { coal : 7 , sand : 4 } } ', '{1:{duo:5},0:{sand:4,coal:7}}']) {
    assert.deepEqual(at(map, 7), one('unloader', { item: 'coal' }), map);
    assert.deepEqual(at(map, 5), one('unloader'), map);
  }
  assert.deepEqual(at('{}', 5), one('unloader'));
  assert.deepEqual(at('{0:{lead:5}}', 5), one('unloader', { item: 'lead' }));
  assert.deepEqual(at('{0:{phase-fabric:5}}', 5, 'sorter'), one('sorter', { item: 'phase-fabric' }));
  assert.deepEqual(at('{0:{no-such-item:5}}', 5), one('unloader'));
  for (const map of ['', '{', '{0:{coal:5}', '{0:{coal:5}}}', '{0:{coal:5,sand:5}}', '{0:{coal:5,coal:6}}', '{0:{coal:5},0:{}}',
    '{0:{co al:5}}', '{0:{coal:}}', '{0:{coal:5.0}}', '{0:{coal:-5}}', '{0:{coal:5,}}', '{0:{coal:555555}}', '{x:{}}', '[]']) {
    assert.equal(at(map, 5), null, map);
    assert.deepEqual(lone('conveyor', [0], { tags: [['contentMap', map]] }), one('conveyor'), map);
  }
  const twice = [['contentMap', '{0:{coal:7}}'], ['contentMap', '{0:{sand:7}}']];
  assert.deepEqual(lone('sorter', [5, 0, 0, 7], { tags: twice }), one('sorter', { item: 'sand' }));
});

test('version 0 settings', () => {
  const old = (block, config) => lone(block, config, { version: 0 });
  assert.deepEqual(old('sorter', int(5)), one('sorter', { item: 'coal' }));
  assert.deepEqual(old('unloader', int(-1)), one('unloader'));
  assert.deepEqual(old('unloader', int(65541)), one('unloader'));
  for (const block of jumps) {
    assert.deepEqual(old(block, [...short(6), ...short(4)]), one(block, { to: [6, 4] }), block);
    const got = old(block, int(-1)).tiles[0], corner = low(block); // the game's "no link", seen from the shifted print
    assert.deepEqual([got.to[0] - got.x, got.to[1] - got.y], [-4 + corner, -5 + corner], block);
  }
  assert.deepEqual(old('power-node', int(7)), one('power-node'));
});

test('offsets: a 2x2 block is placed by its lower left tile, a 3x3 one by its middle', () => {
  const got = decode(file([['silicon-smelter', 5, 5, [0]], ['distributor', 7, 5, [0]], ['mass-driver', 1, 1, [7, ...int(9), ...int(0)]]]));
  assert.deepEqual(got.tiles, [tile('silicon-smelter', 5, 5), tile('distributor', 7, 5), tile('mass-driver', 0, 0, { to: [10, 1] })]);
  // Its corner is left of the origin, so everything moves.
  const moved = decode(file([['conveyor', 0, 0, [0]], ['mass-driver', 0, 3, [0]]]));
  assert.deepEqual(moved.tiles, [tile('conveyor', 1, 0), tile('mass-driver', 0, 2)]);
});

test('the edge of 16 bits', () => {
  const far = (x, config, block = 'mass-driver') => decode(file([[block, x, 0, config]]));
  assert.equal(far(-32768, [0]), null);
  assert.deepEqual(far(-32767, [0]).tiles, [tile('mass-driver', 0, 0)]);
  assert.deepEqual(far(32767, [0]).tiles, [tile('mass-driver', 32766, 0)]);
  assert.equal(far(9, [7, ...int(32767), ...int(0)]), null);
  assert.deepEqual(far(9, [7, ...int(32766), ...int(0)]).tiles, [tile('mass-driver', 8, 0, { to: [32775, 1] })]);
  assert.deepEqual(far(9, [7, ...int(32767), ...int(0)], 'phase-conveyor').tiles, [tile('phase-conveyor', 9, 0, { to: [32776, 0] })]);
  // The game keeps the low halves of a Point2: this is (1, -1).
  assert.deepEqual(far(9, [7, ...int(65537), ...int(65535)], 'phase-conveyor').tiles, [tile('phase-conveyor', 9, 1, { to: [10, 0] })]);
});

test('damaged files are rejected', async () => {
  const print = await written(fixture('tests/fixtures/banks/unloader/chain3.json'));
  assert.ok(decode(print));
  for (let n = 0; n < print.length; n++) assert.equal(decode(print.subarray(0, n)), null, `cut to ${n} bytes`);
  for (const version of [2, 255]) assert.equal(lone('conveyor', [0], { version }), null, `version ${version}`);
});

test('air is dropped, other real blocks are refused', () => {
  assert.deepEqual(decode(file([['air', 1, 1, [0]], ['conveyor', 3, 4, [0]]])), one('conveyor'));
  for (const block of ['duo', 'duct', 'mass-conveyor', 'surge-conveyor', 'silicon-arc-furnace', 'slag-heater', 'thermal-generator', 'battery', 'wave']) assert.equal(lone(block, [0]), null, block);
});

// Random files, against the game
// ------------------------------
// Deterministic, so a failure can be replayed.
let seed = 160;
function random(n) {
  seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
  return Math.floor(seed / 2 ** 32 * n);
}
const pickOne = xs => xs[random(xs.length)];

function randomLayout() {
  const tiles = Array.from({ length: random(25) }, () => {
    const block = pickOne(blocks), x = random(120), y = random(120), near = v => Math.max(0, v + random(40) - 20);
    return tile(block, x, y, {
      rot: random(4), item: sifts.includes(block) && random(4) ? pickOne(items) : null,
      to: jumps.includes(block) && random(4) ? [near(x), near(y)] : null,
      links: nodes.includes(block) ? Array.from({ length: random(11) }, () => [near(x), near(y)]) : []
    });
  });
  return { width: random(129), height: random(129), tiles };
}

// Well-formed: ids that don't exist and the like are refused by the game alone (see the head of Schematic.bend).
function randomFile() {
  const version = random(5) ? 1 : 0, wide = () => pickOne([random(40) - 20, random(65536) - 32768, random(2 ** 32) - 2 ** 31]);
  const config = () => {
    if (!version) return pickOne([int(random(30) - 3), [...short(random(60) - 20), ...short(random(60) - 20)]]);
    return pickOne([[0], [5, 0, ...short(random(24))], [5, random(18), ...short(random(40))], [7, ...int(random(40) - 20), ...int(random(40) - 20)],
      [7, ...int(wide()), ...int(wide())], [8, 2, ...short(random(20) - 10), ...short(random(20) - 10), 0, 0, 0, 1], [1, ...int(5)],
      ...Object.entries(inert).filter(([t]) => t !== '9').map(([t, p]) => [+t, ...p])]);
  };
  const tags = pickOne([[], [], [['name', 'x']], [['contentMap', '{0:{coal:4,sand:5,silicon:1,lead:9}}']], [['contentMap', '{}']]]);
  const at = () => random(60) ? random(50) - 10 : random(60000) - 30000;
  const tiles = Array.from({ length: random(8) }, () =>
    [pickOne(random(12) ? blocks : ['air', 'no-such-block']), at(), at(), config(), random(256)]);
  return file(tiles, { version, tags, width: random(160) - 20, height: random(140) - 20 });
}

const Check = `
import arc.*; import arc.backend.headless.*; import arc.files.*; import arc.math.geom.*; import arc.util.*;
import mindustry.*; import mindustry.core.*; import mindustry.game.*; import mindustry.type.*;
import java.io.*; import java.util.*;
// Each line of the input is a file in base64. Prints how the game reads it, and what it writes back.
public class Check implements ApplicationListener{
  static String in, dir;
  public static void main(String[] a){
    in = a[0]; dir = a[1]; Vars.platform = new Platform(){}; Vars.net = new mindustry.net.Net(Vars.platform.getNet());
    Log.level = Log.LogLevel.err; new HeadlessApplication(new Check(), t -> { t.printStackTrace(); System.exit(1); });
  }
  static String show(Object c){
    if(c instanceof Item i) return "item " + i.name;
    if(c instanceof Point2 p) return "point " + (short)p.x + " " + (short)p.y;
    if(c instanceof Point2[] ps){ var b = new StringBuilder("points"); for(var p : ps) b.append(" " + p.x + " " + p.y); return b.toString(); }
    return c == null ? "null" : c.getClass().getSimpleName();
  }
  static String takes(mindustry.world.Block b){
    var out = new StringJoiner(","); for(var c : b.configurations.keys()) out.add(c.getSimpleName()); return out.toString();
  }
  public void init(){
    try{
      Core.settings.setDataDirectory(new Fi(dir)); Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
      Core.bundle = I18NBundle.createEmptyBundle(); Vars.content.createBaseContent(); Vars.content.init();
      for(String line : java.nio.file.Files.readAllLines(java.nio.file.Path.of(in))){
        try{
          Schematic s = Schematics.read(new ByteArrayInputStream(Base64.getDecoder().decode(line)));
          var out = new StringBuilder(s.width + ";" + s.height + ";" + s.tiles.size);
          for(var t : s.tiles) out.append("|" + t.block.name + ";" + t.x + ";" + t.y + ";" + t.rotation + ";" + show(t.config)
            + ";" + (-(t.block.size - 1) / 2) + ";" + t.block.size + ";" + takes(t.block));
          var bytes = new ByteArrayOutputStream(); Schematics.write(s, bytes);
          System.out.println("@" + out + "@" + Base64.getEncoder().encodeToString(bytes.toByteArray()));
        }catch(Throwable t){ System.out.println("@@"); }
      }
      System.exit(0);
    }catch(Throwable t){ t.printStackTrace(); System.exit(1); }
  }
}`;

let compiled;
function game(files) {
  if (!compiled) {
    writeFileSync(join(dir, 'Check.java'), Check);
    execFileSync('javac', ['-nowarn', '-cp', jar, '-d', dir, join(dir, 'Check.java')], { stdio: 'pipe' });
    compiled = true;
  }
  writeFileSync(join(dir, 'files.txt'), files.map(f => f.toString('base64')).join('\n'));
  const run = spawnSync('java', ['-cp', dir + delimiter + jar, 'Check', join(dir, 'files.txt'), join(dir, 'data')],
    { encoding: 'utf8', timeout: 100000, maxBuffer: 1 << 28 });
  assert.equal(run.status, 0, run.stdout + run.stderr);
  const lines = run.stdout.split('\n').filter(l => l.startsWith('@'));
  assert.equal(lines.length, files.length);
  return lines.map(line => {
    const [, read, bytes] = line.split('@');
    if (!read) return null;
    const [head, ...tiles] = read.split('|');
    const [width, height] = head.split(';').map(Number);
    return { width, height, bytes: Buffer.from(bytes, 'base64'), tiles: tiles.map(t => {
      const [block, x, y, rot, config, offset, size, takes] = t.split(';');
      const [type, ...rest] = config.split(' ');
      return { block, x: +x, y: +y, rot: +rot, type, rest, offset: +offset, size: +size, takes };
    }) };
  });
}

// What the game's own reading says the layout is, or null where the config
// handlers take something a B.Layout can't say.
function meant(read) {
  if (!read) return null;
  const tiles = [];
  for (const t of read.tiles) {
    const out = tile(t.block, t.x + t.offset, t.y + t.offset, { rot: (t.rot % 4 + 4) % 4 }), at = (i = 0) => [t.x + +t.rest[i], t.y + +t.rest[i + 1]];
    if (t.type === 'Integer' && [...jumps, ...nodes].includes(t.block)) return null;
    if (t.type === 'item' && sifts.includes(t.block)) {
      out.item = t.rest[0];
    }
    if (t.type === 'point' && jumps.includes(t.block)) out.to = at();
    if (t.type === 'points' && nodes.includes(t.block)) for (let i = 0; i < t.rest.length; i += 2) out.links.push(at(i));
    tiles.push(out);
  }
  const least = i => Math.max(0, ...tiles.flatMap(t => [[t.x, t.y], ...t.links, ...(t.to ? [t.to] : [])].map(p => -p[i])));
  const [dx, dy] = [least(0), least(1)], move = ([x, y]) => [x + dx, y + dy];
  return {
    width: Math.max(0, read.width), height: Math.max(0, read.height),
    tiles: tiles.map(t => ({ ...t, x: t.x + dx, y: t.y + dy, to: t.to && move(t.to), links: t.links.map(move) }))
  };
}

const layouts = Array.from({ length: 150 }, randomLayout);
test('random layouts survive encode and decode, and the calculator writes the same', async () => {
  for (const lay of layouts) {
    assert.deepEqual(decode(encode(lay)), lay);
    assert.deepEqual(decode(await written(lay)), lay);
  }
});

const real = { skip: !existsSync(jar) && 'vendor/server-release.jar is absent' };
test('every block has its name, size, place and settings from the game', real, () => {
  const bytes = config => blocks.map(block => file([[block, 3, 4, config]]));
  const alone = game(bytes([0]));
  alone.forEach((read, i) => {
    assert.equal(read.tiles[0].block, blocks[i]);
    assert.equal(0 - read.tiles[0].offset, Math.floor((sizes[blocks[i]] - 1) / 2), blocks[i]);
    assert.equal(read.tiles[0].size, sizes[blocks[i]], blocks[i]);
    // What the block's config handlers take: Item, Point2, Point2[].
    const set = read.tiles[0].takes.split(',');
    assert.equal(set.includes('Item'), sifts.includes(blocks[i]), `${blocks[i]} takes ${set}`);
    assert.equal(set.includes('Point2'), jumps.includes(blocks[i]), `${blocks[i]} takes ${set}`);
    assert.equal(set.includes('Point2[]'), nodes.includes(blocks[i]), `${blocks[i]} takes ${set}`);
  });
  const ids = game(items.map((_, id) => file([['sorter', 3, 4, [5, 0, ...short(id)]]])));
  assert.deepEqual(ids.map(read => read.tiles[0].rest[0]), items);
});

test('the game reads what encode writes, and decode reads what the game writes', real, () => {
  const all = [...banks.map(f => fixture(join('tests/fixtures/banks', f))), ...layouts];
  game(all.map(encode)).forEach((read, i) => {
    assert.deepEqual(meant(read), all[i]);
    assert.deepEqual(decode(read.bytes), all[i]);
    if (all[i].tiles.some(t => t.item)) assert.ok(inflateSync(read.bytes.subarray(5)).includes('{0:{'), 'no contentMap to test');
  });
});

test('random odd files read as in the game', real, () => {
  const files = Array.from({ length: 1500 }, randomFile), reads = game(files);
  let kept = 0, refused = 0;
  reads.forEach((read, i) => {
    const want = meant(read);
    assert.deepEqual(decode(files[i]), want, files[i].toString('base64'));
    if (want) kept++; else refused++;
  });
  assert.ok(kept > 300 && refused > 100, `${kept} kept, ${refused} refused`);
});
