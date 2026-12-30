# The argument for six(), on paper (nothing here is proved or tested yet)

Units: smelter ticks. A coal is worth 40, a sand 20. m = 1 below. l <= 6: what a tick owes, w: how many smelters worked.

Total stock: Pc = 40 (all coal inside and in the last outside block) + ticks left of the crafts under way + credit; Ps the same with 20.
Both satisfy P' >= P + l - w, unless the inlet is jammed. At a jam P >= H.

Between "low" and "jammed" a smelter can still wait: a burst fills the smelters next to the inlet first, the unloaders
need a while to spread it. So a potential for these waits:

    Y(state) >= 0 for coal and for sand, and while the stock is high (Pc >= Lc, Ps >= Ls)
    Y' <= Y - (number of smelters that wait for that ore in this tick)

    y = min(Pc - a, Ps - b, K - Yc - Ys)

Then y' >= y + l - w in EVERY tick, also at a jam, if K <= Hc - a, K <= Hs - b and Lc - a, Ls - b + 6 + max(Yc + Ys) <= K:
- one stock low before the tick: y is that stock, and K - Y >= L + 6 after it;
- both high: Yc + Ys falls by at least the number of waiting smelters, 6 - w >= l - w;
- a jam: P >= H >= K, so P is not the smallest.
And a tick with w < l has y < K. So one line is enough for Behind.bend (Lag with d + K <= y + most), and the smelters
are never further behind than K. F needs no line of its own if Yc covers it.

Room: Hs is about 45 * 20 = 900 or more (D, F, Q, link full, 5 wait), Hc about 29 * 40 = 1160.
Ls: all six are joined, so a lasting wait means all are low. Lc: F may be full, A to E are joined: 10 * 40 + a little.

What is open: an explicit Yc and Ys. What helps:
- an unloader steps at least once in 6 ticks and moves from the fullest to the emptiest (model/FourUp.bend of
  claude/bend2-five c77898a: lifter_is, fore_key, for every plant);
- a step is worth 20 for sand, and three smelters behind it use at most 18 in 6 ticks; for coal 40 against 30 for five.
- coal goes F/C -> B -> A, D -> E (three hops), sand D/F/Q -> A, E and B, C (one hop, or two by D).

# Later: a better print for this argument

    E E i P F F u     coal from above into P, sand from below into Q, both ends of phase conveyors
    E E D D F F c     i: inverted sorter for sand (coal goes left through it, D's silicon up)
    u s D D s C C     s: A, D, E and B, C, D, F; c: A, B, D and C, F
    A A c B B C C     u: silicon of A, E and of F; g: gate for the silicon of B, C; N: node
    A A Q B B g N     explore/six/k6-7x5-two-phases.json

One line is enough, with Y = 6 * (N - n), n: how many ticks both stocks have been high, n <= N. So this must be shown:
after N ticks in a row with both stocks high all six work, as long as both stay high.
- Coal: jam at 55 or more (D, E, F, P, link full, 5 wait). High: 51 or more. Then all smelters together lack at most 9
  (plus what P and its link hold), so at most one is empty, and it gets a coal in a few ticks.
- Sand: jam at 45 or more (A, B, Q, link full, 5 wait). High: 36 or more. At most two smelters are nearly empty then,
  and each has an unloader with a fuller smelter. N may be 26: 36 * 20 + 6 + 6 * 26 = 882 <= 45 * 20.
