NOT FINISHED. For two smelters, "no 12-tile print under 127" is proved from one open argument, `Evidence`, a claim about small designs. All tests agree with it.

# The cost of two smelters (branch claude/bend2-cheap, issue #75)

## Proved
**model/CheapParts.bend**, `few_parts`, `few_small`: a legal 12-tile design of cost 126 or less with two smelters or more has exactly two, a node, and at
most three tiles of other blocks. These cost at most 8 together and are of ten kinds (no bridge, phase, unloader, distributor, driver).

**model/CheapTest.bend**, `shown_fails(p, q, d, top, two, u, e, w: Rule.works(q, d, 1n)) -> Empty`: a request that needs two smelters and is at most
`top` is not kept by d if `shown(p, top, d)` computes to true. p is one of `Starved` (raw items reach one smelter at most), `Unfed` (the same by marks
that tell coal from sand), `Spills` (a fault at full supply), `Stops` (allowed arrivals ending in a round with at most 1 silicon in 40 ticks).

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
- Of these 1,888 at full supply, 1,768 stop. In 40 random goes each (600 ticks, any arrivals, a new order of updates every tick) none ever started
  again. Mostly both smelters are full of one item and lack the other. So "stuck" looks like a state that one step can't leave. 120 go on slowly.
- A dead end: a router doesn't limit these prints to 7.5 items a second. It waits 8 ticks only before a router, sorter or gate
  (`Blocks.hub_send`); to a smelter or belt it hands on at once. An earlier version of this report said otherwise.

## Missing, and where to pick it up
1. `Evidence` for paths out: session last builds that law for any tile order (LastLead, LastQuiet). It would be one more kind of `Proof`.
2. The 1,888 without a path out: prove that a stuck state (a block holds an item that all its takers are full of, and what they lack comes only
   through it) is kept by one step in any order. Then that every order gets there; that half is open even on paper.
3. From a design to a finite list: the checked case tree of claude/bend2-columns (LastBoard, LastCheck), for 6x2 and 4x3.
A run per design and tile order is too much for the kernel.

## Files and verdicts
Copied unchanged from claude/bend2-cost ca560b8: Cramped, Cheapest, Choked, Loads, LoadsClosed. No existing file changed.
ALL PROOFS CHECK (`--verdict`) seen on: model/CheapParts, model/CheapTest, model/Cheap. The five copies were not all run again here.
tests/model/cheap.bend: not checked by the kernel yet: the kernel ran out of fuel in the `spill` part, so the `parted` part after it wasn't reached. `--check-only` passes.
explore/cheap/stops.bend: only `--check-only` passed; the full verdict ran out of fuel.

## Work in progress
I was waiting for the verdict of tests/model/cheap.bend (runs written out in stages by explore/cheap/stages.py). Next step: that test, then 2.
