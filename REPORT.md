NOT FINISHED: the general law `sound` is not proved yet; its groundwork is.

# Auto: one proved check that a print keeps up

Goal: a check `ok(p, cert)` that the kernel computes, and a law `sound` from it
to AnyUp.AnyUp(p, top). The class of prints and the plan of the proof are in
explore/auto/DESIGN.md.

## Proved so far (each file is a step, none speaks of AnyUp yet)
Full `--verdict` said ALL PROOFS CHECK for all of these:
- AutoSums: sums over a list when one entry changes.
- AutoLine: the credit of one item's line (calm_in, line_went, line_turn, line_cut).
- AutoDoor: where items end, for every order of neighbours (outs_bare, dead_shut).
- AutoSpot, AutoList: what is known of each block, and one block changing.
- AutoTally, AutoOutlet: what an outlet owes its smelters stays bounded.
- AutoPlan: what is checked of a print before it runs (ok_at), and that timing
  and order of neighbours don't change it.
- AutoEntry, AutoGear, AutoLand: an item goes on a belt or into a smelter.
- AutoState: all blocks stay in order when one changes.
- AutoPut: a belt that takes an item, and what one that takes none says.
- AutoStep (stand_put): a block gets a new cell in the middle of an update.
- AutoFuel (stand_flip, fuel_put): gates that flip change nothing known; updates left.
- AutoFire (fire_is): coal or sand goes into a smelter.
- AutoDrop (drop_is): silicon goes on an outlet.
- AutoBoard (head_is): an item goes on the head of its line, which ends the landings.

## Only a quick check so far (`--check-only`), verdict still to be seen
- AutoCount (five_set, five_fire): what a tick counts over all blocks.

## Only computed
- explore/auto/check.py on the prints known before: see check.txt.

## Missing, in this order
1. What a tick keeps of the sums (each line's credit, labour, outlets), as one record.
2. The updates: head (Drift.roll_is), outlet, smelter (Oven.cook_is, dump_is), feed (Arrive.fill_is).
3. The whole tick (Order.run_is), the change from one tick to the next, all ticks (as in ThreeRide).
4. `sound`, then the 4x2, 2x6 and 6x3 as instances.
5. Phase conveyors, then the 6x4 with four smelters.

Helper scripts: explore/auto/tools (paths in them point to /tmp).
