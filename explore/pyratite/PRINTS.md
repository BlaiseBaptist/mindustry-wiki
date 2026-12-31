# Best prints for pyratite, one blueprint with 1 to 4 mixers

Files: `tests/fixtures/banks/pyratite/`. Score of one copy: its tiles. "Ours now" is the calculator's answer (`explore/baseline/BASELINE.md` on t3/finish-bend-proof).

| mixers | print | tiles | cost | pyratite a second | smaller ones | ours now (score, cost) |
| ---: | --- | ---: | ---: | ---: | --- | --- |
| 1 | 4x2 | 8 | 89 | 3/4 | **proved** none: `PyraSize.eight` | 3x3 (9, 87) |
| 2 | 4x3 | 12 | 169 | 3/2 | computed: 3x3, 5x2 none | two 3x3 (21.6, 174) |
| 3 | 6x3 | 18 | 300 | 9/4 | computed: 4x4, 5x3, 7x2, 8x2 none | 8x5 (40, 909) |
| 4 | 6x4 | 24 | 380 | 3 | computed: up to 5x4, 7x3, 11x2 none | 8x5 (40, 909) |

"Computed": `explore/finder` of claude/bend2-finder went through every print in the box with small nodes, all item blocks and all places for
the ports, and none makes the full rate. Large nodes were left out there. For two and more the costs are the best found, not proved least.
Five and six: nothing yet below 8x5; five mixers have no print in 7x3, 11x2, 12x2, 8x3, 6x4, 5x5, 13x2, 9x3, six none in those and 14x2, 7x4, 15x2, 10x3, 6x5, 16x2 (computed).

What each print was tested with (all passed; `explore/pyratite/test.sh` runs it again):

- every neighbour order and unloader start for 1, 2 and 3 mixers (2, 12, 144); for four, 300 random ones of 165,888; 1200 s each, 0 ticks lost at the end;
- supply in lumps with pauses up to 4000 ticks, each inlet by itself, all but one, and all, with the tiles as placed, reversed and in 60 random orders (`sim2 lumps`);
- supply that tries to make it fall behind (`sim2 adversary`, 24 beams, both timings): the most ever lost was 864 ticks for two mixers, 1013 for three, 1780 for four, and no more after that. The 4x2: `sim2 split` says exactly, for every order, that it can't lose more than one wait;
- the real game (`server-release.jar`): 13 cases each, 78,000 ticks, with other tile and neighbour orders, more supply than needed, and lumps with pauses: the same as the simulator after every tick.
