# The argument for six() of model/SixPrint.bend, on paper and tested, not proved

Smelters A to F. Coal: P feeds A, B; unloaders c join A, D, E and B, C, D, F. Sand: Q feeds D, E, F; unloaders s join
A, B, D and C, F; E shares none. A step of an unloader comes at least once in 6 ticks and moves one item from the
fullest to the emptiest (lifter_is, fore_key in model/FourUp.bend of claude/bend2-five c77898a, for every plant).

Units: smelter ticks. l <= 6: what a tick owes, w: how many smelters worked. Work held, r = ticks left of a craft, 39 to 0:

    Pc = sum(40 c + r - 39) + 40 (P and its link) + credit        Ps = sum(20 s + r - 39) + 20 (Q and its link) + credit

Both satisfy P' >= P + l - w unless the inlet is jammed. At a jam the smelters fed directly, the end and its link are full
and 5 items wait: Pc >= 2*361 + 800 + 200 = 1722, Ps >= 3*161 + 400 + 100 = 983.

High: Pc >= 1500, Ps >= 840. nc, ns: for how many ticks in a row each has been high. Yc(nc), Ys(ns): what may still be waited:
Yc: 4 a tick for 7 ticks, 2 for 6, 1 for 6 (46 in all). Ys: 3 for 13, 2 for 6, 1 for 22 (73 in all).

    y = min(Pc - 739, Ps, 983 - Yc(nc) - Ys(ns))

- y' >= y + l - w in EVERY tick, also at a jam (then P >= 983 resp. 1722, so P is not the smallest), and y <= 983. So the one
  line d + 983 <= y + most of Behind.bend holds for ever. The room: 840 + 6 + 46 + 73 = 965 <= 983, and 1500 - 739 + 125 <= 983.
- To show, for each ore, while it stays high: at most as many wait (E not counted for sand) as Yc, Ys allow at that tick, so
  nobody after 19 and 41 ticks.
  In the first ticks up to three smelters behind unloaders can be empty although D, E, F, Q and the link are full. Later:
  what is lacking is at most 18 sand (more only while Q holds some, and then D, E, F fill at once), and a step comes every
  6 ticks, while two smelters behind one unloader use 4 sand in 40 ticks.
- E has no unloader for sand. If l <= 5: it may wait (w = 5 >= l), also beside others, as l - w is one less than those that
  wait. If l > 5: E gets a third of all sand when it is not full, more than 10/3 in 40 ticks, and uses 2. So after T0 ticks
  it never waits; those first ticks go into `most` of Behind.bend at once.

TESTED: explore/six/invariant.cpp, any update order and ties, uneven supply, 254,000 random starts, 582 million ticks: the
inequality held in every tick (`./invariant SEED 50 19 41 1500 840 400`, seeds 21 to 24). Coal was waited for up to tick 17 of 19,
sand up to 34 of 41. It is a model of mine without silicon, not sim2. With Ys cut to 25 ticks it fails, so the test can fail.
An earlier choice (high at 940, 12 ticks) was wrong: ends can be full while A, B, C are empty.

Silicon: as in the Four files (gates and sorter to outside belts), and two set unloaders.

Tried before: the total stock alone does not work for prints with coal from a belt (too little is held at a jam), nor
for prints whose waiting smelters can be many while the rest is full. Of the 7x5 prints found, none has a direct feed of
both ores to three smelters each with two phase ends. This one has 2 for coal (all six joined) and 3 for sand.
