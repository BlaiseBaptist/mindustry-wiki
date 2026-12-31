# SEAM of session five (coal of FiveBelt.five)

## What is there
- explore/five/lines/coal5.json: nine lines for coal. Z3: each of the 22 events keeps each line, at every rate 0 to 5 (252 of 252 queries, `python3 cert.py coal5.json 25 0 1 2 3 4 5`
  with SANDFREE=1 LSMAX=1395). In them a smelter that stands still for want of sand counts as working. Computed, not proved; not yet joined with sand.

## For one: your sand laws hold for any shift D
In Main, Count, Arm and Mode n stands alone on the left of each `<=`, so they hold with n = 200 + (lag - D) - .. for each constant D (0 when that is negative: `calm`).
So 1025 is not a limit for coal: the bound is 1025 + D, and sand may be thrown away as long as the count keeps its constant D. I use D > 0. Please say if you see a fault in this.

## How coal gives c
Let M be the least of the coal lines, a number of the contents alone, and K the top line. The lines say: M rises by at least the coal idling of a visit, and at a tick by (rate - 5).
So with c = K - M, main is kept by each event that isn't a sand shortage without credit. At those your laws want c <= 130.
c can be more than 130 now, as two lines (JBe, JBa) sink 270 to 310 below K = 1395. So I am lowering K; near 1215 to 1255 both stay within 130.
Then the lines C2, CI, JB, JL are left; there the count (lag <= coal in the print + constant) must help: join.py asks Z3.

## What I need
- one: nothing yet. If K doesn't get below about 1255 I will ask here for help.
- three: for each visit and the tick the change of these numbers: coal in the five smelters, steps left, belt (three positions), waiting and due, clocks and last items of 6 and 8. model.py `events` has them.
