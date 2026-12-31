# Best prints for surge alloy, one blueprint with 1 to 6 smelters

Files: `tests/fixtures/banks/surge/`. Score of one copy: its tiles. "Calculator now" is its answer in `explore/baseline/BASELINE.md`.
All prints are for full speed: 0.8 surge alloy a second for each smelter. Each has its own small power node.

| smelters | print | tiles | cost | smaller ones | calculator now (score, cost) |
| ---: | --- | ---: | ---: | --- | --- |
| 1 | k1-5x3 | 15 | 243 | **proved** none (`SurgeBest.best_one`) | 5x3 (15, 243) |
| 2 | k2-6x4 | 24 | 491 | size **proved** least (`FloorSurge.surge_size`) | two 5x3 (36, 486) |
| 2 | k2-6x4-cheap | 24 | 488 | the cheapest found; not proved least | |
| 2 | k2-8x3 | 24 | 532 | another shape | |
| 3 | k3-9x4 | 36 | 775 | proved: none below 33. Computed: none in 11x3 and 7x5 | three 5x3 (64.8, 729) |
| 3 | k3-6x6 | 36 | 878 | another shape | |
| 4 | k4-8x6 | 48 | 1150 | proved: none below 42; see below | four 5x3 (103.68, 972) |

- "Computed" for 11x3 and 7x5: `explore/finder` of claude/bend2-finder a7fe78f0 went through every print of the box with small nodes. 34 tiles
  are only 17x2 and 34x1, where no smelter fits.
- The cost for one smelter is the least by the same complete search of the 5x3 (computed, not proved). The other costs are the best found.
- The prints for three come from `explore/surge/search`, random changes with a simulator. It finds prints; where it finds none, that proves nothing.

## What each print was tested with

- every neighbour order and unloader start, or 300 random ones where there are more, 1200 s each: full rate, and no smelter stood still in the second half;
- `sim2 forever`: the state repeats at full speed (Nominal timing);
- `sim2 lumps`: supply in lumps with long pauses, each inlet by itself and several, tiles as placed, reversed and in 60 random orders: always back at full speed;
- `sim2 adversary`: supply that tries to make it fall behind, 8 beams and 3 stages, both timings, tiles as placed, reversed and shuffled: no failure;
- the real game (`server-release.jar`): 7 cases of 14,400 ticks, with other neighbour and tile orders and more supply than needed: the same as the
  simulator after every tick.

The 8x6 for four: `sim2 adversary` reported a failure (Float, tiles as placed, seed 1): 6 smelter-ticks lost in 4 million. It is none: with the
same supply for 256 million ticks (`surge follow`) the loss stays at 534 smelter-ticks, all of it from the start. 300 of its 3,981,312 orders were run.
Its lead inlet is a phase conveyor, linked to nowhere, since 12.8 lead a second is more than the 11 of the other blocks.
