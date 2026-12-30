// Builds bend's kernel with one change: the definitions are shared out over
// several threads, BENDTT_PARTS of them (4 if not set). Lean proves with it
// (Book.check_parts_ok) that all parts pass exactly when bend's own kernel passes.
//
//   node explore/ci/kernel/make.mjs            prints the path of the built kernel
//   BENDTT=$(node explore/ci/kernel/make.mjs) bend model/Edges.bend --verdict
//
// Needs lean and leanc on PATH, and bend (or BEND). The source is bend's own
// bendtt.lean; parallel.lean is put in before its main. Bend's own kernel stays
// the official one: tests/general-proofs.mjs keeps passes from this one apart.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, realpathSync, renameSync, writeFileSync } from 'node:fs';
import { delimiter, dirname, join } from 'node:path';

const root = join(import.meta.dirname, '../../..');
const bend = process.env.BEND || process.env.PATH.split(delimiter).map(d => join(d, 'bend')).find(p => existsSync(p));
if (!bend) throw new Error('no bend on PATH');
const source = readFileSync(join(dirname(realpathSync(bend)), '../bend2/bendtt.lean'), 'utf8');
const [before, main] = source.split('-- Main\n-- ====');
const call = '    match Book.parse s >>= Book.check with\n';
if (!main || main.split(call).length !== 2) throw new Error('bendtt.lean is not as expected');
const text = `${before}${readFileSync(join(import.meta.dirname, 'parallel.lean'), 'utf8')}\n-- Main\n-- ====${main.replace(call, () => '    let parts := ((← IO.getEnv "BENDTT_PARTS").bind String.toNat?).getD 4\n    match Book.check_parts s (parts - 1) with\n')}`;
const dir = join(root, 'build/kernel', createHash('sha256').update(text).digest('hex').slice(0, 16));
const out = join(dir, 'bendtt');
if (!existsSync(out)) {
  mkdirSync(dir, { recursive: true });
  writeFileSync(join(dir, 'bendtt.lean'), text);
  writeFileSync(join(dir, 'axioms.lean'), `${text}\n#print axioms Book.check_parts_ok\n`);
  const run = (cmd, ...args) => execFileSync(cmd, args, { cwd: dir, encoding: 'utf8', stdio: ['ignore', 'pipe', 'inherit'] });
  const used = run('lean', 'axioms.lean');
  if (!/check_parts_ok' depends on axioms: \[(?:(?:propext|Classical\.choice|Quot\.sound)(?:, )?)*\]/.test(used)) throw new Error(`not proved from Lean's own axioms:\n${used}`);
  run('lean', '-c', 'bendtt.c', 'bendtt.lean');
  run('leanc', '-O3', '-DNDEBUG', 'bendtt.c', '-o', 'bendtt.new');
  renameSync(join(dir, 'bendtt.new'), out);
}
console.log(out);
