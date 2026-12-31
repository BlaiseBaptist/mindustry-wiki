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
const makers = Object.fromEntries([...text.matchAll(/^def (\w+)\(\) -> G\.Maker:\n  G\.Maker\{(\d+)n, \d+n, \d+n, \w+\{\}, (\d+)n/gm)].map(m => [m[1], { name: m[2], ticks: +m[3] }]));
const recipes = [...text.matchAll(/^def (\w+)\(\) -> G\.Recipe:\n.*\[([\w(), ]+)\],\n.*\n    \[(.*)\]\}/gm)].map(m => ({
  name: m[1], makers: m[2].split(', ').map(k => makers[k.slice(0, -2)]), toils: [...m[3].matchAll(/G\.Toil\{(\d+)n/g)].map(k => k[1])
}));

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

test('a recipe has toils exactly for its makers with crafts longer than craftTime', () => {
  assert.equal(recipes.flatMap(r => r.makers).length, Object.keys(makers).length);
  for (const r of recipes) assert.deepEqual(r.toils, r.makers.filter(k => crafts(k.ticks).longest > k.ticks).map(k => k.name), r.name);
});

const bend = process.env.BEND || 'bend';
const RUN = `import Base
import ../../model/Blocks.bend as B
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/Machine.bend as M
import ../../model/GenRecipes.bend as Rs
import ../../tests/model/gen.bend as T
import ../../tests/model/gen-chain.bend as Chain
import ../../model/Rate.bend as R

def behind(n: Nat, +x: G.Live, +gone: Nat, +sold: Nat, +ticks: Nat, worst: Nat) -> Nat:
  match n:
    case 0n:
      worst
    case 1n+p:
      +s = Nat.add(sold, G.report(x))
      behind(p, G.step(x), 1n+gone, s, ticks, Nat.max(worst, Nat.sub(gone, Nat.mul(ticks, s))))

# The same for the pulverizers' work, which 1.5 metaglass a second asks for in every tick.
def idle(n: Nat, +x: G.Live, +gone: Nat, +done: Nat) -> Nat:
  match n:
    case 0n:
      Nat.sub(gone, done)
    case 1n+p:
      idle(p, G.step(x), 1n+gone, Nat.add(done, L.work(x)))

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print(Nat.show(behind(4500n, L.start(G.Job{Rs.graphite(), T.graphite_with([], []), M.Float{}, B.no_luck()}), 0n, 0n, 90n, 0n)))
    IO.print(Nat.show(behind(9000n, L.start(G.Job{Rs.graphite(), T.graphite_with([], []), M.Float{}, B.no_luck()}), 0n, 0n, 90n, 0n)))
    IO.print(Nat.show(behind(4500n, L.start(G.Job{Rs.metaglass(), T.kiln_print(G.Node{}, [T.link(1n, 0n)], [T.link(4n, 0n)]), M.Float{}, B.no_luck()}), 0n, 0n, 30n, 0n)))
    IO.print(Nat.show(behind(9000n, L.start(G.Job{Rs.metaglass(), T.kiln_print(G.Node{}, [T.link(1n, 0n)], [T.link(4n, 0n)]), M.Float{}, B.no_luck()}), 0n, 0n, 30n, 0n)))
    IO.print(Nat.show(idle(4500n, G.aim(15n, L.start(G.Job{Rs.metaglass_from_scrap(), Chain.glass(), M.Float{}, B.no_luck()})), 0n, 0n)))
    IO.print(Nat.show(idle(9000n, G.aim(15n, L.start(G.Job{Rs.metaglass_from_scrap(), Chain.glass(), M.Float{}, B.no_luck()})), 0n, 0n)))
    IO.print(Nat.show(behind(4500n, L.start(G.Job{Rs.metaglass_from_scrap(), Chain.glass(), M.Nominal{}, B.no_luck()}), 0n, 0n, 40n, 0n)))
    IO.print(Nat.show(behind(9000n, L.start(G.Job{Rs.metaglass_from_scrap(), Chain.glass(), M.Nominal{}, B.no_luck()}), 0n, 0n, 40n, 0n)))
`;
test('a fully fed press, kiln, and pulverizer with a kiln keep up', { skip: spawnSync(bend, ['--help']).status !== 0 && 'no bend on PATH' }, () => {
  mkdirSync('build', { recursive: true });
  const dir = mkdtempSync('build/gen-clock-');
  try {
    writeFileSync(dir + '/run.bend', RUN);
    const run = spawnSync(bend, [dir + '/run.bend'], { encoding: 'utf8', timeout: 300000 });
    assert.equal(run.status, 0, run.stderr + run.stdout);
    const [press, press2, kiln, kiln2, idle, idle2, glass, glass2] = run.stdout.trim().split('\n').map(Number);
    console.log({ press, press2, kiln, kiln2, idle, idle2, glass, glass2 });
    // The most ticks that the delivery is ever behind: no more in 9000 ticks than in 4500.
    assert.deepEqual([press2, kiln2, idle2, glass2], [press, kiln, idle, glass]);
    assert.ok(press < 300 && kiln < 300 && idle < 300 && glass < 300);
  } finally {
    rmSync(dir, { recursive: true });
  }
});
