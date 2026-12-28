INTERIM, paused, not finished: the general laws and the 6x3's update loop are proved; its whole tick and Behind.Steady are not.

Branch claude/bend-three, from t3/bend-laws-snapshot 3a5b59e. k3_6x3 here is the print of cost 192, not the table's (cost 185).
## Proved in Bend: model/Behind.bend (verdict seen: ALL PROOFS CHECK)
For any machine, number of smelters and bound; no assumption:
- counted: give, per state, the work held as coal and as sand (`coal`, `sand`: any Nat), with a ghost G if wanted. Show per
  tick, for each line, `Line`: held + owed <= held' + per * work, or full <= held'; and `Reason`: owed <= per * work, or
  coal' < coal_full, or sand' < sand_full. Then `Behind(owed, per, most, s)`: owed * t <= per * work(t) + most for all t.
  counted_by is the same where each tick's proof picks the next ghost itself (`Turn`).
- sells_by: `Sells`, from a per-tick `Stage`. busy_behind, sold_behind, draws_drawn: from these to Law's words, n copies.
- frugal_fed: `Frugal` for every plant with a coal feed and then a sand feed at r and 2 r a second, whatever its blocks.
- runs_behind, keeps_behind: from `Steady` (Behind and Sells under Nominal, Behind under Float, at the share of the request)
  for every luck to L.runs(o, q, d, 1n+j) and L.keeps(o, q, d, 1n+j), for every order o, request q and design d. runs also
  wants `Frugal` (the draw) and `Affords(q)` (budgets >= use).
For a share of a / (1 + p) silicon a second: owed = 2 a, per = 3 (1 + p).
## Proved in Bend: model/Moves.bend (verdict seen: ALL PROOFS CHECK)
For every plant, every neighbour order and every state in which the gates hold flip bits (`Valves`). No assumption else.
- accepts_is: Blocks.accepts says yes exactly if one of them takes the item. give_is: Blocks.give is refused if none does,
  and else one gets it (`land`) and nothing else changes but flip bits (`Flipped`). hand_is: the same for Blocks.hand.
- unload_is: a smelter's Blocks.unload finds nobody only if every neighbour refuses, whatever its counter and their order.
## Proved in Bend: Drift, Oven, Arrive, Stock (model/*.bend, verdict of each seen: ALL PROOFS CHECK)
- Drift.roll_is: a visit to a belt with 1 to 3 items, any speed with `Speed`: each item's deadline (visits to the end) falls
  by one, or the lead item is refused by every block it can reach. Rounding of the U32 positions is proved.
- Oven.cook_is, dump_is: a smelter's update, for any plant: works, or lacks an item, or holds ten silicon.
- Arrive.Arrival: all that a proof uses of the supply: "it adds at least what is asked, unless five items wait and the belt
  lets none in". Any stricter arrival rule only has to give this again. arrival_of: the law's own feed does (from its
  backlog); fill_is: what B.fill.go leaves. No other fact of the supply is used, but for the draw in L.runs (frugal_fed).
- Stock.line_fed, line_seen, line_jams, line_ends: three smelters, any request up to the full rate: the feed throws nothing
  away unless the print is full of the item. This is the arithmetic heart of the k3_6x3 invariant.
## Proved in Bend: model/ThreeRuns.bend, Order.bend, Luck.bend, Craft.bend, Enter.bend (verdict of each seen: ALL PROOFS CHECK)
- ThreeRuns.init_is: the compiled start of the print, for every timing, luck and supply.
- loop_is(fuel, +e, +w, +h: Holds(e, fuel, w)) -> Over(e, B.run(fuel, ..)): the whole update list of one tick keeps the
  invariant. OPEN argument: h, that Holds is true after the feeds. Below it, one law per block (a_visit .. sink14_visit).
- Order.run_is: the update loop for any plant. Luck: neighbour orders. Craft: a craft's 40 ticks. Enter: a feed onto a belt.
## Per-block laws or a short machine per print?
Per block for gates, flip bits, orders, belts, smelters and feeds. That a full belt means full smelters differs per print and
needs its own invariant. For k = 4 to 10 laws for the unloader, the bridge and the router are missing too.
## Computed only, not proved (explore/three/sim, Python; drive.bend is the model compiled to JavaScript)
The invariant (explore/three/INVARIANT.md) for every request up to 4.5 a second and every supply at or above its use. No luck,
supply or request was found at which k3_6x3 or k3_9x2 fails.
Random requests, supplies, timings, neighbour orders; in a third of the cases also update orders.
- compare.py: both short machines equal the compiled B.step in the whole state: 978,000 ticks with full requests, 720,000
  with any request, half for each print.
- ghost.py, long.py: the invariant after every tick of k3_6x3, 200 runs of 5,000 ticks and three of 100,000 or more with
  supply exactly the use: no violation; at most 824 behind.
- induct.py, induct_out.py: one tick keeps the invariant from every abstract state at its edge: 2,161,665 states for coal,
  909,665 for sand, 13,875 for silicon, none fails. Both do fail with a slower belt or a jam that means less stock.
- close.py: 1,200 runs of 3,000 ticks, both supplies 0 to 5 % above the use in steps of 1/4000, asked 4.5, 3.5 and 3 a
  second, half of them with uneven arrivals of 0 or 1 a tick (at least floor(r t) in every stretch): no violation.
- That a rule of 0 or 1 item a tick gives Arrive.Arrival is tested by close.py, not proved.

## Unfinished: go on in model/ThreeRuns.bend, after loop_is
1. Feeds: Holds(e, 60n, w) after B.pour, from Arrive.fill_is with Enter.enter_is and shut_is, Arrive.arrival_of, Stock.line_fed.
2. Tick: from Over to the next state by B.close (new order, clock, no fault), with Stock.line_ends; ghosts reset per tick.
3. Work and silicon of a tick (Behind.Turn and Stage), then Behind.Steady by counted_by and sells_by, for every r <= 4.5 a
   second, c >= r, s >= 2 r, every luck. So L.runs and L.keeps are NOT proved for k3_6x3; KeepUp.bend (claude/bend-keep)
   would give them from Steady. L.legal: model/Table.bend (claude/bend-table).
tests/model/threeruns.bend is not written. explore/three/gen: the scripts that wrote parts of ThreeRuns.bend (working copies).
