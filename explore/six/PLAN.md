# The argument for six() of model/SixPrint.bend, on paper and tested, not proved

Smelters A to F. Coal: P feeds A, B; unloaders c join A, D, E and B, C, D, F. Sand: Q feeds D, E, F; unloaders s join
A, B, D and C, F; E shares none. A step of an unloader comes at least once in 6 ticks and moves one item from the
fullest to the emptiest (lifter_is, fore_key in model/FourUp.bend of claude/bend2-five c77898a, for every plant).

Units: smelter ticks. l <= 6: what a tick owes, w: how many smelters worked. Work held, r = ticks left of a craft, 39 to 0:

    Pc = sum(40 c + r - 39) + 40 (P and its link) + credit        Ps = sum(20 s + r - 39) + 20 (Q and its link) + credit

Both satisfy P' >= P + l - w unless the inlet is jammed. At a jam the smelters fed directly, the end and its link are full
and 5 items wait: Pc >= 2*361 + 800 + 200 = 1722, Ps >= 3*161 + 400 + 100 = 983.

CORRECTED: an earlier version counted a stock as high from Pc >= 1500, Ps >= 840 and gave room for 125 waits. That is
FALSE in the worst case: a search for bad starts (worst.cpp) found 172 waits while both stay high. Random starts never got there.

Now: high means Pc >= HC and Ps >= HS. V: waits still possible while both stay high.

    y = min(Pc - 739, Ps, 983 - V)        needs HS + 6 + V <= 983 and HC - 739 + 6 + V <= 983

- y' >= y + l - w in every tick, also at a jam (then P >= 983 resp. 1722, so P is not the smallest), and y <= 983. So the one
  line d + 983 <= y + most of Behind.bend holds for ever, PROVIDED such a V exists: V falls by the number that wait in
  every tick in which both are high.
- The lower HS, the more room is left over. Worst found for sand alone, from any start (computed, pot/sand.cpp; smelters may also
  stop for coal; what counts is max(0, waiting - (6 - l)) a tick), against the room 977 - HS:
  HS 400: 303 of 577, 450: 243 of 527, 500: 231 of 477, 550: 178 of 427, 600: 162 of 377, 650: 151 of 327, 700: 135 of 277.
  For coal (pot/poor.cpp, HC = 1716 - V): 80 at HC 1439, 86 at 1200, 92 at 1100, 99 at 1000. So HS = 550 with HC = 1289
  leaves the most: about 265 of 427.
- STILL OPEN: an explicit V that one update at a time keeps. Tried: linear programs over the levels of all smelters
  (levels 0 to 2..5, the last one open above), with a clock for each unloader and end: no solution, also with weights
  that depend on all six levels. The abstraction loses how much an open level holds.
- If every unloader always has a giver with 3 or more, V exists and is small: linear in the timer and the crafts, no order of
  the queue needed (linear program, pot/rich.py): at most 45.6 for a group of 4, 29.9 for a group of 3.
- So what is left is supply. For coal at HC = 1439 a group lacks such a giver only in the first 22 ticks (computed). When
  P and its link are empty, the six hold at least 35 coal, so four of them hold much.
- pot/joint2.py: linear program for all of coal with supply in two cases (P or its link hold coal; both empty). pot/split.py: the
  same with V = V1(A,D,E) + V2(B,C,D,F); no solution found.
- An idea by queues: a smelter behind an unloader is served at the latest after 6 (k + others not yet served) ticks,
  because both sides of a step go to the back of the queue. Not worked out.

Silicon: as in the Four files (gates and sorter to outside belts), and two set unloaders.

Tried before: the total stock alone does not work for prints with coal from a belt (too little is held at a jam), nor
for prints whose waiting smelters can be many while the rest is full. Of the 7x5 prints found, none has a direct feed of
both ores to three smelters each with two phase ends. This one has 2 for coal (all six joined) and 3 for sand.
