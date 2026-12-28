# The invariant for the 4x2, and how it is proved in model/FourRuns.bend

STATUS: PROVED. `four_keeps`, `four_runs` and `four_works` in model/FourRuns.bend check under `--verdict`.
The section "The invariant for every rate" below is what is proved (as `Inv`, with `JN` inside a tick).
The first section and "Earlier version" are history: the Float-only, full-use attempt.

## How the proof is built (generator: gen.py; one Python file per layer, in this order)
- part1.bend, sections.py: the short machine and `tick_eq` / `step_eq` / `init_eq` (it equals the model).
- belts.py: one item on a belt (`lead_far`, `follow_far`, `open18`, `shut18`).
- line.py: `Sch{P}`, the schedule of an inlet belt, and `visit_{P}`: a visit keeps it. P = 40 coal, 20 sand.
- lists.py: counts of each block in the todo and done lists (`Cn`), for any update order.
- feed.py: `feed{P}`: the feed keeps `Sch` and the backlog clause `K`, for any supply.
- clock.py: `Clk`, the craft clock, one statement for Float (bound) and Nominal (exact).
- loop.py: `JN`/`JS`, the invariant inside the update loop; `sm_core` (smelter), `v1..v8` (other blocks),
  `run_keeps` (the whole loop, by induction on its fuel).
- tick.py: `Inv`, `Post`, `keep`: one tick keeps `Inv` and gives the two accounts
  (demand <= work + allowance; under Nominal, work <= 40 silicon + craft in progress + item on the outlet).
- final.py: induction over ticks (`beh_N`, `beh_F`, `sel`), the start (`inv0`), the rates (`sup_coal`,
  `sup_sand`, `rate_fits`), and `four_keeps` = KeepUp.KeepUp(Table.chosen(1n), Table.most(1n)).

## For a second print (what to change)
- line.py, feed.py, clock.py, lists.py, linarith.py are per line or per block and can be reused as they are.
- loop.py and tick.py name the 4x2's fields (two inlet belts, one outlet, one smelter). A print with more
  belts per line needs longer `Sch` chains (a deadline per item across belts) and one visit lemma per belt;
  with two smelters the records `JN` and `IN` need one clock, allowance and demand clock per smelter.
- Bend rules that cost time: a pair is opened with `(+a, +b) = x` only when x is a `+` parameter of a
  `Data` type (declare records with Sigma, not `&`); matches go in binder order, so open a nested pair right
  after it is bound; a record's helper names must not shadow parameters (r1, rest, s2 did); weights in
  linarith.lin repeat the hypothesis, so multiply by a constant with A.mul_le_mul_l instead; closed facts next
  to U32 literals go into named defs (belts.K).

## First version (history): Float, supply at or above full use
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

## The invariant for every rate (proved; also tested by sim/ghost2.py and sim/induct2.py)
The sections below this one are the earlier version, for supply at or above full use and a fixed update order.
It is not enough for the table: requests far below the full rate make the inlet belts sleep and wake, which
permutes the update order, and the smelter then waits for items. The version here covers that.

Parameters: a demand rate kd/md <= 1 of smelter-ticks a tick (the labour of the request), feeds num_k/unit_k with
P_k * md * num_k >= kd * unit_k, P = 40 for coal and 20 for sand (supply at or above the use of the request).
Goal: md * work(n) + const >= kd * n.

Ghost values: a demand clock r < md (r += kd at the smelter's visit; a "demand tick" when it wraps), cc with
T.Ahead(cc, progress), sigma (allowance), c = cc + sigma, a deadline d for every item on an inlet belt and d3 for
the item on the outlet, tu_k for each feed. sigma + 1 on a worked tick without demand, - 1 on an idle demand tick;
so c + P x falls by exactly one on a demand tick and never otherwise, and work(n) + sigma_0 >= demand ticks.

Flags inside a tick: vS = the smelter was visited, vB = this belt was visited (both 0 at the start and both 1 at
the end for every belt with items; they are counts of the block in the done list of the update loop).
For a line with stock x, period P, n items with deadlines d_1..d_n (lead first):
    I_j:     d_j + 80 + vB <= c + P (x + j) + vS
    F:       109 + tu <= c + P (x + n + 1)             (no flags; tu >= 1 between the feed and the smelter's visit)
    K:       P md unit + r unit <= P md level + md unit tu     (r + kd in place of r between feed and smelter)
    bounds:  d_j + 12 (n - j) <= 53, d_j >= 12 for j >= 2, pos(d_j, p_j), cc <= 39
    outlet:  m = 0, at most one item, pos(d3, p), d3 + 1 + vB3 <= cc + vS
Events:
    feed, c items released (needs an open entrance): d := min(d, 18) for the items there, 29 for the new ones,
        tu += P c. Nothing released though level >= unit (entrance shut or belt full): tu := max(tu, 1).
    smelter: demand tick -> tu - 1 for both feeds and c - 1; craft ends -> c + 40, x - 40 / P, d3 := 29.
    belt visit: delivered items leave (x + 1 each); lead d' = d - 1; follower d' = max(d - 1, d'(ahead) + 12).
        A lead that stays at the end means x >= 10 at that moment, and every line then follows from the bounds.
No stock (a = 0 or s <= 1) gives c >= 40 > cc from I_1 or F, so sigma >= 1 on every idle demand tick.
The update order is any list; what is needed of it: the smelter occurs once, a belt with items occurs once.
Start: cc = 39, sigma = 70, tu = P, r = 0.

sim/ghost2.py runs the short machine with these ghosts at random rates (low, exact, far above) and checks every
clause after every event: 0 violations in 700 runs of 6000 to 12000 ticks, up to 17 different update orders in a
run, sigma never below 2. sim/induct2.py checks on 2.7 million abstract states that each event keeps the line
clauses in both orders of smelter and belt: 0 failing states.

## Earlier version: full use only (sim/induct.py)
Order of updates is [0, 1, 2] followed by [3, 5, 6, 7], [3, 7], [7] or [7, 3] (belts 5 and 6 fall asleep at
tick 60, belt 3 sleeps and wakes; belts 1 and 2 never sleep: an empty inlet belt has n + tu <= P).
For a line with stock x (a or s), period P (40 coal, 20 sand), n items with deadlines d_1..d_n, c = cc + sigma:
    I_j (j = 1..n):  d_j + 79 <= c + P (x + j)
    F:               108 <= c + P (x + n + 1)   and   107 + tu <= c + P (x + n + 1)
    Z:               d_1 >= 1 or x >= 10        (an item at the end stays only if the smelter is full)
    bounds:          d_j + 12 (n - j) <= 53, d_j >= 12 for j >= 2, tu <= P, cc <= 39
A release needs an open entrance, so every item then has d <= 18 (re-picked); the new item gets d = 29.
A visit: lead d' = d - 1; follower d' = max(d - 1, d'(ahead) + 12). A craft that ends gives c + 39 and x - 40 / P,
so c + P x falls by at most one a tick, like the left sides. If the lead is blocked then x >= 10 after the tick
and every line follows from the bounds alone. sigma = 0 forces a >= 1 and s >= 2 (I_1 or F with Z), so no tick is
lost once 68 are lost. Supply at or above the use enters only as P * num >= unit (tu = P after a release).
