FINISHED: session "final", branch claude/bend-final

New: model/Final.bend, tests/model/final.bend. model/Law.bend is the shared text. model/Blocks.bend and
tests/model/blocks.bend are 95673f1, unchanged. Each of the five prints ALL PROOFS CHECK with --verdict.

## Proved in Bend, no assumption
- The order on (area, copies, total cost) is Objective.no_worse (5s and 6s cross-multiplied); Objective.trans and
  Objective.total were there already. `Beats(p, r)` is it without cost; new: `beats_refl`, `beats_trans`, `beats_total`.
- `wins(p, r) : Bool` decides Beats exactly, on decimal digits (`wins_true`, `wins_false`, `weigh_value`), as compiled
  Nats stop at 2^48 and the kernel counts in unary.
- Finitely many pairs are enough. `lowest_holds(~limit, ~rises, K, m, c, 0 < m, 0 < c, K <= m c) :
  Beats(lowest(~limit, K), Plan{limit(m), c})`: for a rising limit only (limit(ceil(K/c)), c) with c <= K matter, and the
  search stops where limit(1) tiles a copy already lose. `outside`: more smelters or copies than span(a, n) lose.
- `best_known`: the chosen row beats every row of the table in every number of copies that holds K smelters.
- `dry`: with no coal or no sand supplied at all, no design serves q, even if q wants nothing.

## Proved from arguments
    answer(~powered: B.Design -> Nat, ~limit: Nat -> Nat, ~rises: @m:Nat -> Yes(Nat.is_le(limit(m), limit(1n+m))),
      -Works: Rule(), strict: Stricter(Works), yield: Yield(powered), size: Size(Works, powered, limit),
      +q: R.Request, rows: +List<Row>, serve: Supply.Fits(q) -> Serves(Works, q, rows)) -> Verdict(Works, q)
- Works is ANY rule Request -> Design -> Nat -> Type. Stricter(Works): Works(q, d, n) -> L.works(q, d, n).
- Yield(powered): q, d, n, Wants(q), 0 < n, L.works(q, d, n) -> Enough(q, n * powered(d)).
- Size(Works, powered, limit): q, d, n, Wants(q), 0 < n, 0 < powered(d), Works(q, d, n) -> limit(powered(d)) <= area(d).
- Serves(Works, q, rows): each row has a design of its area that Works in the least number of copies. The table may be
  empty and may differ per request. area(d) and cost(d) come from B.bounds and B.cost of the tiles.
- Verdict is one of: Certain (d, n, and every rival's score and copies are no better); Gap (d, n, a lower limit `low` on
  every rival, and low is strictly below d); Unknown (only the limit: empty table); Unserved (proved, from `dry`);
  Short (coal < wanted or sand < 2 wanted; `starved` refutes all rivals given Thrift(): L.works -> Supply.Fits);
  Idle (nothing wanted, but coal and sand supplied: named, not solved).
- `certain_for`: one K at a time, from a kernel-checked comparison to Certain(q) for every q that needs K smelters.
- COST. Certain is about score and copies only. `with_cost` gives the full order, cost included, from one more argument,
  Cheapest(Works, q, a, n, c): no design of the winner's own area a that Works in n copies costs less than c.

## Instances, and the condition on rivals each needs (all Size laws and all Serves are arguments, assumed here)
- `best_counted`: limit 4m+3+ceil((m+1)/14); Works = `spread` = L.works and `ports_apart` (no tile is both a coal and a
  sand inlet, or an inlet and an outlet). B.legal does not imply that.
- `best_searched`: any stricter Works. `searched` = 8 12 18 24 28 32 40 42, then the count. Works must exclude the rivals the
  searches did not cover (merged ports, extra inlets). A rival may hold more smelters than needed and the count gives only
  40 for m = 9, so for 8 the usable limit is 40, not 42 (`rising`; `eased` proves the step).
- `best_stretched`: as before, also assuming that 9 smelters cover at least 42 tiles.
- `best_loose`: Works = L.works, limit 4m+1+ceil((m+1)/14) (one tile may be every port; unproved), table per request.
## Which answer for K smelters. Score = area x copies x 1.2^(copies-1); y = best known print, x = lower limit
K=1..10 (first three limits; stretched 8, 9) are kernel-checked; the rest is F.grade run compiled. All 150 rows of the
searched, stretched, counted and 14x4 tables agree with a separate brute force over all pairs in exact fractions.
Searched: certain for K = 1 2 3 4 5 7 (8 12 18 24 28 40); gap K=6 32..35, K=8 40..45 (stretched 42..45), K=9 40..54
(stretched 42..54), K=10 44..60. Counted alone: certain K = 1, 2; gap 3: 16..18, 4: 20..24, 5: 24..28, 6: 28..35,
7: 32..40, 8: 36..45, 9: 40..54, 10: 44..60. From K = 11 all three limits give the same gaps (x is one big print):
11: 48..84, 12: 52..84, 13: 56..96, 14: 61..96, 15: 65..108, 16: 69..108, 17: 73..129.6, 18: 77..129.6, 19: 81..144,
20: 85..144, 21: 89..172.8, 22: 93..194.4, 23: 97..194.4, 24: 101..194.4, 25: 105..233.28, 26: 109..233.28,
27: 113..233.28, 28: 118..259.2, 29: 122..259.2, 30: 126..259.2.
With the 14x4 print for k = 10 (`wide_prints`; each copy's coal and sand share above 30/s) y is 56 at 10, 134.4 at 19-20 and
241.92 at 28-30. `best_loose` is a gap for every K, with x two tiles lower than counted (K=1: 6..8, K=2: 10..12).
## Gaps and notes
- No print is proved to meet L.works here, and none of the areas is measured from a design: Serves asks for both.
- model/Best.bend does not check at 3ae7401: it calls Objective.no_worse with 4 arguments, the new one takes 6. So `Enough`,
  `Wants`, `ceil`, `least_of` are restated in Final.bend with the same text; the yield law should use those.
- `powered` in Final.bend follows the task's text (lit ovens of B.compile(B.job(d))); model/Yield.bend was not pushed yet.
- The kernel ran out of fuel on the comparison at K = 30, so none is claimed above 10. A check takes 30 s, 6 GB.
