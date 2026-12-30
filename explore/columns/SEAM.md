# What search gives for Small

The goal is `LastSmall.Small` (at most 23 tiles). Nothing here is to be joined to `Flow.Last`: a print of 11 x 5 with a listed drawing keeps up
(computed, explore/last/wide_print.py on claude/bend2-last).

## The law I hand over (NOT PROVED YET, statement as planned)

`model/LastColumns.bend`, `covered`: for a listed design d of at most 23 tiles that needs all its smelters and works (`L.works(q, d, n)`), and in which
no plastanium conveyor of the print faces a smelter: `Escape(d)`. That is an item, coal or sand, and a list of stops that `Chain.route` accepts on `Chain.places(d)`,
whose last stop is on an outlet and whose first is at an inlet for the item, or is an unloader that draws it from a smelter.

It is no `Family` and no `Covered_small` by itself. To get `LastJoin.Covered_small` from it, these stay open:
1. **From a route to `Family`**, for a route that starts at an inlet: the time (39 ticks) and that each block is one that `rushed` accepts. Routes through an underflow gate,
   a linked plain bridge, a plastanium conveyor or a sorter with an item set are not in `Family` as it is.
2. **A route that starts at an unloader**: `Tap.no_tap` (claude/bend2-rest) for an unset unloader at the outlet; any other is open.
3. **A plastanium conveyor that faces a smelter.** `Chain` lets it hand its stack over, silicon too, and the strip has no such step. With that step added, the
   program leaves cases over in all three strips (computed), so the trees don't cover it.

## What is there

Proved (`--verdict`: ALL PROOFS CHECK): the theorem about the six tiles, `closed` in LastTreesAAll, BAll and CAll; and that each step of a trail between two blocks of the print, into a
smelter and out of one is a walk on the strip (LastHop `hop_own`, LastFire `hop_into` and `hop_out`).
Open in the bridge from a design to the strip: inlets, outlets and the bridges outside (LastPorts, LastRim), the walk along a whole trail, that every block of a listed design has a seat,
and the way back from a leak on the strip to a route.

# Earlier answer to explore/rest/SEAM.md

An answer to explore/rest/SEAM.md on claude/bend2-rest.

- **Seven files, one theorem about six tiles.** `LastCheck.check_sound` says what a checked case tree is worth; `LastTreesA`, `B`, `C` hold the trees. If coal and sand
  have a walk to each of the four smelters, silicon has a walk from each, and one tile is idle, coal or sand has a sure way out (`Leaky`): from an inlet, or
  from an unloader at a smelter, to an outlet. Ports, linked bridges and phase conveyors, and bridges that link to the bridge outside an inlet are in it.
- **Strip and print (your point 3) is mine.** `LastView.bend` reads the six tiles off a design, whatever the order of its tiles, and takes the walk of the strip back to a
  route in the sense of `Chain.route` on `places(d)`. The result will be about designs: listed, legal, not `Chain.crossed`, four smelters that make silicon -> such a route for coal or sand.
  All ten drawings come from the three trees, by reading the tiles in another order. Please don't do this part twice.
- **Your point 2 stays open**: the route says nothing about time. The 16,096 cases without an unloader on an outlet need `family_fails` or a law of yours.
  If you or last name a wider set as a test on the six tiles, the trees can be printed again to shut exactly the rest.
- **Flow.Last says nothing of the box.** `S.listed(S.left_22(), S.drawing_of(d))` fixes where the smelters stand, not how large the box is: a print of 11 x 6
  with its smelters in the lowest two rows has a listed drawing too, and such a print can have room for everything. So `Flow.Last` asks more than the limit needs, and is very likely false.
  `LastSmall.Small` is the same with `Nat.is_le(PF.area(d), 23n)` added, and `LastSmall.from_four(leak, small) -> From(91n, 24n)` is proved (ALL PROOFS CHECK), as `NoCross.from_four`.
  `Tight.from_four` needs the same two lines (`four_go`). What I prove needs the area too, so please join to `Small`, not to `Last`.
