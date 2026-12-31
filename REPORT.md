NOT FINISHED: no second 28-tile print is proved. The sand half of FiveBelt.five is proved on numbers; coal is open.

Branch claude/bend2-other, from t3/finish-bend-proof.

SESSIONS THREE AND FIVE: the SAND half of FiveBelt.five is below, ready to use.

## Proved in Bend (verdict seen: ALL PROOFS CHECK)
- model/PentaPrint.bend: `not_good : Tb.Good(5n, penta()) -> Empty` and `ports : KeepUp.TwoPorts(penta())`. penta() is candidate
  k5-7x4-4, the print with the most room in every test. Its coal inlet is also an outlet, which Table.Apart forbids.

## Computed or tested only
- Seven of the 37 candidates on claude/bend2-five share an inlet and an outlet tile (0, 1, 4, 7, 234, 235, 237), so they can't be Good.
- Of the legal ones, only prints of FiveBelt's own shape (16, 18, 32, 34) have unloaders with guaranteed slack for coal and for sand.
  explore/other/survey: a search for legal prints with such slack, 7x4 not complete, 14x2 not started. So "every 28-tile print
  shares the difficulty" is not shown yet.
- Sand of FiveBelt alone (explore/other/sand/pol.cpp): with every smelter free to pause for coal at any time, a smelter lacked sand
  only at L <= 846, at each rate tried. The coal half on claude/bend2-five needs only 1030. So sand can be proved without coal.
- explore/other/fit/cap.py: the coal lines with the cap lowered from 1344 to 1250 still break by 7 to 30 after a minute of fitting.

## The sand half of FiveBelt.five: proved on numbers (every verdict seen: ALL PROOFS CHECK)
FOR SESSIONS THREE AND FIVE: sand is done as arithmetic. What remains of it is to feed these laws with the visits of FiveState.
- model/FiveSand.bend: `Inv` (what the letters mean is in its head; the reasons are in explore/other/sand/INVARIANT.md), `Stock`, `start` (the empty print).
- One law for each event, Inv before it to Inv after it; the facts it needs are one `Data` with the event's name, all as `<=`:
  FiveSandIdle (`calm` for work and running clocks, `idle_l` .. `idle_e` without sand, `pause_l` .. for any other reason), FiveSandTick (`tick`),
  FiveSandSix (`six_no`, `six_ha`, `six_ra`, `six_hr`, `six_rh`), FiveSandEight (`eight_no`, `eight_hr` ..), FiveSandEnd (`end_no`, `end_e`, `end_h`, `end_l`,
  `out_send`, `out_wait`). tests/model/fivesand.bend uses them.
- What it gives: n <= 1225, so the smelters are at most 1025 ticks behind, less c. c is what the coal half may use, at most 130 in these laws.
  A smelter may stand still for coal (`pause_`) whenever the main line still holds after it. That is the one thing coal has to show. No argument is open in
  them, but they speak of numbers: that the print's own visits are these events is not proved yet.
- Written by explore/other/bend/gen.py (finds the case trees and the weights itself; events.py is the list of events). It can do the same for coal lines.
- explore/other/replay: the invariant after each of 36.6 million ticks of FiveBelt in sim2 with uneven supply: never broken (at most 991
  ticks behind). It can't see the clocks of 6 and 8, P's turn and O's beat, so there it tests a slightly weaker form.

## What is missing: coal, and a warning about it (tested, not proved)
- Coal must never let anyone stand still when the smelters are 1025 ticks behind (less c, less what A and R still lack of sand). Beyond that, sand that is needed
  can be thrown away: L, H and E full, A and R nearly empty is 1027. The 1030 that session five's coal lines assume is too much for these laws.
- Found by a beam search on sim2 (explore/other/replay/src/bin/push.rs, 8 seeds, about 5 minutes in all): at most 1003.
  A search can miss worse cases. If 1003 is near the truth, there is room for about 20 ticks, not more.
- How the worst runs go: above 960 behind, L and A hold 350 to 400 each, H, R and E share 200 to 240, and again and again R or E runs dry for 5 to 10 ticks before its
  turn at 8. (My guess at one cause, not checked: 8 finds all three equal and moves nothing.) So coal needs credits for R and E that come back while h + r + e is below about 240.
- explore/other/coal/co.cpp: the coal half alone with blocks in any order. It reaches 975 in 45 seconds, less than sim2 does, so as a search it is weak.

## Also tested
FiveBelt under supply that comes in lumps with long pauses, each inlet by itself, tiles in any building order: explore/other/lumps, 1542 runs, all recover.
sim2 adversary, 300 beams, 300 of 6912 orders, both timings: no failure, at most 1002 smelter-ticks lost.
