// Offline, fail-closed certificate check for the direct Serpulo silicon request.
// Run from the repository root after compiling Sim.java. No generator metadata
// or user-supplied Bend source enters the proof.
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { delimiter } from 'node:path';
import { pathToFileURL } from 'node:url';

export function verifySilicon(bytes) {
  mkdirSync('build', { recursive: true });
  const dir = mkdtempSync('build/silicon-');
  try {
    const print = dir + '/print.b64';
    writeFileSync(print, Buffer.from(bytes).toString('base64'));
    const run = { encoding: 'utf8', stdio: 'pipe', timeout: 60000 };
    const output = execFileSync('java', [
      '--enable-native-access=ALL-UNNAMED', '-DsiliconTrial=true', '-Dverify=true', '-DplayerPlans=true',
      '-cp', ['build/classes', 'vendor/server-release.jar'].join(delimiter), 'Sim', print, '-', '600'
    ], run);
    const score = /^SILICON ((?:\d+ ){6}\d+)$/m.exec(output);
    const rate = /^RESULT product=silicon .* rate=([\d.]+)\/s /m.exec(output);
    if (!score || Number(rate?.[1]) !== 1.5) throw new Error('Silicon trial did not measure 1.5/s');
    const [width, height, items, machines, belts, space, premium] = score[1].split(' ').map(Number);
    const area = `Nat.mul(${width}n, ${height}n)`;
    const file = dir + '/candidate.bend';
    writeFileSync(file, `import Base
import ../../Objective.bend as Laws
import ../../PROOF.bend as P

def candidate(
  -w: +List<U32> -> Nat, -h: +List<U32> -> Nat, -cost: +List<U32> -> Nat,
  -placed: +List<U32> -> Bool, -trial: +List<U32> -> Nat -> Bool, -made: +List<U32>,
  legal: {placed(made) == True{} : Bool},
  runs: {trial(made, 1n) == True{} : Bool},
  measured_area: {${area} == Nat.mul(w(made), h(made)) : Nat},
  measured_cost: {${items}n == cost(made) : Nat}
) -> Laws.is_minimal(Unit, Unit{}, x => {placed(x) == True{} : Bool},
    req => x => n => P.eligible(w, h, cost, trial, x, n), w, h, cost, made, 1n):
  P.bind_measurements(w, h, cost, placed, trial, made, ${area}, ${items}n,
    legal, runs, measured_area, measured_cost, {==}, {==},
    (${machines}n, 1n, ${belts}n, ${space}n, ${premium}n, Unit{}, Unit{}, Unit{}, {==}, {==}))
`);
    const result = execFileSync(process.env.BEND || 'bend', [file], run);
    if (!result.includes('ALL PROOFS CHECK')) throw new Error('No Bend certificate');
    return { width, height, items, rate: Number(rate[1]) };
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    console.log('Direct silicon certificate:', verifySilicon(readFileSync(process.argv[2])));
  } catch (err) {
    console.error(err.stdout || '', err.stderr || err.message);
    process.exitCode = 1;
  }
}
