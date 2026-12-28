INTERIM: session "shared", branch claude/bend-flow

# Flow: a print whose every smelter is needed touches

From t3/bend-laws-snapshot (5e0e27d) with claude/bend-shared merged. New: model/Flow.bend. model/Chain.bend is brought in unchanged from claude/bend-chain 962de1c.
`flow` and the Rooms are NOT proved yet. S = SharedSize, C = Chain, L = Law, PF = PortFacts.

## Prints with more smelters than needed: proved, no named argument (the open point of session sat2)
`touches` is asked only of a design with exactly k smelters. A design with k + 1 or more is excluded by its places alone:
    more_three: 3 <= PF.powered(d), 4 <= S.smelters_of(d), L.works(q, d, n) -> 18 <= PF.area(d)
    more_four:  4 <= PF.powered(d), 5 <= S.smelters_of(d), L.works(q, d, n) -> 24 <= PF.area(d)   (the ten drawings do not matter here)
    more_five:  5 <= PF.powered(d), 6 <= S.smelters_of(d), L.works(q, d, n) -> 28 <= PF.area(d)
`smelters_of` counts every smelter, powered or not, idle ones that only hold items for an unloader too. Inside SharedSize it is `gap_go`
(first branch), by the scans seen_3_more, seen_4_more, seen_5_more. Powered >= makers >= what the share needs is C.makers_powered, C.worked.

## `touches` has to be corrected (found by hand, not a proof)
SharedSize.touches does not follow from where the items go: one unset unloader can be the outlet and feed its smelter out of another
smelter. The new `settled` in Flow.bend allows a single free tile c beside smelter s if c touches another free tile, or touches another
smelter j and lies in a corner of the box, or j touches four free tiles. Links need no exception. Computed in Python, not in Bend yet:
the same drawings are left as before, none for k = 3 and 5, the ten below for k = 4.

## The ten drawings that remain, for session strips
Four smelters in 11 x 2, left columns 0 3 5 8, 0 3 5 9, 0 3 6 9, 0 4 6 9, 1 4 6 9, and the same five turned to 2 x 11.

## Proved so far in model/Flow.bend
- all_makers: with no more smelters than makers, each smelter is a maker.
- touch_to, stand, in_ring, in_around, free_has: a block that touches a smelter stands on a free cell of its ring in the drawing.
- drawn_tile, one_index: each smelter is in the drawing; two blocks on one place are the same block.
- outer_far, apart_far: a bridge or phase conveyor outside stands two tiles from the box and touches none of the print's blocks.

Verdict seen: `$BEND model/Flow.bend --verdict`: ALL PROOFS CHECK (51 s).
