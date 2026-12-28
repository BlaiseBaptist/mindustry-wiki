INTERIM: k3_6x3, the print of the table's row for k = 3. Invariant found and tested; nothing proved in Bend yet.

Branch claude/bend-three, from t3/bend-laws-snapshot 3a5b59e. No Bend proof is started: the go-ahead was to be a line in
REPORT.md on claude/bend-two that the generator carries over. At 8ceef37 it says "The method does, the script does not".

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
- L.runs and L.keeps are not proved for any print here. L.legal of this print is a computation in tests/model/law.bend.

## Next, after the go-ahead: model/ThreeRuns.bend
legal, then the short machine equal to B.step, then `runs` and `keeps` from one lemma, for every request.

## Run again
    $BEND explore/three/sim/drive.bend -o build/drive.mjs
    cd explore/three/sim; python3 compare.py ../../../build/drive.mjs 1 12 1500; python3 ghost.py 1 12 3000
    python3 induct.py 0 0 4      # coal, part 0 of 4; first number 1 for sand; add slow or small to see it fail
    python3 induct_out.py
