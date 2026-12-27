FINISHED: model/Bound.bend proves a law of exactly the type Best.OneOven(); tests/model/bound.bend passes it to Best.best.

## Scope
- Latest instruction: the only target is Best.OneOven(). TrialBound was handed to another session and is left as a parameter here.
- Files created: model/Bound.bend and tests/model/bound.bend, plus this report. Machine.bend and every other file are unchanged.
- Branch claude/bend-bound includes a merge of t3/bend-laws-snapshot at c9e2bd8.
- The snapshot is now at 1413b45. That commit leaves Best, Runs, Machine, Service and Cycle unchanged, so I did not merge it.
- Toolchain: bend v2.0.41 and lean v4.34.0. Both downloads matched their sha256 checksums.

## Public signatures (model/Bound.bend)
- law one_oven: for +q: Rate.Request, for want: Best.Wants(q), for +l: Game.Layout, for +n: Nat,
  for works: Runs.runs(q, l, n) -> Best.Enough(q, n)
- def one_oven_law() -> Best.OneOven()  (one_oven, curried)
- law one_per_40: for +q, +l, +n, t: Nat ->
  Le(Nat.mul(made(Runs.job(q, l, n), t), 40n), t)  (40 * silicon delivered by tick t <= t, no constant)
- Kept from before: runs_trial, one_node, some_smelter, port_belts_east (now optional).

## tests/model/bound.bend
- law answered: for seed: B.Seed(), for bound: B.TrialBound(), for +q: R.Request -> B.Answer(q) | B.Unserved(q)
  is defined as B.best(Bound.one_oven_law(), seed, bound, q). The seed and the trial bound stay parameters.
- def one_oven() -> B.OneOven(): Bound.one_oven_law()

## Verdicts seen
- `$BEND model/Bound.bend --verdict`: ALL PROOFS CHECK (about 9 s)
- `$BEND tests/model/bound.bend --verdict`: ALL PROOFS CHECK (about 10 s)

## How the proof goes
1. Taint: every cell holding coal is reachable from the coal port by following belt exits (`nxt`, `walk`, `Reach`).
   This holds through belts, offers, feeding and smelters; smelters only send out silicon (update_c and fill_*_ri).
2. Each belt has one exit and an oven has none, so a reachable stopping cell is unique (walk_uniq, reach_uniq).
   So every oven that ever holds coal is the same index.
3. Potential: phi(cells) + 40 * sold grows only when an oven holding coal cooks (update2_ok, base cookb).
4. Each index appears at most once in the update order: `allc` holds at the start (one_order) and is kept by visits,
   sleeps, wakes and feeding. So the one oven cooks at most once per tick (flag FL, first_cook).
   This gives 40 * silicon + phi' <= 1 + phi for each tick (tick_ri, live_step).
5. phi starts at 0, so 40 * made(t) <= t (made_bound, one_per_40).
6. one_oven: Service.one_delivers gives num * T <= den * n * made(T) + c. Taking T = 40 * (1 + c),
   rate_go concludes num * 40 <= n * den.

## Gaps and assumptions
- No @unsafe, no holes, no assumed lemmas. Every argument is proved inside Bound.bend from the repo's own files.
- Not proved here, as instructed: TrialBound (w*h >= 8, items >= 66). Best.best still takes it and Seed as arguments.
- I proved the one-oven fact in the form the bound needs: coal cells are reachable stops of one walk, and reachable stops are equal (reach_uniq).
  I did not state the original invariant (1), "at most one oven index ever holds coal", as its own law.
- The wanted > 0 hypothesis (want) is not needed: one_oven holds for every q.
