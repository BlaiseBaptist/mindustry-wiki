# The potential for the 4x2 (what is left to prove in model/FourRuns.bend)

Goal: `T.tireless(~Run, ~mstep, ~mdial, run0(M.Float{}, l, cn, cd, sn, sd), 1n)` whenever the supply is at
least the use (2 cn >= 3 (1 + cd) for coal, sn >= 3 (1 + sd) for sand). `tireless_4x2` then gives the theorem
on model/Blocks.bend. Below is the invariant I intend to prove. It is NOT proved. It was tested with
`sim/ghost.py` (a Python copy of the short machine plus the ghost values): no violation on 60 random
supplies at or above the use, 6,000 ticks each, and on the exact supply for 100,000 ticks, where it is
tight: 68 ticks are lost and the bound below is 68.

## Ghost values (not in the state; the proof picks them tick by tick)
- `cc`: `T.Ahead(cc, pr)`, so the craft in progress needs at least cc more steps before the step that ends it.
  After a craft ends cc = 39 (`T.turn_over`), a step that does not end lowers it by one (`T.turn_on`).
- `rho`: ticks lost so far. The potential. Claim: rho <= 68. Write sigma = 68 - rho.
- For each inlet belt a deadline d per item, lead first: `val(one) <= val(pos) + d * v`, v = speed - 100.
  Each visit: lead d' = pred(d); follower d' = max(pred(d), d'(item ahead) + 12); new item d = 29.
  From `lead(p) >= min(p + v, one)` and `follow(q, p') >= min(q + v, p' - gap - 96)`, and 12 v >= gap + 96.
- For each feed `tu`: `unit <= level + tu * num`. After a release tu = P (40 coal, 20 sand; this is where
  supply >= use enters: P * num >= unit), else pred(tu).
- For the outlet belt one deadline d3, with d3 + 10 <= cc: the belt is empty whenever a craft ends, so the
  smelter's buffer stays empty (m = 0) and it never waits for room.

## The invariant, at the end of every tick
Order of updates is [0, 1, 2] followed by [3, 5, 6, 7], [3, 7], [7] or [7, 3] (belts 5 and 6 fall asleep at
tick 60, belt 3 sleeps and wakes; belts 1 and 2 never sleep: an empty inlet belt has n + tu <= P).
For a line with stock x (a or s), q items per craft (1 or 2), deadlines d_1..d_n, up(h) = ceil(h / q):
    I_j  (j = 1..n):  d_j + 79 <= cc + sigma + 40 up(x + j)
    F1:               28 + K + 79 <= cc + sigma + 40 up(x + n + 1)
    F2:               28 + K + P + 79 <= cc + sigma + 40 up(x + n + 2)
      where K = max(1, tu, d_n - 16 if n >= 1, d_1 + 1 if n = 3)   (feeds until the next release)
    Z0:               d_1 = 0 implies x >= 10      (an item at the end stays only if the smelter is full)
    bounds:           d_j <= 53, tu <= P, cc <= 39
In words: the j-th item still to come arrives no later than the smelter visit that needs it, up to sigma
visits. The left sides fall by one each tick; the right side falls by one on a working tick (cc - 1, or
cc 0 -> 39 with x - q) and by one on a lost tick (sigma - 1), and not at all on the 41st step of a late craft.
If x >= 8 after a tick every line holds by the bounds alone, which covers a full smelter and blocked belts.
sigma = 0 forces a >= 1 and s >= 2 (I_1 or F1 with Z0), so no tick is lost once rho = 68.

## Proof plan
1. Belt lemmas on U32 (lead, follow, entrance open when the rear deadline is <= 17) with T.round_loses, T.add_val.
2. Closed forms of feed, smelter (with T.turn_on, T.turn_over, T.pace_on, T.pace_over) and belt visits,
   each returning the new ghost values; the four order shapes.
3. keep: Inv(gh, x) gives gh' with Inv(gh', mstep(x)) and 1 + rho <= work_on(x) + rho'; linear steps by T.lin.
4. n + rho <= made(n, x) + 68 by induction on n; then tireless_4x2.
The 4x3 needs the same for the overflow gate and the armored belt; not started.
