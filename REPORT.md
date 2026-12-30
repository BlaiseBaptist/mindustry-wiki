NOT FINISHED: `covered` is proved on the strip (the six free tiles as kinds), not yet for real designs. Work in progress.

Task: every listed design of four needed smelters in 11 x 2 is starved, leaky or in the family that session last refutes.

## Proved (each file printed ALL PROOFS CHECK under --verdict)
- `LastTreesAAll/BAll/CAll.closed(vs, fit, node, w1, w2, w3) : C.Leaky(T.foot(), vs)`: for each of the three strips, six tiles of
  listed kinds that serve their smelters, with one idle tile (the node), leak coal or sand to an outlet. Any links in line.
  Open arguments: none on the strip. They speak of kinds and views, not of designs.
- `LastSmall.from_four(leak: NoLeak, last: Small()) : From(91n, 24n)`: the size limit of four needs the last case only for areas up to 23.
  Open arguments: `leak`, `last`.

## Checked only with --check-only, no verdict seen yet
- `LastPlace`, `LastFrames` (the ten drawings turned onto the three strips), `LastView` (reads the strip off a design),
  `LastGive.gives_ok` (what a block gives, its kind gives).

## Does not check yet
- `LastTake` (what a block takes, its kind takes): fails at the item void, which takes everything but has no kind. It needs the
  hypothesis that the block is no void (a legal design has none).

## A finding on the statement
`Flow.Last` does not bound the box, so it also speaks of larger prints with the same smelter places. It is very likely false as stated;
no counterexample has been computed. `LastSmall.Small` adds area <= 23. See explore/columns/SEAM.md.

## Computed only
`explore/columns/src/bin/board.rs`: nothing left over. A 3,483 cuts and 787,771 tests, B 4,658 and 2,144,325, C 7,422 and 2,208,526.
The outputs are in explore/columns/results.

## Next steps
1. LastTake with the void hypothesis; verdicts for the five files above.
2. LastStep.bend: a step of a chain in the design is a walk on the strip (touching, link, stack, the bridge outside an inlet).
3. The view of a listed design fits `full`; one tile is idle (node); each smelter is served (Flow.all_makers, Chain.chained).
4. A leak on the strip is a leak in the design.
5. `covered` in model/LastColumns.bend, tests in tests/model/, then the join with last and rest.
