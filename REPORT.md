NOT FINISHED. For two smelters, "no 12-tile print under 127" is proved from one open argument, `Evidence`, which by decision stays open. All tests agree with it.

# The cost of two smelters (branch claude/bend2-cheap, issue #75)

## Proved
**model/CheapParts.bend**, `few_parts`, `few_small`: a legal 12-tile design of cost 126 or less with two smelters or more has exactly two, a node, and at
most three tiles of other blocks. These cost at most 8 together and are of ten kinds (no bridge, phase, unloader, distributor, driver).

**model/CheapTest.bend**, `shown_fails(p, q, d, top, two, u, e, w: Rule.works(q, d, 1n)) -> Empty`: a request that needs two smelters and is at most
`top` is not kept by d if `shown(p, top, d)` computes to true. p is one of `Starved` (raw items reach one smelter at most), `Unfed` (the same by marks
that tell coal from sand), `Spills` (a fault at full supply), `Escapes` (a trail out for coal or sand, for any order of the tiles; by claude/bend2-last's
`family_faults`), `Stops` (allowed arrivals ending in a round with at most 1 silicon in 40 ticks).

**model/Cheap.bend**. `Evidence(low, top, cap)`: for each q over low and up to top, and each legal 12-tile d of cost at most cap that is as `few_parts` and
`few_small` say, there is a p with `shown(p, top, d)`. OPEN ARGUMENT of all three:
- `cheap_from`: for cap <= 126, no design of 12 tiles in one copy that meets Rule.works costs cap or less.
- `best_six`: over low and up to 3 a second the 2x6 (127) is `Obj.no_worse` than every design that works: score, then copies, then cost.
- `best_at`: the same for any 12-tile print of cost 1 + cap (cap = 125: the 4x3 of cost 126).

## Computed or tested only (explore/cheap)
6,224 designs with cost up to 126 have a path for every item over 2 a second (boxes 6x2, 4x3). Evidence was looked for in random tile orders:
| requests | cost up to | runs | without evidence |
| --- | --- | --- | --- |
| over 2, to 3 | 126 | 49,792, and 24,896 in turned boxes | 0 |
| over 3/2, to 2 | 125 | 4,416 | 0 |
| over 3/2, to 11/7 | 126 | 19,328 | 32: overflow gate with coal, sand on the conveyor behind it |
Random orders are samples, not all orders. That designs without a path are always `Unfed` was not tested over all of them. The turned boxes were not run below 2.
- 4,336 of the 6,224 have a path out for coal or sand, and every one faults. The other 1,888 stall or starve.
- Of these 1,888 at full supply 1,768 stop, and none started again in 40 random goes each (600 ticks, any arrivals). 120 go on slowly.
- Trails: of the 4,336, 1,880 have one as `Escapes` asks, 2,352 only through a set sorter, 32 only after tick 39, 72 none (junctions, plastanium). By `rushed` in Rust.
- Jams, in every order: the 1,888 others have 125,952 orders that can matter (blocks that update, and the inlets). With coal at full supply
  and sand as late as allowed at 3 a second, the smelters never get over 25 more sand than coal in 107,744 of them (4,000 ticks each).
  A craft takes 2 sand and 1 coal, so then only a bounded number of crafts can ever happen. In 18,208 this supply doesn't show it.

## Missing: the open argument `Evidence`, in three parts
Decided: it stays open. Several large laws for a difference of 1 in cost aren't worth it. To pick it up:
1. **Leaks** (4,336 designs). `Escapes` covers the 1,880 with a trail. For the 2,352 with a set sorter make LastQuiet's marks `raws` finer, so that they
   say which item can stand before the sorter, then change `LastTrail.pick_way` and what follows (some 6,000 lines). The other 104 need laws of their own.
2. **Jams** (1,888). A law by counting: sand handed to smelters stays within a constant of coal, since coal always waits at the shared router and the
   sand belt needs some ticks after each item. It would cover 107,744 of the 125,952 orders; for the 18,208 others (gates without a router, silicon
   in the router, junctions, plastanium) no argument is known.
3. **From a design to a finite list.** A checked case tree as in claude/bend2-columns (LastBoard, LastCheck), for 6x2 and 4x3, with the designs without a
   path in it (`Unfed`). One kernel run per design and order is too much: 125,952 runs of up to 2,000 ticks.
The 4x3 of cost 126 works from 30/19 to 2 a second (claude/bend2-gate f8f3ba8), but a pause in the sand stops it for good. So the calculator keeps the 2x6 of 127.

## Set sorters and `LastSmall.Small` (4.5 to 6 a second): not needed (computed)
Question: do designs of at most 23 tiles need a trail through a sorter with an item set? No, so the law was not widened. Checked on the 384 views left
over in claude/bend2-rest (one_inlet.txt), 928 designs with each choice of gates, with `LastSplit.rushed` itself, one tile order each:
- 624 have a trail, none of them through a set sorter. 304 have none; 88 of these hold a set sorter.
- In those 88 I put for each set sorter the unset one that treats coal, then sand, the same way. That is what a wider law could use. Still no trail in any.
- For 64 of the 88 the only quick way out does lead through a set sorter, but two of its sides can take the item, and `way` allows only one.
- **For sessions last and rest:** so 304 designs, in 160 of the 384 views, need another law, not only the 64 views named in rest's seam. In 192 (64 of them just named) an item meets a gate or
  sorter with two sides that take, in 112 there is no quick way out at all. Each design: explore/cheap/results/one_inlet_trails.txt.gz.
- The trees of claude/bend2-columns d0d1a2c shut A, B and C with ways out that use no set sorter (run again here: nothing left over).

## Files and verdicts
Copied unchanged from claude/bend2-cost ca560b8: Cramped, Cheapest, Choked, Loads, LoadsClosed. From claude/bend2-last 3a4b6ce:
LastSplit, LastLead, LastQuiet, LastTrail, LastWay, LastTick, LastStart, LastFamily, LastGiven (not run on their own again here). t3/finish-bend-proof da5e351 is merged in.
ALL PROOFS CHECK (`--verdict`) seen on: model/CheapParts, model/CheapTest, model/Cheap. The five copies were not all run again here.
tests/model/cheap.bend and cheap_trail.bend (one print with its tiles shuffled, refuted by `Escapes`): ALL PROOFS CHECK too (`spill_fails`, `parted_fails`: two prints refuted for every request over 1.5 and up to 3). explore/cheap/stops.bend: only `--check-only` passed; the full verdict ran out of fuel.
