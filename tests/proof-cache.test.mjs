// Does tests/general-proofs.mjs ever pass a file that wasn't checked? Spoils
// copies of small proofs in every way we could think of.
//
// Uses a stand-in for bend that rejects a file if WRONG stands in it or in an
// import. With PROOFS_REAL=1 it uses the real bend (BEND or PATH), and spoils
// real proofs: node --test tests/proof-cache.test.mjs
import assert from 'node:assert/strict';
import { spawn, spawnSync } from 'node:child_process';
import { appendFileSync, chmodSync, existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, renameSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { after, test } from 'node:test';
import { inputs, Reader } from './helpers/proofs.mjs';

const real = process.env.PROOFS_REAL === '1';
const runner = join(import.meta.dirname, 'general-proofs.mjs');
const home = mkdtempSync(join(tmpdir(), 'proof-cache-'));
after(() => rmSync(home, { recursive: true, force: true }));

const fake = `#!/usr/bin/env node
const fs = require('fs'), path = require('path');
const [file] = process.argv.slice(2);
if (file === 'version') { console.log('fake 1'); process.exit(); }
const top = path.resolve(file);
fs.appendFileSync(path.join(__dirname, 'runs'), path.basename(file) + '\\n');
const seen = new Set();
const walk = f => {
  if (seen.has(f)) return; seen.add(f);
  for (const m of fs.readFileSync(f, 'utf8').matchAll(/^\\s*import\\s+(\\.\\S+)/gm)) walk(path.resolve(path.dirname(f), m[1]));
};
walk(fs.realpathSync(top));
const all = [...seen].map(f => fs.readFileSync(f, 'utf8')).join('\\n');
const eat = [...all.matchAll(/EAT (\\d+)/g)].reduce((n, m) => n + Number(m[1]), 0), ms = Number(/WAIT (\\d+)/.exec(all)?.[1] || 0);
const held = Buffer.alloc(eat * 1048576, 1);
setTimeout(() => {
  if (all.includes('SILENT')) process.exit(0);
  const bad = [...seen].find(f => fs.readFileSync(f, 'utf8').includes('WRONG'));
  if (bad) { console.error('SOME PROOFS FAIL\\nLocation: wrong\\n' + (all.includes('NOWHERE') ? '' : '--> ' + bad + ':1:1')); process.exit(1); }
  console.log('ALL PROOFS CHECK'); process.exit(held.length < 0 ? 1 : 0);
}, ms);
`;
let count = 0;
function setup() {
  const dir = join(home, String(count++));
  mkdirSync(join(dir, 'tools', 'bin'), { recursive: true });
  mkdirSync(join(dir, 'tools', 'bend2'));
  mkdirSync(join(dir, 'w', 'lib'), { recursive: true });
  const bend = join(dir, 'tools', 'bin', 'bend');
  writeFileSync(bend, fake);
  chmodSync(bend, 0o755);
  for (const f of ['bend2/base.bend', 'bend2/bendtt.lean', 'kernel']) writeFileSync(join(dir, 'tools', f), f);
  const w = join(dir, 'w');
  const one = '  {==}\n';
  writeFileSync(join(w, 'lib/A.bend'), `import Base\n\ndef two() -> {Nat.add(1n, 1n) == 2n : Nat}:\n${one}`);
  writeFileSync(join(w, 'lib/B.bend'), `# About A.\nimport Base\nimport ./A.bend as A\n\ndef again() -> {Nat.add(1n, 1n) == 2n : Nat}:\n  A.two()\n`);
  writeFileSync(join(w, 'C.bend'), 'import Base\nimport ./lib/B.bend as B\n\ndef more() -> {Nat.add(1n, 1n) == 2n : Nat}:\n  B.again()\n');
  writeFileSync(join(w, 'D.bend'), `import Base\n\ndef three() -> {Nat.add(1n, 2n) == 3n : Nat}:\n${one}`);
  const env = real ? { ...process.env } : { ...process.env, BEND: bend, BENDTT: join(dir, 'tools', 'kernel') };
  delete env.PROOF_CACHE;
  const all = ['lib/A.bend', 'lib/B.bend', 'C.bend', 'D.bend'];
  const args = (files, more) => [runner, '--root', w, ...more, ...files];
  const parse = r => ({
    code: r.status, out: r.stdout + r.stderr,
    ran: [...r.stdout.matchAll(/^(?:ok|FAIL|AGAIN) +(\S+)/gm)].map(m => m[1]).sort(),
    skipped: [...r.stdout.matchAll(/^SKIP +(\S+)/gm)].map(m => m[1]).sort(),
    known: Number(/(\d+) passed before/.exec(r.stdout)?.[1])
  });
  return {
    dir, w, env, all,
    read: f => readFileSync(join(w, f), 'utf8'),
    write: (f, text) => writeFileSync(join(w, f), text),
    // A false statement with the same proof.
    spoil: f => writeFileSync(join(w, f), real ? readFileSync(join(w, f), 'utf8').replace(/== (\d)n/, '== 7n') : readFileSync(join(w, f), 'utf8') + '# WRONG\n'),
    run: (files = all, more = []) => parse(spawnSync(process.execPath, args(files, more), { env, encoding: 'utf8' })),
    start: (files = all, more = []) => new Promise(res => {
      const p = spawn(process.execPath, args(files, more), { env });
      const r = { stdout: '', stderr: '' };
      p.stdout.on('data', d => { r.stdout += d; });
      p.stderr.on('data', d => { r.stderr += d; });
      p.on('close', status => res(parse({ ...r, status })));
    })
  };
}
const passed = (s, n = 4) => { const r = s.run(); assert.equal(r.code, 0, r.out); assert.equal(r.ran.length + r.known, n, r.out); return r; };

test('checks once, then only what changed and what imports it', () => {
  const s = setup();
  assert.deepEqual(passed(s).ran, s.all.toSorted());
  assert.equal(passed(s).known, 4);
  s.write('lib/B.bend', s.read('lib/B.bend') + '# a remark\n');
  assert.deepEqual(passed(s).ran, ['C.bend', 'lib/B.bend']);
  assert.equal(passed(s).known, 4);
  assert.deepEqual(s.run(s.all, ['--full']).ran, s.all.toSorted());
});

test('a spoilt import fails it and all that rest on it', () => {
  const s = setup();
  passed(s);
  const good = s.read('lib/A.bend');
  s.spoil('lib/A.bend');
  for (let i = 0; i < 2; i++) {
    const wide = s.run();
    assert.deepEqual([wide.code, wide.ran.length + wide.skipped.length, wide.known], [1, 3, 1], wide.out);
    assert.match(wide.out, /3 failed/);
    const r = s.run(s.all, ['--jobs', '1']);
    assert.equal(r.code, 1, r.out);
    assert.deepEqual([r.ran, r.skipped, r.known], [['lib/A.bend'], ['C.bend', 'lib/B.bend'], 1], r.out);
    assert.match(r.out, /FAILED\n[\s\S]*- lib\/A\.bend[\s\S]*- lib\/B\.bend\n +not checked/);
  }
  // Asked for alone, the top file is really checked, and fails.
  assert.deepEqual([s.run(['C.bend']).code, s.run(['C.bend']).ran], [1, ['C.bend']]);
  s.write('lib/A.bend', good);
  assert.equal(passed(s).known, 4);
});

test('spoilt copies under other names, by other ways in', () => {
  const s = setup();
  passed(s);
  // A copy beside the good file, and the import turned to it.
  s.write('lib/A2.bend', s.read('lib/A.bend')); s.spoil('lib/A2.bend');
  s.write('lib/B.bend', s.read('lib/B.bend').replace('./A.bend', './A2.bend'));
  assert.equal(s.run().code, 1);
  s.write('lib/B.bend', s.read('lib/B.bend').replace('./A2.bend', './A.bend'));
  assert.equal(passed(s).known, 4);
  // The file replaced by a link to the spoilt copy.
  rmSync(join(s.w, 'lib/A.bend')); symlinkSync('A2.bend', join(s.w, 'lib/A.bend'));
  assert.equal(s.run(['C.bend']).code, 1);
  // The import written in odd but valid ways.
  for (const line of ['  import   ./A2.bend   as A', 'import\t./A2.bend as A # note', 'import ../lib/A2.bend as A', '\n\n# x\n\nimport ./A2.bend as A']) {
    s.write('lib/B.bend', `import Base\n${line}\n\ndef again() -> {Nat.add(1n, 1n) == 2n : Nat}:\n  A.two()\n`);
    const r = s.run(['C.bend']);
    assert.equal(r.code, 1, line + r.out);
  }
  // A missing import.
  rmSync(join(s.w, 'lib/A2.bend'));
  assert.equal(s.run(['C.bend']).code, 1);
});

test('two files that change places', () => {
  const s = setup();
  s.write('lib/E.bend', s.read('lib/A.bend').replace('two', 'other'));
  assert.equal(s.run([...s.all, 'lib/E.bend']).code, 0);
  renameSync(join(s.w, 'lib/A.bend'), join(s.w, 'x')); renameSync(join(s.w, 'lib/E.bend'), join(s.w, 'lib/A.bend')); renameSync(join(s.w, 'x'), join(s.w, 'lib/E.bend'));
  const r = s.run([...s.all, 'lib/E.bend']);
  assert.equal(r.known, 1, r.out); // D
  assert.equal(r.ran.length + r.skipped.length, 4, r.out);
  if (real) assert.equal(r.code, 1);
});

test('a record under the wrong name or with another verdict is not used', () => {
  const s = setup();
  passed(s);
  const dir = join(s.w, 'build/proofs');
  const old = readdirSync(dir).filter(f => /^[0-9a-f]{64}/.test(f));
  assert.equal(old.length, 4);
  const good = readFileSync(join(dir, old[0]), 'utf8');
  for (const f of old) writeFileSync(join(dir, f), good); // one file's record in place of all
  assert.equal(passed(s).known, 1);
  for (const f of old) writeFileSync(join(dir, f), readFileSync(join(dir, f), 'utf8').replace('ALL PROOFS CHECK', 'SOME PROOFS FAIL'));
  assert.equal(passed(s).ran.length, 4);
  for (const f of old) writeFileSync(join(dir, f), '{');
  assert.equal(passed(s).ran.length, 4);
});

test('checking together is kept apart from verdicts on single files', () => {
  const s = setup();
  const r = s.run(s.all, ['--joint']);
  assert.equal(r.code, 0, r.out);
  assert.match(r.out, /4 only together/);
  assert.match(s.run(s.all, ['--joint']).out, /4 only together/);
  assert.equal(passed(s).ran.length, 4);
  s.spoil('lib/A.bend');
  assert.equal(s.run(s.all, ['--joint']).code, 1);
  // A law left open is filled in by the file on top; alone it is no proof.
  const t = setup();
  t.write('lib/A.bend', 'import Base\n\nlaw two: {Nat.add(1n, 1n) == 2n : Nat}\n');
  const got = t.run(t.all, ['--joint']);
  assert.ok(got.ran.includes('lib/A.bend'), got.out);
});

test('a wrong file in a group is named, and the others are still checked', () => {
  const s = setup();
  s.spoil('lib/B.bend');
  const r = s.run(s.all, ['--joint', '--jobs', '1']);
  assert.equal(r.code, 1);
  assert.match(r.out, / 2 only together with others, 2 failed/, r.out);
  assert.match(r.out, /- lib\/B\.bend\n +SOME PROOFS FAIL/);
  assert.match(r.out, /- C\.bend\n +not checked: it imports lib\/B\.bend, which failed/);
  assert.match(r.out, /Not passed: .*C\.bend/);
  const t = setup();
  t.spoil('lib/A.bend');
  t.spoil('D.bend');
  assert.match(t.run(t.all, ['--joint', '--jobs', '1']).out, / 0 only together with others, 4 failed/);
});

if (!real) {
  test('a wrong file that bend does not name: the group is split until it is found', () => {
    const s = setup();
    for (const f of ['E', 'F', 'G']) s.write(`${f}.bend`, `# ${f}\n`);
    s.write('F.bend', '# F WRONG NOWHERE\n');
    const r = s.run(['E.bend', 'F.bend', 'G.bend'], ['--joint', '--jobs', '1']);
    assert.match(r.out, / 2 only together with others, 1 failed/, r.out);
    assert.match(r.out, /Not passed: F\.bend\n/);
  });

  test('other tools: everything is checked again', () => {
    const s = setup();
    passed(s);
    for (const f of ['bend2/base.bend', 'bend2/bendtt.lean', 'kernel', 'bin/bend']) {
      appendFileSync(join(s.dir, 'tools', f), '\n');
      assert.equal(passed(s).ran.length, 4, f);
      assert.equal(passed(s).known, 4, f);
    }
    rmSync(join(s.dir, 'tools/bend2/base.bend')); // tools it can't tell apart: remember nothing
    assert.equal(passed(s).ran.length, 4);
    assert.equal(passed(s).ran.length, 4);
  });

  test('a file that changes during its check, even if it is put back', async () => {
    const s = setup();
    s.write('D.bend', s.read('D.bend') + '# WAIT 1500\n');
    const text = s.read('D.bend');
    s.run(['C.bend']);
    const r = s.start(['C.bend', 'D.bend']);
    const seen = () => readFileSync(join(s.dir, 'tools/bin/runs'), 'utf8').split('\n').filter(l => l === 'D.bend').length;
    while (seen() < 1) await new Promise(res => setTimeout(res, 20));
    s.write('D.bend', 'WRONG'); s.write('D.bend', text);
    const got = await r;
    assert.equal(got.code, 1, got.out);
    assert.match(got.out, /changed while it was checked/);
    assert.deepEqual(s.run(['D.bend']).ran, ['D.bend']);
  });

  test('imports it cannot follow are checked every time', () => {
    const s = setup();
    s.write('D.bend', 'import Base\nimport tools@1.0.0.0/X.bend as X\n');
    s.run();
    assert.deepEqual(passed(s).ran, ['D.bend']);
  });

  test('no verdict, too slow and too large are failures', () => {
    const s = setup();
    s.write('D.bend', '# SILENT\n');
    assert.match(s.run().out, /- D\.bend\n +gave no verdict/);
    s.write('D.bend', '# WAIT 60000\n');
    assert.match(s.run(s.all, ['--timeout', '0.02']).out, /- D\.bend\n +stopped after/);
    s.write('D.bend', '# EAT 700 WAIT 5000\n');
    assert.match(s.run(['D.bend'], ['--memory', '0.4']).out, /- D\.bend\n +took more than 0\.4 GB/);
  });

  test('files that are too large together run one after the other', () => {
    const s = setup();
    for (const f of ['E', 'F', 'G']) s.write(`${f}.bend`, `# ${f} EAT 400 WAIT 1500\n`);
    const files = ['E.bend', 'F.bend', 'G.bend'];
    const r = s.run(files, ['--memory', '0.75']);
    assert.equal(r.code, 0, r.out);
    assert.deepEqual(r.ran, files);
    assert.ok(readFileSync(join(s.dir, 'tools/bin/runs'), 'utf8').trim().split('\n').length > 4, 'one was stopped and run again');
  });

  test('a group that is too large is split, and says what is left', () => {
    const s = setup();
    for (const f of ['E', 'F']) s.write(`${f}.bend`, `# ${f} EAT 300 WAIT 1500\n`);
    const files = ['E.bend', 'F.bend'];
    const r = s.run(files, ['--joint', '--jobs', '1', '--memory', '0.55']);
    assert.match(r.out, /SPLIT/);
    assert.match(r.out, / 2 only together with others, 0 failed/);
    assert.equal(r.code, 0, r.out);
    s.write('F.bend', '# F EAT 310 WAIT 1500 WRONG\n');
    s.write('E.bend', '# E EAT 310 WAIT 1500\n');
    const t = s.run(files, ['--joint', '--jobs', '1', '--memory', '0.55']);
    assert.match(t.out, / 1 only together with others, 1 failed/);
    assert.match(t.out, /Not passed: F\.bend\n/);
    assert.equal(t.code, 1);
  });
}

test('equal keys mean equal texts, over random edits', () => {
  const s = setup();
  const tools = { key: 'x' };
  const texts = ['', '# a\n', '# b\n', '# c\n', 'import ./A.bend as A\n', 'import ./B.bend as A\n', 'import Base\nimport ./C.bend as C\n'];
  const dir = join(s.w, 'r');
  mkdirSync(dir);
  const names = ['A', 'B', 'C', 'T'];
  const now = Object.fromEntries(names.map(n => [n, 0]));
  let seed = 7;
  const pick = n => (seed = (seed * 48271) % 2147483647) % n;
  const seen = new Map(), back = new Map();
  names.forEach(n => writeFileSync(join(dir, `${n}.bend`), ''));
  for (let i = 0; i < 3000; i++) {
    const n = names[pick(4)];
    now[n] = pick(texts.length);
    writeFileSync(join(dir, `${n}.bend`), texts[now[n]]);
    const reached = {};
    const walk = f => { if (f in reached) return; reached[f] = now[f]; for (const m of texts[now[f]].matchAll(/\.\/(\w)/g)) walk(m[1]); };
    walk('T');
    const want = JSON.stringify(Object.entries(reached).sort());
    const { key } = inputs(join(dir, 'T.bend'), tools, s.w, new Reader());
    assert.equal(seen.get(key) ?? want, want);
    assert.equal(back.get(want) ?? key, key);
    seen.set(key, want); back.set(want, key);
  }
  assert.ok(seen.size > 60, `only ${seen.size}`);
});

if (!real) test('real files are read as bend reads them', () => {
  const root = join(import.meta.dirname, '..');
  if (!existsSync(join(root, 'model'))) return;
  const reader = new Reader();
  for (const f of readdirSync(join(root, 'model')).filter(n => n.endsWith('.bend'))) {
    const got = reader.file(join(root, 'model', f));
    assert.equal(got.odd, null, f);
    const all = readFileSync(join(root, 'model', f), 'utf8').match(/^import \.\S+/gm) || [];
    assert.equal(got.paths.length, all.length, f);
  }
});
