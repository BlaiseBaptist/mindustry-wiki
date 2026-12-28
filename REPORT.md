INTERIM

# Session two: p_k2_cost127 runs for every request (Table.Runs for k = 2)

Print being proved: p_k2_cost127 (2x6), the table's coming row for k = 2. It is as easy as k2_6x2: the
same machine turned by a quarter, only its outlet belt is slower. The invariant and its test cover both,
and no Bend proof had been started for k2_6x2, so switching costs nothing.
Nothing is proved in Bend yet.

## For the session that waits: does gen.py carry over to a second print?

The method does, the script does not. From reading it and planning this print:
- Kept: a short state Z, one closed form per block visit with a proof that B.visit equals it, then the
  update loop for any order, the feeds, the tick, step_eq and init_eq. The outlet belt, the feed rounds
  and the empty belts keep their text with other indices. The lemmas on Which, perm and mscan carry over.
- Hard-wired to the 4x2 and to be rewritten: one smelter at index 0, both inlet belts facing it, a
  silicon that always enters the outlet belt at its start, four neighbours of which one takes silicon.
- New here: gates (a give goes through one or two of them and may turn a flip bit), two smelters that share
  the outlet belt, and a side entrance to that belt besides the one from behind.
- The invariant is a new one, with no deadlines. It covers every request at or below the full rate and
  every supply at or above the use: explore/two/INVARIANT.md. It may well fit the 4x2 too (not tried).

## Why this print is easy
State: two smelters, two flip bits, the outlet belt, two supply belts outside, their backlogs. The gates
hold nothing. Coal and sand never share a belt; silicon passes the gates only to the outlet and turns no
flip bit. Neighbour orders: 2 for S1 (outlet belt from behind or from the side), 2 for S2 (no effect but
its counter); the other orders change nothing. The 4x3 has an armored belt and an overflow gate in a row,
so one item can hold up another there.

## Tested, not proved (explore/two)
- compare.sh: the Python machine equals model/Blocks.bend in 24 runs of 3,000 ticks.
- ghost.py: the invariant holds after every block update in 100 runs of 2,500 ticks on both prints and in
  160 more on this one: random requests from 1/36 of the full rate up, supply at the use, just above it
  and up to 11 a second, both timings, all neighbour orders.
