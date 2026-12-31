# Best prints for blast compound

| mixers | print | tiles | cost | blast compound a second | smaller ones | calculator now (tiles, score, cost) |
| ---: | --- | ---: | ---: | ---: | --- | --- |
| 1 | k1-4x2 | 8 | 61 | 0.75 | none, computed | 4x2 (8, 8, 61) |
| 2 | k2-2x6 | 12 | 117 | 1.5 | none, computed | two 4x2 (16, 19.2, 122) |

"Computed": explore/finder of claude/bend2-finder searched every smaller box completely, and no print of the same size costs less.

Tested with `sh explore/blast/test.sh` (JAR set), all passed: steady supply for 1200 s, every order of the neighbours; lumps with pauses up to 4000 ticks, each
inlet by itself and several, with the tiles as placed, reversed and in 60 random orders; the search for a supply that breaks it, both timings,
three building orders; and 8 cases of 6000 ticks each in the real game, the same after every tick.
