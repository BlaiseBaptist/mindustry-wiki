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
| crucible-k2-6x4-proof | up to 10.67 silicon/s | 24 | 620 | score 36 | all; 48 game cases. No belt for inputs inside, a way out for each crucible: the print the proof is about |
| crucible-k2-6x4-to-9.33 | 9.33 silicon/s | 24 | 612 | score 36 | **fails** with lumps (21 of 22 building orders lose a little for good); the rest passes |
| crucible-k3-9x4 | up to 14.67 silicon/s | 36 | 1021 | score 64.8 | all; 48 game cases (1) |
| crucible-k3-10x4 | up to 16 silicon/s | 40 | 1082 | score 64.8 | all; 48 game cases |
| crucible-k4-13x4 | up to 21.33 silicon/s | 52 | 1443 | score 80 | all; 48 game cases (2) |
| press-k2-6x4 | up to 7.33 graphite/s | 24 | 576 | 7x4, 28 tiles, cost 670 | all; 48 game cases |
| press-k3-10x4 | up to 12 graphite/s | 40 | 1051 | score 64.8 | all; 48 game cases |

(1) Its rate is less than three crucibles can do, so they pause now and then; the test looks at 20000 ticks and counted 63 to 74 lost
ticks where it allows 60, at the edges. With 200000 ticks it finds nothing.
(2) At full speed the coal belt has only 0.33 a second to spare, so after a long pause it takes more than 5.5 minutes to be back at full
speed (3 of 22 building orders lost up to 224 of 80000 ticks then). Given 55 minutes it always is.

From three machines on an unloader without a setting stands between two neighbours and evens out all their inputs at once. Sand for more
than 14.67 silicon a second and coal for more than 7.33 graphite don't fit on one titanium belt (11 a second); they come through a phase
conveyor. Its end takes nothing back from the machines beside it, and gives nothing in the direction it comes from.

## Best answers known, score by rate

| machines | silicon/s | best here | calculator | graphite/s | best here | calculator |
| ---: | ---: | --- | ---: | ---: | --- | ---: |
| 1 | 4.5 / 5.33 | 12 / 15 | 15 | 4 | 12 | 15 |
| 2 | 10.67 | 24 | 36 | 7.33 / 8 | 24 / 28 (calculator's 7x4) | 28 |
| 3 | 14.67 / 16 | 36 / 40 | 64.8 | 12 | 40 | 64.8 |
| 4 | 21.33 | 52 | 80 | 14.67 / 16 | 57.6 (two 6x4) / 67.2 (two 7x4) | 67.2 |
| 5 | 26.67 | 86.4 (two 9x4) | 96 | 20 | 96 (two 10x4) | 155.5 |
| 6 | 32 | 96 (two 10x4) | 117 | 24 | 96 (two 10x4) | 121 |

24 tiles is the least there is for two crucibles (FloorCrucible.crucible_silicon_size). crucible-k2-6x4-one-out is made by hand to be easy to
prove: the only thing in it that holds items besides the crucibles is one belt for pyratite and the belt that takes the silicon of both away.
A 5x3 of cost 307, which the finder gives, is not here: it delivers only 5.25/s and loses for good after a long pause.

Both use one trick: a sorter in the corner has two sides outside, so it is an inlet and an outlet (or two inlets) at once. What its item is
goes straight through into the machine, everything else turns off to the side. It holds nothing, so nothing can block in it.

The crucible in 3x4 stops at 4.5/s only since the law puts a plain conveyor behind an outlet that isn't a belt.
