# Best prints for blast compound

| mixers | print | tiles | cost | blast compound a second | smaller ones | calculator now (tiles, score, cost) |
| ---: | --- | ---: | ---: | ---: | --- | --- |
| 1 | k1-4x2 | 8 | 61 | 0.75 | none, computed | 4x2 (8, 8, 61) |
| 2 | k2-2x6 | 12 | 117 | 1.5 | none, computed | two 4x2 (16, 19.2, 122) |
| 3 | k3-6x3 | 18 | 170 | 2.25 | none, computed | three 4x2 (24, 34.56, 183) |
| 4 | k4-6x4 | 24 | 257 | 3 | search running | 6x7 (42, 42, 535) |
| 5 | k5-7x4 | 28 | 417 | 3.75 | not searched | 7x8 (56, 56, 939) |
| 6 | k6-7x5 | 35 | 712 | 4.5 | not searched | 12x5 (60, 60, 363) |

"Computed": explore/finder of claude/bend2-finder searched every smaller box completely, and no print of the same size costs less.
k4-6x4, k5-7x4 and k6-7x5 are the 6x4, 7x4 and 7x5 of claude/bend2-metaglass with mixers for the kilns, spore pods for lead and pyratite for sand
(in k6-7x5 the other way round; both ways work).

Tested with `sh explore/blast/test.sh` (JAR set), all passed: steady supply for 1200 s, every order of the neighbours; lumps with pauses up to 4000 ticks, each
inlet by itself and several, with the tiles as placed, reversed and in 60 random orders; the search for a supply that breaks it, both timings,
three building orders; and 8 cases of 6000 ticks each in the real game, the same after every tick.

For k6-7x5 test.sh says "leak": the linked phase conveyor that the test puts outside for the supply stands beside the sink of an outlet. It gives
that sink nothing, and the rate is the full 4.5. All its other tests passed.
A 6x6 with six mixers was dropped: it makes 4.5 a second with steady supply, but stops for good when the spore pods pause now and then.
