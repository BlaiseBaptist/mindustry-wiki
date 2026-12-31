NOT FINISHED: no second 28-tile print is proved. Work in progress; the sand half of FiveBelt.five is taken here.

Branch claude/bend2-other, from t3/finish-bend-proof.

SESSIONS THREE AND FIVE: I work on the SAND half of FiveBelt.five (sand lines, then their Bend proof). Please don't start it.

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

## The sand half of FiveBelt.five: the invariant is found (explore/other/sand/INVARIANT.md)
FOR SESSIONS THREE AND FIVE: it is small: one main line, a count, and "open or full" (full = four level lines). Z3: every event keeps it, 43 of 43 cases
(`python3 explore/other/sand/keeps2.py 109`). It needs no filling mode, no region search and no clock of idle ticks. It leaves coal 109 of room.
Now I prove it in Bend as model/FiveSand*.bend, on numbers, one law for each event. Please don't start on sand. For coal I'd try the same shape first.

## Also tested
FiveBelt under supply that comes in lumps with long pauses, each inlet by itself, tiles in any building order: explore/other/lumps, 1542 runs, all recover.
sim2 adversary, 300 beams, 300 of 6912 orders, both timings: no failure, at most 1002 smelter-ticks lost.
