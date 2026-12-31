# Sand half of FiveBelt.five: the invariant so far (tested by climbing only, not finished, nothing proved)

so2.cpp: the model. Any smelter may pause for coal at any time, at the cost of 1 of a budget c (the sum of coal's idling credits, see PLAN.md
of session five). inv4.cpp: the invariant and the attack. Print names L H A R E, L' = ticks behind. S = sand in the five smelters.
1. count:  L' <= S + sand on its way (at most about 480 of it)
2. main:   L' <= M - c - fa - fr. fa, fr: ticks that A and R may still lack sand; they fall by 1 in each such tick.
   ya = sand of A - 1.17 * (visits to 6's next sure turn); above 19 A never lacks again, while H or R has sand. fa = (19-ya)/1.17 + 1.
   The same for R with 8 and 1.8. fr is weighed .85, so that 6 giving H's sand to an empty R pays for A's lost turn.
3. either  L' <= S + 40 + Z/2 (inlet not blocked), or the inlet is loaded and L, H, E are nearly full (the number `full`).
In the first case nothing more is needed: whoever lacks sand, S <= 820, so L' <= 880. So H, E and L need no credit there.
M is at most about 990: when sand is thrown away L, H and E are full but may be in mid-craft: 963 + A + R. So c may be at most about 130.
FOR SESSION FIVE: the sand half needs only this of coal: all coal credits together at most about 130 (maybe a little more).

Open (inv4.cpp, all else is kept): 6 or 8 takes from R while H or E is lower, inlet loaded (18); O when P is full (10); L, H or E lacks
sand while the inlet is loaded (1 a tick). Idea for the last: a credit f3 = max(0, T1 - full): `full` rises by 1 for each such tick.

Later (inv6.cpp, with f3): what still breaks is 12 in a tick with L, H, E full (their crafts go on while P can't give, so `full` falls),
10 once when 8 takes from R in mode 1, and 1 a tick where L, H or E lacks sand with the others full (T1 a little low). M = 1040 with c up to
170 broke in no new way, so the budget for coal may be about 170 rather than 130.
Next: `full` with each stock capped at 160, so that crafts in a blocked print don't count; then P's gifts to a smelter above 160 are wasted.
inv8.cpp: f3 counts only while the lowest of L, H, E is low: .5 (T1 - full) - (lowest - 20). The break of 12 in a blocked print is gone. Left:
20 when 6 or 8 takes an item from the lowest of H and E. Next: f3 for L alone (no unloader touches it), and for H and E a credit of
their own, tied to P's next gift (at least 5 a tick for each of E and the gate while the inlet is loaded).

tune.cpp finds the constants by itself: it attacks, keeps the bad states, and looks for constants (within bounds) that satisfy them all.
Without the bounds they ran away (M = 3000), as the LP of session five did.

## A split that is easier to prove (full.cpp; tested by climbing, not finished)
While the inlet holds at least 40 of sand and L, H and E have all been full once, a region without any lag keeps itself (FULL):
H + E, H alone, E alone each stay above a level (with the timers of 6 and 8 and P's turn), and e(L) + S/5 stays above about 254:
S rises at least 5 a tick while an item is waiting for a place, L loses 1. In FULL only A and R can lack sand, and only as long as their credits
fa, fr last. The lines for H alone, E alone and L hold in the search; the line for H + E still breaks by up to 10.
Then only the way into FULL (the filling) needs the credit of `main`. Constants of the best run: full1.txt.
