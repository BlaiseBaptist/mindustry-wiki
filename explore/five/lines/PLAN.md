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

Worst case for one smelter when the runs start in bad corners (idle-result.txt), sand 700: h 22, a 56, r 45, e 23. Coal 750: a 44, h 120
(h is counted too high: below the full rate idling costs no lag; e and r of coal were not reached in the time).
NET=1 counts the rise of L itself, both items: at most 170 (sand 700, coal 750), 158 (840, 750), 113 (840, 900), 76 (980, 900). There is
room for about 280, so the numbers fit together, if the search doesn't miss much.
settle.cpp (settle-result.txt), sand 700 and coal 750: how low each stock can be, by ticks since the start. After 40 to 60 ticks no smelter is short any
more: from tick 60 on h and e hold at least 119 of sand, r 37, a 23; coal h 87, a 46, r 34, e 36. Later only more. Lower bounds again.
pot.cpp (tests one credit alone): the first guesses all fail, and always because H or R falls to 0 or 1, so that 6 passes A over or 8 serves another.

## A simpler shape for the same plan: a clock
t = ticks since L was last at most Lambda. At t = 0 nothing is known but the two stock counts. A few stages: from t1 on h and e are safe, from
t2 on r, from t3 on a. The lag can rise only while t < t3, by at most the number of smelters not yet safe in each tick. From t3 on nothing stands
idle, so L doesn't rise. That needs only (1) a region that keeps itself while the stocks are at least 700 and 750, in which nobody lacks anything,
without any L in it, and (2) that each stage is reached in time. L <= Lambda + the rise (170 measured, 280 allowed).

Correction for slow supply (SLOW=1, settle-low.txt). Sand 700 settles just as fast. Coal 750 does NOT: L and A can hold 400 each while H, R and E stay
near 0 for more than 100 ticks (h still at -39 after 120 ticks), as the belt gives to L first. With coal 950 h, r and e are at 29 or more from tick 40 on;
850 is unclear (the least values met there are higher than at 950, so the search missed some). So sigma for coal must be about 950, or the clock
must not count ticks of slow supply. With 950 the allowed rise is only about 1042 + (coal in A, R, E) - 950, plus what the credits of empty A, R, E
give, by a rough estimate 200. The rise measured at coal 900 was 76 to 158. That is tight: this is the open question of the plan.

## Next
1. The region that keeps itself: level lines between h, r, e with the timers of 6 and 8, a on top of them (H and R never empty). Use the attack
   with the stock counts as facts before each event; no lag. 2. The stages. 3. All of it in Z3, sim2, LINES.md, then model/FiveLines.bend.
Take care of: 6 passes A over once when H or R is empty of the item (v = 0), which costs A one more turn; a smelter with 1 sand stands idle.
Longer hunts (idle, settle: more seeds, more ticks, slow supply) should come before a long proof.

## The sand region: first results (region.cpp, region2.cpp; *-result.txt)
A region needs no L: a few conditions on the sand of h, r, e, a and the timers, kept by every event while the print holds sigma of sand. The first
search gave empty regions (it asked for more than a smelter holds); now thousands of settled states from hostile runs must lie inside.
region.cpp, sigma 700: all 5550 settled states inside, but 50 of 300 climbs still break it: 2 at a tick, up to 15 at a move of 6. Not a region yet.
region2.cpp: each of h, r, e is high, or has enough for its real wait for 8, those served first included. See region2-result.txt.

## The plan now in use (after the restart)

Coal and sand are taken apart. Z3 answers one "event and line" question in about a tenth of a second, so it finds the breaks itself (cegis.py), and an LP moves the coefficients.

1. **Coal alone** (coal3.json, SANDFREE=1): h, a, r, e standing idle for sand counts as work, so the lines bound L less that idle time. L (the lower left smelter) stands idle for sand only while the lag is at most LSMAX=1346; the sand count must give that. K is 1400 here. The largest break left is about 0.2.
2. **Sand credits** (idleloop.py): for each of h, a, r, e, how many ticks can it still stand idle for sand from any state with SIGMA sand. The four numbers are added to K.
3. **Sand count**: lag is at most the sand held plus a constant, because sand is thrown away only when l, h, e, o, q and the belt are full.
