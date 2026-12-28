FINISHED (stopped at a session handover): monotonicity refuted for general rows; not proved for the 4x2

Branch claude/bend-mono. Files: model/Mono.bend, tests/model/mono.bend.
Setup: bend 2.0.41 and lean 4.34.0, checksums matched. Verdicts I saw:
`bend model/Runs.bend --verdict`, `bend model/Mono.bend --verdict` and
`bend tests/model/mono.bend --verdict` (run in tests/model) all print ALL PROOFS CHECK.
To compile: `bend f.bend -o f.c`, then /usr/bin/clang (Lean's bundled clang has no stdbool.h).

Public signatures (model/Mono.bend)
- tick_in(+m: M.Machine, ca: Nat, sa: Nat, s: M.State) -> M.After and
  step_in(x: M.Live, ca: Nat, sa: Nat) -> Service.Tally<M.Live>: Machine.tick with
  ca coal and sa sand arriving this tick, waiting outside with no cap.
- type Inlet{port, side, item}, Row{parts, inlets}, Run{cells, order, queue, clock, fault},
  Out{silicon, run}, Pace{tick, made, run}.
- tick_row(+r: Row, arr: +List<Nat>, s: Run) -> Out: any number of inlets (P1);
  each inlet is entered from behind or from the side, with its own uncapped queue.
  Otherwise it is Machine.bend's own fill rounds, update loop and fault rule.
- go(n, +r, +xss, p) -> Pace; made_by(n: Nat, +r: Row, +xss: +List<+List<Nat>>) -> Nat;
  ahead(a, b) -> Bool: both schedules sorted, and the k-th item of a no later than b's.
- law go_add: go(a + b) = go(b) after go(a). PROVED.
- law not_monotone: Yes(ahead(cx_a(), cx_b())) & made_by(197n, cx_row(), cx_a()) == 1n
  & made_by(197n, cx_row(), cx_b()) == 2n. PROVED (kernel; 8-tick chunks, with states
  printed by a compiled run).

The result: the claim "earlier items never delay a later delivery" is FALSE for rows
cx_row: smelter (listed first); coal 1 -> 2 (side entry) -> smelter; sand 3 -> 4 -> 5 ->
smelter; silicon 6 -> 7 -> 8 -> sink. One layout that fits P2/P5/P6: an 8x3 box, with
the node next to the smelter. a = coal [7,7], sand [0,5,24,40,102];
b = coal [12,12], sand [0,8,31,51,117].
Cause (belts falling asleep): a's last sand comes earlier, so belt 3 sleeps at tick 175,
not 190. Its removal swaps the last order entry, belt 8, in front of belts 6 and 7.
a's silicon then loses one tick on the 7 -> 8 hop. Stale minitem played no part.
Random rows (tests/model/mono.bend, mode 1): 3 failures in 500 trials, and more in a
3000-trial hunt. Every failure was a lag of exactly 1 silicon, which looks like a 1-tick
phase shift. All failing rows had a chain of 2 or more belts. That the lag stays bounded
is NOT proved, and NOT exhaustively computed either.

The 4x2 print itself: COMPUTED only, not proved. Random dominated arrival pairs over
3000 ticks found no failure: 3200 trials with Machine.tick's rules (tick_in), and 3200
with the 4x2 as a row. The 5x2 (two-belt exit) and 6x2 (two-belt inlets) rows each had
200+ trials with no failure. Argument (not formalised): the smelter is first and never
moves
in the order, and no belt hands to another belt, so the order cannot matter there.

Gaps and assumptions
- Nothing here proves Best.Seed() or any rate claim. No monotone order on states was
  found or proved for the 4x2. Belt floats, stacking with a stale minitem, and the order
  list would all need lemmas.
- tick_in and tick_row use uncapped outside queues. Machine.tick (as Runs.job uses it)
  drops anything waiting past 5. tick_row on the 4x2 row was not proved equal to M.tick.
- Rows in the tests are built from parts, not from Game.Layout. Random rows may not all
  be buildable; cx_row is (layout above). Arrival schedules are arbitrary, not P3 rates.
- Inlet belts running alongside a smelter (P6) were not tested.

What I was about to try next: (1) measure the worst-case lag in ticks on random rows, to
check a "monotone up to a constant" statement; (2) for the 4x2, define an order on
virtual item positions (an item stacked or queued counts as 0.4 behind the one ahead)
and test whether one tick preserves it, before trying any proof.
