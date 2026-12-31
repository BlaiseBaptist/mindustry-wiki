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
- One group behind an unloader that always has a giver with 3 or more: V = 3u(u+1) - z(6-k), u unsafe smelters, z smelters at 0,
  k ticks to the next step. Safe: 2 or more coal, or 1 and k + 6 (others ahead in the queue or unsafe) < r. Tested, pot/queue.cpp: 300
  million single updates for groups of 2, 3, 4, none broken; at most 60 for 4, 36 for 3. It assumes that a smelter at 0 has r = 39,
  which is false when the unloader took its last item. Not proved in Bend.
- STILL OPEN for coal: the first ticks, when a group has no such giver (up to tick 22 at HC = 1439, computed), and D, which is in
  both groups. When P and its link are empty, the six hold at least 35 coal, so four of them hold much.
- STILL OPEN for sand: all of V. Its unloader groups {A,B,D}, {C,F} don't overlap, but D, E and F share what Q gives.
- A V that is linear in the timers and the crafts does not work: there is none even for one group with a giver always there
  (pot/rich.py), nor for all of coal with levels 0 to 3 (pot/hj.py). CORRECTION: an earlier commit said rich.py had found one (45.6 and
  29.9). That was a fault in the program: it forgot the craft clock of a smelter that gets its first item. The queue order is needed.

Silicon: as in the Four files (gates and sorter to outside belts), and two set unloaders.

Tried before: the total stock alone does not work for prints with coal from a belt (too little is held at a jam), nor
for prints whose waiting smelters can be many while the rest is full. Of the 7x5 prints found, none has a direct feed of
both ores to three smelters each with two phase ends. This one has 2 for coal (all six joined) and 3 for sand.

Since then: sand as a set of lines instead of one V, after FiveSand. Three forms failed, each with a reason: sand/NOTES.md.
