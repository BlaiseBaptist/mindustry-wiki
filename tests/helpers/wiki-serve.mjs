// Shared by every wiki. CANONICAL COPY: mindustry-wiki/tests/helpers/wiki-serve.mjs (scripts/sync-shared.sh).
// Builds a server crate under packages/ once per test run and starts it on a free port.
import { execFileSync, spawn } from 'node:child_process';
import { createServer } from 'node:net';
import { fileURLToPath } from 'node:url';

const ROOT = fileURLToPath(new URL('../../', import.meta.url));
const built = new Map();

/** Path to the release binary of packages/<crate>, building it first if needed. */
export function serverBin(crate = 'wiki-serve') {
  if (!built.has(crate)) {
    execFileSync('cargo', ['build', '-q', '--release', '--manifest-path', `${ROOT}packages/${crate}/Cargo.toml`], { stdio: 'inherit' });
    built.set(crate, `${ROOT}packages/${crate}/target/release/${crate}`);
  }
  return built.get(crate);
}

export const freePort = () => new Promise((resolve, reject) => {
  const s = createServer();
  s.unref();
  s.on('error', reject);
  s.listen(0, '127.0.0.1', () => { const { port } = s.address(); s.close(() => resolve(port)); });
});

/** Serve `site` on a free port until the test ends; resolves to the base URL. */
export async function serve(t, site, args = [], { crate = 'wiki-serve', env = {} } = {}) {
  const port = await freePort();
  const proc = spawn(serverBin(crate), [String(port), site, '127.0.0.1', ...args], { env: { ...process.env, ...env }, stdio: ['ignore', 'ignore', 'pipe'] });
  let err = '';
  proc.stderr.on('data', d => { err += d; });
  t.after(() => proc.kill());
  const base = `http://127.0.0.1:${port}`;
  for (let i = 0; i < 100; i++) {
    if (proc.exitCode !== null) throw new Error(`the server exited ${proc.exitCode}: ${err}`);
    try { await (await fetch(base + '/')).arrayBuffer(); return base; } catch { await new Promise(r => setTimeout(r, 50)); }
  }
  throw new Error(`the server did not start: ${err}`);
}
