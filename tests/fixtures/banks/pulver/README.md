# Sand from scrap in pulverizers

Serpulo, v160.9, every machine at full speed: 1.5 sand a second each. Each print has its own power node. "Calculator" is what the site makes today
(explore/baseline/BASELINE.md), scored width x height x copies x 1.2^(copies - 1).

| pulverizers | sand/s | print | tiles | cost | calculator: tiles (score) | calculator: cost | proved least tiles |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 1.5 | k1-3x1 | 3 | 67 | 4 | 65 | 3 (claude/bend2-floor) |
| 2 | 3 | k2-4x1 | 4 | 122 | 14 | 365 | 4 (claude/bend2-floor) |
| 3 | 4.5 | k3-7x1 | 7 | 233 | 18 | 201 | 6 |
| 4 | 6 | k4-4x2 | 8 | 242 | 18 | 256 | 7 |

By computer search (claude/bend2-finder with a line for this recipe) no smaller box works, and the costs are the least for the box.

Tested with `explore/pulver/test.sh`: every neighbour order, hostile supply at 25, 50, 75 and 100 %, lumps with long pauses, tiles built in the order
of the file, reversed and at random, both timings; and in the real game 24 runs of 6000 ticks each, the same as the simulator after every tick.

The first is proved to be best (`model/PulvBest.bend`; the second in `model/PulvBest2.bend`, not checked yet) in tiles times copies; that their cost is the least is only computed.
