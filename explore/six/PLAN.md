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
- With HS = 700 and HC = 1439 the room for V is 277. Worst found from any start (computed by annealing, model without silicon,
  true tie rule, E counted): coal alone 80 waits, sand alone 129, both searched together (HC 1300) 181. Last waiting tick 32 and 89.
- Other HS, sand alone: 600: 160, 650: about 145, 750: 114, 800: 107, 850: 107, 900: 102.
- STILL OPEN: an explicit V that one update at a time keeps. Tried: linear programs over the levels of all smelters
  (levels 0 to 2..5, the last one open above), with a clock for each unloader and end: no solution, also with weights
  that depend on all six levels. The abstraction loses how much an open level holds.
- An idea by queues: a smelter behind an unloader is served at the latest after 6 (k + others not yet served) ticks,
  because both sides of a step go to the back of the queue. Not worked out.

Silicon: as in the Four files (gates and sorter to outside belts), and two set unloaders.

Tried before: the total stock alone does not work for prints with coal from a belt (too little is held at a jam), nor
for prints whose waiting smelters can be many while the rest is full. Of the 7x5 prints found, none has a direct feed of
both ores to three smelters each with two phase ends. This one has 2 for coal (all six joined) and 3 for sand.
