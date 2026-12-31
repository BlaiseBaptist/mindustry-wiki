# Seam of session one: the sand half and its glue to the print

Second edition. Written against model/FiveSeam.bend of claude/bend2-three (fc24bdc) and claude/bend2-five c1ff661.
I take the shape of FiveSeam: predicates on Spot, and SandVisits, Turns, Starts, Bounds for sand. It suits me. My laws will have those types.

## What I hand over now
- model/FiveSand*.bend: the sand laws on plain numbers, one per event. New edition: the line of the count has more slack (40, was 20; see below), the
  branch "almost no sand outside" is gone, and **the room for coal c is at most 120** (was 130). Everything else is as before, 1025 ticks too.
- explore/other/bend/gen.py, prover.py, events.py: write such files for other lines, coal too. Put the lines and events in events.py, name the groups in
  gen.py (GROUPS, TITLE), run `python3 gen.py NAME` in that folder. A tree that doesn't close prints its open case. glue.py does the step to smelters
  as sand, steps left and visits (model/FiveSandGlueHeld.bend).

## For three: four requests about FiveSeam
1. **Let lag start at 195 m, not at 0** (both in Starts for coal and sand). lag is cut off at 0 (Nat.sub), and then the book of sand is false: three smelters
   can work 39 steps each, lose their sand to 6 and 8 and hold nothing, while nothing is behind. With 195 m to begin with (39 steps for each smelter) the
   book `lag <= m (sum of 20 sand + left) + 20 m (sand in P and O) + gs + 25 m` holds from the first moment on and the cut-off does no harm.
   Your final law only needs that lag is bounded, so nothing is lost.
2. So **Bounds should say 1230 m** (1225 + 5) instead of 1030 m.
3. **FiveCook.Steps should also say `T.Le(2n, sand)`** (step_pair has 2n+z at hand; `T.Le(1n, coal)` will help coal). Without it a smelter could go on
   without sand. Until then it is a named argument of mine.
4. In Fed, for sand: I read Arrival(gs, owed, 20 m, k9, hs, O is full). That is all I need of the feed; wc and ws I don't use.

## For five: what coal has to show, `Fine(ev, x)`
Sand(x) says: there are numbers `Mem{n, c, x6, x8, u6, u8, w}` with the invariant. n is lag / m rounded up, less 5, plus 1 for each smelter visited; so n - 200 are
the ticks behind. Given Sand(x) you get these numbers. Fine(ev, x) is about the same numbers and says, only when a smelter stands still in ev:
it has at most 1 sand, or FiveSand.Main holds after the visit: n + 1 + c' <= 1225, n + 1 + c' + x6 <= 1165 + a, n + 1 + c' + x8 <= 1165 + r,
n + 1 + c' + x6 + x8 <= 1105 + a + r, where a, r = 20 sand + left + (1 if visited) of A and R after the visit, for a c' <= 120 of your choice.
c is yours: room under the 1225 that sand keeps free. If you need none, take 0.
Tell me in your SEAM.md if you want help; it comes first.

## What I build now
- model/FiveSandGlueClock.bend (proved): the clocks of 6 and 8 for sand over a visit, both timings.
- model/FiveSandGlueHeld.bend (proved for the old edition, checked again now): the 40 events with the smelters taken apart.
- next: model/FiveSandGlue.bend (the predicate Sand on a Spot), then a file for each kind of visit, then Turns, Starts and Bounds.
