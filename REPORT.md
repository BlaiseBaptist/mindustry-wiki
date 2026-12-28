INTERIM: session "final", branch claude/bend-rate. The text below is still that of claude/bend-final.

One top theorem for every silicon request, for designs and blueprint files: model/Top.bend, Final.bend, Files.bend,
Table.bend (from the snapshot at 5e0e27d, adapted; k = 2 is the 2x6 of cost 127), their tests and table_swap.bend. Yield.bend and
PortFacts.bend are unchanged. The snapshot's Calm, Every, Handover and Replay are merged, not rechecked.
F = Final, W = Files, X = Table, Y = Yield, L = Law. `F.loose(q, d, n)` is `L.works(q, d, n)`, by definition.
## The main theorem (model/Top.bend)
    law top:        for +q: R.Request, run: Run(q), rooms: Rooms(F.needed(q)).  F.Verdict(F.loose, q)
    law top_files:  for +m: W.Measure, and the same.                            W.Verdict(m, F.loose, q)
    law plain, plain_files: the same without `rooms`
    law sure: for K, listed(K) (1 to 10), a, p, c, s, fit: Supply.Fits(ask(a, p, c, s)), needed(ask(a, p, c, s)) == K.
      X.Runs(K, ask(a, p, c, s)) -> Rooms(K) -> F.Certain(F.loose, ask(a, p, c, s))
Verdict: Certain (d in n copies meets L.works; none in any number of copies has a lower score, or the same with fewer copies); Gap
(such d and n, and a strictly better limit `low` on all rivals); Unserved (nothing serves q); Blank (q asks nothing); Unknown (never here).
For files the winner is the bytes with ports, grid links and copies, and the rivals are all files with any of those.
## Its open arguments: all of them
1. Run(q) = Y.Wants(q) -> Supply.Fits(q) -> X.Runs(pick(q), q). Law.runs and Law.keeps of ONE print, the one the table picks for q
   (1 to 10), in the copies used. All ten are needed to cover all q. Asked only if q wants something and coal and sand suffice.
2. Rooms(K) = Room(j, a) for the j below, K = needed(q). Room(j, a): for every q, d, n with Y.Wants(q), n > 0, F.share_needs(q, n) = j
   and L.works(q, d, n), F.area(d) >= a. share_needs(q, n) = needed(M.split(q, n - 1)): the smelters ONE copy's share of q needs, not
   those it holds; j = ceil(K / n) (`F.share_exact`). Asked only where the proved limit is too low:
       K    1, 2   3    4    5    6    7    8    9    10               11 up
       j    none   3    4    5    6    7    8    9    10 and 5         none
       a           18   24   28   35   40   45   54   60 and 25
   With these K = 1 to 10 are Certain (`sure`). Each a is the least that gives it. No Room is proved. If one is false, `plain` holds.
   WRONG by tests, not by proof: Room(9, 54), as a legal 10x5 of 50 tiles for nine smelters makes its full rate in the tick model
   (claude/bend-tricks, 21d4600), and Room(6, 35), as session small's k6_8x4 (629f8c1) serves 7.5 to 7.95 a second on 32 tiles
   there. L.works is proved for neither; where it holds the Room is false (`room_against`) and `top` and `sure` say nothing for
   that K. Room(7, 40), (8, 45), (10, 60) are doubtful for the same reasons. Limits by rate follow on claude/bend-rate.
   The form before this one counted powered smelters and was FALSE: `counted_false` refutes m = 3, a = 18 with session shared's
   idle_two (3 powered, 16 tiles), `counted_false_6` m = 6, a = 35 with k6_8x4, `counted_false_10` m = 10, a = 60 (10 powered,
   52 tiles): the legal part of L.works only. That idle_two and k6_8x4 also run was only tested, by those sessions, in the tick model.
## The Rooms against designs with idle smelters (tests/model/top.bend, proved)
Filed print k with idle powered smelters beside it. Legal for the filed request, and its share needs j = k (`one_k_shows`, `most_k_shows`):
       k                       1         2         3         4         5
       a asked                 8         12        18        24        28       (k = 1, 2: no Room, the area of the print)
       one: powered, area      2, 12     3, 16     4, 24     5, 32     6, 36
       most: powered, area     12, 56    12, 56    9, 54     11, 56    10, 52   (below 60, found by hand; more may fit)
`beside_stands`: for any design of at least a tiles, any tiles beside it, any q, n and j, what Room(j, a) asks holds. So smelters beyond
j ask nothing more. This shows that the Rooms survive these designs, NOT that they are true. That these designs run is not shown.
## Proved in Bend, no assumption
- Yield and Thrift. Too little coal or sand is Unserved (`F.starved`). Blank comes first, also without coal or sand.
- Size(Works, limit): limit(share_needs(q, n)) <= F.area(d) for what serves q in n copies. `F.by_share` gets it from the count by
  powered smelters (`F.Power`) for a rising limit. Proved: `F.tight_size` for L.works, 4m+2+ceil((m+1)/14) with 7 raised to 8 and
  11 to 12 (a smelter needs two rows and columns); `F.counted_size` for `F.spread` = L.works and Pf.ports_differ, one tile higher.
- K = 1 and 2 are Certain from Run alone (also `F.best_one`, `F.best_two`, `W.best_one`, `W.best_two`).
- The order, the finite search for the limit, the choice from the table, legality, area and file of each print.
- General: `F.answer`, `W.answer` (any stricter rule, limit least at 1, table), `F.best`, `W.best`, `F.best_counted`, `F.best_searched`.
## Without any Room (`plain`): score, best print and lower limit
K = 1 to 10 checked by the kernel, the rest F.grade run compiled; all 30 agree with a separate brute force in exact fractions.
1: 8 certain, 2: 12 certain, 3: 15..18, 4: 19..24, 5: 23..28, 6: 27..35, 7: 31..40, 8: 35..45, 9: 39..54, 10: 43..60, 11: 47..84,
12: 51..84, 13: 55..96, 14: 60..96, 15: 64..108, 16: 68..108, 17: 72..129.6, 18: 76..129.6, 19: 80..144, 20: 84..144,
21: 88..172.8, 22: 92..194.4, 23: 96..194.4, 24: 100..194.4, 25: 104..233.28, 26: 108..233.28, 27: 112..233.28, 28: 117..259.2,
29: 121..259.2, 30: 125..259.2
- The filed 9x6 and 10x6 have two outlets on one block and fail ports_differ. Certain says nothing about cost (`F.with_cost` needs its own argument).
## Verdicts seen (`--verdict`, ALL PROOFS CHECK for each)
model: Top 53 s, Final 17 s, Files 22 s, Table 37 s; tests/model: top 78 s, final 44 s, files 45 s, table 54 s, table_swap 54 s.
Yield, PortFacts, BlockPlace and their tests did not change and were checked before. At most 3.9 GB each. No @unsafe, holes or
assumed lemmas. The kernel has no fuel for a whole verdict of a concrete request.
