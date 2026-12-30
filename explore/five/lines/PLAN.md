# The search for the lines: state of the work (nothing here is proved, no line is final)

Session three: LINES.md does not exist yet. Don't build on the lines below.

## What there is
- coal.json: lines and facts for coal alone, print FiveBelt.five(). They assume that no smelter lacks sand above L = 1030. The program that
  wrote it found no break above 0.5 in three rounds of 38,400 climbs. A heavier run (attack.py, 18,000 climbs, also lower rates) then found
  3 breaks: 2.5 (8, JBa), 0.4 (6, JB), 0.1 (e, JB). A later run of old/kk.py showed 8/JBa broken by 10. So they are close, not kept. No Z3 yet.
- joint.py, find_sand.py: the first try at sand lines beside them. Not kept; the LP ran away (V's constant fell from 464 to 115). Don't use its result.
- keeps.py: Z3: the model's range is kept by every event (21 of 21 queries), with the new rule that L and A have no progress while they lack an item.
- test.py: core.cpp and model.py agree (25 states, 196 steps, 0 differences) in the version here.

## The new plan: count idling for each smelter and item apart
Two counts of stock: L <= coal + Dc, L <= sand + Ds (exact but for items thrown away). One main line: L <= M + sum of d(x, item).
d(x, item) <= 0 is minus the ticks x may still stand idle for the item. It goes up by 1 whenever x does so, and may only drop while the
stock of the item is below a level sigma. K and the other coal lines are then not needed. On paper this fits if
- an item is thrown away only at a stock X (sand about 983 + A + R, coal about 1042 + A + R + E), so D = M - X;
- the credits together are at most X - sigma: about 340 with sigma = 700 for sand and 750 for coal;
- L's sand needs no credit: L stands idle only while the sand is at most about 839. L's coal is the line JL.
AnyUp allows another constant for each rate, but every rate up to full must be covered. Below full the sum of the two halves alone isn't enough.

## Measured (idle.cpp, a hostile search: it can miss losses, so these are lower bounds)
Most ticks lost for want of sand from any state with at least that much sand, all smelters: 104 at 400, 86 at 500 and 600, 56 at 700, 70 at 800, 76 at 900.
One smelter, sand 500: h 21, a 55, r 40, e 32; l 300 or more (it waits until the others are full).
One smelter, coal 700: h 63, a 41, r 51, e 63. Coal, all: 205 at 700, 145 at 850. Both items at once, 750 to 850: 94 to 160.
Known to be too low: for h's sand at 700 the search gave 11, by hand it is 22. idle-result.txt: runs that start in the bad corners (if there).

## Next
1. The true size of the eight losses. 2. A potential d for each, tested alone by attack. 3. The main line with all of them, Z3, sim2, LINES.md.
Take care of: 6 passes A over once when H or R is empty of the item (v = 0). That costs A one more turn.
