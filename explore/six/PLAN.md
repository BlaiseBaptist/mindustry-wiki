# The argument for six() of model/SixPrint.bend, on paper (nothing here is proved or tested yet)

Smelters A to F. Coal: P feeds A, B; unloaders c join A, D, E and B, C, D, F. Sand: Q feeds D, E, F; unloaders s join
A, B, D and C, F; E shares none. A step of an unloader comes at least once in 6 ticks and moves one item from the
fullest to the emptiest (lifter_is, fore_key in model/FourUp.bend of claude/bend2-five c77898a, for every plant).

Units: smelter ticks. l <= 6: what a tick owes, w: how many smelters worked. Work held, r = ticks left of a craft, 39 to 0:

    Pc = sum(40 c + r - 39) + 40 (P and its link) + credit        Ps = sum(20 s + r - 39) + 20 (Q and its link) + credit

Both satisfy P' >= P + l - w unless the inlet is jammed. At a jam the smelters fed directly, the end and its link are full
and 5 items wait: Pc >= 2*361 + 800 + 200 = 1722, Ps >= 3*161 + 400 + 100 = 983.

High: Pc >= 42*40 = 1680, Ps >= 47*20 = 940. Then the smelters lack at most 18 coal and 13 sand, less what the ends hold.
So while both are high at most one smelter is out of coal (10 lacking, the next has 2) and at most one has less than 4 sand (7 lacking).
nc, ns: for how many ticks the stock has been high, up to N (about 12 each).

    y = min(Pc - 739, Ps, K - (N - nc) - (N - ns)),   K about 983

- y' >= y + l - w in every tick, also at a jam (then P >= K, so P is not the smallest), if a smelter that waits while
  both are high does so only while nc < N or ns < N. y < K in a tick with w < l. So one line carries Behind.bend.
- To show: after N ticks in a row nobody waits, as long as both stay high.
  A smelter that is low is alone in its group, so each step (6 ticks) goes to it: from 0 sand to 2 in 12 ticks, and a
  craft (40 ticks) takes 2 sand, 1 coal. With r = 39 at the moment it gets low, it is refilled long before r = 0.
- E has no unloader for sand. If l <= 5: one smelter may wait (w = 5 >= l). If l > 5: E gets a third of all sand when
  it is not full, more than 10/3 in 40 ticks, and uses 2. So after T0 ticks it never waits; those first ticks go
  into `most` of Behind.bend at once.

Silicon: as in the Four files (gates and sorter to outside belts), and two set unloaders.

Tried before: the total stock alone does not work for prints with coal from a belt (too little is held at a jam), nor
for prints whose waiting smelters can be many while the rest is full. Of the 7x5 prints found, none has a direct feed of
both ores to three smelters each with two phase ends. This one has 2 for coal (all six joined) and 3 for sand.
