# How the 6x9 could be proved to keep up

Nothing here is proved. The fact in step 1 is tested, the rest is an argument on paper.

The proof of the 6x4 says: when an item is turned away at an inlet, the print holds more of it than when a smelter lacks
it. That fails here. The belts take time, so an inlet can turn sand away while a far smelter has none.

1. **Each half keeps pace while the end has items.** Take one item and one half (4 smelters). As long as the phase end of
   that item isn't empty, and until all 4 smelters hold 8 or more of it, the half gets what 4 smelters use, but for a fixed
   number of items. Tested (`anneal/src/bin/halves.rs`): at most 2.4 sand or 1.2 coal too little, which is 12 ticks of use,
   and the same in runs of 20,000 and of 400,000 ticks. Sand moves only in column 2 and coal only in column 3, so the two
   can be treated apart.
2. **At full supply an end that has been full never runs dry.** Tested (`anneal/src/bin/rounds.rs`, 1,137 runs of 60,000
   ticks, both timings, other neighbor orders): after the first full backlog the end held at least 7 sand or 8 coal, and no
   smelter lacked that item again. So step 1 would hold for good from there on. The runs start with a flood and then switch
   between floods and the least that is guaranteed; other ways to a first full backlog are covered only by the hostile runs.
   Why it should be so: to empty the end, 20 items more must leave than come in, and they can only go to the smelters.
3. **Before the first full backlog nothing is lost**, so what the smelters did and what is in the print add up to what came.

So the invariant would be: either nothing was turned away yet, and the books balance; or the end holds at least 7 (8), and
each half is at most 12 ticks behind. Going from the first to the second needs a bound on what the smelters hold when the end
first fills up; that isn't worked out.

Below full supply step 2 is false: 8 smelters use more than comes in, so the end does run dry (seen at 0.5 to 0.95 of the
supply). There the books must count what the smelters do beyond the request. AnyUp asks for all rates, so this has to be
solved too, and it is the larger gap.

In Bend, step 1 is new work: two armored belts and four gates for each item. Drift.bend and FourBelt.bend have the belt's
clock, but for outlets. Tick, order and smelters are as in the Four* files, for 8 smelters in place of 4.
