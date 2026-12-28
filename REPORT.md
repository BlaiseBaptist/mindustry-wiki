INTERIM: the counting law and its way to Law.runs and Law.keeps are proved (model/Behind.bend), and laws per block that follow
an item through gates in any plant (model/Moves.bend). k3_6x3 itself: invariant tested, not proved yet.

Branch claude/bend-three, from t3/bend-laws-snapshot 3a5b59e.

## Ready for others: model/Behind.bend (verdict seen: ALL PROOFS CHECK)
Any machine, any number of smelters, any bound; no print in it. Proved in Bend, no assumption:
- counted: give, per state, the work held as coal and as sand (`coal`, `sand`: any Nat), with a ghost G if wanted. Show per
  tick, for each line, `Line`: held + owed <= held' + per * work, or full <= held'; and `Reason`: owed <= per * work, or
  coal' < coal_full, or sand' < sand_full. Then `Behind(owed, per, most, s)`: owed * t <= per * work(t) + most for all t.
  counted_by is the same where each tick's proof picks the next ghost itself (`Turn`); it is the easier one to use.
- sells_by: `Sells`, from a per-tick `Stage`: work + held <= 40 silicon + held', with held bounded.
- frugal_fed: `Frugal` for every plant with a coal feed and then a sand feed at r and 2 r a second, whatever its blocks. All
  ten rows of the table have these feeds.
- busy_behind: Behind gives Timing.busy_on for n copies. sold_behind: Behind and `Sells` (work <= 40 silicon + kept) give
  the silicon. draws_drawn: one copy's draw to that of n.
- runs_behind, keeps_behind: from `Steady` (Behind and Sells under Nominal, Behind under Float, at the share of the request)
  for every luck to L.runs(o, q, d, 1n+j) and L.keeps(o, q, d, 1n+j), for every order o, request q and design d. runs also
  wants `Frugal` (the draw) and `Affords(q)` (budgets >= use).
For a share of a / (1 + p) silicon a second: owed = 2 a, per = 3 (1 + p).

## Ready for others: model/Moves.bend (verdict seen: ALL PROOFS CHECK)
For every plant, every neighbour order and every state in which the gates hold flip bits (`Valves`). No assumption else.
- outs(3n, parts, to, part, dir, from, item): the blocks where an item can end, computed from the plant alone.
- accepts_is: Blocks.accepts says yes exactly if one of them takes the item. give_is: Blocks.give is refused if none does,
  and else one gets it (`land`) and nothing else changes but flip bits (`Flipped`). hand_is: the same for Blocks.hand.
- unload_is: a smelter's Blocks.unload finds nobody only if every neighbour refuses, whatever its counter and their order.

## Can the per-block laws replace a short machine per print?
Yes for where items go: gates, flip bits and neighbour orders are done once, above. No for the rest: when a belt lets the next
item in and that a full belt means full smelters differ per print, so each needs an invariant of its own. For k = 4 to 10 a
law for the unloader, the bridge and the router is missing too; accepts and hand already cover what they hand on.

## Result
k3_6x3 is the easier one, and the table needs no change. The invariant covers EVERY request up to the full 4.5 a second and
every supply at or above its use, `runs` and `keeps` alike. It has no case for "less than full".
Statement and reasons: explore/three/INVARIANT.md.
k3_9x2 also keeps up in every run, but its third smelter is fed by an unset unloader with counters of its own.
No luck, supply or request was found at which either print fails.

## Tested, not proved (explore/three/sim, Python; drive.bend is the model compiled to JavaScript)
Random cases: request from about 0.01 a second to full, supply at the use, just above, any, and 11 a second, both timings,
random neighbour orders and unloader counters, and in every third case a random update order (beyond Law.works).
- compare.py: both short machines equal the compiled B.step in the whole state: 978,000 ticks with full requests, 720,000
  with any request, half for each print.
- ghost.py: the invariant after every tick of k3_6x3, 200 runs of 5,000 ticks: no violation; at most 824 behind.
- long.py: supply exactly the use, Float: 150,000 ticks at 4.5 a second, 100,000 at 3.5 and at 0.1: no violation.
- induct.py: one tick keeps the coal and sand part from every abstract state at the edge of the invariant, with the request's
  labour at 1, 2 or 3 ticks a tick: 2,161,665 states for coal, 909,665 for sand, none fails.
- induct_out.py: the same for the silicon part, all 6 orders of A, B and the belt: 13,875 states, none fails.
- Both do fail with a slower belt or a jam that means less stock. survey.py: k3_9x2, 80 runs of 8,000 ticks, 545 behind.

## Gaps
- The induct tests are on abstract states and take E at its least value; that more E only helps is argued, not checked.
- That the ghosts follow the U32 belt positions (rounding) is tested by ghost.py, not proved.
- L.runs and L.keeps are not proved for k3_6x3 yet. L.legal for every request: model/Table.bend on claude/bend-table.

## Next
Laws for a belt's and a smelter's update and for the update order; then model/ThreeRuns.bend.
