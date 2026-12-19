// The map library API (packages/mindustry-serve /api/maps) with a stand-in for the game's map importer, plus the page gen.mjs writes.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync, spawn } from 'node:child_process';
import { chmodSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { request } from 'node:http';
import { createServer } from 'node:net';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import vm from 'node:vm';
import { deflateSync } from 'node:zlib';
import { serverBin } from './helpers/server.mjs';

const freePort = () => new Promise((resolve, reject) => {
  const s = createServer();
  s.on('error', reject);
  s.listen(0, '127.0.0.1', () => { const { port } = s.address(); s.close(() => resolve(port)); });
});

function call(port, method, path, { headers = {}, body } = {}) {
  return new Promise((resolve, reject) => {
    const req = request({ host: '127.0.0.1', port, method, path, headers: { Host: `localhost:${port}`, ...headers } }, res => {
      const chunks = [];
      res.on('data', d => chunks.push(d));
      res.on('end', () => {
        const buf = Buffer.concat(chunks);
        let json = null; try { json = JSON.parse(buf); } catch {}
        resolve({ status: res.statusCode, json, buf, headers: res.headers });
      });
    });
    req.on('error', reject);
    req.end(body);
  });
}

// Stands in for dumper/MapImport: fails on "broken" maps, otherwise writes the files the real one does.
const IMPORTER = `#!/usr/bin/env node
const fs = require('fs'), zlib = require('zlib');
const [src, out, base] = process.argv.slice(2);
const raw = zlib.inflateSync(fs.readFileSync(src));
if (raw.includes('broken')) { console.error('map import failed: java.io.IOException: Error reading region'); process.exit(2); }
const info = { name: raw.subarray(4).toString(), author: 'someone', description: '', w: 2, h: 1, planet: 'erekir',
  waves: true, attack: false, pvp: false, groundSpawns: 1, flyerSpawns: 0,
  ores: { beryllium: 1 }, wallOres: {}, liquids: {}, extra: 'dropped' };
fs.writeFileSync(\`\${out}/\${base}.info.json\`, JSON.stringify(info));
fs.writeFileSync(\`\${out}/\${base}.json\`, JSON.stringify({ w: 2, h: 1, player: 'sharded', kinds: [], cores: [], spawns: [] }));
fs.writeFileSync(\`\${out}/\${base}.tiles\`, zlib.deflateSync(Buffer.alloc(4)));
fs.writeFileSync(\`\${out}/\${base}.png\`, 'PNG');
`;

const msav = name => deflateSync(Buffer.from('MSAV' + name));
const FUNNEL = { 'X-Forwarded-For': '203.0.113.9', 'X-Forwarded-Host': 'wiki.example', 'X-Forwarded-Proto': 'https', 'Tailscale-Funnel-Request': '?1' };

async function start(t) {
  const dir = mkdtempSync(join(tmpdir(), 'wiki-maplib-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  writeFileSync(join(dir, 'index.html'), '<!doctype html><title>x</title>');
  writeFileSync(join(dir, 'importer'), IMPORTER);
  chmodSync(join(dir, 'importer'), 0o755);
  const port = await freePort();
  const proc = spawn(serverBin(), [String(port), dir, '127.0.0.1', '--prod'], {
    env: { ...process.env, MAP_LIB: join(dir, 'maps'), MAP_IMPORTER: join(dir, 'importer'), BLUEPRINT_LIB: join(dir, 'lib.json') }, stdio: 'ignore',
  });
  t.after(() => proc.kill());
  for (let i = 0; i < 100; i++) {
    try { await call(port, 'GET', '/'); return { port, dir }; } catch { await new Promise(r => setTimeout(r, 50)); }
  }
  throw new Error('the server did not start');
}

const upload = (port, body, headers = FUNNEL) => call(port, 'POST', '/api/maps', { headers: { 'Content-Type': 'application/octet-stream', ...headers }, body });

test('uploaded maps are imported, listed, served and deduplicated', async t => {
  const { port, dir } = await start(t);
  const up = await upload(port, msav('Rocky'));
  assert.equal(up.status, 201);
  assert.match(up.json.id, /^[0-9a-f]{12}$/);
  assert.ok(up.json.token);

  const list = await call(port, 'GET', '/api/maps');
  assert.equal(list.json.length, 1);
  const [m] = list.json;
  assert.equal(m.name, 'Rocky');
  assert.equal(m.planet, 'erekir');
  assert.deepEqual(m.ores, { beryllium: 1 });
  assert.equal(m.extra, undefined, 'only known fields are kept');
  assert.equal(m.tok, undefined);
  assert.equal(m.sha, undefined);
  assert.equal((await call(port, 'GET', `/api/maps/${m.id}`)).json.name, 'Rocky');

  const png = await call(port, 'GET', `/api/maps/${m.id}/map.png`);
  assert.equal(png.headers['content-type'], 'image/png');
  assert.equal(png.buf.toString(), 'PNG');
  const file = await call(port, 'GET', `/api/maps/${m.id}/map.msav`);
  assert.deepEqual(file.buf, msav('Rocky'));
  assert.equal(file.headers['content-disposition'], 'attachment; filename="Rocky.msav"');
  assert.equal((await call(port, 'GET', `/api/maps/${m.id}/map.tiles`)).status, 200);
  assert.ok(existsSync(join(dir, 'maps', m.id, 'map.json')));

  const again = await upload(port, msav('Rocky'));
  assert.deepEqual(again.json, { id: m.id, dup: true });
  assert.equal((await call(port, 'GET', '/api/maps')).json.length, 1);
});

test('the map library rejects files that are not maps and maps the game cannot load', async t => {
  const { port } = await start(t);
  assert.equal((await upload(port, Buffer.from('not a map'))).status, 400);
  assert.equal((await upload(port, deflateSync(Buffer.from('MSCH xx')))).status, 400);
  const broken = await upload(port, msav('broken'));
  assert.equal(broken.status, 400);
  assert.match(broken.json.error, /Error reading region/);
  assert.equal((await call(port, 'GET', '/api/maps')).json.length, 0);
});

test('only map ids and known file names are served', async t => {
  const { port } = await start(t);
  const { json: { id } } = await upload(port, msav('Paths'));
  for (const p of [`/api/maps/${id}/info.json`, `/api/maps/${id}/../index.json`, '/api/maps/..%2Findex.json', `/api/maps/${id.toUpperCase()}`, '/api/maps/000000000000', '/api/maps/index.json']) {
    assert.equal((await call(port, 'GET', p)).status, 404, p);
  }
});

test('only the uploader or an admin can remove a map', async t => {
  const { port, dir } = await start(t);
  const a = await upload(port, msav('Mine'));
  const b = await upload(port, msav('Theirs'));
  const del = (id, headers) => call(port, 'DELETE', `/api/maps/${id}`, { headers });
  assert.equal((await del(a.json.id, FUNNEL)).status, 403);
  assert.equal((await del(a.json.id, { ...FUNNEL, 'X-Delete-Token': b.json.token })).status, 403);
  assert.equal((await del(a.json.id, { ...FUNNEL, 'X-Delete-Token': a.json.token })).status, 200);
  assert.ok(!existsSync(join(dir, 'maps', a.json.id)));
  assert.equal((await del(b.json.id, {})).status, 200, 'the local site is admin');
  assert.equal((await call(port, 'GET', '/api/maps')).json.length, 0);
});

test('the map library page loads the viewer, planner and the block table for raw uploads', t => {
  const dir = mkdtempSync(join(tmpdir(), 'wiki-maplib-gen-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const DATA = join(dir, 'data.json'), OUT = join(dir, 'site'), SECTORS = join(dir, 'scan', 'sectors.json');
  const block = (name, localizedName, $class, fields = {}) => ({ name, localizedName, classChain: [$class, 'Block'], fields: { $class, ...fields }, stats: [], hasIcon: true });
  writeFileSync(DATA, JSON.stringify({
    tech: [], logic: { statements: [], categories: [], sensors: [], ops: [] },
    content: {
      block: [block('stone', 'Stone', 'Floor'), block('ore-copper', 'Copper Ore', 'OreBlock', { itemDrop: { name: 'copper' } }), block('stone-wall', 'Stone Wall', 'StaticWall')],
      item: [{ name: 'copper', localizedName: 'Copper', fields: { hardness: 1 }, stats: [] }], liquid: [], unit: [], planet: [], sector: [], status: [], weather: []
    }
  }));
  mkdirSync(join(dir, 'scan'), { recursive: true });
  writeFileSync(SECTORS, '{}');
  execFileSync(process.execPath, ['gen/gen.mjs'], { env: { ...process.env, DATA, SECTORS, OUT, GUIDES: join(dir, 'none') } });
  const page = readFileSync(join(OUT, 'map-library/index.html'), 'utf8');
  for (const f of ['drills.js', 'mapkinds.js', 'map.js', 'maplib.js']) assert.match(page, new RegExp(`<script src="/assets/${f.replace('.', '\\.')}\\?v=`));
  assert.match(page, /data-blocks="\/maps\/blocks\.json"/);
  assert.match(page, /href="\/map-library\/">Maps</);

  // The browser enriches an uploaded map with the published table, the same way sector maps are built.
  const env = JSON.parse(readFileSync(join(OUT, 'maps/blocks.json'), 'utf8'));
  const m = { exports: {} };
  vm.runInNewContext(readFileSync('gen/mapkinds.js', 'utf8'), { module: m });
  const meta = m.exports.enrich({ w: 2, h: 1, player: 'sharded', kinds: [['stone', 'ore-copper', 'air', '', 1], ['stone', 'air', 'stone-wall', '', 2]], cores: [], spawns: [] }, env);
  assert.deepEqual(JSON.parse(JSON.stringify(meta.kinds)), [['stone', 'ore-copper', 'air', '', 1, 'item:copper', 'copper', 1], ['stone', 'air', 'stone-wall', '', 2, '', '', 0]]);
  assert.equal(meta.names['ore-copper'], 'Copper ore');
});
