INTERIM (branch claude/bend-search-lim9, work in explore/search-lim9/): exhaustive limits for k = 9

# Result so far
**No print of 47 tiles or less makes 9 x 1.5 = 13.5 silicon/s for ever, however many smelters it holds.** At 48 only 4x12 and 6x8 with
exactly nine smelters are left, at 49 only 7x7 with nine; those runs are under way.
**For k = 8: no print of 41 tiles or less with nine or more smelters makes 12 silicon/s.** So there a k = 8 print has exactly 8 smelters
(that case is the task of claude/bend-sat2), and with nine needing 42 or more, the step from 9 to 8 holds.

## Proved
Nothing (no Bend code).

## Exhaustively computed (assumptions below)
A smelter gets coal and sand only from a tile it touches that moves items: smelters hand out only silicon and take none. So a print makes
at most 1.5/s for each smelter that touches a tile that is neither smelter nor the node. small/touch.py goes through all
packings of 8 or more smelters with 2 or more tiles left (results/touch.txt). "Fed" = most smelters that touch such a tile.

| area | boxes | smelters in the box: fed at most | 13.5/s |
| --- | --- | --- | --- |
| 38 | 2x19 | 8: 6, 9: 2 | out |
| 39, 41, 43, 45, 47 | hold at most 8 (5x9) | 8 | out |
| 40 | 2x20; 4x10; 5x8 | 8: 8, 9: 4; 8: 8, 9: 6; 8: 8 | out |
| 42 | 2x21; 6x7 | 9: 6, 10: 2; 9: 8 | out |
| 44 | 2x22; 4x11 | 9: 8, 10: 4; **9: 9**, 10: 6 | 4x11 with 9: 1134 port choices, no static candidate |
| 46 | 2x23 | **9: 9**, 10: 6, 11: 2 | 9: 18568 port choices, no static candidate |
| 48 | 2x24 | **9: 9**, 10: 8, 11: 4 | 9: 650485 port choices, no static candidate: out |
| 48 | 4x12; 6x8, 10 smelters | **10: 10**, 11: 6 (both) | 4358 and 3280 port choices, no static candidate: out |
| 48 | 4x12; 6x8, 9 smelters | 9: 9 | open: 2.06 and 2.48 million port choices, running |
| 49 | 7x7 | 9: 9 (no tenth fits) | open: 5.06 million port choices, to run |

In 4x11 and 2x23 all nine must run at full speed, so the filter may ask that of each. Both were run with my cuts and without
(results/small-boxes.txt). For k = 8 with nine smelters the first open box is 6x7 = 42 (6 packings feed 8).

## R1 to R4, F1 to F3
- R2 (ports may share a block): redone with both inlets on one block. The rows by touch alone use nothing about ports.
- R3: silicon was never kept off an inlet block, nothing to redo.
- F1 (unloaders take only from smelters): not assumed. F2 (an inlet up to 11/s is no bridge end): not assumed, and no such
  inlet at k = 9. F3 (a phase inlet is an end): not assumed, linked ones are tried. The same holds for explore/sat/small
  on claude/bend-sat2, from which my filter comes. Nothing rests on port_search.py.
- k as "13.5/s", not "9 smelters with power": all rows above say that. With ten smelters
  the filter asks that nine can be fed and emptied and that the ways carry 13.5/s in total; one may idle, be unpowered, or all run slower.

## Only tested or sampled
- The 10x5 (claude/bend-tricks): drift runs under way, no failure so far. The 13x4 is left to claude/bend-window2.
- The filter: 1,088,814 random whole prints of 1 and 2 smelters (one or none to spare) simulated without it; 3241 work, it refuses none
  (results/random-prints.txt). With cuts off it keeps as many prints as the program of claude/bend-sat2 (1578 on 6x2, 16 on 11x2).
- The new search against each print of the uncut filter alone, on 6 small boxes (results/compare): none lost that works.

## Assumptions of an exclusion
1. The node takes a tile of the print. That and the touch rule are all that 38 to 43, 45 and 47 use.
2. P10: one coal and one sand inlet; 13.5 and 27 items/s are both above 11/s, so both inlet blocks are phase conveyors.
3. explore/sat/README.md on claude/bend-sat2, "New blocks", for the block rules of the static filter (44 and 46).
