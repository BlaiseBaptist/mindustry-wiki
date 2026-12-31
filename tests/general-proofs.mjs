// Opt-in: the normal JS suite does not require the Bend/Lean toolchain.
//
//   node tests/general-proofs.mjs            check what has changed since it last passed
//   node tests/general-proofs.mjs --full     check everything again
//   node tests/general-proofs.mjs --joint    quick: check changed files together, see below
//   node tests/general-proofs.mjs --list     only say what would be checked
//   node tests/general-proofs.mjs model/Table.bend model/Top.bend
//
// Options: --jobs N files at once (PROOF_JOBS, 4), --memory GB for all of them
// together (PROOF_MEMORY_GB, 80 % of the machine), --timeout MINUTES for one
// file (60), --cache FOLDER (PROOF_CACHE, build/proofs).
//
// Checking a file checks all it imports again, so the shared files are checked
// a hundred times over. --joint writes files that import many others and checks
// those: Bend and its kernel then go through every definition of each of them,
// once. That is the same check of each proof, but it isn't a verdict on the file
// itself, so it is kept and counted apart, and a normal run doesn't accept it.
import { mkdirSync, readFileSync, readdirSync, realpathSync, rmSync, writeFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseArgs } from 'node:util';
import { defaultMemory, inputs, PASS, Reader, runAll, Store, toolchain } from './helpers/proofs.mjs';

const { values: opt, positionals } = parseArgs({
  allowPositionals: true,
  options: {
    full: { type: 'boolean' }, joint: { type: 'boolean' }, list: { type: 'boolean' },
    jobs: { type: 'string', default: process.env.PROOF_JOBS || '4' },
    memory: { type: 'string', default: process.env.PROOF_MEMORY_GB },
    timeout: { type: 'string', default: '60' },
    cache: { type: 'string', default: process.env.PROOF_CACHE || 'build/proofs' },
    root: { type: 'string', default: join(dirname(fileURLToPath(import.meta.url)), '..') } // for tests/proof-cache.test.mjs
  }
});
const root = realpathSync(opt.root);
process.chdir(root);
const number = (name, value) => {
  if (!(Number(value) > 0)) throw new Error(`--${name} takes a number above 0`);
  return Number(value);
};
const memory = opt.memory ? number('memory', opt.memory) * 1024 : defaultMemory();
const limits = { jobs: number('jobs', opt.jobs), memory, timeout: number('timeout', opt.timeout) * 60000 };

const under = dir => readdirSync(dir).filter(f => f.endsWith('.bend')).sort().map(f => `${dir}/${f}`);
const targets = positionals.length ? positionals.map(f => relative(root, join(root, f))) : [
  'Objective.bend', 'Search.bend', 'Probe.bend', 'Optimize.bend', 'PROOF.bend', 'Delivery.bend', 'Generate.bend',
  'Ceiling.bend', 'tests/search.bend', 'tests/delivery.bend', 'tests/generate.bend', 'tests/silicon-scores.bend',
  ...under('model'), ...under('tests/model')
];

// Spoilt proofs that Bend must reject, so that a checker that passes
// everything is noticed: file, place, what is wrong, old and new text, message.
const spoilt = [
  ['Optimize.bend', 'certify', 'wrong copy count',
    '    (x, n, pos, (placed_ok, first), runs, second,', '    (x, 1n+n, pos, (placed_ok, first), runs, second,',
    /expected : \{True\{\} == True\{\} : Bool\}\s+- observed : \{Cmp\.is_lt\(Nat\.cmp\(0n, n\)\) == True\{\} : Bool\}/],
  ['tests/delivery.bend', 'cost_one', 'unsubstantiated rejection', 'Inr{no_cost}', 'Inr{p => Unit{}}',
    /expected : Empty\s+- observed : Unit/],
  ['PROOF.bend', 'Laws.generate', 'an unoptimized seed passed off as the minimum',
    'G.minimize(~R, ~P, ~query, r, area, count, cost, seed, caps)',
    '(area, count, cost, seed, b => m => d => pb => pm => rival => Inl{{==}})',
    /expected : Cmp\.is_lt\(Nat\.cmp\(Nat\.mul\(Nat\.mul\(area, .*Nat\.mul\(Nat\.mul\(b, .*\s+- observed : True\{\}/],
  ['tests/generate.bend', 'caps', 'a false cost ceiling',
    '(1n, d => p => %Probe.identity', '(0n, d => p => %Probe.identity',
    /expected : first\(1n, Probe\.index\(d, 2n\)\)\s+- observed : first\(1n, Probe\.index\(d, 1n\)\)/],
  ['Ceiling.bend', 'bound', 'a cost ceiling that ignores copies',
    'scale(n, Nat.mul(w(x), h(x)), price, items(x), per_tile(x, legal))', 'per_tile(x, legal)',
    /expected : I\.covers\(Nat\.mul\(n, bound~items\(x\)\).*\s+- observed : I\.covers\(bound~items\(x\),/],
  ['Objective.bend', 'one_beats_two_large', 'one print of 100 tiles claimed to beat two of 40',
    'strict(100n, 1n, c, 50n, 2n, d, {==})', 'strict(100n, 1n, c, 40n, 2n, d, {==})',
    /expected : False\{\}\s+- observed : True\{\}/]
];

const store = new Store(opt.cache);
const tools = toolchain();
if (tools.note) console.log(`Nothing will be remembered: ${tools.note}.`);
const say = (mark, name, note = '') => console.log(`${mark.padEnd(6)} ${name}${note && `  ${note}`}`);
const took = r => `${Math.round(r.seconds)} s, ${(r.mb / 1024).toFixed(1)} GB`;

const reader = new Reader();
const jobs = [], passed = [], known = [], together = new Set(), failed = [];
const jointKey = key => key && createHash('sha256').update(`joint ${key}`).digest('hex');
for (const file of targets) {
  let of;
  try { of = inputs(file, tools, root, reader); } catch (e) {
    failed.push([file, `can't be read: ${e.message}`]);
    continue;
  }
  if (!opt.full && store.get(of.key, file)) known.push(file);
  else if (!opt.full && opt.joint && store.get(jointKey(of.key), file)) together.add(file);
  else jobs.push({ file, of, args: [file, '--verdict'], estimate: store.estimate(file, of.bytes) });
}

const negatives = [];
if (!positionals.length) {
  mkdirSync('build', { recursive: true });
  for (const [n, [file, location, reason, before, after, expected]] of spoilt.entries()) {
    const dir = `build/negative/${n}`;
    const name = `rejects ${reason} (${file})`;
    const source = readFileSync(file, 'utf8').replaceAll(file.startsWith('tests/') ? 'import ../' : 'import ./', 'import ../../../').replace(before, after);
    if (!source.includes(after)) { failed.push([name, 'the text to spoil is no longer there']); continue; }
    mkdirSync(dir, { recursive: true });
    writeFileSync(`${dir}/bad.bend`, source);
    const of = inputs(`${dir}/bad.bend`, tools, root);
    of.key &&= createHash('sha256').update([of.key, location, expected].join('\n')).digest('hex');
    if (!opt.full && store.get(of.key, name)) known.push(name);
    else negatives.push({ file: name, of, args: [`${dir}/bad.bend`, '--verdict'], estimate: 500, location, expected });
  }
}

// A law without a def of its name may be filled in by another file: such a file
// needs its own verdict, and so does one this script can't follow.
function needsOwn(j) {
  const text = readFileSync(join(root, j.file), 'utf8');
  const names = word => [...text.matchAll(new RegExp(`^${word}\\s+([\\w.]+)`, 'gm'))].map(m => m[1]);
  const defs = new Set(names('def'));
  return !j.of.key || j.file === 'PROOF.bend' || names('law').some(l => !defs.has(l));
}

// Files that import many of the jobs', so that shared imports are checked once
// in each. Only files that nothing else here imports need to be named.
function jointly() {
  const left = new Map(jobs.map(j => [j, new Set(j.of.files)]));
  const alone = jobs.filter(needsOwn);
  const rest = jobs.filter(j => !alone.includes(j));
  const imported = new Set(rest.flatMap(j => j.of.files.slice().filter(f => f !== join(root, j.file))));
  const roots = rest.filter(j => !imported.has(join(root, j.file))).sort((a, b) => b.of.bytes - a.of.bytes);
  const size = f => reader.file(f).size;
  const all = new Set(roots.flatMap(r => r.of.files));
  // No group may need more than the memory limit; a file that does alone gets a group to itself.
  let room = 1e6;
  while (store.estimate('', room + 1e5) <= memory) room += 1e5;
  const cap = Math.min(room, Math.max(roots[0]?.of.bytes || 0, [...all].reduce((n, f) => n + size(f), 0) / limits.jobs) * 1.15);
  const groups = [];
  for (const r of roots) {
    const cost = g => [...left.get(r)].reduce((n, f) => n + (g.files.has(f) ? 0 : size(f)), 0);
    const fits = groups.map(g => [cost(g), g]).filter(([c, g]) => g.bytes + c <= cap).sort((a, b) => a[0] - b[0])[0];
    let group = fits?.[1];
    // Better a new group than one that shares little, as long as there are places.
    if (!group || (fits[0] > r.of.bytes / 2 && groups.length < limits.jobs)) groups.push(group = { files: new Set(), bytes: 0, roots: [] });
    group.bytes += cost(group);
    left.get(r).forEach(f => group.files.add(f));
    group.roots.push(r);
  }
  return [...alone, ...groups.map(g => runOf(g.roots))];
}

let made = 0;
function runOf(roots) {
  const files = new Set(roots.flatMap(r => r.of.files));
  const file = `build/joint/joint${made++}.bend`;
  mkdirSync(dirname(file), { recursive: true });
  writeFileSync(file, ['import Base', ...roots.map((r, i) => `import ../../${r.file} as J${i}`), '',
    'def all_checked() -> Nat:', '  0n', ''].join('\n'));
  const of = inputs(file, tools, root);
  return { file, roots, of, covers: jobs.filter(j => files.has(join(root, j.file)) && !needsOwn(j)),
    args: [file, '--verdict'], estimate: store.estimate('', of.bytes) };
}

const plan = [...negatives, ...(opt.joint ? jointly() : jobs)];
// Small first: a mistake in a shared file shows early, and what rests on it needn't run.
plan.sort((a, b) => a.of.bytes - b.of.bytes);
console.log(`${targets.length} files: ${known.length} passes on record are still good, ${jobs.length} to check` +
  `${opt.joint ? ` in ${plan.length - negatives.length} runs` : ''}, ${limits.jobs} at once within ${(memory / 1024).toFixed(1)} GB.`);
if (opt.list) {
  for (const j of plan) say('CHECK', j.file, j.covers ? `with ${j.covers.length} files` : '');
  rmSync('build/negative', { recursive: true, force: true });
  process.exit(failed.length ? 1 : 0);
}

const wrong = new Set();
const began = Date.now();
const settle = (job, result) => {
  let after = null;
  try { after = inputs(job.args[0], tools, root); } catch { /* a file is gone */ }
  if (after?.stamp !== job.of.stamp) {
    failed.push([job.file, 'a file changed while it was checked; run it again']);
    return say('AGAIN', job.file, took(result));
  }
  if (!job.covers && result.kind !== 'memory' && result.kind !== 'killed') store.cost(job.file, result.seconds, result.mb, job.of.bytes);
  const entry = { file: job.file, verdict: PASS, date: new Date().toISOString(), seconds: Math.round(result.seconds), mb: Math.round(result.mb) };
  if (job.expected) {
    if (result.kind === 'fail' && result.text.includes(`Location: ${job.location}`) && job.expected.test(result.text)) {
      if (job.of.key) store.put({ ...entry, key: job.of.key });
      passed.push(job.file);
      return say('ok', job.file, took(result));
    }
    failed.push([job.file, `not rejected as it should be:\n${result.text}`]);
    return say('FAIL', job.file, took(result));
  }
  if (result.kind === 'pass') {
    if (job.covers) {
      for (const j of job.covers) if (j.of.key) store.put({ ...entry, file: j.file, key: jointKey(j.of.key), run: job.of.files.map(f => relative(root, f)) });
      job.covers.forEach(j => together.add(j.file));
      return say('ok', job.file, `${job.covers.length} files, ${took(result)}`);
    }
    if (job.of.key) store.put({ ...entry, key: job.of.key });
    passed.push(job.file);
    return say('ok', job.file, took(result));
  }
  // One wrong file in a group: name it, and check the others without it.
  const at = job.covers && result.kind === 'fail' && [...result.text.matchAll(/--> (.+\.bend):\d+/g)].map(m => resolve(root, m[1])).find(f => job.of.files.includes(f) && f !== resolve(root, job.file));
  if (at) {
    if (!wrong.has(at)) failed.push([relative(root, at), result.text]);
    wrong.add(at);
    say('FAIL', relative(root, at), `in ${job.file}, ${took(result)}`);
    return without(job);
  }
  if (job.roots?.length > 1) {
    // Too much for one run, or no word on which file is wrong: two halves, each with files that share most.
    say('SPLIT', job.file, took(result));
    const half = Math.ceil(job.roots.length / 2);
    return [job.roots.slice(0, half), job.roots.slice(half)].map(runOf);
  }
  const why = { time: `stopped after ${opt.timeout} minutes`, memory: `took more than ${(memory / 1024).toFixed(1)} GB alone`,
    killed: 'was killed', broken: 'gave no verdict' }[result.kind];
  if (result.kind === 'fail' && !job.covers) wrong.add(join(root, job.file));
  failed.push([job.covers ? `${job.file} (${job.covers.length} files together)` : job.file, [why, result.text].filter(Boolean).join('\n')]);
  say('FAIL', job.file, `${why || ''} ${took(result)}`);
};
// What imports a file that Bend rejected can't pass: its verdict covers the import.
const blocked = job => !job.expected && job.of.files.find(f => wrong.has(f));
const skipped = (job, by) => {
  if (failed.some(([f]) => f === job.file)) return;
  failed.push([job.file, `not checked: it imports ${relative(root, by)}, which failed`]);
  say('SKIP', job.file);
};
// A group without the files that import a wrong one.
function without(job) {
  const good = job.covers.filter(j => !blocked(j) && !together.has(j.file));
  for (const j of job.covers) if (blocked(j)) skipped(j, blocked(j));
  const under = new Set(good.flatMap(j => j.of.files.filter(f => f !== join(root, j.file))));
  const roots = good.filter(j => !under.has(join(root, j.file)));
  return roots.length ? [runOf(roots)] : [];
}
await runAll(plan, { ...limits, bend: tools.bend, done: settle, skip: job => {
  const by = blocked(job);
  if (by && job.covers) return without(job);
  if (by) skipped(job, by);
  return Boolean(by);
} });
rmSync('build/negative', { recursive: true, force: true });

console.log(`\n${passed.length} passed now, ${known.length} passed before and unchanged` +
  `${opt.joint ? `, ${together.size} only together with others` : ''}, ${failed.length} failed; ${Math.round((Date.now() - began) / 1000)} s.`);
const open = jobs.filter(j => !passed.includes(j.file) && !together.has(j.file)).map(j => j.file);
if (open.length) console.log(`Not passed: ${open.join(', ')}`);
if (failed.length) {
  console.log('\nFAILED');
  for (const [file, why] of failed) console.log(`\n- ${file}\n${why.split('\n').slice(0, 25).map(l => `    ${l.slice(0, 400)}`).join('\n')}`);
}
process.exitCode = failed.length ? 1 : 0;
