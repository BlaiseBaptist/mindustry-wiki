// Checks Bend files with `bend FILE --verdict`, and remembers which passed.
//
// A pass is stored under a key made from everything the verdict depends on: the
// text and place of the file, of all it imports, and the programs that check
// it. Any change gives another key, so an old pass can't be used for it. What
// this module can't follow (a package from the hub, a foreign body) gets no key
// and is checked every time.
import { spawn, execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, realpathSync, renameSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { homedir, tmpdir, totalmem } from 'node:os';
import { basename, delimiter, dirname, join, relative, resolve } from 'node:path';

export const PASS = 'ALL PROOFS CHECK';
const FORMAT = 'proofs 1';
const clear = tmp => rmSync(tmp, { recursive: true, force: true, maxRetries: 3 });
const sha = data => createHash('sha256').update(data).digest('hex');

// The imports of a Bend text, read the way bend reads them: lines from the top,
// up to the first that is neither blank, a comment nor an import.
// `odd` tells of a line this module can't follow.
export function importsOf(text) {
  const paths = [];
  let odd = null;
  for (const raw of text.split('\n')) {
    const line = raw.trim();
    if (line === '' || line.startsWith('#')) continue;
    if (!/^import(\s|$)/.test(line)) break;
    const m = /^import\s+(\S+)(?:\s+as\s+([A-Za-z_]\w*))?\s*(?:#.*)?$/.exec(line);
    if (m && m[2] === undefined && m[1] === 'Base') continue;
    if (m && m[2] !== undefined && /^\.\.?\/[^@]*\.bend$/.test(m[1])) paths.push(m[1]);
    else odd ??= line;
  }
  if (/\bimport\s*"/.test(text)) odd ??= 'a foreign body';
  return { paths, odd };
}

// Files are read once per Reader. `stamp` changes when a file is written, even
// if its old text is put back.
export class Reader {
  #files = new Map();
  file(path) {
    const real = realpathSync(path);
    let got = this.#files.get(real);
    if (!got) {
      const s = statSync(real, { bigint: true });
      const bytes = readFileSync(real);
      got = {
        real, hash: sha(bytes), size: bytes.length, stamp: `${s.dev} ${s.ino} ${s.size} ${s.mtimeNs} ${s.ctimeNs}`,
        ...importsOf(bytes.toString('utf8'))
      };
      this.#files.set(real, got);
    }
    return got;
  }
  // The file and all it imports, by real path. Throws if one is missing.
  closure(path) {
    const all = new Map();
    const todo = [path];
    while (todo.length) {
      const f = this.file(todo.pop());
      if (all.has(f.real)) continue;
      all.set(f.real, f);
      for (const p of f.paths) todo.push(resolve(dirname(f.real), p));
    }
    return all;
  }
}

// What a verdict of `path` depends on. key is null if that can't be told.
export function inputs(path, tools, root, reader = new Reader()) {
  const top = realpathSync(path);
  const all = [...reader.closure(top).values()].sort((a, b) => (a.real < b.real ? -1 : 1));
  const odd = all.find(f => f.odd);
  // bend refuses a PROOF.bend beside a LAWS.bend it doesn't import.
  const laws = basename(top) === 'PROOF.bend' && existsSync(join(dirname(top), 'LAWS.bend'));
  const lines = [FORMAT, tools.key, relative(realpathSync(root), top), `laws ${laws}`,
    ...all.map(f => `${f.hash} ${relative(dirname(top), f.real)}`)];
  return {
    key: tools.key === null || odd ? null : sha(lines.join('\n')),
    odd: odd ? `${relative(root, odd.real)}: ${odd.odd}` : null,
    stamp: sha(all.map(f => `${f.real} ${f.stamp}`).join('\n')),
    bytes: all.reduce((n, f) => n + f.size, 0),
    files: all.map(f => f.real)
  };
}

const which = name => (name.includes('/') ? [resolve(name)] : (process.env.PATH || '').split(delimiter).map(d => join(d, name)))
  .find(p => existsSync(p));

// The programs that check, by content: bend, its Base and the source of its
// kernel, and the built kernel. key is null if one can't be found, and then
// nothing is remembered. A tiny proof is checked first, so that bend builds its
// kernel now and not in several jobs at once.
export function toolchain(bend = process.env.BEND || 'bend') {
  const found = which(bend);
  if (!found) throw new Error(`no ${bend} found; set BEND or PATH`);
  const program = realpathSync(found);
  const tmp = mkdtempSync(join(tmpdir(), 'proofs-'));
  try {
    writeFileSync(join(tmp, 'warm.bend'), 'import Base\n\ndef one() -> {1n == 1n : Nat}:\n  {==}\n');
    const got = execFileSync(found, [join(tmp, 'warm.bend'), '--verdict'], { encoding: 'utf8', stdio: 'pipe' }).trim();
    if (got !== PASS) throw new Error(`${found} gave no verdict on a tiny proof: ${got}`);
  } finally {
    clear(tmp);
  }
  const lib = join(dirname(program), '..', 'bend2');
  const base = join(lib, 'base.bend');
  const source = join(lib, 'bendtt.lean');
  if (!existsSync(base) || !existsSync(source)) return { bend: found, key: null, note: `${program} has no ../bend2 beside it` };
  const version = execFileSync(found, ['version'], { encoding: 'utf8' }).trim();
  let kernel = process.env.BENDTT;
  if (!kernel) {
    // As bend names it: by the Lean version in the program and the source.
    const lean = /LEAN_VERSION = "([^"]+)"/.exec(readFileSync(program, 'latin1'))?.[1];
    if (!lean) return { bend: found, key: null, note: `${program} names no Lean version` };
    const name = createHash('sha256').update(lean).update('\0').update(readFileSync(source, 'utf8')).digest('hex').slice(0, 16);
    kernel = join(homedir(), '.bend', 'bendtt', name, 'bendtt');
  }
  if (!existsSync(kernel)) return { bend: found, key: null, note: `no built kernel at ${kernel}` };
  const parts = [version, ...[program, base, source, kernel].map(p => sha(readFileSync(p)))];
  return { bend: found, key: sha(parts.join('\n')), version, note: null };
}

// The store: one small file per pass, and what each file took last time.
export class Store {
  constructor(dir) {
    this.dir = dir;
    mkdirSync(dir, { recursive: true });
    this.costs = this.#read('costs.json') || {};
  }
  #read(name) {
    try { return JSON.parse(readFileSync(join(this.dir, name), 'utf8')); } catch { return null; }
  }
  #write(name, value) {
    const tmp = join(this.dir, `${name}.${process.pid}.tmp`);
    writeFileSync(tmp, JSON.stringify(value) + '\n');
    renameSync(tmp, join(this.dir, name));
  }
  get(key, file) {
    const got = key && this.#read(`${key}.json`);
    return got && got.key === key && got.file === file && got.verdict === PASS ? got : null;
  }
  put(entry) { this.#write(`${entry.key}.json`, entry); }
  cost(file, seconds, mb, bytes) {
    this.costs[file] = { seconds: Math.round(seconds), mb: Math.round(mb), bytes };
    this.#write('costs.json', this.costs);
  }
  // Memory a file will take, in MB. Unknown files: 2.5 GB for the first 4 MB of
  // source, as measured, and rising a little faster than the source.
  estimate(file, bytes) {
    const old = this.costs[file];
    const mb = old ? old.mb * Math.max(1, bytes / old.bytes) : 300 + 600 * (bytes / 1e6) ** 1.15;
    return Math.ceil(mb * 1.1);
  }
}

export const defaultMemory = () => {
  let mb = totalmem() / 2 ** 20;
  for (const f of ['/sys/fs/cgroup/memory.max', '/sys/fs/cgroup/memory/memory.limit_in_bytes']) {
    try { mb = Math.min(mb, Number(readFileSync(f, 'utf8')) / 2 ** 20 || mb); } catch { /* not there */ }
  }
  return Math.floor(mb * 0.8);
};

// Resident memory of each job's process tree, in MB.
function treeMemory(pids) {
  const kids = new Map(), rss = new Map();
  let text;
  try { text = execFileSync('ps', ['-axo', 'pid=,ppid=,rss='], { encoding: 'utf8', maxBuffer: 1 << 26 }); } catch { return new Map(); }
  for (const line of text.trim().split('\n')) {
    const [pid, parent, kb] = line.trim().split(/\s+/).map(Number);
    rss.set(pid, kb / 1024);
    if (!kids.has(parent)) kids.set(parent, []);
    kids.get(parent).push(pid);
  }
  const sum = pid => (rss.get(pid) || 0) + (kids.get(pid) || []).reduce((n, k) => n + sum(k), 0);
  return new Map(pids.map(p => [p, sum(p)]));
}

// Every job gets a folder for its temporary files: bend leaves large ones behind when it is stopped.
const live = new Map();
const stop = child => { try { process.kill(-child.pid, 'SIGKILL'); } catch { /* gone */ } };
process.on('exit', () => live.forEach((tmp, child) => { stop(child); clear(tmp); }));
for (const [name, code] of [['SIGINT', 130], ['SIGTERM', 143], ['SIGHUP', 129]]) process.on(name, () => process.exit(code));

// Runs jobs side by side. A job is { args, estimate }; the
// next one starts when a place is free and its estimated memory fits below
// `memory` MB (or nothing else runs). If the measured memory passes the limit,
// the youngest job is stopped and tried again later, alone if need be. A job
// `skip` may refuse a job just before it starts. A job that
// passes the limit alone fails with "too much memory".
export async function runAll(jobs, { jobs: places = 4, memory = defaultMemory(), timeout = 3600000, cwd = '.', bend = 'bend', done, skip = () => false }) {
  const waiting = [...jobs];
  const running = new Map();
  let wake;
  const start = job => {
    const began = Date.now();
    const tmp = mkdtempSync(join(tmpdir(), 'proofs-'));
    const child = spawn(bend, job.args, { cwd, detached: true, stdio: ['ignore', 'pipe', 'pipe'], env: { ...process.env, TMPDIR: tmp } });
    live.set(child, tmp);
    const run = { child, job, began, peak: 0, why: null };
    let out = '', err = '';
    child.stdout.on('data', d => { out += d; });
    child.stderr.on('data', d => { err += d; });
    run.timer = setTimeout(() => { run.why = 'time'; stop(child); }, timeout);
    const end = (code, signal, error) => {
      if (!running.delete(child)) return;
      clearTimeout(run.timer);
      stop(child); // if only bend was killed, its kernel is still running
      live.delete(child);
      clear(tmp);
      const seconds = (Date.now() - began) / 1000;
      if (run.why === 'retry') {
        job.estimate = Math.max(job.estimate, run.peak * 1.3);
        job.tries = (job.tries || 0) + 1;
        if (job.tries >= 2) job.estimate = memory; // alone
        waiting.push(job);
      } else {
        const text = (out + err).trim();
        const kind = run.why || (error ? 'broken' : signal || code === null ? 'killed'
          : code === 0 && out.trim() === PASS ? 'pass' : text.includes('SOME PROOFS FAIL') || /^Error: /m.test(text) ? 'fail' : 'broken');
        waiting.push(...(done(job, { kind, text: error ? String(error) : text, out: out.trim(), code, seconds, mb: run.peak }) || []));
      }
      wake();
    };
    child.on('error', e => end(null, null, e));
    child.on('close', (code, signal) => end(code, signal));
    running.set(child, run);
  };
  const watch = setInterval(() => {
    const now = treeMemory([...running.keys()].map(c => c.pid));
    let sum = 0;
    for (const run of running.values()) {
      const mb = now.get(run.child.pid) || 0;
      run.peak = Math.max(run.peak, mb);
      sum += mb;
    }
    if (sum <= memory) return;
    const youngest = [...running.values()].filter(r => !r.why).at(-1);
    if (!youngest) return;
    youngest.why = running.size > 1 ? 'retry' : 'memory';
    stop(youngest.child);
  }, 500);
  try {
    while (waiting.length || running.size) {
      const used = [...running.values()].reduce((n, r) => n + Math.max(r.job.estimate, r.peak), 0);
      const at = running.size >= places ? -1
        : running.size === 0 ? 0 : waiting.findIndex(j => used + j.estimate <= memory);
      if (at >= 0 && waiting.length) {
        const [job] = waiting.splice(at, 1);
        const other = skip(job); // true: leave it out; a list: these instead
        if (Array.isArray(other)) waiting.push(...other);
        else if (!other) start(job);
        continue;
      }
      await new Promise(r => { wake = r; });
    }
  } finally {
    clearInterval(watch);
  }
}
