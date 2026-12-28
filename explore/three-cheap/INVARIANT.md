# Why the 6x3 of cost 185 keeps up with every request (tested; what is proved is in REPORT.md)

Smelters A 0 (left), C 1 (right), B 2 (top middle). Belt 8 brings coal up into sorter 6 (set to sand), belt 9 sand up into
overflow gate 5. Belt 3 takes A's silicon, belt 4 that of C (from behind) and of B (from the side).

## Coal and sand: the same as for the older 6x3
The gates hold nothing. Coal goes to C, or through gate 5 to A, else to B; sand goes to B, else to A, or through the sorter to
C. So an item at the end of a belt goes into a smelter in that tick, and it waits only if all three hold 10 of it. Then the count
of explore/three/INVARIANT.md applies as it is (model/Stock.bend). With P = 40 for coal and 20 for sand, and cc the steps left
in a craft:

    x = P (items in the smelters and on the belt) + sum of cc,   g = the feed's credit, at most 5 P m
    rest:  with r = max(0, last deadline - 7):   g + r L <= 5 P m,   or   x + 5 P >= F + 1 + 3 r     (F = 1240, 699)

A smelter that stands still lacks an item: x is then at most 1037 for coal or 597 for sand, F less the backlog of 5 items.
Of the supply only "at least what is asked arrives" is used, and a backlog of at most 5 items.

## Silicon
Both outlets are plain conveyors: 29 visits from behind, 15 from the side, 12 between two items. Far: T, the last deadline on
the belt; it also runs down while the belt is empty. Belt 4 is open to C once T <= 17 and to B once T <= 8.

    out:   8 (17 c + 13 b + T) <= 232 + 5 cc(C) + 3 cc(B)       b, c: silicon waiting in B and in C
    wait:  c > 0 gives T + psi >= 17,  b > 0 gives T + psi >= 8       psi: ticks since the unload timer last ran, 0 to 4

So b <= 5 and c <= 4: no smelter holds 10, so none stops for room. Belt 3 is the same with A for C and nothing for B.
The weights 5 and 3 matter: with 4 and 4 one tick can break it, when two silicon wait in B and C takes the belt.
No run gets near such a state: only the one-tick test found it.

## Tests (sim; Python, the model compiled to JavaScript)
- compare.py: the short machine equals B.step in the whole state: 304,000 ticks, any request, supply, timing, neighbour orders,
  half of the runs also with other update orders.
- ghost.py runs: 392 + 366 + 290 runs of 5,000 ticks and 47 of 30,000, about half of them with both supplies 0 to 6 % above the use in
  steps of 1/1000: no violation, at most 817 smelter-ticks behind.
- ghost.py tick: one tick from 188,693 made-up states that satisfy the invariant, most at its edge: none breaks it.
- Spoilt numbers fail: the marks F, the jam, the wait, the base of `out`, and even weights.

    python3 ghost.py runs 1 40 5000 near;  python3 ghost.py tick 13 55
    bend drive.bend -o drive.mjs;  python3 compare.py drive.mjs 7 40 4000
