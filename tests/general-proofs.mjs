// Opt-in: the normal JS suite does not require the Bend/Lean toolchain.
import assert from 'node:assert/strict';
import { execFile, execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { describe, test } from 'node:test';
import { promisify } from 'node:util';

const run = promisify(execFile);
const bend = process.env.BEND || 'bend';
const timeout = Number(process.env.PROOF_TIMEOUT_MS || 900000);
const options = { encoding: 'utf8', stdio: 'pipe', timeout, maxBuffer: 1 << 26 };
const verdict = file => execFileSync(bend, [file, '--verdict'], options).trim();
const under = dir => readdirSync(dir).filter(f => f.endsWith('.bend')).sort().map(f => `${dir}/${f}`);

// PROOF_JOBS files are checked side by side; each takes about a core.
describe('BendTT', { concurrency: Number(process.env.PROOF_JOBS || 3) }, () => {
  for (const file of [
    'Objective.bend', 'Search.bend', 'Probe.bend', 'Optimize.bend', 'PROOF.bend', 'Delivery.bend', 'Generate.bend',
    'Ceiling.bend', 'tests/search.bend', 'tests/delivery.bend', 'tests/generate.bend', 'tests/silicon-scores.bend',
    ...under('model'), ...under('tests/model')
  ]) {
    test(`verifies ${file}`, async () => {
      assert.equal((await run(bend, [file, '--verdict'], options)).stdout.trim(), 'ALL PROOFS CHECK');
    });
  }
});

for (const [file, location, reason, before, after, expected] of [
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
]) {
  test(`Bend rejects a proof with ${reason}`, () => {
    const fixture = readFileSync(file, 'utf8');
    mkdirSync('build', { recursive: true });
    const dir = mkdtempSync('build/negative-');
    try {
      const bad = dir + '/bad.bend';
      const source = fixture.replaceAll(file.startsWith('tests/') ? 'import ../' : 'import ./', 'import ../../').replace(before, after);
      assert.ok(source.includes(after));
      writeFileSync(bad, source);
      assert.throws(() => verdict(bad), err => {
        const diagnostic = err.stdout + err.stderr;
        assert.ok(diagnostic.includes(`Location: ${location}`), diagnostic);
        assert.match(diagnostic, expected);
        return true;
      });
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  });
}
