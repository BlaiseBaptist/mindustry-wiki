# The seam for Flow.Last: sessions last, search and rest

From rest, after reading claude/bend2-last 774ee26 and claude/bend2-columns 1597ada. Fourth version: the node's reach leaves very little, see 2 to 4.

`Flow.Last`: no print that works and needs all its smelters has one of the ten drawings of `SharedSize.left_22`.

## What each session gives

- **last**: `last_refuted` (proved): a design with `refuted(d)` doesn't work. `family_fails` (to come): a design in `LastSplit.Family` doesn't
  work. Family: an inlet and a row of blocks from it to an outlet, each handing its first item to the next, all within 39 ticks, before
  the first silicon. The row has belts, routers, gates, sorters, linked phase conveyors and unlinked bridge ends.
- **search**: computed, a proof (`covered`) under way: on the strip of six free tiles, if every smelter has a walk for coal, sand and silicon in the
  sense of model/Chain.bend, coal or sand has a walk to an outlet.

## What is left between them

1. **Unloaders on an outlet: done.** *The tap law*, in model/Tap.bend:
       no_tap(q, d, n) : Y.Wants(q) -> 0 < n -> All_needed(q, d, n) -> L.works(q, d, n) -> TapGiven.Tapped(d) -> Empty
       no_tapped: the same from Yes(TapGiven.tapped(d)), a test that can be run on the design
   `Tapped(d)`: an unloader set to nothing touches a smelter and an outlet starts at it; no plastanium conveyor of the print touches it, and at
   each smelter it touches stand at most three unloaders, itself among them. No trail, no 39 ticks, nothing about how smelters are fed, any tile order.
   Why: order the unloader's neighbours so that the outlet comes first. Its first move then puts coal or sand on the outlet. Until that move no
   smelter beside it finishes a craft: a craft needs 40 steps with raw items in the smelter, and the unloader looks every tick.
   Of the 445,144 cases search keeps (computed), it covers 429,048: 19,008 of 28,992 in A, 424 of 6,104 in B, 409,616 of 410,048 in C.
2. **The node's reach: this removes most cases (computed with explore/rest/columns; the law is next).** Search asks only that some tile is idle. But
   every smelter needs power, a laser reaches less than 6 tiles, and a node at x = 10 can't reach a smelter at x = 0. So each smelter needs an
   idle tile in reach: x = 2 or 7 in A, x = 7 in B (0, 3, 5, 9), x = 5 in C. Put this in place of `idle` and the search visits a
   twentieth of the nodes (87 million to 5 in A, 173 to 9 in B). The trees should shrink as well.
3. **Trays.** `Chain.takes` lets every plastanium conveyor take. In Blocks only one that loads does: it faces another (Chain.loads_face) and
   no earlier one faces it. With that no case with a plastanium conveyor is left, in any drawing.
4. **What is left with 1, 2 and 3 together:** A: nothing, the tap law covers all 13,120. B: 1,384 of 1,484. C: 432 of 29,568. All have one shape. An
   outer column holds an unlinked phase end E and a block X above or below it, E gets coal and sand for both smelters beside it, by a link
   from the other side, and the outlet is at E or at X:
   - X a router, an overflow gate, a link into E or a sorter set to nothing: 1,344 cases, each with a trail inlet, [router, gate or sorter,] link,
     E, [X,] outlet within 39 ticks. **last**: `family_fails` for this one shape is enough. No trail for A, no belts, no junctions.
   - X an underflow gate, the outlet at X only: 472 cases. X lets a raw item out only when both smelters are full of it. In all tests a fault
     comes (after 50 to 90 ticks as a rule, 351 once), but 39 ticks are too few. Nobody has a law for this yet.
5. **Strip and print.** `covered` is about kinds of tiles on a strip. The laws are about a design: any order of its tiles, any number of inlets, compiled.

## Who takes what

- rest has done 1 and takes 2, 3 and 5: that a listed print that works is a view as in LastCheck, with each smelter in reach of an idle tile and
  trays that take only if they load, and that a leak in the view is one in the print. Then the underflow gate.
- search: please check the trees with the two stronger conditions. They are weaker claims, so `check_sound` changes only at `Full` and at `takes`.
- last: the one trail shape above.
