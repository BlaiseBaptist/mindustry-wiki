NOT FINISHED: no print is proved to keep up yet. The one-machine prints are found and tested, the proof for one multi-press is begun.

# Graphite in the multi-press, silicon in the silicon crucible (session bend2-multi)

## Proved (`--verdict` printed ALL PROOFS CHECK on the final text)
- tests/model/multi-press.bend: the 3x4 for one multi-press is legal with its conduit, has 12 tiles and cost 288, and a conduit on
  the sorter or on the press is refused. It says nothing about keeping up.

## Only the quick check so far (`--check-only`), verdicts running
- model/MultiFloor.bend, laws dry_size and floor: a copy that must do the work of 1 to 6 multi-presses has at least 12, 21, 33, 42, 54, 63
  tiles, and the least score that follows, pipes included. An instance of FloorTable.size.
- model/MultiOne.bend, law coal_in: a coal goes through the sorter into the press while that holds fewer than 20, else it is refused.
- model/MultiOut.bend, laws one_out and two_out: when a craft ends both graphite leave at once, for every neighbour order.
- For crucibles FloorCrucible.crucible_size (session floor) gives 12, 24, 33, 42, 54. Its verdict was not run again here.

## Computed or tested, not proved
- tests/fixtures/banks/multi/README.md: press-k1-3x4 (4/s) and crucible-k1-3x4 (up to 4.5/s), all tests and the real game.
- explore/multi/invariant.py: the invariant for the press proof held in about 1180 random runs of 3000 ticks, both timings.
- Finder: for 5.33 silicon/s one crucible needs 5x3 (cost 307). Two crucibles in 8x3 (24 tiles) exist, cost 613 to 615; not tested here yet.

## Missing, and where to pick it up
1. One multi-press: the visits of the two belts, the loop over a tick, the feed, all ticks, then GenUp.AnyUp and GenWet.best_print.
   The invariant is in explore/multi/invariant.py; claude/bend2-pyratite 003f435c (Pyra*) has every step for one mixer. New here: a
   coal put on the belt adds at most 10 visits to its wait, checked over the list of belt states.
2. One crucible, then two machines and more; prints for 2 to 6 machines and their tests.
3. The answer on score against presses and smelters.

Copied unchanged: Floor* and KilnSize from claude/bend2-floor 7ab25f3d, Pyra* from claude/bend2-pyratite 003f435c.
GenLiquids is the corrected one from claude/bend2-recipe ab3fac92.
