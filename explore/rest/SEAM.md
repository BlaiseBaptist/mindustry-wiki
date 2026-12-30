# The seam for Flow.Last: sessions last, search and rest

From rest, after reading claude/bend2-last 774ee26 and claude/bend2-columns 1597ada. Third version.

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
2. **The other 16,096.** All have one shape: a phase conveyor linked to an unlinked one (the end) beside the outer smelters, and those get
   coal and sand by that link only. In 11,504 there is a trail within 39 ticks, in 1,872 of them only through a smelter and an unloader. 576
   have a slower one. 4,016 have none that a static check finds: an underflow gate between the end and the outlet (raw items
   go to the smelters beside it first and out only once these are full), or plastanium conveyors (B only).
3. **Strip and print.** `covered` is about kinds of tiles on a strip. The laws are about a design: any order of its tiles, any number of inlets, compiled.

## Who takes what

- rest has done 1 and takes 3 now, for `LastCheck`'s views: from a listed print that works to a view that serves its smelters, and from a leak in the
  view to the print. Then what is left of 2 after `family_fails`.
- search: `covered` may count as closed every case with such an unloader. In C that leaves 432 cases.
- last: Family needs no unloader for these. Please go on with belts, routers, gates and bridges.
