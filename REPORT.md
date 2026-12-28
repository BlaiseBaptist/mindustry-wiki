FINISHED, but Runs(7, q) is NOT proved. Proved: all of it except that one print keeps up, which is now a single claim about it.
No failing luck, supply or request was found.

Branch claude/bend-seven: t3/bend-laws-snapshot 441c079 with claude/bend-three 37d531c merged. Law, Blocks and Table unchanged.

## Proved in Bend: model/SevenRuns.bend (--verdict: ALL PROOFS CHECK, 50 s). No @unsafe, no holes
- seven_runs(own_rates: AllKeepUp(), all_rates: AllKeepUp(), +q, +want: F.Wants(q), fit: Supply.Fits(q)) -> Tb.Runs(7n, q)
  For every request and its number of copies. AllKeepUp(), the same claim twice, is the HYPOTHESIS and is not proved: for every r
  up to 10.5 silicon a second and all supplies c >= r, s >= 2 r with c <= 11, s <= 30, for every luck, Behind.Steady holds of
  the print's starts. Copies, budgets, what the print draws and every supply L.offers allows are settled.
- frugal7(+r, +l) -> H.Frugal(..): the print draws no more than r coal and 2 r sand a second, for every luck.
- offered7(+w, +cb, +sb, rs, +x, +y, +ok: M.Yes(L.offers(..))) -> Offered(w, rs): what may be offered is c >= w, s >= 2 w, in the caps.
- three_marks(~S, ~step, ~work, ~E, ~G, ~Inv, ~coal, ~sand, ~group, ~owed, ~per, ~cf, ~sf, ~gf, ~most, ~turn, ~coal_fits,
  ~sand_fits, ~group_fits, +e, +g, +s, +i) -> H.Behind(..): Behind.counted_by with a third count, for any machine. In a tick it
  may do worse than the lag if coal or sand as a whole is at least as far under its mark.
- arrivals_bring(+parts, +t, +to, +dir, +back, +item, +unit, +level, +w, +came, +asked, +enough: T.Le(asked, came)) -> Brought(..)
  For every plant and ANY arrivals: all of `asked` was placed or waits, or the backlog is at its cap. feed_brings is the law's feed.
- item_line(+each, +unit, ..): from Brought and an item's books over a tick to the count's line. The books are a premise.
- tests/model/sevenruns.bend (ALL PROOFS CHECK, 51 s): a machine that only the third count explains, a feed that brings too
  little refuted, seven_runs at the full rate and at 0.01 a second. Three spoilt copies of SevenRuns.bend fail, an unspoilt one checks.

## The invariant, tested and not proved: explore/seven/INVARIANT.md
- Where items share a way: unloader 8 carries all coal and sand of A and E, 9 of its 11 items a second, out of B. Silicon leaves
  through the same gates as coal comes in, but gates hold nothing.
- Plain totals of coal and sand fail: B can wait for sand while all others are full. A third count, P = sand of B + 0.7 (sand of A
  and E) with the crafts and two unloader timers, closes that. Marks: coal 2600, sand 1290, P 300.

## Computed and tested (explore/seven/sim, C; equal to the compiled B.step in the whole state)
- compare.py: 2,250,000 ticks equal, then 2,250,000 more with sand up to 30 a second.
- hunt.c, about 100,000 runs found by hill climbing over supply, luck, order and timing: every condition keeps some room; the least
  is 9 (sand at its cap), 10 (idle for sand), 66, 75 and 174. The first two are tight: half an item.
- runs.c, steady supplies: 8,112 runs of 60,000 ticks and 548 of 600,000, most of them within 6 % of the use: at most 1,774 behind.
- Broken variants fail: no third count, weight 0.5, each mark moved, unloaders of 10, 9 and 8 a second.

## Gaps
1. AllKeepUp: the three conditions of INVARIANT.md for all reachable states, the books of coal and sand over B.step, and Sells. Its
   last section lists the facts needed. They are timing facts of three unloaders; I found no invariant that one tick keeps.
2. One-tick tests from abstract states were asked for and NOT done, for want of such an invariant.
3. Supply: the counts need only "at least what is asked" (proved). The conditions also depend on how fast items can come: tested
   to 11 coal and 30 sand a second, not for bursts of one item in every tick. Frugal needs the law's rate as an upper bound.
4. quick_runs (claude/bend-timing) was not run: its list of starts multiplies all neighbour orders, far too many here, and it settles
   one request at a time.
5. No other print of 40 tiles for k = 7 was found in the repository; I did not search for one.
