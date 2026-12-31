NOT FINISHED: no second 28-tile print is proved. The sand half of FiveBelt.five is proved on numbers; coal is looked at next.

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
- What it gives: n <= 1203, so the smelters are at most 1003 ticks behind, less c. c is what the coal half may use, at most 108 in these laws.
  A smelter may stand still for coal (`pause_`) whenever the main line still holds after it. That is the one thing coal has to show.
- Written by explore/other/bend/gen.py (finds the case trees and the weights itself; events.py is the list of events). It can do the same for coal lines.
- explore/other/replay: the invariant after each of 37.8 million ticks of FiveBelt in sim2 with hostile supply: never broken (at most 991 ticks behind).

## Also tested
FiveBelt under supply that comes in lumps with long pauses, each inlet by itself, tiles in any building order: explore/other/lumps, 1542 runs, all recover.
sim2 adversary, 300 beams, 300 of 6912 orders, both timings: no failure, at most 1002 smelter-ticks lost.
