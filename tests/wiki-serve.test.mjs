// Shared by every wiki. CANONICAL COPY: mindustry-wiki/tests/wiki-serve.test.mjs (scripts/sync-shared.sh).
// The static server in packages/wiki-serve, with this wiki's hosting/serve.conf and dev theme.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { request } from 'node:http';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { serve, serverBin } from './helpers/wiki-serve.mjs';

const PORT = Number(readFileSync(new URL('../hosting/serve.conf', import.meta.url), 'utf8').match(/^\s*port\s*=\s*(\d+)/m)[1]);

function site(t) {
  const dir = mkdtempSync(join(tmpdir(), 'wiki-serve-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const root = join(dir, 'site');
  for (const d of ['calc', 'assets', 'icons', '.hidden', 'empty']) mkdirSync(join(root, d), { recursive: true });
  const page = title => `<!doctype html><html><head><title>${title}</title></head><body><header class="top"><a class="brand" href="/">Wiki</a></header></body></html>`;
  writeFileSync(join(root, 'index.html'), page('Home'));
  writeFileSync(join(root, 'calc', 'index.html'), page('Calc'));
  writeFileSync(join(root, '404.html'), page('Missing'));
  writeFileSync(join(root, 'assets', 'app.js'), 'let x = 1;\n');
  writeFileSync(join(root, 'assets', 'p.wasm'), 'w');
  writeFileSync(join(root, 'icons', 'a.svg'), '<svg/>');
  writeFileSync(join(root, '.hidden', 'x.txt'), 'secret');
  writeFileSync(join(dir, 'outside.txt'), 'secret');
  symlinkSync(join(dir, 'outside.txt'), join(root, 'escape.txt'));
  return root;
}

// Raw HTTP, so paths reach the server exactly as written.
const raw = (base, method, path, body) => new Promise((resolve, reject) => {
  const { port } = new URL(base);
  const req = request({ host: '127.0.0.1', port, method, path }, res => {
    let data = '';
    res.on('data', d => { data += d; });
    res.on('end', () => resolve({ status: res.statusCode, headers: res.headers, body: data }));
  });
  req.on('error', reject);
  req.end(body);
});

test('config: dev mode off the default port or host unless overridden', () => {
  const probe = (args, env = {}) => {
    const c = JSON.parse(execFileSync(serverBin(), [...args, '--print-config'], { env: { ...process.env, WIKI_DEV: '', DEV: '', BIND_HOST: '', ...env }, encoding: 'utf8' }));
    return { ...c, root: c.root.split('/').slice(-2).join('/') };
  };
  assert.deepEqual(probe([], { BIND_HOST: '127.0.0.1' }), { port: PORT, host: '127.0.0.1', dev: false, root: 'build/site' });
  assert.equal(probe([String(PORT + 1000)]).dev, true);
  assert.equal(probe([String(PORT), 'build/site', '100.64.0.1']).dev, true);
  assert.equal(probe(['--dev'], { BIND_HOST: '127.0.0.1' }).dev, true);
  assert.equal(probe(['--prod', String(PORT + 1000)]).dev, false);
  assert.equal(probe([], { WIKI_DEV: '1', BIND_HOST: '127.0.0.1' }).dev, true);
  assert.equal(probe([String(PORT + 1000)], { WIKI_DEV: 'off' }).dev, false);
});

test('--dev themes every page and the 404, and caches nothing', async t => {
  const base = await serve(t, site(t), ['--dev']);
  const home = await fetch(base + '/');
  assert.equal(home.headers.get('cache-control'), 'no-store');
  assert.match(await home.text(), /<style id="dev-theme">.*--accent:#[0-9a-f]{6}.*content:"DEV".*<\/style><\/head>/s);
  const head = await fetch(base + '/calc/', { method: 'HEAD' });
  const full = Buffer.from(await (await fetch(base + '/calc/')).arrayBuffer());
  assert.equal(head.headers.get('content-length'), String(full.length));
  assert.match(full.toString(), /dev-theme/);
  const nf = await fetch(base + '/nope/');
  assert.equal(nf.status, 404);
  assert.match(await nf.text(), /dev-theme/);
  assert.equal((await fetch(base + '/assets/app.js?v=1')).headers.get('cache-control'), 'no-store');
});

test('--prod serves files untouched, with types and cache rules', async t => {
  const base = await serve(t, site(t), ['--prod']);
  const home = await fetch(base + '/');
  assert.doesNotMatch(await home.text(), /dev-theme/);
  assert.equal(home.headers.get('cache-control'), 'no-cache');
  assert.equal(home.headers.get('x-frame-options'), 'DENY');
  assert.match(home.headers.get('content-security-policy'), /default-src 'self'/);
  const js = await fetch(base + '/assets/app.js?v=abc');
  assert.equal(js.headers.get('content-type'), 'text/javascript');
  assert.equal(js.headers.get('cache-control'), 'public, max-age=31536000, immutable');
  assert.equal(await js.text(), 'let x = 1;\n');
  assert.equal((await fetch(base + '/assets/p.wasm')).headers.get('content-type'), 'application/wasm');
  const svg = await fetch(base + '/icons/a.svg');
  assert.equal(svg.headers.get('content-type'), 'image/svg+xml');
  assert.equal(svg.headers.get('cache-control'), 'public, max-age=3600');
  const again = await fetch(base + '/icons/a.svg', { headers: { 'If-Modified-Since': svg.headers.get('last-modified') } });
  assert.equal(again.status, 304);
  const redir = await fetch(base + '/calc?x=1', { redirect: 'manual' });
  assert.equal(redir.status, 301);
  assert.equal(redir.headers.get('location'), '/calc/?x=1');
});

test('only GET and HEAD; nothing outside the site, no dotfiles, no listings', async t => {
  const base = await serve(t, site(t), ['--prod']);
  for (const m of ['POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS']) {
    const r = await raw(base, m, '/', '');
    assert.equal(r.status, 405, m);
    assert.equal(r.headers.allow, 'GET, HEAD');
  }
  for (const p of ['/%00', '/..%2f..%2foutside.txt', '/../outside.txt', '/%2e%2e/%2e%2e/etc/passwd', '/.hidden/x.txt', '/%2ehidden/x.txt', '/escape.txt', '/empty/', '/index.html/']) {
    const r = await raw(base, 'GET', p);
    assert.equal(r.status, 404, p);
    assert.match(r.body, /Missing/, p);
  }
});
