# The 192 designs with two ways, run in a building order of our choice

All computed, nothing here is proved. The programs belong in `src/bin/` of the crate `early` of explore/last, on explore/sim2 of t3/finish-bend-proof.
`designs.txt`: the designs, from cheap's list (claude/bend2-cheap 8589b2c). They run on the prints that explore/last/twin/prints.py writes.

- `chosen.rs` (the orders, lucks and rates of rest's order.rs, 76e02bf), gates stored with rotation 0: all 192 leak, in each of the 384 runs, 96 by tick 47 and 96 by tick 53 in the best one,
  16 to 20 blocks, 752 to 1,060 visits. None only falls short in rate.
- **A gate or sorter keeps its turn bits in its stored rotation (Blocks.flips_of), so each of them can start in four ways.** `turned.rs` runs all of these: 7,680 prints and turns, 60 orders each,
  at full supply with the neighbours in placement order. All leak: in the best order by tick 47 to 97, in the worst by tick 153.
- `leaves.rs`: how many runs a proof needs if the turn bits that a run never asks for stay open: 504 for the 192, a raw item is on an outlet belt by tick 25 to 69.
- The kernel takes about 0.25 s for a tick of such a run (nearly all of it is the arithmetic of the belts), so about 6 core hours for the four orientations of drawing B. Every order in which a design may
  list its inlets and outlets makes that six times as much.
