INTERIM. Session "placing", branch claude/bend-placing: what a pasted schematic builds, and moving a print.

model/BlockPlace.bend --verdict: ALL PROOFS CHECK (moving only so far).

Proved in Bend (move adds dx, dy to tiles, bridge targets, node links, ports and grid; tile order kept):
- move_compile(dx, dy, d, t, l) -> {B.compile(Job{d, t, l}) == B.compile(Job{move(d, dx, dy), t, l})}
- move_init: the same for B.init
- moved(dx, dy, q, d, n, L.works(q, d, n)) -> L.works(q, move(d, dx, dy), n), and moved_back for the other way

To do: area and cost of a moved design, the origin, and what a pasted file builds.
