# Best prints for pyratite, one blueprint with 1 to 6 mixers

Files: `tests/fixtures/banks/pyratite/`. Score of one copy: its tiles. "Ours now" is the calculator's answer (`explore/baseline/BASELINE.md` on t3/finish-bend-proof).

| mixers | print | tiles | cost | pyratite a second | proved size limit | smaller ones | ours now (score, cost) |
| ---: | --- | ---: | ---: | ---: | ---: | --- | --- |
| 1 | k1-4x2 | 8 | 89 | 3/4 | 8 | none | 3x3 (9, 87) |
| 2 | k2-4x3-proved | 12 | 174 | 3/2 | 12 | none | two 3x3 (21.6, 174) |
| 2 | k2-4x3 | 12 | 169 | 3/2 | 12 | none | the same |
| 3 | k3-6x3-cost298 | 18 | 298 | 9/4 | 16 | computed: 4x4, 5x3, 7x2, 8x2 none | 8x5 (40, 909) |
| 3 | k3-6x3 | 18 | 300 | 9/4 | 16 | the same | the same |
| 4 | k4-6x4 | 24 | 380 | 3 | 20 | computed: up to 5x4, 7x3, 11x2 none | 8x5 (40, 909) |
| 5 | k5-7x4 | 28 | 563 | 15/4 | 26 | computed: 7x3, 11x2, 12x2, 8x3, 6x4, 5x5, 13x2, 9x3 none | 8x5 (40, 909) |
| 6 | k6-7x5 | 35 | 592 | 9/2 | 30 | computed: those and 14x2, 7x4, 15x2, 10x3, 6x5, 16x2 none; 8x4 not found | 8x5 (40, 909) |

The size limits are `FloorPyratite.pyratite_size` of claude/bend2-floor. k2-4x3-proved is the one whose claim is proved for every arrival pattern
(model/PyraPairAny.bend); the one of cost 169 is cheaper and passed the same tests, but isn't proved.

"Computed": `explore/finder` of claude/bend2-finder went through every print in the box with small nodes, all item blocks and all places for
the ports, and none makes the full rate. Large nodes were left out there. No cost is proved least.
k3-6x3-cost298 is from the tables of claude/bend2-finder (1731dd03), which went through 6x3 and 9x2 completely: 298 is the least cost for three
mixers in 18 tiles, 169 for two in 4x3 and 89 for one in 4x2 (computed, not proved).

Found by random search and so perhaps not the best: k5 (no cheaper one in 7x4 that passes the lumps; one of cost 525 jams for good in 3 of 42 building
orders), k6 (396,029 runs in 7x5; none found in 8x4, best 1.45 of 1.9, with a large node 0.91). A large node made no print better.

What each print was tested with (all passed; `explore/pyratite/test.sh` runs it again):

- every neighbour order and unloader start for 1, 2 and 3 mixers (2, 12, 144, and 576 for the 6x3 of cost 298); for four, 200 random ones of 165,888 for 600 s, for five, 100 of 82,944 for 300 s, for six, 300 of 1,769,472 for 1200 s: always the full rate;
- supply in lumps with pauses up to 4000 ticks, each inlet by itself, all but one, and all, with the tiles as placed, reversed and in 40 to 60 random orders (`sim2 lumps`);
- supply that tries to make it fall behind (`sim2 adversary`, 24 beams, both timings): the most ever lost was 864 ticks for two mixers, 1029 for three, 1780 for four, 1877 for five, 1587 for six; after tick 6000 at most 79 more for three, 30 for four and 94 for six, and nothing when the same was tried again and again. The 4x2: `sim2 split` says exactly, for every order, that it can't lose more than one wait;
- the real game (`server-release.jar`): 13 cases each, 78,000 ticks, with other tile and neighbour orders, more supply than needed, and lumps with pauses: the same as the simulator after every tick.
