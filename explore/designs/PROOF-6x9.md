# How the 6x9 could be proved to keep up

Nothing here is proved. The fact in step 1 is tested, the rest is an argument on paper.

The proof of the 6x4 says: when an item is turned away at an inlet, the print holds more of it than when a smelter lacks
it. That fails here. The belts take time, so an inlet can turn sand away while a far smelter has none.

1. **Each half keeps pace while the end has items.** Take one item and one half (4 smelters). As long as the phase end of
   that item isn't empty, and until all 4 smelters hold 8 or more of it, the half gets what 4 smelters use, but for a fixed
   number of items. Tested (`anneal/src/bin/halves.rs`): at most 2.4 sand or 1.2 coal too little, which is 12 ticks of use,
   and the same in runs of 20,000 and of 400,000 ticks. Sand moves only in column 2 and coal only in column 3, so the two
   can be treated apart.
2. **A worth that covers every rate.** For one item, counted in items: F1 and F2 are what the smelters and belts of each half
   hold, less the part of a craft that is done. S is what the end, the phase conveyor outside and the backlog hold, and what
   the supply is behind. With C = 35 and R = 24:

       worth = min(F1, C) + min(F2, C) + min(R, S + (F1 - C)+ + (F2 - C)+)

   In each tick worth rises by at least asked - done, or it is at its cap 2 C + R, but for a fixed number of items. At the cap no
   smelter lacks the item. Tested (`anneal/src/bin/worth.rs`, both timings, supply 0.3 to 1): the fixed number is at most
   1.7 sand and 0.6 coal, hardly more in runs of 300,000 ticks than in runs of 20,000, and no lack in 200 million ticks at the cap.
   With C = 33 there were lacks. With C = 37 and R = 20 the shortfall reached 6.6 sand in long runs, 2.7 in short ones, so it
   may have no bound there. The choice of C and R matters.

   Why: if the end is empty, S and the overhang are under R, so worth is all there is of the item, and nothing is turned away.
   If the end holds items, step 1 lets each half that is under C gain 4 smelters' use less what it does, and that covers
   asked - done. A half at C has all it needs of this item. An item is turned away only with S at 25, over R.

   A hole in this: a half at C may still stand idle because it lacks the *other* item. Then it adds nothing to asked - done, and
   the other half would have to gain more than its own use, which its belt may not carry. Runs aimed at that (one item at the
   bare guarantee, the other flooding) didn't show it with C = 35 and R = 24, but a proof needs an argument for it.

3. **From worth to the law.** A tick does less than asked only if a smelter lacks an item, so that item's worth is under its cap
   and grows by what is missing. This is the shape of the 6x4's supply facts (`held + asked <= held' + done, or held' is over
   LACK`), so FourSums, Supply and what follows should carry over with worth in place of `held`. Not checked.

At full supply alone more is true: an end that has been full never runs dry (`rounds.rs`, 1,137 runs). Below it that is false.

In Bend, step 1 is new work: two armored belts and four gates for each item. Drift.bend and FourBelt.bend have the belt's
clock, but for outlets. Tick, order and smelters are as in the Four* files, for 8 smelters in place of 4.
