// Copied from explore/pattern/real.mjs on branch claude/bend-pattern2 (commit e6d851c); only the root path differs.
// Runs prints with ports on any distribution block of the print (P9) and phase conveyor inlets (P10) in the real game,
// through dumper/Sim.java. Needs vendor/server-release.jar and vendor/assets.
//   SECONDS=1200 JOBS=4 node explore/pattern/real.mjs design.json...
// Outside the print it adds: a titanium conveyor pushing into each inlet block, a powered
// phase conveyor hop for each phase inlet, a titanium conveyor taking from each outlet block.
import { execFile, execFileSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, delimiter } from 'node:path';
import { fileURLToPath } from 'node:url';
import vm from 'node:vm';
import { deflateSync } from 'node:zlib';

const root = fileURLToPath(new URL('../../..', import.meta.url)), jar = join(root, 'vendor/server-release.jar');
const m = { exports: {} };
vm.runInNewContext(readFileSync(join(root, 'gen/blueprint.js'), 'utf8'), { module: m, TextEncoder });
const SIDES = ['east', 'north', 'west', 'south'], D = [[1, 0], [0, 1], [-1, 0], [0, -1]];
const SIZE = { 'silicon-smelter': 2, distributor: 2, 'mass-driver': 3 }, ITEMS = { sand: 4, coal: 5, silicon: 9 };
const S = 20, secs = Number(process.env.SECONDS || 1200);
const go = ([x, y], d, n = 1) => [x + D[d][0] * n, y + D[d][1] * n];
const dir = mkdtempSync(join(tmpdir(), 'real-'));
execFileSync('javac', ['-nowarn', '-cp', jar, '-d', dir, 'dumper/Sim.java'], { cwd: root, stdio: 'ignore' });

function expand(d) {
  const tiles = d.tiles.map(t => ({ ...t, rot: t.rot || 0 })), at = new Map(), taken = new Set();
  const cells = t => { const n = SIZE[t.block] || 1; return [...Array(n * n)].map((_, i) => [t.x + i % n, t.y + Math.floor(i / n)]); };
  const put = t => cells(t).forEach(c => { if (at.has(c + '') || taken.has(c + '')) throw Error('overlap at ' + c); at.set(c + '', t); });
  tiles.forEach(put);
  const add = t => { put(t); tiles.push(t); };
  const keep = c => { if (at.has(c + '')) throw Error('blocked ' + c); taken.add(c + ''); };
  const xs = tiles.flatMap(cells), W = Math.max(...xs.map(c => c[0])) + 1, H = Math.max(...xs.map(c => c[1])) + 1;
  const items = {}, phases = [];
  const belt = b => b?.endsWith('conveyor') && !['bridge-conveyor', 'phase-conveyor'].includes(b);
  for (const i of d.inlets) {
    const s = SIDES.indexOf(i.from), t = at.get([i.x, i.y] + ''), [ox, oy] = go([i.x, i.y], s);
    if (ox >= 0 && oy >= 0 && ox < W && oy < H) throw Error(`inlet ${i.x},${i.y} is not on the edge`);
    if (SIZE[t?.block] || t?.block === 'power-node' || !t) throw Error(`inlet ${i.x},${i.y} is not a distribution block`);
    let port;
    if (t.block === 'phase-conveyor') {
      port = go([i.x, i.y], s, 4);
      add({ block: 'phase-conveyor', x: port[0], y: port[1], rot: (s + 2) % 4, to: [i.x, i.y] });
      phases.push([port, s]);
    } else if (belt(t.block) && s === (t.rot + 2) % 4) port = [i.x, i.y];
    else { port = [ox, oy]; add({ block: 'titanium-conveyor', x: ox, y: oy, rot: (s + 2) % 4 }); }
    keep(go(port, s));
    (items[i.item] ||= []).push({ at: [port[0] + S, port[1] + S], rate: i.rate, from: i.from });
  }
  const outlets = d.outlets.map(o => {
    const s = SIDES.indexOf(o.side), t = at.get([o.x, o.y] + '');
    let p = [o.x, o.y];
    if (SIZE[t?.block] || t?.block === 'power-node' || !t) throw Error(`outlet ${o.x},${o.y} is not a distribution block`);
    if (!belt(t.block)) { p = go(p, s); add({ block: 'titanium-conveyor', x: p[0], y: p[1], rot: s }); }
    keep(go(p, s));
    return { kind: 'item', at: [p[0] + S, p[1] + S], side: o.side, rate: 0 };
  });
  // Power sources touching nothing, one for the grid node and one per outside phase conveyor.
  const source = (p, side) => {
    const all = [];
    for (let dx = -5; dx <= 5; dx++) for (let dy = -5; dy <= 5; dy++) {
      const c = [p[0] + dx, p[1] + dy], inside = c[0] >= -1 && c[1] >= -1 && c[0] <= W && c[1] <= H;
      if (dx * dx + dy * dy > 25 || inside && side !== undefined || [[0, 0], ...D].some(([a, b]) => at.has([c[0] + a, c[1] + b] + '') || taken.has([c[0] + a, c[1] + b] + ''))) continue;
      all.push([dx * dx + dy * dy, c]);
    }
    if (!all.length) throw Error('no room for a power source near ' + p);
    const c = all.sort((a, b) => a[0] - b[0])[0][1];
    add({ block: 'power-source', x: c[0], y: c[1], rot: 0, links: [p] });
  };
  source(d.nodes[0]);
  phases.forEach(([p, s]) => source(p, s));
  return { tiles, spec: { ports: { items, products: { silicon: { outlets } }, node: null, excess: null } } };
}

async function run(file, n) {
  const d = JSON.parse(readFileSync(file, 'utf8')), { tiles, spec } = expand(d);
  const moved = tiles.map(t => ({ block: t.block, x: t.x + S, y: t.y + S, rot: t.rot, size: SIZE[t.block] || 1,
    config: t.item ? { item: t.item } : t.to ? { point: [t.to[0] - t.x, t.to[1] - t.y] } : t.links ? { links: t.links.map(([x, y]) => [x - t.x, y - t.y]) } : null }));
  const lay = { tiles: moved, width: Math.max(...moved.map(t => t.x + t.size)), height: Math.max(...moved.map(t => t.y + t.size)) };
  const a = join(dir, n + '.txt'), b = join(dir, n + '.json');
  writeFileSync(a, Buffer.from(await m.exports.encode(lay, { name: 'x', description: '' }, ITEMS, deflateSync)).toString('base64'));
  writeFileSync(b, JSON.stringify(spec));
  const out = await new Promise(r => execFile('java', ['-Xmx700m', '-Ddebug=1', '-cp', dir + delimiter + jar, 'Sim', a, b, String(secs)],
    { cwd: root, maxBuffer: 1 << 27 }, (e, o, x) => r(o + x)));
  const bad = out.match(/IllegalStateException: (.*)/);
  const meas = [...out.matchAll(/^RESULT product=silicon .*measured=([\d.]+)/gm)].map(x => +x[1]);
  if (bad || !meas.length) return `FAIL ${d.name}: ${bad ? bad[1] : out.slice(-600)}`;
  const win = secs - Math.floor(secs / 2), total = meas.reduce((x, y) => x + y, 0);
  const dark = [...out.matchAll(/^ {2}(silicon-smelter|phase-conveyor)@(\d+),(\d+) .* pw=([\d.]+)/gm)].filter(x => x[1] === 'silicon-smelter' && +x[4] < .99).map(x => `${x[2] - S},${x[3] - S}`);
  const ok = !dark.length && total >= d.want * win - 2 * Math.max(1, d.want / 1.5);
  return `${ok ? 'OK  ' : 'FAIL'} ${d.name}: ${(total / win).toFixed(4)}/s of ${d.want}, short ${(d.want * win - total).toFixed(0)} items in ${win}s${dark.length ? ', no power: ' + dark : ''}`;
}
const todo = process.argv.slice(2).map((f, i) => [f, i]);
await Promise.all([...Array(Number(process.env.JOBS || 4))].map(async () => {
  for (let t; (t = todo.shift());) { try { console.log(await run(...t)); } catch (e) { console.log(`FAIL ${t[0]}: ${e.message}`); } }
}));
rmSync(dir, { recursive: true, force: true });
