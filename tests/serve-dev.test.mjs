import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync, spawn } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:net';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

function freePort() {
  return new Promise((resolve, reject) => {
    const s = createServer();
    s.unref();
    s.on('error', reject);
    s.listen(0, '127.0.0.1', () => {
      const { port } = s.address();
      s.close(() => resolve(port));
    });
  });
}

async function startServer(t, siteDir, extraArgs = []) {
  const port = await freePort();
  const lib = join(siteDir, '_lib.json');
  const proc = spawn('python3', ['serve.py', String(port), siteDir, '127.0.0.1', ...extraArgs], {
    env: { ...process.env, BLUEPRINT_LIB: lib },
    stdio: ['ignore', 'pipe', 'pipe'],
  });
  let err = '';
  proc.stderr.on('data', d => { err += d; });
  t.after(() => { if (!proc.killed) proc.kill(); });
  const base = `http://127.0.0.1:${port}`;
  for (let i = 0; i < 60; i++) {
    if (proc.exitCode !== null) throw new Error(`serve.py exited ${proc.exitCode}: ${err}`);
    try {
      const res = await fetch(`${base}/`);
      await res.arrayBuffer();
      return base;
    } catch {
      await new Promise(r => setTimeout(r, 50));
    }
  }
  throw new Error(`serve.py did not listen on ${port}: ${err}`);
}

function makeFixtureSite(t) {
  const dir = mkdtempSync(join(tmpdir(), 'wiki-serve-dev-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  mkdirSync(join(dir, 'calc'));
  mkdirSync(join(dir, 'assets'));
  const page = title => `<!doctype html><html><head><title>${title}</title><link rel="stylesheet" href="/assets/style.css?v=abc"></head><body><header class="top"><a class="brand" href="/">Mindustry Wiki</a></header></body></html>`;
  writeFileSync(join(dir, 'index.html'), page('Home'));
  writeFileSync(join(dir, 'calc', 'index.html'), page('Calc'));
  writeFileSync(join(dir, '404.html'), page('Missing'));
  writeFileSync(join(dir, 'assets', 'style.css'), ':root{--bg:#161616}\n');
  return dir;
}

test('serve.py config enables purplish dev theme off default 8747/127.0.0.1 unless overridden', () => {
  const probe = (args, env = {}) => JSON.parse(execFileSync('python3', [
    '-c',
    'import json, sys, serve; r, p, h, d = serve.parse_config(sys.argv[1:]); print(json.dumps({"port": p, "host": h, "dev": d, "root": r.name}))',
    ...args,
  ], { env: { ...process.env, WIKI_DEV: '', DEV: '', ...env }, encoding: 'utf8' }));

  assert.deepEqual(probe([]), { port: 8747, host: '127.0.0.1', dev: false, root: 'site' });
  assert.deepEqual(probe(['8757', 'build/site', '100.67.231.41']), { port: 8757, host: '100.67.231.41', dev: true, root: 'site' });
  assert.deepEqual(probe(['--dev']), { port: 8747, host: '127.0.0.1', dev: true, root: 'site' });
  assert.deepEqual(probe(['--prod', '8757', 'build/site', '100.67.231.41']), { port: 8757, host: '100.67.231.41', dev: false, root: 'site' });
  assert.deepEqual(probe([], { WIKI_DEV: '1' }), { port: 8747, host: '127.0.0.1', dev: true, root: 'site' });
});

test('serve.py injects purplish dev theme on dev HTML and skips caching', async t => {
  const site = makeFixtureSite(t);
  const base = await startServer(t, site);

  const rootRes = await fetch(`${base}/`, { headers: { 'If-Modified-Since': 'Wed, 21 Oct 2099 07:28:00 GMT' } });
  assert.equal(rootRes.status, 200);
  assert.equal(rootRes.headers.get('cache-control'), 'no-store');
  const rootHtml = await rootRes.text();
  assert.match(rootHtml, /<style id="dev-theme">.*--bg:#171124.*--accent:#ffd37f.*--accent2:#cc9eff.*content:"DEV".*<\/style><\/head>/s);

  const calcHead = await fetch(`${base}/calc/`, { method: 'HEAD' });
  assert.equal(calcHead.status, 200);
  const calcRes = await fetch(`${base}/calc/`);
  const calcBuf = Buffer.from(await calcRes.arrayBuffer());
  assert.equal(calcHead.headers.get('content-length'), String(calcBuf.length));
  assert.match(calcBuf.toString('utf8'), /<style id="dev-theme">/);

  const redir = await fetch(`${base}/calc`, { redirect: 'manual' });
  assert.equal(redir.status, 301);

  const miss = await fetch(`${base}/nope`);
  assert.equal(miss.status, 404);
  assert.match(await miss.text(), /<style id="dev-theme">/);

  const css = await fetch(`${base}/assets/style.css?v=abc`);
  assert.equal(css.status, 200);
  assert.equal(css.headers.get('cache-control'), 'no-store');
  assert.equal(await css.text(), ':root{--bg:#161616}\n');
});

test('serve.py with --prod serves untouched HTML and immutable versioned assets', async t => {
  const site = makeFixtureSite(t);
  const base = await startServer(t, site, ['--prod']);

  const rootRes = await fetch(`${base}/`);
  assert.equal(rootRes.status, 200);
  const rootHtml = await rootRes.text();
  assert.doesNotMatch(rootHtml, /dev-theme/);

  const css = await fetch(`${base}/assets/style.css?v=abc`);
  assert.equal(css.status, 200);
  assert.equal(css.headers.get('cache-control'), 'public, max-age=31536000, immutable');
});
