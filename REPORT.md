FINISHED: calm. The decision has no third answer. B.calm holds for every design that can be placed, not for every job. The step limit of the plastanium replay is tested, not proved.

Merged with t3/bend-laws-snapshot at 4020251; model/Law.bend, model/Blocks.bend and their tests are its versions, unchanged.
`--verdict` printed `ALL PROOFS CHECK` for model/Calm.bend, tests/model/calm.bend, model/Law.bend, model/Blocks.bend, tests/model/law.bend, tests/model/blocks.bend. No @unsafe, no holes, no assumed lemmas.

## Proved in Bend (model/Calm.bend)

No third answer, for every design and job, placed or not:
- `decide(+q: Rate.Request, +d: B.Design, +n: Nat) -> B.runs(q, d, n) | (B.runs(q, d, n) -> Empty)`
- `decide_job(+j: B.Job, +q: Rate.Request, +n: Nat) -> B.serves(j, q, n) | (B.serves(j, q, n) -> Empty)`

The same for the machine of Law.bend, in any order the blocks may have been built, each with `(+o: L.Order, +j: B.Job, +q: Rate.Request, +n: Nat, ok: M.Yes(L.is_order(o, j)))`:
- `decide_serves(..) -> L.serves(L.start(o, j), q, n) | (L.serves(L.start(o, j), q, n) -> Empty)`
- `decide_delivers(..)` and `decide_busy(..)`: the same for `L.delivers` and `L.busy`.
- `begin_cycle(+o: L.Order, +j: B.Job, ok: M.Yes(L.is_order(o, j))) -> Rep.cycle(~B.Live, ~B.step, L.start(o, j))`

These decide one job (one luck, one timing, one supply). L.works asks for every luck and every offered rate; it is not decided here. No theorem here takes L.works as a hypothesis.

The invariant: `Kept(+l: Nat, x: B.Live) -> Data`, with `init_ok` and `step_ok(x: B.Live, +l: Nat, o: Kept(l, x)) -> Kept(l, B.step(x))`. It bounds every list and number of the state. Nothing grows for ever: ages are capped, ranks stay below the number of partners, `sold` counts one tick only.

The room:
- `calm_placed(+n: Nat, +j: B.Job, ok: M.Yes(B.placed(B.design_of(j)))) -> M.Yes(B.calm(n, B.init(j)))`
- `calm_small(+n: Nat, +j: B.Job, le: I.covers(wide(j), 40n)) -> M.Yes(B.calm(n, B.init(j)))`: also when blocks overlap, up to 40 blocks in the site.
- `never_wild(+d: B.Design, +ok: M.Yes(B.placed(d))) -> B.Wild(d) -> Empty`

Step limits, for every job:
- B.run, 4 per block and tick: `run_enough` (more steps give the same work, from any state that `Kept` allows).
- B.accepts, 3: `accepts_enough` (3 + x steps answer as 3 do; a third gate in a row refuses).
- B.hand, 3: `hand_enough` (once accepted, 3 + x steps do as 3 do and nothing is lost). Every caller asks first: `give_lost`, `unload_lost`, `hub_lost` show that the lost flag does not change. They are stated per caller, not joined into one theorem about a whole tick.
- Plastanium replay, 64 * (1 + n) per placed block: `replay_none(+s: B.Site, +l: B.Luck, e: M.No(B.has_tray(B.places_of(s)))) -> M.No(B.dock_short(s, l))`, and `replay_exact`: if the limit is not reached, x more steps give the same docks, so the result does not depend on the limit.

## False

"B.calm for every job": stacked blocks break it. Put unloaders on two adjacent tiles, half on each; each has all of the other tile's as partners, so the state grows with n^3 and the room with n^2. The state at tick 0 is already too big. Computed with a compiled run:
- no luck: 199 unloaders fit (2082713 of 2092806 bits), 200 do not (2118706 of 2109702).
- counters spread by luck: 151 fit (1351775 of 1357062), 152 do not (1381306 of 1370886).
These are the smallest of this family, not proved the smallest of all. Such designs can't be placed, so they fault anyway, and decide still answers. No change to Blocks.bend is needed.

## Open: the plastanium replay with plastanium conveyors

Not proved: that a placed design never needs 64 * (1 + n) steps for one placement. No design was found that comes near it.
- Tested with a model of the replay in C (not in the repository): 2.25 million random layouts of 3x3, 5x5 and 9x9 tiles with random neighbour orders, and hill climbs on full 4x4, 6x6 and 10x10 squares. Worst: 67 steps for 16 blocks (limit 1088), 106 for 36 (2368), 213 for 100 (6464). At most 3.95 per 1 + n; no conveyor changed more than twice per placement.
- The C model agrees with Bend on the worst 3x3 and 4x4 layouts in the filed order, on the exact number of steps and the docks (tests/model/calm.bend).
- What a proof needs: a bound on how often docks change in one placement. Each change costs at most 5 steps, so 12 changes per block would do. Whether a conveyor unloads depends on the one behind it, and those chains can close into rings, so an argument along the chain alone is not enough.
A caller can check `B.dock_short` for one design and one luck by computing it.
