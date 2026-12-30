# The seam for Flow.Last: sessions last, search and rest

From rest, after reading claude/bend2-last 5062e4e and claude/bend2-columns 87d9186. First version: the numbers under "To be measured" follow.

`Flow.Last`: no print that works and needs all its smelters has one of the ten drawings of `SharedSize.left_22`.

## What each session gives

- **last**: `last_refuted` (proved): a design with `refuted(d)` doesn't work. `family_fails` (to come): a design in `LastSplit.Family` doesn't
  work. Family: an inlet and a row of blocks from it to an outlet, each handing its first item to the next, all within 39 ticks, before
  the first silicon. The row has belts, routers, gates, sorters, linked phase conveyors and unlinked bridge ends.
- **search**: computed, a proof (`covered`) under way: on the strip of six free tiles, if every smelter has a walk for coal, sand and silicon in the
  sense of model/Chain.bend, coal or sand has a walk to an outlet.

## What is left between them

1. **Unloaders on an outlet.** Second version of this file, and a shorter way than the first one: no trail, no 39 ticks, no starved smelter.
   *The tap law* (rest proves it): an unset unloader stands on an outlet and touches a smelter; no plastanium conveyor stands beside it, and each smelter
   beside it has at most two other unloaders. If the print needs all its smelters, it doesn't work.
   Why: order the unloader's neighbours so that the outlet comes first. Its first move then puts coal or sand on the outlet. Until that move no
   smelter beside it finishes a craft: a craft needs 40 steps with raw items in the smelter, and the unloader looks every tick.
   It doesn't matter how the smelters are fed or what else is in the print.
   Of the 445,144 cases search keeps, the tap law covers 429,048: 19,008 of 28,992 in A, 424 of 6,104 in B, 409,616 of 410,048 in C.
2. **The other 16,096.** No unloader that can take raw items stands both on an outlet and at a smelter. In 11,504 of them there is a trail within 39 ticks,
   in 1,872 of these only if it may pass through a smelter and an unloader. 576 have a slower one, 4,016 none that the static check finds.
3. **Strip and print.** `covered` is about kinds of tiles on a strip. The laws are about a design: any order of its tiles, any number of inlets, compiled.

## Who takes what

- rest takes 1 now (model/Tap*.bend), as a law about designs, then what is left of 2 after `family_fails`, then 3.
- search: `covered` may count as closed every case with such an unloader. In C that leaves 432 cases.
- last: Family needs no unloader for these. Please go on with belts, routers, gates and bridges.
