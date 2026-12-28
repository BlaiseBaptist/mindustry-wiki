# Do pauses keep coming back? (P8)

`sim2 drift` follows Float timing for billions of ticks. Between two moments when a smelter needs its 41st tick the
state repeats a short pattern, so it jumps over the identical rounds, and it stops when the whole state comes back
exactly: from then on every round is the same for ever. Each run follows all neighbor orders and starts of the unloader
counters that would decide the same way, and the rest is run again until every order is covered. That is
exhaustive computing, not a Bend proof. `explore/sim2/tests/drift.rs` checks both against plain simulation.

- `run.sh print.json...`: every order, 5 supplies (exact, +20%, +50%, coal x3, sand x1.8), direct and by belt.
- `clock.sh print.json...`: every order in long sessions, when the game's 32-bit clock has become coarse (see below).
- `k4_2x11.py`: the 136 candidates for k=4 in 11x2 (`SAVE=dir` writes the prints).

Results (`results/`): `exact.txt` (k=1 to 7), `k8.txt`, `clock-plain.txt` and
`clock-fast.txt` (plain or titanium conveyors
outside the print take its silicon away), `k4-2x11.txt`. "--order" picks one order for `sim2 run` and `sim2 cases`.

## Pauses that happen once

A smelter needs 41 ticks instead of 40 once in 2,796,201 ticks, at another moment for each smelter. That moves it
against the feeds, the unloaders and the others by one tick. When two of them then want the same item or the same
gap in the same tick for the first time, a smelter waits a few ticks. This shifts it out of the way and it keeps the new
distance. After one or a few such shifts (the last at tick 53 million) nothing meets any more.

## Pauses that return: the clock, a plain belt, and more than 3.75 silicon/s in one outlet

From 2^26 ticks in one session (12.9 days) the game's clock moves in steps of 8, from 2^27 (25.9 days) of 16. A smelter puts a
finished silicon straight onto the belt if there is room. Otherwise it stores it, and the store is only offered when the
clock moves. `k7-8x5` sends the silicon of three smelters, 4.5/s, through (13,8). With the clock from 2^27, +20% supply and
order 0,0,0,0,0,0,0,0,0,0,0 (same in the server jar, every tick from 0 to 9,000):

| tick | clock | what happens at (13,8), where an item needs 0.4 of a tile |
|---|---|---|
| 8009 | moves | smelter 2 stores 2 silicon, smelter 3 stores 9, but only 0.35 is free: both keep them |
| 8011 to 8023 | | there is room, but no store is offered |
| 8024 | moves | two items get in: one from the store of smelter 2, one just made |
| 8041 | moves | 0.23 free: smelter 3 now stores 10 and stops |
| 8048 | | one item just made goes straight in |
| 8056 | moves | 0.31 free |
| 8064 | | one item just made goes straight in |
| 8073 | moves | 0.35 free; there is room again 2 ticks later, too late |
| 8088 | moves | two items get in, as at 8024 |

So 4 items leave in 64 ticks, 3.75/s, where 4.5/s should. Smelter 3 stands still half the time, for ever. With an exact
clock a store is offered every 5 ticks, meets every gap, and all 4.5/s leave.
`k4-6x4` (4.4/s through (11,8)) does the same from 2^27 with +20% supply in 72 of its 288 orders: first at tick
13,982,446 (in the server jar too), when a slip has made the three smelters finish at the wrong moments.

**Cure:** titanium instead of plain conveyors outside, for the silicon; the prints don't change. No print of k=1 to 7 then
pauses again up to 2^28 ticks (51.8 days in one session). From 2^28 the clock moves every 32 ticks and one print still does:
`k7-8x5`, in an eighth of its orders, about 17 ticks once every 14 to 17 million ticks. There too a silicon store that is only
offered when the clock moves has filled up to 10.

A server that is restarted within 12 days never gets there.

## Not covered

- `k6-7x5` had 3 of its 356 runs not back at an exact state after 10 billion ticks, and none for `k8-8x6` in 3 billion in the few
  tried. An unloader there drifts freely and an exact repeat would take far longer. They had no pause after tick 14 and 54 million.
- `clock.sh` runs are 100 million ticks each: "no pause in the second half", often without an exact repeat. For k=8 the coarse clock
  was only sampled (`clock-k6-k8-sampled.txt`, 12 runs a case).
- By belt means two more titanium conveyors on each supply line. One coal line of `k8-8x6` has no room for them and stays as drawn.

## 22 tiles for k=4

None of the 136 candidates works, with any choice of outlets (312 prints), and it isn't a matter of order: all their orders
fail. For each, `results/k4-2x11.txt` names an order (`--order`), a supply and a state that comes back exactly:
in 216 coal or sand leaves for ever, in 96 everything jams and nothing leaves. At best one of the four smelters keeps running.
All need only the exact supply except number 28, which repeats exactly with coal x3. With the tiles placed in reverse or in a shuffled
order (`--tiles reversed`, `--tiles 7`) the outcome is the same. The first 6,000 ticks of all 312 are the
same in the server jar.
