INTERIM (branch claude/bend-search-lim9, work in explore/search-lim9/): exhaustive limits for k = 9

# Result so far
**Nine running smelters need at least 48 tiles.** Boxes 48 (24x2, 12x4, 8x6) and 49 (7x7) are being searched.
In particular 38, 39, 40 and 41 are out, so nine smelters need 42 tiles or more: the step the k = 8 limit waits for.

## Proved
Nothing (no Bend code).

## Exhaustively computed (a Rust program; assumptions below)
| area | boxes that hold 9 smelters | result |
| --- | --- | --- |
| 38 | 19x2 | no tiling lets all nine touch a tile that isn't a smelter or the one node |
| 39, 41, 43, 45, 47 | none (3 high and 9x5 hold 7 or 8; 41, 43, 47 are prime) | |
| 40 | 20x2, 10x4 | as 38 |
| 42 | 21x2, 7x6 | as 38 |
| 44 | 22x2: as 38. 11x4: 27 tilings with inert tiles, 716 port choices | none passes the static filter: excluded without timing |
| 46 | 23x2: 363 tilings with inert tiles, 18568 port choices | none passes the static filter: excluded without timing |

Each row was run twice, with my added cuts and without (results/small-boxes.txt): the same answer, under a second a box.
38 to 42 are pure geometry: ports, rates, blocks and rules about them play no part, only that the node takes a tile and
each running smelter touches a block that moves items. Prints with 10 or 11 smelters of which 9 run don't fit up to 47
either: at most 6 of them touch such a tile (small/ten.py, results/extra-smelters.txt).

## R1 to R4, F1 to F3
- R2 (ports may share a block): all rows above redone with both inlets on one block. Inlet = outlet needs no extra case:
  both inlets are phase conveyors; a linked one hands nothing out here, an end hands its coal or sand to the outlet as well.
- R3: silicon was never kept off an inlet block, nothing to redo.
- F1 (unloaders take only from smelters): not assumed. F2 (an inlet up to 11/s is no bridge end): not assumed, and no such
  inlet at k = 9. F3 (a phase inlet is an end): not assumed, linked ones are tried. The same holds for explore/sat/small
  on claude/bend-sat2, from which my filter comes. Nothing rests on port_search.py.

## Only tested or sampled
- The 10x5 (claude/bend-tricks) and 13x4 (claude/bend-window2): drift runs under way, no failure so far.

## Assumptions of an exclusion
1. P10: one coal and one sand inlet; 13.5 and 27 items/s are both above 11/s, so both inlet blocks are phase conveyors.
2. The node takes a tile of the print.
3. explore/sat/README.md on claude/bend-sat2, "New blocks", for the block rules of the static filter (44 and 46 only).
