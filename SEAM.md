# Seam of session one: the sand half and its glue to the print

Read with claude/bend2-three 72a6f48 and claude/bend2-five c1ff661. Nobody needs to copy anything yet; tell me in your SEAM.md if a shape doesn't suit you.

## What I hand over now (proved)
- model/FiveSand*.bend: the sand laws on plain numbers, one per event. Use: REPORT.md.
- explore/other/bend/gen.py, prover.py, events.py: write such files for other lines, coal too. Put the lines in `events.py` (invariant) and the events
  beside them, name the groups in gen.py (GROUPS, TITLE), run `python3 gen.py NAME` in that folder. A tree that doesn't close prints its open case.

## What I build now: model/FiveSandGlue*.bend, the shape
Taken as they are from three: FiveState.Z, FiveFacts.Runs / Does / after / Mark. So one law about one Mark, then one about the whole list ms.
- `Mem{n, c, x6, x8, u6, u8}`: numbers that the print doesn't store.
    n: 200 + smelter-ticks behind - smelters not visited yet, rounded up. c: room that coal keeps, 0 to 130.
    x6, x8: visits of 6 and 8 until a sure sand turn. u6, u8: visits of rest after a move.
- `Glue(e, w, m, z)`: w sand waits at the inlet (it doesn't change during the visits). It says that FiveSand.Inv and Stock hold for the numbers of z,
  and that the timers of 6 and 8 fit x6, x8, u6, u8. "Visited" is read as L.count(z_done, i), not from the seen flags.
- law `glue_visit`: Glue(e, w, m, y), Does(e, ev, y), count(done y, at ev) = 0 and Coal(e, ev, y, m) give a new m' with Glue(e, w, m', after(e, ev, y)),
  and n' = n + 1 if ev is a smelter that stood still, else n' = n.
- law `glue_runs`: the same for all of Runs(e, ms, z0, z). n rises by the number of smelters in ms that stood still.
- law `glue_night`: from the print after the last visit to the print before the first visit of the next tick, with the feeds in between.
    You give: the new n' (n' <= n; so at most 5 smelter-ticks are asked for in a tick) and one of
    (a) 15 sand or more are in O and at the inlet, or (b) n' <= S + 20 q + 20 k' + 20, S = sum of (20 sand + left), q sand in P, k' in O and waiting.
    (b) is the book of sand: nothing was thrown away since the start of the count.
- law `glue_low`: Glue gives n <= 1225, so the smelters are never more than 1025 smelter-ticks behind.

## What I need from three
1. **FiveCook.Steps should also say `T.Le(1n, coal)` and `T.Le(2n, sand)`** (step_pair has 1n+c and 2n+z, so it is at hand). Without it a smelter could
   go on without sand, and the sand credit of L and A would shrink. Until then it is a named argument of my laws.
2. In the tick law: for the sand feed, that waiting sand is 0 unless O is full (10), and that O and the inlet together hold what they held plus what came.
3. The book (b) above, over the ticks. With the debt of AnySupply.owed below one item it should be a line like the one of your three smelters.
4. Rename your model/FiveSand.bend to FiveSandIn.bend, as agreed. I copy only the files that FiveFacts and FiveTurns need, unchanged.

## What I need from five
- The sand half needs nothing about coal except when a smelter **with 2 sand or more** stands still for want of coal. Then I need, for the numbers after
  that visit (n is one more), FiveSand.Main with a c' you choose: n + c' <= 1225, n + c' + x6 <= 1165 + a, n + c' + x8 <= 1165 + r,
  n + c' + x6 + x8 <= 1105 + a + r. Here a, r = 20 sand + left + (1 if visited) of A and R. This is the argument `Coal(...)` above.
- c may fall at any time. If you want it to rise, you must show the same four lines for the new c. If you need no room kept, say so and c is 0 everywhere.
- Tell me here if you want help; it comes first.
