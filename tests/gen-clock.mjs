// Opt-in: node --test tests/gen-clock.mjs
// The law of model/GenLaw.bend counts the makers' work under Float only for recipes with toils; the others have
// to deliver their goal. Checks that a recipe has no toils exactly if no craft of its maker takes longer than
// craftTime in 32-bit floats, over the whole cycle of its progress, and runs a fully fed press and kiln in the
// model (needs bend) to see that they deliver at full speed.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { test } from 'node:test';

const text = readFileSync(new URL('../model/GenRecipes.bend', import.meta.url), 'utf8');
const makers = Object.fromEntries([...text.matchAll(/^def (\w+)\(\) -> G\.Maker:\n  G\.Maker\{\d+n, \d+n, \d+n, \w+\{\}, (\d+)n/gm)].map(m => [m[1], +m[2]]));
const recipes = [...text.matchAll(/^def (\w+)\(\) -> G\.Recipe:\n.*\[(\w+)\(\)\],\n.*\n    \[(.*)\]\}/gm)].map(m => ({ name: m[1], maker: m[2], toils: m[3] }));

/** The longest and the shortest craft. What is left after a craft decides all that follows, so this ends. */
function crafts(ticks) {
  const gain = Math.fround(1 / ticks), seen = new Set();
  let p = 0, longest = 0, shortest = Infinity;
  while (!seen.has(p)) {
    seen.add(p);
    let n = 0;
    do { p = Math.fround(p + gain); n++; } while (p < 1);
    p = Math.fround(p % 1);
    longest = Math.max(longest, n);
    shortest = Math.min(shortest, n);
  }
  return { longest, shortest };
}

test('a recipe has toils exactly if its maker has crafts longer than craftTime', () => {
  assert.equal(recipes.length, Object.keys(makers).length);
  for (const r of recipes) {
    const ticks = makers[r.maker], { longest } = crafts(ticks);
    assert.equal(r.toils === '', longest <= ticks, `${r.name}: ${longest} ticks, toils [${r.toils}]`);
  }
});

const bend = process.env.BEND || 'bend';
const RUN = `import Base
import ../../model/Blocks.bend as B
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/Machine.bend as M
import ../../model/GenRecipes.bend as Rs
import ../../tests/model/gen.bend as T
import ../../model/Rate.bend as R

def behind(n: Nat, +x: G.Live, +gone: Nat, +sold: Nat, +ticks: Nat, worst: Nat) -> Nat:
  match n:
    case 0n:
      worst
    case 1n+p:
      +s = Nat.add(sold, G.report(x))
      behind(p, G.step(x), 1n+gone, s, ticks, Nat.max(worst, Nat.sub(gone, Nat.mul(ticks, s))))

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print(Nat.show(behind(4500n, L.start(G.Job{Rs.graphite(), T.graphite_with([], []), M.Float{}, B.no_luck()}), 0n, 0n, 90n, 0n)))
    IO.print(Nat.show(behind(9000n, L.start(G.Job{Rs.graphite(), T.graphite_with([], []), M.Float{}, B.no_luck()}), 0n, 0n, 90n, 0n)))
    IO.print(Nat.show(behind(4500n, L.start(G.Job{Rs.metaglass(), T.kiln_print(G.Node{}, [T.link(1n, 0n)], [T.link(4n, 0n)]), M.Float{}, B.no_luck()}), 0n, 0n, 30n, 0n)))
    IO.print(Nat.show(behind(9000n, L.start(G.Job{Rs.metaglass(), T.kiln_print(G.Node{}, [T.link(1n, 0n)], [T.link(4n, 0n)]), M.Float{}, B.no_luck()}), 0n, 0n, 30n, 0n)))
`;
test('a fully fed press and kiln deliver at full speed under Float', { skip: spawnSync(bend, ['--help']).status !== 0 && 'no bend on PATH' }, () => {
  mkdirSync('build', { recursive: true });
  const dir = mkdtempSync('build/gen-clock-');
  try {
    writeFileSync(dir + '/run.bend', RUN);
    const run = spawnSync(bend, [dir + '/run.bend'], { encoding: 'utf8', timeout: 300000 });
    assert.equal(run.status, 0, run.stderr + run.stdout);
    const [press, press2, kiln, kiln2] = run.stdout.trim().split('\n').map(Number);
    console.log({ press, press2, kiln, kiln2 });
    // The most ticks that the delivery is ever behind: no more in 9000 ticks than in 4500.
    assert.deepEqual([press2, kiln2], [press, kiln]);
    assert.ok(press < 300 && kiln < 300);
  } finally {
    rmSync(dir, { recursive: true });
  }
});
