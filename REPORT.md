INTERIM (branch claude/bend-search-lim9, work in explore/search-lim9/): limits for k = 8 and 9 by the rate asked for

# Result so far
**k = 9: no print of 47 tiles or less serves any rate above 12 silicon/s for ever, however many smelters it holds.** At 48 only 4x12 and
6x8 with exactly nine smelters are left, at 49 only 7x7 with nine.
**k = 8: no print of 41 tiles or less serves any rate above 10.5/s**, nor does 2x21 = 42. Left: 6x7 with eight smelters (42), 2x22 and
4x11 with eight (44). All of this holds for EVERY rate above (k - 1) x 1.5, not from some rate on. No box has a print yet (largest R:
nothing above (k - 1) x 1.5).

## Proved
Nothing (no Bend code).

## Exhaustively computed (assumptions below)
**By touch alone (no rates, no port rules).** Smelters hand out only silicon and take none, so one gets coal and sand only from a tile it
touches that is neither smelter nor the node. A rate above (k - 1) x 1.5 needs k such smelters. small/touch.py goes through every
packing of 8 or more smelters with 2 or more tiles left (results/touch.txt); in brackets smelters: most that touch such a tile.
- fewer than 8 can: 34 (8: 2), 36 (8: 6), 38 (8: 6, 9: 2), 40 with 9 (6), 42 2x21 with 9 or 10 (6, 2), 44 with 10 (6). 35, 37, 39 hold none.
- fewer than 9 can: 38 to 43, 45, 47; 2x22 (9: 8, 10: 4); 4x11 with 10 (6); 2x23 with 10, 11 (6, 2); 2x24 with 10, 11 (8, 4);
  4x12 and 6x8 with 11 (6).

**By the search** (results/above/quick.txt; port choices tried, survivors):
| rate | box: smelters | port choices | how | left |
| --- | --- | --- | --- | --- |
| > 10.5 | 2x20: 8 | 512 | static filter | 0 |
| > 10.5 | 4x10: 8; 5x8: 8 | 2299; 2641 | 337 and 930 runs of sets, all stop or leak | 0 |
| > 10.5 | 2x21: 8; 6x7: 9; 2x22: 9 | 44245; 82; 2144 | static filter | 0 |
| > 10.5 | 4x11: 9 | 8933 | 262 runs; again with each smelter in turn unpowered (above/dark.txt) | 0 |
| > 12 | 4x11: 9; 2x23: 9; 2x24: 9 | 349; 11376; 650485 | static filter | 0 |
| > 12 | 4x12: 10; 6x8: 10 | 2378; 2497 | static filter | 0 |
Each took under a second, 2x24 69 core seconds. A run excludes only if the supply is one that P11 allows for every rate the print
could be asked for (from 1.5 x smelters up to what the block carries) and the output is at most (k - 1) x 1.5.

**Compared with claude/bend-search-thin (07f3c89).** Its limits rest on one more assumption, argued there and not proved: an outlet that hands
items out in turn can't also carry coal or sand. Mine doesn't assume it: the filter refuses such an outlet only where coal or sand surely
comes to it, all others are simulated. Both exclude 2x20 and 2x21 for k = 8 and 2x24 for k = 9; nothing contradicts. Its limits leave
4x10 for k = 8 and 4x10, 4x11 for k = 9 open, which are out here.

## A fault in the filter that others use
`ends` in explore/sat/small/src/main.rs (also at 9428f18) says an unlinked bridge end hands items to every side no CHOSEN bridge links from.
An open tile in line may still become that bridge, so the filter can drop a set that holds a good print. Found with MONO=1, fixed here
(small/src/bin/lim.rs), all rows above run after the fix. Exclusions of claude/bend-sat2 by its fail-first filter should be run again; its
boxes of 40 tiles and 2x21 for k = 8 I have redone: still out.

## R1 to R4, F1 to F3
- R2: both inlets may share a block in every row. R3: silicon was never kept off an inlet block.
- F1, F2, F3: none assumed. At k = 8 the coal inlet may be any block for rates up to 11/s, a bridge end included. Nothing rests on port_search.py.

## Only tested or sampled
- Control: asked for more than 7.5/s in 8x4 the search finds the print k6-8x4-partial of claude/bend-small.
- The filter: millions of random whole prints of 1 to 3 smelters simulated without it; it refuses none that works (results/random-prints.txt).
- The search against each print of the uncut filter alone, on small boxes (results/compare): being run again with the present program. An
  older one, which let runs without a verdict pass, reported five prints on 6x3 that a cut drops though they seemed to work; not settled yet.
- The 10x5 of claude/bend-tricks: `drift` finished two of ten settings, all orders good. The 13x4 is left to claude/bend-window2.

## Assumptions of an exclusion
1. The node takes a tile of the print. Rows by touch use only this.
2. P10: one inlet for each item, a phase conveyor above 11/s. Block rules as in explore/sat/README.md on claude/bend-sat2, "New blocks".
3. Where runs decide: a print is out if it fails in ONE neighbour order and ONE placement order (sim2, Float).
