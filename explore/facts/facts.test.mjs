import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';

const FACTS_DIR = 'explore/facts';
const facts = JSON.parse(readFileSync(join(FACTS_DIR, 'facts.json'), 'utf8'));

const jar = process.env.JAR ?? 'vendor/server-release.jar';

function freshDump() {
  const dir = mkdtempSync(join(tmpdir(), 'facts-'));
  try {
    execFileSync('javac', ['-cp', jar, '-d', dir, join(FACTS_DIR, 'DumpFacts.java')], { stdio: 'pipe' });
    const out = join(dir, 'facts.json');
    execFileSync('java', ['-Xmx1500m', '-cp', `${dir}:${jar}`, 'DumpFacts', out], { stdio: 'pipe' });
    return JSON.parse(readFileSync(out, 'utf8'));
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

test('facts.json has expected Serpulo block counts and matches fresh dump', { skip: !existsSync(jar) && 'needs the game jar (JAR)' }, () => {
  assert.equal(facts.version, '160.9');
  assert.equal(facts.planet, 'serpulo');
  assert.equal(facts.crafters.length, 19);
  assert.equal(facts.transport.length, 27);
  assert.equal(facts.generators.length, 9);
  assert.equal(facts.overdrive.length, 2);
  const fresh = freshDump();
  assert.deepEqual(facts, fresh);
});
