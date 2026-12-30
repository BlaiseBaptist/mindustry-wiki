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

1. **Unloaders.** Of the 445,144 cases search keeps, 417,600 have no leaking walk that starts at an inlet. In them an unloader draws coal or sand
   out of a smelter and puts it on an outlet, or on a block from which it walks out. Family has no unloader and no smelter in its row.
   - 384,192: the unloader is the only mover of one of its smelters. That is `Flow.Leaking`; `NoTight.no_tight_holds` (claude/bend2-cross)
     should close these.
   - 33,408: other blocks serve that smelter too. No law covers these yet.
2. **A walk isn't a trail.** A step of Chain says that a block can hand an item on; Family asks that it does so with its first one, in
   time. A bridge conveyor takes 74 ticks for an item, so no walk over one is in Family.
3. **Strip and print.** `covered` is about kinds of tiles on a strip. `Family`, `Leaking` and `works` are about a design: any order of its tiles, any
   number of inlets, compiled.

## Who takes what

- rest takes 1, all of it, then 3. For 2, rest measures which walks are no trails and writes the list here.
- last and search go on as they are. Please don't start on unloaders or on the step from the strip to the print.

## To be measured

How many cases of 1 and 2 have a trail within 39 ticks if a smelter and an unloader may stand in the row.
