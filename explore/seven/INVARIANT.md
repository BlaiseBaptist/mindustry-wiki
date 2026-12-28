# The 8x5 (k = 7): how far its smelters can fall behind

Nothing on this page is proved in Bend unless it says so. It is measured with `explore/seven/sim`, a C machine that equals the
compiled B.step in the whole state, tick for tick. No failing luck, supply or request is known.

    y4  E E . F F U G G      A..G smelters      U15 (5,3) unset: D, F, G share coal and sand
    y3  E E N F F U15 G G    S  sorters         U17 (5,4) silicon of F and G to the north outlet
    y2  S6 S7 U8 U9 D D S10 P    S6 silicon, S7 coal, S10 sand, S2 coal; V underflow; P phase conveyor (sand)
    y1  A A B B D D C C      U8  (2,2) unset: from B through S7 to A and E
    y0  A A B B S2 V C C     U9  (3,2) sand: B, D, F
    coal comes in from the south at V, sand from the east at P

## Where the items share a way
- Coal enters V: B (through S2) and C in turn, D only if both refuse. A and E get coal from B alone, F and G from D alone.
- Sand enters P: C, D (through S10) and G in turn. B gets sand from U9 alone, which takes it from the fuller of D and F.
- **U8 carries all coal and all sand of A and E**, 9 of its 11 items a second at the full rate, and it does so by emptying B.
  U9 brings B at most 11 sand a second; B, A and E use 9. U15 shares coal and sand among D, F and G.
- Silicon of B, C and D leaves through V and S2, against the coal; that of A and E through S7 and S6, where U8's items cross.
  Every gate passes an item on at once and holds none, so silicon can only be refused by its outlet belt.

## The invariant
Units: ticks of one smelter. A coal is worth 40, a sand 20.
- Ec = 40 (coal in smelters, on the belt and in the feed's backlog) - (ticks done of the crafts under way).
- Es = 20 (sand, the same) - (the same ticks).
- P = 20 (sand of B) + 14 (sand of A and E) - (ticks done in B) - 0.7 (ticks done in A and E) + 20 t9 - 6 t8,
  where t8 and t9 are the timers of U8 and U9 as parts of a full turn. It says how well U9 keeps up with B, A and E.
- Marks: cf = 2600, sf = 1290, pf = 300. L is the work asked per tick (at most 7), D how far the smelters are behind.

The bound is D <= most, D <= most - (cf - Ec), D <= most - (sf - Es) and D <= most - (pf - P). A tick keeps it if
1. while the coal feed's backlog is at its cap, Ec >= cf; while the sand feed's is, Es >= sf;
2. a smelter that doesn't work means Ec < cf or Es < sf or P < pf;
3. in each tick P grows by at least L - work, or P >= pf, or a plain total is low enough already: cf - Ec or sf - Es is at
   least pf - P.
That these three suffice, for any machine, is `three_marks` in model/SevenRuns.bend.

Why P: with the plain totals alone the claim is false. B can wait for its second sand while all others are full of both, for
U8 empties it. The 0.7: when U8 fills A and E, B loses 3 sand while they gain 5, so what they hold counts less than what B holds.
P grows by 3.67 (U9) - 1 (B) - 1.4 (A, E) - 1.1 (U8's timer) = 0.17 a tick while U9 works for B.

None of the three asks for the supply to be steady or even enough: that a feed adds at least what is asked is used only in
"Ec (Es) grows by at least L - work unless the backlog is at its cap", which is plain counting. So it holds for any arrivals
that keep up with the use, not only for a constant rate.

## Tested (explore/seven/sim)
- `compare.py`: random requests, supplies up to 11 coal and 30 sand a second, both timings, all lucks: 2,250,000 ticks equal.
- `hunt.c`: searches by hill climbing for the least room in each condition, over any supply at any time (nothing to all),
  luck, update order (beyond the law) and timing. Least room seen in about 100,000 searched runs of up to 40,000 ticks:
  coal at its cap 66, idle for coal 75, sand at its cap 9, idle for sand 10, P short 174.
  `near=1` keeps the supply just above the use, a new rate every few ticks: 140, 788, 10, 958, 738.
- Broken variants fail within 20 seconds: no P (idle for sand, -282), weight 0.5 for 0.7 (P short, -316), pf 350 (P short, -301),
  sf 1500 (-197), cf 2800 (-114), cf 2450 (idle for coal, -69), unloaders of 10 a second for 11 (sand at its cap -22,
  P short -322) or of 9 (-116, -259).
- Not tested yet: one tick from abstract states. The three conditions are not inductive by themselves; the facts behind them
  (how long an unloader leaves a smelter short, how long a hole lasts while a feed waits) are still to be found.

    gcc -O2 -w -o hunt explore/seven/sim/hunt.c -lm && ./hunt 1 55        # seed, seconds, then w= pf= cf= sf= lift= op= near=
    gcc -O2 -w -o trace explore/seven/sim/trace.c
    bend explore/seven/sim/drive.bend -o drive.mjs && python3 explore/seven/sim/compare.py drive.mjs ./trace 1 150 5000
