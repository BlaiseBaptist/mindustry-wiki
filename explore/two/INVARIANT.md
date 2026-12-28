# Why the 2x6 with two smelters runs for ever

Print: p_k2_cost127. p_k2_6x2 is the same machine turned by a quarter with a titanium outlet belt; what
differs is at the end. S1 and S2 are the smelters. Coal comes from a titanium belt outside
into the sorter, sand from another into the inverted sorter. Gates hold nothing: an item at the end of a
supply belt goes to S1 and S2 in turn, or to the one with room; it waits only when both hold 10. The two
items never share a belt. Silicon passes the gates only onto the outlet belt and turns no gate.

One copy is asked for wn / wd silicon a second, wn <= R = 3 wd. In a tick a smelter then owes 2 wn units
of work, and a tick of work pays 2 R. Everything below is in these units. Supply enters only as: coal at
least wn / wd, sand at least twice that. So low requests and extra supply need no case of their own.

## Ghost values
- T, per belt (outlet, coal, sand): with n items, item j from the front reaches the end within
  T - g (n - j) visits. Supply belts (titanium): 13 visits from the start of the belt to its end, g = 5
  between items. Outlet (a plain conveyor): 29 and g = 12. A visit takes 1 off T; an item put on makes it
  max(13, T + 5), or max(29, T + 12); a supply belt that waits gets 23, which always holds. T <= 7, or
  T <= 17, means the belt has room and its entrance is open. e = T - 7 for the supply belts, at least 0.
- D, per smelter: work owed. +2 wn at the start of a tick, -2 R (not below 0) when it works.
- cc, per smelter: Timing.Ahead, at least cc more steps before the craft ends; pr = 39 - cc.
- lc, ls: the worth of a feed's backlog l (unit u): lc u <= 40 R l, ls u <= 20 R l.
- psi, per smelter: ticks since the last one in which it could unload its buffer.

## The invariant
v is 1 once a block has had its update in this tick, else 0. For each smelter i with stock a, s, m; f, g is 1
if the coal, sand gate serves i next; p, q items on the coal, sand belt:

    A coal:  D + 2 R pr            <= R (80 a + 40 f + 40 p) + lc
    A sand:  D + 2 R pr            <= R (40 + 40 s + 20 g + 20 q) + ls
    B coal:  D + 2 R pr + 2 wn e   <= R (200 + 80 a + 40 f + 40 p) + 2 wn (1 - v belt)
    B sand:  D + 2 R pr + 2 wn e   <= R (140 + 40 s + 20 g + 20 q) + 2 wn (1 - v belt)
    K:       D                     <= 360 R + 2 wn (1 - v i)
    out:     2 (17 (m1 + m2) + T out) + 2 v out <= 58 + cc1 + cc2 + v1 + v2
    wait:    m > 0  gives  T out + psi >= 18 - v out

Why it is kept: K gives A and B whenever the stock is 10; A gives K whenever the stock is too low to work;
B gives A when the backlog is cut to five items; A gives B when less than one item waits. `out` keeps
m1 + m2 <= 4, so no smelter waits for room.

It holds after every block update, not only after a tick, so the order of the updates doesn't matter as
long as each smelter has one update a tick and each belt that isn't empty has one.

For p_k2_6x2 the outlet has 13, 5 and 7 instead of 29, 12 and 17; then `out` reads
2 (10 (m1 + m2) + T out) + 2 v out <= 26 + ..., and `wait` has 8 instead of 18.

## Tests, not proofs
- compare.sh: mini.py against model/Blocks.bend, all of the state after each of 3,000 ticks, 24 runs, equal.
- ghost.py: the invariant after every block update. See REPORT.md for the runs.

## The form that is proved (model/TwoRuns.bend, State and Loop)
The proof keeps one count for the whole print in place of A, B and K per smelter. With l / m of a tick owed:
- Kept_c: m (40 coal + ticks to go) + the feed's credit grows by l less m times the work, or is over 799 m
  (sand: 20 a piece, 459 m). K_c ties the credit to how far the last item is, so a full belt means full stock.
- Lack: in a tick with less than two ticks of work, coal is at most 598 or sand at most 358.
- Outlet (Far, Room, Wait) is `out` and `wait`. The distance is counted by itself when the belt is empty.
- Ord: each block is listed once at most, by counts, so the order never matters.
