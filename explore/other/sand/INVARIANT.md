# The sand half of FiveBelt.five: an invariant that no search breaks

State of 31 December: inv16.cpp finds no break in 542,000 climbs (supply at 5/5, 4/5, 3/5 and 2/5 of the full rate). Not yet proved.
Model: so3.cpp. Anything may be visited in any order, once a tick. 6 and 8 follow their clocks (FiveTurns). Coal is left to an adversary: a smelter may
pause at any time at the cost of 1 of a budget c, which starts at 120. AnyUp's supply: an item may also come early.

## Names
x° = 20 * (sand of x) - (progress of x), 0..40 ticks of a craft. u(x) = 1 if x isn't updated yet in this tick, else 0. x' = x° - u(x).
S = l'+h'+a'+r'+e'. lag = smelter-ticks behind, less one for each smelter not updated yet. pi = 20 * (items in O, P and waiting) + the part due.
v = min(20 q + ph, 40, or 20 when P is done); q = items in P; ph = what O brings: O not done: 20 if its timer is up (b=1), else 10; done: 10 b.
U6 = visits of rest after a move of 6, + 1 if 6 is done; U8 the same. k6, k8: visits to the next sure turn (17, 11), less 1 if not done.
t = 1 if it is E's turn at P. T = S + v.
A's credit fa = max(0, 17(20-a°) + 20 u(A) + 20 k6), R's fr = max(0, 18(20-r°) + 22 u(R) + 32 k8), both times 20.

## The invariant
1. main:   20 (1018 - c - lag) >= fa + fr
2. count:  lag <= S + min(20q + min(sand outside and in O, 290 + ph/2), 450 + v)
3. one of
   - open:    lag <= S + pi if pi < 40, else lag <= max(S + v + 30, S + 40)
   - full:    pi >= 40, and e' + 4 U8 + v/2 + 10 t >= 160,   h' + 4 U6 + v/2 + 10 (1-t) >= 114,
              h' + e' + 4 U6 + 4 U8 + v >= 306,   6 l' + h' + a' + r' + e' + v >= 1238
   - filling: pi >= 40, and 20 (1018 - c - lag + n) >= Phi(T-n-5) + ha + hr
   Phi(x) = 4 max(0, 860-x) + 6 max(0, 775-x). n = idle L, H, E in this tick (and A if T < 680, R if T < 780).
   ha = fa, but 700 if T < 680. hr = fr, but if T < 780 at least min(1460, 18(780-T)+40 if T >= 761, else 9(761-T)+382).
4. within a tick: an idle L, H or E has x° <= 20 + 20 for each of P, 8 (and 6 for H) that is done; one idle: S + (not updated) + v <= 860; two: <= 721.

## Why it is kept (short)
- full: every line is level in the worst case. A tick costs E 1 and 4 (rest of 8) and brings 5 (v/2). P's gift to E: +20 -10 -10. A move of 8: -20 +20.
  H the same with 6; that 8 takes from H only if h >= e gives the line for H from the one for H + E. L: S gains 5 a tick while L loses 1.
  So h >= 5 when 6 may move and e >= 5 when 8 may move: R is served whenever it is low, and A always. Nobody else lacks sand.
  `he.cpp` computes all 2.4 million reachable states of H and E here: h' >= 80, e' >= 125 always.
- filling: while an item waits to go in, T rises by 5 and by 1 for each idle smelter in every tick. One idle needs S <= 820, two S <= 640...
  So Phi pays for all idling of L, H and E, without a line for any of them. ha and hr are the most that a bad move of 6 or 8 can cost A and R; bad
  moves need T < 780.
- open: whoever lacks sand, S <= 820, so the lag is at most 880.
- P is blocked only when L, H and E hold 10: then `full` holds.

## What it asks of coal
That all pauses for want of coal, from any moment on, are at most c <= 120 more than what has been paid back.
