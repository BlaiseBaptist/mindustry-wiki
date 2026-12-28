INTERIM - work in progress (branch claude/bend-fable-compose)

Model: not recorded here. A `Model: <id>` line was requested, but this session's
rules forbid writing a model identifier into any pushed file; ask in the session.

# Compose: independent parts of a print don't affect each other

Task: model/Compose.bend and tests/model/compose.bend. Base merged: t3/bend-laws-snapshot 8e0130c
(for model/Ports.bend). The join and the proofs are stated on Ports' Plant/Feed and Machine's loop.

## Verdicts seen

- `$BEND model/Runs.bend --verdict` -> `ALL PROOFS CHECK` (baseline).
- `$BEND model/Compose.bend --verdict` -> `ALL PROOFS CHECK` (this commit).

## Proved so far (kernel-checked, no @unsafe, no holes)

`join(a, b)`: b's parts and feeds after a's, b's indices moved by a's number of parts.

    def sim(fuel: Nat, y: Yard, +fa: Nat, +fb: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool,
      +n: Nat, +nb: Nat, +len: {List.length(&2, M.Part, pa) == n : Nat}, +ca: Closed(n, pa), +cb: Closed(nb, pb),
      hw: M.Held(Nat.add(n, nb), 0n, fuel, whole(y)), ha: M.Held(n, 0n, fa, low(n, y)),
      hb: M.Held(nb, 0n, fb, high(n, y)), calm: Calm(fuel, n, join_parts(pa, pb), fire, whole(y))) ->
        Split(n, M.run(fuel, join_parts(pa, pb), fire, whole(y)), M.run(fa, pa, fire, low(n, y)),
          M.run(fb, pb, fire, high(n, y)))

In words: one run of Machine's update loop on the joined parts ends in the two groups' own
loops side by side (cells appended, each group's update order the whole's order restricted
to it, silicon counts added, wrong-item flags or-ed), provided
- `Closed`: no belt or smelter exit of a group points outside it,
- `Held`: the three works are within Machine's bounds (as Ports' `Steady` gives), and
- `Calm`: the exact condition on the shared order. Whenever a belt falls asleep in the
  whole loop, the swap Machine.requeue does (last queued entry to the front) must be the
  swap the sleeper's group does alone and must not reorder the other group's entries (`Home`).

## The claim is false as stated (kernel-checked, tests/model/compose.bend)

`$BEND tests/model/compose.bend --verdict` -> `ALL PROOFS CHECK`. One tick, three cells:
group A is one empty belt about to fall asleep; group B is a smelter one update short of a
craft and out of coal, and a belt holding the coal. `alone_a`, `alone_b`: each alone delivers 0
silicon this tick. `together`: joined in placement order they deliver 1. A's sleeping belt
moves B's belt ahead of B's smelter in the shared update order. Every hypothesis of `sim`
but `Calm` holds there. (Also seen by running: two 4x2 prints joined deliver on ticks 135
and 136 where each alone delivers on 136, for 2000 ticks; same long-run rate.)

## Still missing

- The tick-level theorem for Ports.tick (feeds, faults, reports add) and many ticks.
- The simple sufficient condition (no belt of either group falls asleep in the tick).
- A concrete instance of the theorem in tests/model/compose.bend.
