FINISHED (branch claude/bend-fable-compose; files: model/Compose.bend, tests/model/compose.bend, REPORT.md)
Model: not recorded here. A `Model: <id>` line was requested, but this session's rules forbid writing a model
identifier into any pushed file; ask in the session.

# Compose: independent groups of a print (old blocks: smelter, conveyors, node; on model/Ports.bend)
Base merged: t3/bend-laws-snapshot 8e0130c. Verdicts seen at the last commit, each exactly `ALL PROOFS CHECK`:
`$BEND <f> --verdict` for model/Compose.bend, tests/model/compose.bend, model/Runs.bend, model/Ports.bend.
No @unsafe, no holes, no assumed lemmas. Deliberately wrong variants of the statements and test proofs are rejected.

## 1. The claim as stated is FALSE (kernel-computed counterexample, tests/model/compose.bend)
Group A = one empty belt about to fall asleep; group B = smelter + coal belt; no exit crosses. In placement order:
`alone_a`, `alone_b`: each alone sells 0 silicon in the tick; `together`: the join sells 1. Cause: a belt falling
asleep moves the LAST queued entry to the front (Machine's swap), here putting B's belt ahead of B's smelter.

## 2. What holds (proved in Bend; `<7>` = `+a: P.Plant, +b: P.Plant, +s: P.State, +sa: P.State, +sb: P.State,
## +seal_a: Sealed(a), +seal_b: Sealed(b)`; `<St m x>` = `P.Steady(P.size(m), P.fcount(m), P.ftop(m), x)`)
    def join(a: P.Plant, b: P.Plant) -> P.Plant        # b's parts and feeds after a's, indices moved by size(a)
    def tick_join(a: P.Plant, b: P.Plant, s: P.State, sa: P.State, sb: P.State, seal_a: Sealed(a), seal_b: Sealed(b),
      joined: Joined(P.size(a), s, sa, sb), ok: <St join(a, b) s>, oka: <St a sa>, okb: <St b sb>, fed: Fed(a, sa),
      calm: CalmTick(P.size(a), join(a, b), s)) -> Tocked(P.size(a), P.tick(join(a, b), s), P.tick(a, sa), P.tick(b, sb))
    def run_join(t: Nat, <7>, inv: Inv(a, b, s, sa, sb), calm: CalmRun(t, P.size(a), join(a, b), s)) ->
        Inv(a, b, ticks(t, join(a, b), s), ticks(t, a, sa), ticks(t, b, sb))
    def sum_join(t: Nat, <7>, inv: Inv(a, b, s, sa, sb), calm: CalmRun(1n+t, P.size(a), join(a, b), s)) ->
        Tocked(P.size(a), P.tick(join(a, b), ticks(t, join(a, b), s)), P.tick(a, ticks(t, a, sa)), P.tick(b, ticks(t, b, sb)))
    def still_tick(a: P.Plant, b: P.Plant, s: P.State, sa: P.State, sb: P.State, +fuel: Nat, seal_a: Sealed(a),
      seal_b: Sealed(b), joined: Joined(P.size(a), s, sa, sb), oka: <St a sa>, okb: <St b sb>, fed: Fed(a, sa),
      ua: QuietTick(fuel, a, sa), ub: QuietTick(fuel, b, sb)) -> StillTick(fuel, P.size(a), join(a, b), s)
    def quiet_run(t: Nat, <7>, +inv: Inv(a, b, s, sa, sb), ua: QuietRun(t, M.tank(P.size(join(a, b))), a, sa),
      ub: QuietRun(t, M.tank(P.size(join(a, b))), b, sb)) -> Inv(a, b, ticks(t, join(a, b), s), ticks(t, a, sa), ticks(t, b, sb))
    def quiet_join(t: Nat, <7>, +inv: Inv(a, b, s, sa, sb), ua: QuietRun(1n+t, M.tank(P.size(join(a, b))), a, sa),
      ub: QuietRun(1n+t, M.tank(P.size(join(a, b))), b, sb)) -> Tocked(<as sum_join>)
Underneath: `sim` (Machine's update loop on joined parts ends in the two groups' loops side by side, given `Calm`)
and `calm_quiet` (both groups quiet alone => the whole calm and quiet). Types, all defined in Compose.bend:
- `Sealed(m)`: every belt/smelter exit and every inlet of m points at one of m's own parts (sinks, walls are free).
- `Joined(n, s, sa, sb)`: cells and backlogs appended, same clock, fault = either's, and each group's update order is
  the whole's order restricted to it. ANY interleaving of the two orders is allowed, not only "a first".
- `Tocked(n, rw, ra, rb)`: next states Joined; coal in = sum; sand in = sum; silicon = `M.deliver(fault of whole, sum)`:
  the sum unless the whole has faulted (Ports then reports 0); the whole faults iff a group does.
- `Inv`: Joined + Ports.Steady of all three + one backlog per inlet of a. Every calm tick keeps it (`tick_inv`).
- `CalmTick/CalmRun`, the exact order condition, on the whole: at each update where a belt falls asleep, moving the
  last queued entry to the front commutes with restricting the queue to the sleeper's group and leaves the other
  group's restriction unchanged (`Home`). For distinct entries: the last queued entry belongs to the sleeper's group,
  or no group has two entries queued. In the counterexample it fails exactly as `[1n, 0n] == [0n, 1n]`.
- `QuietTick/QuietRun`, a condition on each group ALONE: no update puts a cell to sleep (fuel = the whole's 4 per
  part). Then the whole is calm and quiet, so the sums hold at every tick for every interleaved order.
tests/model/compose.bend instantiates `sum_join` (order [1,2,0] of the counterexample cells; A's belt does fall
asleep) and `quiet_join` (placement order, awake belt), and computes the values (0, then 1 = 0 + 1).

## 3. Timing (P8) and side belts
Nothing uses Nominal timing: parts, gain/full and `fire` are arbitrary, so every result holds for Float-timed parts.
Side belts are not excluded: a belt passing a smelter of its own group is inside the group; `Sealed` only forbids
exits that leave the group. A smelter that offers to a belt of another group makes the groups dependent (not covered).

## 4. Gaps and assumptions
- Calm is sufficient and is what the proof needs at each sleep; it is not shown necessary for the sums (they can
  agree by luck). Real prints do have sleeps (a belt empty for 60 updates, so at start-up and on sparse belts), so
  Calm must be checked on the whole for those ticks, or the belts kept busy (then QuietRun, checked per group).
- `join` is a block join of parts lists. A compiled print (Ports.compile) is not literally a join of compiled rows;
  invariance under renumbering parts is NOT proved. No k-row corollary (dropped as instructed). `Inv` and `Sealed`
  are hypotheses (explicit terms in the tests); Sealed/Steady of a join from its halves is not proved.
- Two groups per theorem; more by nesting joins (a join is quiet when its halves are: `still_quiet_tick`).

## 5. What carries over to more blocks (P9)
Reusable as is: join/lift, frames (`embed`), order projections (`below/above`), `Yard`, Home/Calm/Quiet, the loop
inductions, the tick assembly (feeds, faults, reports), the many-tick theorems. Per new block kind: one frame lemma for
its update (the chain ending in `update_in`, today Track and Oven), and `Shut` must list every cell the block reads or
writes: unloaders pull from neighbours, bridges and mass drivers link at range, routers/sorters hand back. Shared
power is a coupling: with phase conveyors or mass drivers, groups are independent only if each group's power state
is fixed (as `Oven.on` is today). The counterexample stays as long as belts can sleep and reorder the queue.
