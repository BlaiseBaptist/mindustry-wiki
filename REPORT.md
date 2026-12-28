INTERIM (rules P8-P11) — branch claude/bend-pattern2; all code in explore/pattern

First prints with block ports (P9), one coal and one sand inlet (P10), run in the REAL game
(600 s, second half measured, exact and full supply, all at full speed):
k=1 2x3=6, k=2 5x2=10, k=3 8x2=16, k=4 11x2=22. JSON in explore/pattern/json, text in prints/.
Inlets there may sit on a smelter ("x","y" = the smelter's edge tile, "from" = the side) or on a
phase conveyor; tests/model-banks.mjs refuses those, explore/pattern/real.mjs runs them (it adds
the outside titanium conveyor / powered phase hop). The search for larger k is running.
