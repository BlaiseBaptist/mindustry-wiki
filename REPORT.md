INTERIM (branch claude/bend-fable-flow, task: model/Flow.bend). Nothing is proved yet.

Toolchain: bend 2.0.41 and lean 4.34.0, checksums matched; `model/Runs.bend --verdict`
printed ALL PROOFS CHECK.

Plan (each step is pushed when it checks):

1. Static data per part: `Info` (belt: coal forbidden, sand forbidden, silicon counted;
   smelter: coal forbidden, sand forbidden, can craft, counted in U; other). A decidable
   check `sound(parts, feeds, infos)` ties them to the plant: flags follow every belt's
   one exit, a smelter that is not "live" is unpowered or has coal or sand forbidden, a
   smelter outside U has no counted belt next to it, no feed puts a forbidden item on its
   port, no feed carries silicon, every oven has Nominal timing.
2. Dynamic core, for every plant and every sound infos: each tick keeps all cells clean
   and 40 * (silicon delivered so far) + potential <= |U| * ticks. This is (d), and the
   dynamic half of (a), (b), (c).
3. Rates: Ports.serves gives |U| >= ceil(wanted / (1.5 n)). This is (e).
4. Static: labels (the smelter a belt's exits lead to), canonical infos are sound, and
   the roles for Floor.bend (coal and sand inlet per smelter of U, a belt next to it
   whose exits do not lead to a smelter, a node, each shared by at most 1, 1, 3, 14).

No fault is used so far: a belt whose exits lead to a smelter can never give its silicon
away, so it is not counted, which covers inlets that feed a smelter.
