// Opt-in: the normal JS suite does not require the Bend/Lean toolchain.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { test } from 'node:test';

function verdict(file) {
  return execFileSync(process.env.BEND || 'bend', [file, '--verdict'], {
    encoding: 'utf8', stdio: 'pipe', timeout: 120000
  }).trim();
}

for (const file of ['Delivery.bend', 'tests/search.bend', 'tests/delivery.bend']) {
  test(`BendTT verifies ${file}`, () => {
    assert.equal(verdict(file), 'ALL PROOFS CHECK');
  });
}

const fixture = readFileSync('tests/delivery.bend', 'utf8');
for (const [reason, before, after, expected] of [
  ['wrong copy count', '[42], 1n, {==}', '[42], 2n, {==}', /expected : 1n\s+- observed : 2n/],
  ['unsubstantiated rejection', 'Inr{no_cost}', 'Inr{p => Unit{}}', /expected : Empty\s+- observed : Unit/]
]) {
  test(`Bend rejects a proof with ${reason}`, () => {
    // Keep the same relative imports as tests/delivery.bend.
    mkdirSync('build', { recursive: true });
    const dir = mkdtempSync('build/negative-');
    try {
      const file = dir + '/bad.bend';
      const source = fixture.replaceAll('import ../', 'import ../../').replace(before, after);
      assert.ok(source.includes(after));
      writeFileSync(file, source);
      assert.throws(() => verdict(file), err => {
        const diagnostic = err.stdout + err.stderr;
        assert.match(diagnostic, /Location: cost/);
        assert.match(diagnostic, expected);
        return true;
      });
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  });
}
