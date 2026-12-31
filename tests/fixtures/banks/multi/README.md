# Multi-press and silicon crucible

Serpulo, v160.9. Short forms and names are in explore/multi/mk.py; the tests are explore/multi/test.sh: every neighbour order, lumps with
long pauses, hostile supply in both timings, three building orders, and the real game tick by tick.

| print | makes | tiles | cost | calculator today (same machines) | tested |
| --- | --- | --- | --- | --- | --- |
| press-k1-3x4 | 4 graphite/s | 12 | 288 | 5x3, 15 tiles, cost 290 | all; 48 game cases |
| crucible-k1-3x4 | up to 4.5 silicon/s | 12 | 311 | 5x3, 15 tiles, cost 309 (up to 5.33/s) | all; 48 game cases |
| crucible-k1-5x3 | up to 5.33 silicon/s | 15 | 309 | the same size and cost | all; 48 game cases |
| crucible-k2-8x3 | up to 10.67 silicon/s | 24 | 615 | score 36 | all; 48 game cases |
| crucible-k2-6x4 | up to 10.67 silicon/s | 24 | 613 | score 36 | all; 48 game cases |
| crucible-k2-6x4-one-out | up to 10.67 silicon/s | 24 | 614 | score 36 | see below |
| crucible-k2-6x4-proof | up to 10.67 silicon/s | 24 | 620 | score 36 | no belt for inputs inside, a way out for each crucible: the print the proof is about |
| crucible-k2-6x4-to-9.33 | 9.33 silicon/s | 24 | 612 | score 36 | **fails** with lumps (21 of 22 building orders lose a little for good); the rest passes |

24 tiles is the least there is for two crucibles (FloorCrucible.crucible_silicon_size). crucible-k2-6x4-one-out is made by hand to be easy to
prove: the only thing in it that holds items besides the crucibles is one belt for pyratite and the belt that takes the silicon of both away.
A 5x3 of cost 307, which the finder gives, is not here: it delivers only 5.25/s and loses for good after a long pause.

Both use one trick: a sorter in the corner has two sides outside, so it is an inlet and an outlet (or two inlets) at once. What its item is
goes straight through into the machine, everything else turns off to the side. It holds nothing, so nothing can block in it.

The crucible in 3x4 stops at 4.5/s only since the law puts a plain conveyor behind an outlet that isn't a belt.
