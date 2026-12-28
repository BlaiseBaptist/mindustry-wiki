INTERIM: the counting law and its way to Law.runs and Law.keeps are proved (model/Behind.bend). k3_6x3 itself: invariant
tested, no print proved yet.

Branch claude/bend-three, from t3/bend-laws-snapshot 3a5b59e.

## Ready for others: model/Behind.bend (verdict seen: ALL PROOFS CHECK)
Any machine, any number of smelters, any bound; no print in it. Proved in Bend, no assumption:
- counted: give, per state, the work held as coal and as sand (`coal`, `sand`: any Nat), with a ghost G if wanted. Show per
  tick, for each line, `Line`: held + owed <= held' + per * work, or full <= held'; and `Reason`: owed <= per * work, or
  coal' < coal_full, or sand' < sand_full. Then `Behind(owed, per, most, s)`: owed * t <= per * work(t) + most for all t.
  counted_by is the same where each tick's proof picks the next ghost itself (`Turn`); it is the easier one to use.
- sells_by: `Sells`, from a per-tick `Stage`: work + held <= 40 silicon + held', with held bounded.
- frugal_fed: `Frugal` for every plant with a coal feed and then a sand feed at r and 2 r a second, whatever its blocks. All
  ten rows of the table have these feeds.
- busy_behind: Behind gives Timing.busy_on for n copies. sold_behind: Behind and `Sells` (work <= 40 silicon + kept) give
  the silicon. draws_drawn: one copy's draw to that of n.
- runs_behind, keeps_behind: from `Steady` (Behind and Sells under Nominal, Behind under Float, at the share of the request)
  for every luck to L.runs(o, q, d, 1n+j) and L.keeps(o, q, d, 1n+j), for every order o, request q and design d. runs also
  wants `Frugal` (the draw) and `Affords(q)` (budgets >= use).
For a share of a / (1 + p) silicon a second: owed = 2 a, per = 3 (1 + p).

## Result
k3_6x3 is the easier one, and the table needs no change. The invariant covers EVERY request up to the full 4.5 a second and
every supply at or above its use, `runs` and `keeps` alike. It has no case for "less than full".
Idea: count the work held as coal and as sand in the whole print. Supply adds at least what the request asks, so the ovens
can fall behind by no more than the stock that fits, 1121 smelter-ticks. Which oven an item goes to doesn't matter, so no
neighbour order, flip bit or update order occurs. Statement and reasons: explore/three/INVARIANT.md.
k3_9x2 also keeps up in every run, but its third smelter is fed by an unset unloader with counters of its own.
No luck, supply or request was found at which either print fails.

## Tested, not proved (explore/three/sim, Python; drive.bend is the model compiled to JavaScript)
Random cases: request from about 0.01 a second to full, supply at the use, just above, any, and 11 a second, both timings,
random neighbour orders and unloader counters, and in every third case a random update order (beyond Law.works).
- compare.py: both short machines equal the compiled B.step in the whole state: 978,000 ticks with full requests, 720,000
  with any request, half for each print.
- ghost.py: the invariant after every tick of k3_6x3, 200 runs of 5,000 ticks: no violation; at most 824 behind.
- long.py: supply exactly the use, Float: 150,000 ticks at 4.5 a second, 100,000 at 3.5 and at 0.1: no violation.
- induct.py: one tick keeps the coal and sand part from every abstract state at the edge of the invariant, with the request's
  labour at 1, 2 or 3 ticks a tick: 2,161,665 states for coal, 909,665 for sand, none fails.
- induct_out.py: the same for the silicon part, all 6 orders of A, B and the belt: 13,875 states, none fails.
- Both tests do fail when they should: a slower belt, or a jam that means less stock.
- survey.py: the short k3_9x2, 80 runs of 8,000 ticks: at most 545 behind, not growing.

## Gaps
- The induct tests are on abstract states and take E at its least value; that more E only helps is argued, not checked.
- That the ghosts follow the U32 belt positions (rounding) is tested by ghost.py, not proved.
- L.runs and L.keeps are not proved for k3_6x3 yet. L.legal for every request: model/Table.bend on claude/bend-table.

## Next
Whether laws per block about B.step can replace a short machine
per print; then model/ThreeRuns.bend.

## Run again
    $BEND explore/three/sim/drive.bend -o build/drive.mjs
    cd explore/three/sim; python3 compare.py ../../../build/drive.mjs 1 12 1500; python3 ghost.py 1 12 3000
    python3 induct.py 0 0 4      # coal, part 0 of 4; first number 1 for sand; add slow or small to see it fail
    python3 induct_out.py
