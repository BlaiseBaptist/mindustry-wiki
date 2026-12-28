# Does the law say what was asked?

A reading of the law by someone who wrote none of it. It is about an early version of model/Law.bend and model/Blocks.bend, and the
findings led to changes. What the present Law.bend says about them:

- Finding 1 (inlets counted against the budget): changed. `enough` counts the inlets against what is used, and all but one must be full.
  joined.json is not legal any more.
- Finding 2 (more supply than is used): changed. `keeps` asks for every rate an inlet block carries, from what is used upwards.
  k2-cost126.json jams at 2 percent more in runs (not proved); the table has k2-cost127.json, which also passed in the real game.
- Finding 6 (update order and timer phase): partly. Works asks for the order of the tiles in the file; `works_built` covers other orders
  and is not asked for. All timers still start at the same tick, as the head of Law.bend says.
- The other findings and the questions: compare with Law.bend and Blocks.bend before you rely on them.

The five .bend files here still pass the kernel with the present law, but what they print when run was not looked at again.
The box reruns below are searches, not proofs. The rest is the report as it was written, without the lines about how it was run.

Read: model/Blocks.bend (the ports, power, bridge and feeding parts line by line, not every update rule), model/Law.bend,
Service, Rate, Timing (P8 part), LAWS.bend, issue #75 (no comments), both box searches, and v160.9 source.
Nothing here is proved in Bend: "computed" means a compiled Bend run or explore/sim2.

## The two questions first

**Can one block be two ports?** Yes under B.legal, and such prints run (computed, Shared.bend, 4800 ticks, Nominal and Float).
- sorter(coal) on a corner, coal from the west and sand from the south: legal 1, 120 coal, 240 sand, 118 silicon, no fault.
- sorter(coal) as coal inlet and outlet: legal 1, 117 silicon, no fault. The filed 4x7 for k = 5 also does this.
- Asked (correction 1): "at least one coal inlet tile, one sand inlet tile, one outlet tile and one node".
- Effect: no known minimum moves. With shared blocks allowed, every box that explore/sat/small excludes for k = 3 to 8 which I reran
  (list below) has 0 static solutions, 2x11 (k = 4) has 8 and none runs. At k = 2 the cheapest found with shared inlets costs 128, separate 126.
- But a proof of `area >= 4m + 3 + ...` that takes three different port tiles from L.works takes something the law does not give.
- Fix: in ports_ok, ask that the blocks found under all inlets and outlets are pairwise different. See question 1.

**Is L.works the right reading of P8?** Yes, better than runs_always, with two limits.
- runs_always refuses every full-rate print: 69905 crafts take 2796201 ticks, one more than 40 each (computed).
- busy counts full-speed smelter ticks, stops counting at a fault, and one constant covers all time: "a bounded number lost".
- It asks for the labour of the *request* (40 w), not of every running smelter. They agree at w = 1.5 k. With spare smelters some
  may pause for ever. Asking more would refuse all prints for requests that are no multiple of 1.5/s at exact supply. Question 2.
- It holds only for the stated inlet rates: P11 is missing (finding 2).

## Findings, by how much they could change the best print

1. **Inlets are counted against the budget, not the need (P10).** Changes the best print.
   Law: `minimal(count, budget)`, so a budget over 30/s allows a second inlet however little is used. Asked: ceil(k/20) coal, ceil(k/10) sand.
   Example: joined.json / Joined.bend, the filed 7x4 (k = 5) and its mirror image as one 14x4, k = 10, two inlets per item.
   Computed: budgets 15 and 30: legal 0. Budgets 31 and 31: legal 1, 600 silicon per 2400 ticks = 15/s, no fault. sim2: no pause in 10
   neighbour orders; drift over 20M ticks: no returning pause in the 446 million orders it settled, the rest are open.
   Area 56; the filed print with one inlet each is 10x6 = 60. Same way 7x4 + 6x4 = 52 for k = 9 (argued), filed 9x6 = 54.
   Smaller: k = 1 with two coal inlets, legal 0 at budget 1.5, legal 1 at budget 31 (Cases.bend).
   Fix: count against min(budget, use), use = wanted (coal) and 2 * wanted (sand) per copy. At exact budgets the law agrees with P10:
   coal 1, 1, 1, 2 and sand 1, 2, 2, 3 for k = 10, 11, 20, 21 (computed in Bend), and for every rate 0.1 to 99.9/s (script).
   Also missing: "all but one of them full". Two half-full inlets pass.
2. **P11 is not in the law.** Changes the best k = 2 print, by the cost tie-break.
   k2-cost126.json (3x4, a plain coal belt beside a smelter): with inlets at 3.6 coal and 7.2 sand it is legal, delivers in Bend (Nominal and
   Float) and never pauses in any of its 12 neighbour orders (sim2 drift, exact repeat). At x1.02 of what the smelters use it jams (Bend: fault;
   sim2: 0/s); at exact supply it stops for good after 30.8M ticks (6 days). So with budgets of 3.6 and 7.2 the law's best has cost 126.
   k2-cost127.json (2x6) keeps running at x1, x1.02 and x1.2 (drift) and beats the filed prints, 130 and 129. Not run in the real game.
   Second example, p11.json (2x4, k = 1): legal; no pause in 1e9 ticks at 1.5 and 3; at 5% more it jams.
   The box searches test exact and flooded supply, so they take the 126 print for good. They also drop a print that fails when flooded, so
   exclusions that rest on simulation did not cover L.works. Rerun with "any of six supplies is enough": 2x11 (k = 4), 6x6 and 4x9
   (k = 7) still have no print. The 7 filed prints for k = 2 to 8 run at 1, 2, 5 and 10% extra supply (10 minutes each).
   Fix: ask serves and busy for every inlet rate from what the smelters *use* up to `carries(block)`, not only the stated rate.
3. **Bridge and phase ends as inlets are refused at 11/s or less.** B.site always sets a titanium conveyor outside; an unlinked end takes
   items only from a link (ItemBridge.checkAccept, read). Asked: "up to 11/s a titanium conveyor or bridge will do".
   Computed: 4x2 with a bridge end as coal inlet: legal 1 but 0 silicon in Bend; with a bridge outside, sim2 gives 1.5/s, no pause
   (bridge-end.json). explore/sat/small does feed such ends, so its lower bounds are safe; the law only has fewer rivals.
   No filed best print needs it. Fix: Beamed, with the inlet's own kind of bridge, whenever the inlet is an unlinked end.
4. **Linked mass drivers are refused** (`placed` is false). Two take 18 tiles, so this can only matter for large k. Not examined.
5. **Purity is checked unevenly (P3).** A belt fed from behind must hold only its item; for any other inlet the check looks at the belt
   *outside*. k2-2x6-85 of my search runs in sim2 with silicon touching its coal inlet belt, and the law faults it; the same on a sorter,
   router or side-fed belt passes. It cost 129, so no best print moves. Question 3.
6. **What the law fixes but the game doesn't: update order and timer phase.** Luck covers neighbour orders and unloader counters. It does
   not cover the order blocks were built in, nor that each smelter's 5-tick and each bridge's 4-tick timer starts when it is placed
   (arc Interval, read); the model fires all of them together. So a print may pass that fails when built in another order.
   Computed on the filed k = 2 (both), 3, 5, 6, 7, 8 prints: no pause in 8 placement orders x 2 supplies, nor at 6 clock starts x 2 supplies.
   Different phases per block were not tested: neither simulator can. Fix: a start phase per timer in Luck; the order as in question 4.
7. **"Every luck" is not too strict** for neighbours: on loading a save every block rebuilds its list from a hash set (World.java:228,
   BuildingComp.updateProximity), so every order can occur. Counters start stale because records are pooled (read).

## Checked, no change of the best print

- Idle or unpowered smelters: legal (Cases.bend; `joined` with half its smelters dark is legal and serves 7.5/s). They only cost area.
- False header: Layout{1, 1} around a 4x2 is legal; scores must come from B.bounds, as intended.
- Phase conveyor without power: legal, delivers nothing, so L.works refuses it. With power it runs.
- Coal or sand that leaves: reaches a sink, faults for ever.
- Start-up loss: any finite loss passes, as Service.bend says. Coal or sand 60 s late: 7 filed prints reach full speed again (Late.bend).
- Ports on corners: work (Shared.bend). Costs: all 17 match Blocks.java, mass driver 375.
- Laser range: 6 tiles from the node's *centre* to the target's edge, in game and model alike; BLOCKS.md says edge to edge.
- Nothing wanted: with budgets it still needs a print; with budget 0 no print is legal. Question 5.
- Score: LAWS.bend is a * n * (6/5)^(n-1), then copies, then total cost, exactly, for any rate. As asked.
- Cheapest k = 2 found: 126 (3x4) and 127 (2x6), see finding 2. The search samples three placement orders and four supplies.

Boxes rerun with both inlets in one block: k=3 2x8 4x4; k=4 2x10 4x5 3x7 2x11; k=5 2x12 3x8 4x6 5x5 2x13 3x9; k=6 2x14 4x7 2x15 5x6 2x16 3x11;
k=7 2x16 4x8 5x7 2x17 2x18 3x12; k=8 2x18 4x9 6x6 2x19 3x13 2x20 4x10 5x8. An inlet that is also the outlet was already in that search when
three or more blocks move items; I reran with fewer for all of these that have a tiling, except 2x11.

## Open questions

1. May one block be two ports at once (both inlets, or an inlet and an outlet), or must they be different tiles?
2. If a print has more smelters than the request needs, may some of them pause as long as the silicon keeps up?
3. May silicon pass over an inlet block, or must that block only ever hold its own item?
4. Must a print work in whatever order its blocks get built, or is the file's order enough?
5. What is the best blueprint for a request of nothing: no print at all?
6. Do several copies count as one print for P10 (one coal inlet for all), or does each copy have its own inlets?

## Not checked, and runs I would want

- Per-block timer phases (needs a change in sim2), then the filed prints over all of them.
- More than one inlet per item in explore/sat/small, to see what finding 1 allows below k = 9.
- The cheapest k = 2 print that keeps P11: every print of the 3x4 and 2x6 lists at 1, 2, 5 and 10% extra supply; the 127 print in the game.
- Drift of `joined` over all orders; more supplies than the six sampled.
- Update rules of routers, junctions, plastanium and mass drivers against the source: explore/sim2's comparison with the game was taken as is.
- No real-game run.

Files: Shared.bend, Cases.bend, Late.bend, Cheap.bend, Joined.bend (run with bend), join.py, *.json (sim2), share/ (search; SHARE, ONLY, ANYRATE, GAP, LAW).
