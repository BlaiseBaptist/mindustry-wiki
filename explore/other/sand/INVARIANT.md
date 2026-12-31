# The sand half of FiveBelt.five: the invariant

31 December. Z3 says every event keeps it, for all integers in range: `python3 keeps2.py 109`, 43 of 43 cases, a few seconds. Proved in Bend in model/FiveSand*.bend, with
n = lag + 200, l = l' + 40 and so on, v written out as two lines, and 1 more in `open` for rounding (explore/other/bend/events.py).
In Bend the main line has 1025 in place of 1003 and the second count 10 more in each part (510, 310): more room for coal, c <= 130.
The model is so3.cpp / `events` in keeps2.py: the blocks may be visited in any order, once a tick; 6 and 8 follow their clocks (model/FiveTurns.bend).
Supply is AnyUp's: at most what is used falls due in a tick, and an item may also come early. Any rate up to the full one.

## Names
x° = 20 * (sand of x) - (progress of x). u(x) = 1 if x isn't visited yet in this tick, else 0. x' = x° - u(x). S = l'+h'+a'+r'+e'.
lag = smelter-ticks behind, less one for each smelter not visited yet (a tick adds 5 or less to L, a working visit takes 1 off).
pi = 20 * (items in O, P and waiting) + ds, the part of the next item that is due. q = items in P. b = 1 if O sends at its next visit.
ph = what O brings: before O's visit 20 if b=1 and O has an item, else 10; after it 10 b.
v = min(20 q + ph, 40), but min(20 q + ph, 20) once P is visited. t = 1 if E is next at P, else 0.
U6 = visits of rest after a move of 6, + 1 once 6 is visited; U8 the same. k6, k8 = visits to the next sure turn (17, 11), one less before the visit.
Fs = fa + fr, the ticks that A and R may still lack sand: fa = max(0, 20 - a° + u(A) + k6), fr = max(0, 20 - r° + u(R) + k8).

## The invariant
1. main:   lag + Fs + c <= 1003. c = the same credits for coal, c >= 0.
2. count:  lag <= S + pi, and lag <= S + 490 - 5 (P visited) if q = 10, else lag <= S + 20 q + 290 + ph/2.
3. open or full:
   open:   lag <= S + pi if pi < 40, else lag <= S + v + 34.
   full:   pi >= 40 and
           E:  2e' + 8 U8 + v + 20 t     >= 320
           H:  2h' + 8 U6 + v + 20 (1-t) >= 228
           HE: h' + e' + 4 U6 + 4 U8 + v >= 306
           L:  6l' + h' + a' + r' + e' + v >= 1238

## Why
- open: a working visit takes 1 off lag and nothing off S; one that stands idle adds nothing to lag and 1 to S (nothing is used). So lag - S only rises in a tick,
  by 5, and v rises by 10 then. P's gift moves 20 from v to S. So open stays until P can't give, and then L, H and E hold 10: full.
- full: every line is level at worst. E: a tick takes 1 and 4 (rest of 8) and brings 5 (half of 10). P's gift to E: +20 -10 -10. A move of 8: -20 +20.
  H the same with 6. That 8 takes from H only if h >= e gives H from HE. L: S gains 5 a tick while L loses 1.
  So h >= 5 when 6 may move, e >= 5 when 8 may: R is served whenever it is low, A always, and L, H and E never lack sand.
- full to open when pi falls below 40: that is the count. The count is needed only while items are thrown away; then main and `full` give it.

## The deal with coal
A visit without coal is allowed whenever main still holds after it. A visit without sand either lowers Fs by 1, or happens in `open`, where
lag <= 893 and main holds with any c <= 109. So of coal it needs: c <= 109 whenever someone lacks sand in `open` (lag <= 893).
Fs is at most 37 + 71. If the coal lines need more room, all lines for sand may be shifted by a constant D (1003 + D, S + D).
I expect that coal has the same shape: main, count, and open or full, with credits for the smelters that only 6 and 8 serve.
