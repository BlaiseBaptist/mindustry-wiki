# Multi-press and silicon crucible

Serpulo, v160.9. Short forms and names are in explore/multi/mk.py; the tests are explore/multi/test.sh: every neighbour order, lumps with
long pauses, hostile supply in both timings, three building orders, and the real game tick by tick.

| print | makes | tiles | cost | calculator today (same machines) | tested |
| --- | --- | --- | --- | --- | --- |
| press-k1-3x4 | 4 graphite/s | 12 | 288 | 5x3, 15 tiles, cost 290 | all; 48 game cases |
| crucible-k1-3x4 | up to 4.5 silicon/s | 12 | 311 | 5x3, 15 tiles, cost 309 (up to 5.33/s) | all; 48 game cases |

Both use one trick: a sorter in the corner has two sides outside, so it is an inlet and an outlet (or two inlets) at once. What its item is
goes straight through into the machine, everything else turns off to the side. It holds nothing, so nothing can block in it.

The crucible in 3x4 stops at 4.5/s only since the law puts a plain conveyor behind an outlet that isn't a belt.
