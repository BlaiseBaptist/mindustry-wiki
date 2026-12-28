INTERIM: session "final", branch claude/bend-final. Rooms and Size are in their new form; the newest Table.bend is not merged yet.

One top theorem for every silicon request, for designs and for blueprint files. Files: model/Top.bend (new), Final.bend, Files.bend,
Table.bend (from claude/bend-table at b336ef1, adapted) and their tests. Yield.bend, PortFacts.bend and their tests are unchanged.
F = Final, W = Files, X = Table, Y = Yield, L = Law. `F.loose(q, d, n)` is `L.works(q, d, n)`, by definition.
## The main theorem (model/Top.bend)
    law top:        for +q: R.Request, run: Run(q), rooms: Rooms(F.needed(q)).  F.Verdict(F.loose, q)
    law top_files:  for +m: W.Measure, and the same.                            W.Verdict(m, F.loose, q)
    law plain, plain_files: the same without `rooms`
    law sure: for K, listed(K) (1 to 10), a, p, c, s, fit: Supply.Fits(ask(a, p, c, s)), needed(ask(a, p, c, s)) == K.
      X.Runs(K, ask(a, p, c, s)) -> Rooms(K) -> F.Certain(F.loose, ask(a, p, c, s))
Verdict is one of: Certain (d in n copies meets Law.works; no design in any number of copies has a lower score, or the same with
fewer copies); Gap (such d and n, and a limit `low` on all rivals that is strictly better); Unknown (a limit only: never here, as
the table is not empty); Unserved (nothing serves q); Blank (L.answers(q, Blank{}), and nothing scores below its 0).
For files the winner is the bytes with ports, grid links and copies, and the rivals are all files with any of those.
## Its open arguments: all of them
1. Run(q) = Y.Wants(q) -> Supply.Fits(q) -> X.Runs(pick(q), q). Law.runs and Law.keeps of ONE print, the one the table picks for q
   (pick(q) is 1 to 10), in the copies used. All ten are needed to cover all q. Asked only if q wants something and coal and sand
   suffice: elsewhere no run exists, and the theorem would say nothing.
2. Rooms(K) = Room(j, a) for the j below, K = needed(q). Room(j, a): for every q, d, n with Y.Wants(q), n > 0, F.share_needs(q, n) = j
   and L.works(q, d, n), F.area(d) >= a. share_needs(q, n) = needed(M.split(q, n - 1)): the smelters ONE copy's share of q needs, not
   those it holds. A rival in c copies has j = ceil(K / c) (`F.share_exact`). Asked only where the proved limit is too low:
       K    1, 2   3    4    5    6    7    8    9    10               11 up
       j    none   3    4    5    6    7    8    9    10 and 5         none
       a           18   24   28   35   40   45   54   60 and 25
   With these K = 1 to 10 are Certain (`sure`). Each a is the least that gives it. If one is false, the filed print may not be
   best for that K, and `plain` still holds. No Room is proved here, and none is known to be true.
   The form before this one counted powered smelters and was FALSE for m = 3, a = 18: `counted_false` in tests/model/top.bend, by
   session shared's idle_two (legal, 3 powered, 16 tiles; that it runs was only tested, in the tick model).
## Proved in Bend, no assumption
- Yield, Thrift: from Yield.bend, no longer arguments. Too little coal or sand is Unserved (`F.starved`), not a named case.
- Size(Works, limit): limit(share_needs(q, n)) <= F.area(d) for what serves q in n copies. `F.by_share` gets it from the count by
  powered smelters (`F.Power`), for a rising limit. No longer an argument: `F.shared_size` 4m+2+ceil((m+1)/14) for L.works; `F.tight_size` the same with 7 raised to 8 and 11
  to 12 (a smelter needs two rows and two columns: `not_seven`, `not_eleven`); `F.counted_size` 4m+3+ceil((m+1)/14) for `F.spread`
  = L.works and Pf.ports_differ. `powered_same`, `area_same`, `poles_same`: PortFacts' own definitions equal the ones used here.
- Blank comes first, for any request of nothing, also without coal or sand. The verdict has 5 cases (Short and Idle are gone).
- K = 1 and 2 are Certain from Run alone (also `F.best_one`, `F.best_two`, `W.best_one`, `W.best_two`).
- The order, the finite search for the limit (`F.lowest_holds`), the choice from the table, legality, area and file of each print.
- General versions stay: `F.answer`, `W.answer` (any stricter rule, any limit least at 1 with its Size, any table), `F.best`, `W.best`
  (Serves of the table as argument), `F.best_counted` (4m+3), `F.best_searched` (Size as argument; best_stretched is gone, a limit need not rise now), `F.with_cost`.
  Their `serve` argument now starts with Y.Wants(q), and `answer` asks for the chosen row only.
## Without any Room (`plain`): score, best print and lower limit
K = 1 to 10 checked by the kernel, the rest F.grade run compiled; all 30 agree with a separate brute force in exact fractions.
1: 8 certain, 2: 12 certain, 3: 15..18, 4: 19..24, 5: 23..28, 6: 27..35, 7: 31..40, 8: 35..45, 9: 39..54, 10: 43..60, 11: 47..84,
12: 51..84, 13: 55..96, 14: 60..96, 15: 64..108, 16: 68..108, 17: 72..129.6, 18: 76..129.6, 19: 80..144, 20: 84..144,
21: 88..172.8, 22: 92..194.4, 23: 96..194.4, 24: 100..194.4, 25: 104..233.28, 26: 108..233.28, 27: 112..233.28, 28: 117..259.2,
29: 121..259.2, 30: 125..259.2
## Notes
- The filed 9x6 and 10x6 have two outlets on one block, so they fail ports_differ (tests/model/final.bend). ports_apart does not give
  ports_differ: 9x6 is a counterexample. So `spread` is not Milder, spread_milder is gone and best_counted takes any table.
- Table.bend: only names moved to Yield, `ports_apart` and `no_share` moved in from Final, and spread_milder removed.
- About cost, Certain says nothing. `with_cost` still needs its own argument (no cheaper print of the winning area).
- The Rooms for K = 8, 9 and 10 are the least supported: the earlier searches gave 42 for m = 8, not 45.
## Verdicts seen (`--verdict`, ALL PROOFS CHECK for each)
model: Top 72 s, Final 17 s, Files 22 s, Table 58 s, Yield 16 s, PortFacts 14 s, BlockPlace 14 s. tests/model: top 76 s, final 46 s,
files 50 s, table 75 s, yield 25 s, portfacts 14 s. At most 3.6 GB each. No @unsafe, holes or assumed lemmas. The kernel has no
fuel for a whole verdict of a concrete request, so tests/model/top.bend tests `sure` for any request that needs 3 smelters.
