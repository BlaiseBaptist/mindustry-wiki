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
- AutoCount (five_set, five_fire): what a tick counts over all blocks.
- AutoGoes (goes_is): coal or sand lands in a smelter whatever door it takes, and
  the counts, the outlets' debts and the updates left hold.
- AutoHead (going_pass): what holds while a line's head passes its items on.
- AutoEnd (stand_end, fuel_end): an update ends, the block leaves the list or sleeps.
- AutoFull (full_is): a line that is stuck has every smelter full of its item.
- AutoFlow (flow_set), AutoRun (head_close): the end of the head's update.
- AutoRoll (head_rolls): the whole update of a line's head that holds items: the
  credit stays, or it is cut and every smelter is full.
- AutoSell (sell_rolls): the whole update of an outlet that holds silicon: all
  that reaches its end is sold, and it is never stuck.
- AutoDoze (head_dozes, drain_dozes, idle_dozes): the update of an empty belt.
- AutoStow (stows_is), AutoOpen (open_is), AutoBooks (burns): a smelter's silicon
  lands on its outlet, a refusal means the outlet isn't due yet, the books of one update.
- AutoMelt, AutoMeal, AutoCooks (cooks_is), AutoRolls, AutoCaps, AutoTall, AutoGauge, AutoScene,
  AutoLevel: the whole update of a smelter and of a line's head, and what they do to the counts.

## Only a quick check so far (`--check-only`), verdict still to be seen
- AutoSold (pass_sold): what was sold stays sold, wherever an item lands.

## Only computed
- explore/auto/check.py on the prints known before: see check.txt.

## Missing, in this order
1. A smelter's update
   (Oven.cook_is, dump_is, AutoDrop.drop_is, AutoOutlet.outlets_end).
2. The feed (Arrive.fill_is, AutoBoard.head_is, AutoLine.line_turn).
3. The whole tick (Order.run_is), the change from one tick to the next, all ticks (as in ThreeRide).
4. `sound`, then the 4x2, 2x6 and 6x3 as instances.
5. Phase conveyors, then the 6x4 with four smelters.

Helper scripts: explore/auto/tools (paths in them point to /tmp).
