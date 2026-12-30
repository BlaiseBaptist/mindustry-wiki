# How the 6x9 could be proved to keep up

Nothing here is proved. The fact in step 1 is tested, the rest is an argument on paper.

The proof of the 6x4 says: when an item is turned away at an inlet, the print holds more of it than when a smelter lacks
it. That fails here. The belts take time, so an inlet can turn sand away while a far smelter has none.

1. **Each half keeps pace while the end has items.** Take one item and one half (4 smelters). As long as the phase end of
   that item isn't empty, and until all 4 smelters hold 8 or more of it, the half gets what 4 smelters use, but for a fixed
   number of items. Tested (`anneal/src/bin/halves.rs`): at most 2.4 sand or 1.2 coal too little, which is 12 ticks of use,
   and the same in runs of 20,000 and of 400,000 ticks. Sand moves only in column 2 and coal only in column 3, so the two
   can be treated apart.
2. **An item is turned away only when the end is nearly full** (the end and the phase conveyor outside hold 10 each, the
   supply waits with 5). To run dry after that, more must leave than comes in.
3. What leaves goes to the smelters. So between "turned away" and "empty" the smelters' stock rises, and between "empty" and
   the next "turned away" nothing is lost but the few items a guaranteed supply may be late. With 1, every such round
   leaves the smelters fuller, until none lacks anything.

Step 3 needs numbers: how much a round gains must be more than the 2.4 (1.2) items of step 1 and the at most 6 the supply is
late. That isn't worked out. Check it with random runs first.

In Bend, step 1 is new work: two armored belts and four gates for each item. Drift.bend and FourBelt.bend have the belt's
clock, but for outlets. Tick, order and smelters are as in the Four* files, for 8 smelters in place of 4.
