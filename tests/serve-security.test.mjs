import { test } from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { request } from 'node:http';
import { createServer } from 'node:net';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { deflateSync } from 'node:zlib';
import { serverBin } from './helpers/server.mjs';

const freePort = () => new Promise((resolve, reject) => {
  const s = createServer();
  s.on('error', reject);
  s.listen(0, '127.0.0.1', () => { const { port } = s.address(); s.close(() => resolve(port)); });
});

// Raw HTTP so we can send any Host and proxy headers, like Tailscale does.
function call(port, method, path, { headers = {}, body } = {}) {
  return new Promise((resolve, reject) => {
    const req = request({ host: '127.0.0.1', port, method, path, headers: { Host: `localhost:${port}`, ...headers } }, res => {
      let data = '';
      res.on('data', d => { data += d; });
      res.on('end', () => { let json = null; try { json = JSON.parse(data); } catch {} resolve({ status: res.statusCode, headers: res.headers, json }); });
    });
    req.on('error', reject);
    // Send the whole body at once so Node sets Content-Length instead of chunking.
    req.end(body);
  });
}

function schematic(name) {
  const utf = s => { const b = Buffer.from(s); const l = Buffer.alloc(2); l.writeUInt16BE(b.length); return Buffer.concat([l, b]); };
  const size = Buffer.alloc(4); size.writeInt16BE(2, 0); size.writeInt16BE(2, 2);
  const n = Buffer.alloc(4); n.writeInt32BE(0);
  const inner = Buffer.concat([size, Buffer.from([1]), utf('name'), utf(name), Buffer.from([0]), n]);
  return Buffer.concat([Buffer.from('msch'), Buffer.from([1]), deflateSync(inner)]).toString('base64');
}

async function start(t) {
  const dir = mkdtempSync(join(tmpdir(), 'wiki-serve-sec-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  writeFileSync(join(dir, 'index.html'), '<!doctype html><title>x</title>');
  writeFileSync(join(dir, '404.html'), '<!doctype html><title>missing</title>');
  const port = await freePort();
  const proc = spawn(serverBin(), [String(port), dir, '127.0.0.1', '--prod'], {
    env: { ...process.env, BLUEPRINT_LIB: join(dir, 'lib.json') }, stdio: 'ignore',
  });
  t.after(() => proc.kill());
  for (let i = 0; i < 100; i++) {
    try { await call(port, 'GET', '/'); return port; } catch { await new Promise(r => setTimeout(r, 50)); }
  }
  throw new Error('the server did not start');
}

const FUNNEL = { 'X-Forwarded-For': '203.0.113.9', 'X-Forwarded-Host': 'wiki.example', 'X-Forwarded-Proto': 'https', 'Tailscale-Funnel-Request': '?1' };
const share = (port, name, headers = FUNNEL) => call(port, 'POST', '/api/blueprints', {
  headers: { 'Content-Type': 'application/json', ...headers }, body: JSON.stringify({ str: schematic(name) }),
});

test('the local site is admin; Funnel, proxied and rebound requests are not', async t => {
  const port = await start(t);
  const session = async headers => (await call(port, 'GET', '/api/session', { headers })).json;
  assert.deepEqual(await session({}), { admin: true, login: null, local: true });
  assert.deepEqual(await session({ Host: `127.0.0.1:${port}` }), { admin: true, login: null, local: true });
  assert.equal((await session(FUNNEL)).admin, false);
  assert.equal((await session({ ...FUNNEL, 'Tailscale-User-Login': 'evil@example.com' })).admin, false);
  assert.equal((await session({ 'X-Forwarded-For': '100.64.0.2', 'X-Forwarded-Host': 'mini.ts.net' })).admin, false);
  assert.equal((await session({ Host: 'attacker.example' })).admin, false, 'DNS rebinding must not count as local');
  assert.equal((await session({ Host: `127.0.0.1:${port}`, 'X-Forwarded-Proto': 'https' })).admin, false, 'through the nginx front proxy');
  assert.deepEqual(await session({ 'X-Forwarded-For': '100.64.0.2', 'X-Forwarded-Host': 'mini.ts.net', 'Tailscale-User-Login': 'me@example.com' }),
    { admin: true, login: 'me@example.com', local: false });
});

test('scripts may compile the blueprint WebAssembly but not call eval', async t => {
  const { headers } = await call(await start(t), 'GET', '/');
  const [, sources] = headers['content-security-policy'].match(/script-src ([^;]*)/);
  assert.deepEqual(sources.split(' '), ["'self'", "'wasm-unsafe-eval'"]);
});

test('the local site can delete any blueprint; the public site only its own', async t => {
  const port = await start(t);
  const a = (await share(port, 'a')).json, b = (await share(port, 'b')).json;
  assert.ok(a.token && b.token);
  const del = (id, headers) => call(port, 'DELETE', `/api/blueprints/${id}`, { headers });
  assert.equal((await del(a.id, FUNNEL)).status, 403);
  assert.equal((await del(a.id, { ...FUNNEL, 'Tailscale-User-Login': 'evil@example.com' })).status, 403);
  assert.equal((await del(a.id, { Host: 'attacker.example' })).status, 403);
  assert.equal((await del(b.id, { ...FUNNEL, 'X-Delete-Token': b.token })).status, 200);
  assert.equal((await del(a.id, {})).status, 200, 'local delete without a token');
  assert.deepEqual((await call(port, 'GET', '/api/blueprints')).json, []);
});

test('public uploads are rate limited per client; the local site is not', async t => {
  const port = await start(t);
  let last;
  for (let i = 0; i < 31; i++) last = await share(port, `p${i}`);
  assert.equal(last.status, 429);
  assert.equal((await share(port, 'other', { ...FUNNEL, 'X-Forwarded-For': '198.51.100.7' })).status, 201);
  assert.equal((await share(port, 'local', {})).status, 201);
});

test('odd paths stay inside the site', async t => {
  const port = await start(t);
  for (const p of ['/%00', '/..%2f..%2fserve.py', '/.git/config', '/%2e%2e/%2e%2e/etc/passwd']) {
    assert.equal((await call(port, 'GET', p)).status, 404, p);
  }
});

test('owners and admins can edit schematic metadata without changing the shared link', async t => {
  const port = await start(t);
  const { id, token } = (await share(port, 'old')).json;
  const update = (headers, name = 'New 🚀', description = 'Line one\nLine two') =>
    call(port, 'PATCH', '/api/blueprints/' + id, { headers, body: JSON.stringify({ name, description }) });
  assert.equal((await update(FUNNEL)).status, 403);
  assert.equal((await update({ ...FUNNEL, 'X-Delete-Token': 'wrong' })).status, 403);
  assert.equal((await update({}, '   ')).status, 400);
  assert.equal((await update({}, 'ok', 'x'.repeat(5001))).status, 400);
  const saved = await update({ ...FUNNEL, 'X-Delete-Token': token });
  assert.equal(saved.status, 200);
  const [item] = (await call(port, 'GET', '/api/blueprints')).json;
  assert.equal(item.id, id);
  assert.equal(item.name, 'New 🚀');
  assert.equal(item.str, saved.json.str);
  assert.ok(!('tok' in saved.json));
  await import('../gen/blueprints.js');
  const sc = await globalThis.Schematic.decodeString(item.str);
  assert.equal(sc.name, item.name);
  assert.equal(sc.description, 'Line one\nLine two');
  assert.equal(sc.width, 2);
  assert.equal((await update({}, 'Admin edit', '')).status, 200);
});

test('library tags survive export and later name edits, and can be cleared', async t => {
  const port = await start(t);
  const { id, token } = (await share(port, 'Tagged')).json;
  const edit = labels => call(port, 'PATCH', '/api/blueprints/' + id, {
    headers: { ...FUNNEL, 'X-Delete-Token': token },
    body: JSON.stringify({ name: 'Tagged', description: '', labels }),
  });
  await import('../gen/blueprints.js');
  const exported = async labels => {
    const result = await edit(labels);
    assert.equal(result.status, 200);
    return (await globalThis.Schematic.decodeString(result.json.str)).labels;
  };
  assert.equal((await edit('power')).status, 400);
  assert.equal((await edit([null])).status, 400);
  assert.equal((await edit(['x'.repeat(101)])).status, 400);
  const tags = ['power', 'a,b', '🚀', '<test>'];
  assert.deepEqual(await exported([...tags, ' power ']), tags);
  assert.deepEqual(await exported(undefined), tags);
  assert.deepEqual(await exported([]), []);
});
