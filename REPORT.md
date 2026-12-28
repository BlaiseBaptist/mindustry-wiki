INTERIM: session "floor", branch claude/bend-scan. Paused by instruction; NO file of this branch has printed its --verdict yet.
Goal (42 tiles for eight smelters) not reached. Laws for 26, 30, 36 and 40 tiles without the flow fact are written; the kernel run was cut off.

Merged: t3/bend-laws-snapshot a53d849, claude/bend-slope, claude/bend-rate f0ccb2f, claude/bend-small 4fe1a48. Law.bend and Blocks.bend unchanged.

## The idea
A smelter that works gets its raw items from a mover beside it, so it stands beside a free cell. At least as many smelters do as the share
needs, whatever idle ones there are. In the scan this alone leaves nothing below 36 tiles for seven and below 40 for eight.
It needs neither `touches` nor any other named fact.

## State of each file
| file | state |
| --- | --- |
| model/ScanSize.bend, all but its last section | plain check (no --verdict): ALL PROOFS CHECK. --verdict NOT seen |
| model/ScanSize.bend, last section (seen_five, seen_six_free, seen_seven) | not seen to pass; a --verdict run was under way |
| model/ScanEight.bend (seen_eight) | not seen to pass; a --verdict run was under way |
| model/ScanEightMore.bend (40 and 41 tiles) | UNFINISHED, not seen to pass: a plain check ran for 5 minutes without an answer |
| tests/model/scansize.bend, tests/model/scaneight.bend | written, never run |

An earlier ScanSize.bend that imported SmallSize.bend FAILED --verdict: "In SmallSize seen_6: out of fuel". The import is gone. SmallSize's session
reports that it passes on its own; importing it under a larger file does not.

## Statements in model/ScanSize.bend
    def reach(+d, +q, +k, +y: Yes(B.legal(d, q)), +l: Yes(k <= Slope.usable(d))) -> Yes(touching(Need{False{}, k}, d))     (plain check only)
    def legal_met(d, q, top, areas, k, need, spare, c: Clean(top, k, need, areas, spare), ...) -> Yes(S.listed(spare, S.drawing_of(d)))
    def free_works(q, d, n, top, k, len, see: Free(top, k, len), ...) -> Yes(4 k + 3 + len <= Fi.area(d))
    def bound_works(... touch: Touching(k), see: Bound(top, k, len, spare) ...)      open argument: Touching(k), the corrected flow fact of
                                                                                     claude/bend-flow e8d9e66 (`settled`, copied word for word)
    room_five_free: Room(5n, 26n)   room_six_free: Room(6n, 30n)   room_seven: Room(7n, 36n)   ScanEight.room_eight: Room(8n, 40n)
The section "Blocks that touch, and their cells" is copied from Flow.bend; it can be imported once that file is final.

## Results as Top.From(u, a)
| u | a | how sure |
| --- | --- | --- |
| 41 | 26 | computed; Bend file written, kernel scan not seen to pass; no open argument |
| 51 | 30 | the same |
| 61 | 36 | the same |
| 71 | 40 | the same |
| 71 | 42 | unfinished; open arguments Touching(8n) and Shut_40 (no legal design stands as in the 20 drawings below) |

## Computed only (Python scan of the same boxes)
- Eight or nine smelters, eight beside a free cell: none in 35 to 39 tiles. In 40: 22 drawings in 10x4, 15 in 8x5, one in 20x2. 41 has no box.
- With `settled`: 11 in 10x4 and 9 in 8x5 are left (left_40 in ScanEightMore.bend, with the same on their sides). `touches` alone therefore
  does not give 42. Nine smelters in 40 tiles: at most six touch a free cell, so idle ones are excluded without a flow fact.
- To close the 20: in some, a group of free cells has only one or two open sides, but coal in, sand in and silicon out need three. This needs
  the routes of each item, and bridges and phase conveyors can join the groups. In others every group has three or more: those need block rules.
- Nine smelters: the free-cell condition leaves nothing in 39 to 43 tiles, ten drawings in 11x4 = 44 and six in 23x2 = 46. It gives nothing
  beyond the slope limit of 46.

## To go on
1. `$BEND model/ScanSize.bend --verdict`, then ScanEight.bend. If fuel runs out, give each scan its own file or split `Free` by area.
2. ScanEightMore.bend: split seen_eight_left and seen_eight_more by box; then prove Shut_40.
3. Run the two tests.
