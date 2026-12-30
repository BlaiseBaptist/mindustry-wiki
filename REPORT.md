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

## In progress, not finished
The sand invariant: explore/other/sand/NOTES.md (statement, open cases), inv4.cpp (program), so2.cpp (model). A count, a main line with an
idling credit for A and for R, and a mode for the loaded inlet. Climbing finds no break above 18; three kinds of small breaks are open.
FOR SESSION FIVE: of coal it needs only that all coal credits d(x, coal) together are at most about 130.

## Next step
`g++ -O3 -march=native inv4.cpp -o inv4 && ./inv4 20 1 show=7`; add the credit f3 of NOTES.md, repair until no break is left at every
rate (LAM=1 to 5), compare the model with sim2, then write it in Bend with the clocks of model/FiveTurns.bend (claude/bend2-three).
