import { execFileSync } from 'node:child_process';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { verifySilicon } from '../gen/verify-silicon.mjs';
import { siliconPrint } from './helpers/silicon-print.mjs';

test('the law rejects dominated scores, prioritizes area and permits ties', () => {
  const output = execFileSync(process.env.BEND || 'bend', ['tests/silicon-scores.bend'], { encoding: 'utf8' });
  assert.match(output, /ALL PROOFS CHECK/);
});

test('the generated silicon smelter works and attains both lower bounds', async () => {
  assert.deepEqual(verifySilicon(await siliconPrint()), { width: 4, height: 2, items: 66, rate: 1.5 });
});

for (const [variant, expected, observed] of [['bad', 8, 10], ['costly', 66, 68]]) {
  test(`Bend rejects the working ${variant} print on its measured score`, async () => {
    const bytes = await siliconPrint(variant);
    assert.throws(() => verifySilicon(bytes), err => {
      // Failure to simulate, a missing tool or a broken proof is NOT a passing negative test.
      const error = err.stdout + err.stderr;
      assert.match(error, /Location: candidate/);
      assert.ok(error.includes('expected : ' + expected + 'n'));
      assert.ok(error.includes('observed : ' + observed + 'n'));
      return true;
    });
  });
}

test('an equally small print with its output reversed fails before scoring', async () => {
  const bytes = await siliconPrint('broken');
  assert.throws(() => verifySilicon(bytes), /missing machine, power node or directed silicon ports/);
});

test('intact exterior ports do not hide a blocked internal output', async () => {
  const bytes = await siliconPrint('blocked');
  assert.throws(() => verifySilicon(bytes), err => {
    assert.match(err.stdout, /rate mismatch at silicon OUT/);
    return true;
  });
});
