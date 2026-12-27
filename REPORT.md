FINISHED: model/Best.bend and tests/model/best.bend (branch claude/bend-best)

## Setup
Both checksums matched (bend-2.0.41-linux-x64.tar.gz dd76436b…, lean-4.34.0-linux.tar.zst caaa9835…).
On every run, bend tried to reach bend-lang.com; the sandbox blocked it. It had no effect on the results.

## Verdicts seen (`$BEND <file> --verdict`)
- model/Runs.bend: `ALL PROOFS CHECK`
- model/Best.bend: `ALL PROOFS CHECK`
- tests/model/best.bend: `ALL PROOFS CHECK` (a planted wrong count, `copies(3/s) == 3`, failed as it should and was removed)

## Public signatures (model/Best.bend)
```
law best:
  for one_oven: OneOven()
  for seed: Seed()
  for bound: TrialBound()
  for +q: R.Request
  Answer(q) | Unserved(q)
Answer(q)   = Msch.Real(R.Request, q, runs)          # runs(q, l, n) = Runs.runs(q, l, n)
Unserved(q) = @y:+List<U32> -> @k:Nat -> Lift.serves(Game.Layout, R.Request, Msch.seen, runs, q, y, k) -> Empty
Wants(q)    = Yes(0 < R.num(wanted(q)))
Enough(q,n) = Yes(R.num(R.per_tick(wanted q)) * 40 <= n * R.den(R.per_tick(wanted q)))
Least(q,n)  = Yes(0 < n) & Enough(q, n) & (@m:Nat -> Enough(q, m) -> Yes(n <= m))
OneOven()   = @q -> Wants(q) -> @l -> @n -> Runs.runs(q, l, n) -> Enough(q, n)
Seed()      = @q -> Wants(q) -> Supply.Fits(q) -> @n -> Least(q, n) -> Runs.runs(q, oven(), n)
TrialBound()= @l -> Yes(M.trial(l)) -> Yes(8 <= P.w(l) * P.h(l)) & Yes(66 <= P.items(l))
copies(q)   : Nat   # 1 for 0 silicon, else ceil(40 num / den)
```
`oven()` is the 4x2 print of tests/model/machine.bend (node linked to the smelter). `belt()` is one east conveyor.
Msch.Real is exactly what Msch.generate_all concludes: Opt.result over the files that decode and hold a block, with service and all measures taken on Overlap.built. `runs` is Runs.runs eta-expanded, because Real takes an affine function. The two are definitionally equal.

Proved laws, no arguments: `ceil_enough`, `ceil_least`, `ceil_pos`, `least` (copies(q) is the least positive count with Enough), `lex` (no more area and no more cost implies Objective.no_worse), `tried` (Runs.runs with wanted > 0 implies Yes(M.trial(l)), via Same.rejected), `cost_pos`.

## How it goes
- wanted numerator 0, for any coal, sand and denominator: `zero` answers encode(belt()) with 1 copy, using no argument. It is served via Same.frugal; delivery of 0 is trivial. Every rival has area k·w·h ≥ 1 by legality and cost ≥ 1, because a file holds a block and every block costs ≥ 1.
- Otherwise, Supply.possible decides. If supply is short, the answer is Unserved, from Supply.starved, for every k including 0. If supply is enough, the answer is encode(oven()) with n = copies(q) (Seed). A rival (y, k) builds l. If l fails the trial, it serves nothing, which contradicts wanted > 0. If it passes, OneOven and Least give n ≤ k, and TrialBound gives area ≥ 8 and cost ≥ 66. Then n·8 ≤ k·area and n·66 ≤ k·cost, so `lex` applies.
- The print's bytes go through Msch.encode, Msch.round (decode) and Msch.seen_round. `fits` is checked by evaluation.

## Tests (tests/model/best.bend)
- `copies` = 1, 2, 2, 1 for 1.5, 2, 3 and 0 silicon/s. Coal is set to w and sand to 2w.
- `Enough` holds at those counts, and one fewer copy fails for 2 and 3/s.
- `best` is instantiated with the three facts as parameters. Evaluated, it returns counts Some 1, 2, 2, 1, and None for a coal-starved request. Its bytes for 2/s are `Msch.encode(oven())`.
- `zero_answer` is the full 0-silicon theorem, with no parameters.
- The print measures area 8 and cost 66; the conveyor measures area 1 and cost 1.

## Gaps and assumptions
1. Three facts are arguments and are not proved here: OneOven, Seed and TrialBound. TrialBound is the "trial implies area ≥ 8 and cost ≥ 66" half of Bound's work. The other half, "runs implies trial", is proved here (`tried`).
2. No law states that the count in the answer equals copies(q). That holds by construction and is checked by evaluation for the four requests above. The theorem itself is existential, as Opt.result is.
3. Everything is relative to the model, as MACHINE.md states it.

## The statement a reader may quote
Assume OneOven, Seed and TrialBound. Then, for every request q (silicon, coal and sand as exact rates; Rate cannot write a zero denominator), `Best.best` computes one of two answers.
- (a) Bytes x and a count n > 0. x decodes (Msch.decode) to a print holding a block, and what the game builds from it has positive area. n identical copies, each fed 1/n of q's coal and sand, serve q as Runs.runs defines it. No other file y with any count k > 0, judged the same way, has a smaller total area k·w·h; at equal area, none has a smaller total cost k·items.
- (b) A proof that no file and no count serves q.

This is in the scope Runs.runs sets:
- Nominal timing: exactly 40 ticks per craft, about 3.6e-7 faster than the game.
- Copies are identical and fed independently.
- The model and its listed differences from the game are in MACHINE.md.

Since `tried` is proved, every serving rival must pass Machine.trial:
- Coal and sand enter the lowest two rows at the west edge, and silicon leaves the lowest row at the east edge, each on an east-facing belt.
- There is exactly one power node and at least one smelter.
- A fault, such as a wrong item at a port or the exit, voids delivery.

Prints outside that scope count as not serving.

The 0-silicon case (one conveyor, area 1, cost 1, one copy) holds with no assumption at all.
