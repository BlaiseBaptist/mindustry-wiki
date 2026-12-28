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
Both outlets are plain conveyors: 29 visits from behind, 15 from the side, 12 between two items. r: the last deadline on the belt,
0 if it is empty. Belt 4 has C behind it and B beside it: that is `Half` of model/SixByFourHalf.bend (session more), with
a = cc(B), b = cc(C). Between two ticks:

    last from behind:    r <= 29,  r + 10 <= b
    last from the side:  r <= 41,  r <= a + 2,  and  r <= 15 or r <= b + 2
    C keeps no silicon. B keeps at most one; then for some h with the unload timer due in h ticks:
        r <= h + 7,  r + 10 <= a,  13 + h <= a,  h <= b,  and the last item is from behind or the belt is empty

Belt 3 is the same with A behind it and nothing beside it: Half with made 0, a = 0. The lemmas of SixByFourHalf hold for any order
in which the two smelters and the belt are updated. An earlier version counted waiting silicon with weights; that count was not
kept for every update order, so it is gone.

## Tests (sim; Python, the model compiled to JavaScript)
- compare.py: the short machine equals B.step in the whole state: 304,000 ticks, any request, supply, timing, neighbour orders,
  half of the runs also with other update orders.
- ghost.py runs: 287 (both supplies 0 to 6 % above the use in steps of 1/1000) and 251 runs of 5,000 ticks: no violation, at most
  817 smelter-ticks behind.
- ghost.py tick: one tick from 168,394 made-up states that satisfy the invariant, most at its edge, any update order: none breaks it.
- Spoilt numbers (BREAK) fail: full 900, wait 939, side 15, rear 2, jam 1 bad states. The last two are weak: few states get there.

    python3 ghost.py runs 11 40 5000 near;  python3 ghost.py tick 1 40
    bend drive.bend -o drive.mjs;  python3 compare.py drive.mjs 7 40 4000
