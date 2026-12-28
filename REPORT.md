INTERIM. Session "placing", branch claude/bend-placing: what a pasted schematic builds, and moving a print.

model/BlockPlace.bend --verdict: ALL PROOFS CHECK.

Proved in Bend (move adds dx, dy to tiles, bridge targets, node links, ports and grid; tile order kept):
- move_compile(dx, dy, d, t, l) -> {B.compile(Job{d, t, l}) == B.compile(Job{move(d, dx, dy), t, l})}
- move_init: the same for B.init
- moved(dx, dy, q, d, n, L.works(q, d, n)) -> L.works(q, move(d, dx, dy), n), and moved_back for the other way

- built_apart(l) -> Yes(B.apart(tiles(built(l)))); built_area(l), built_cost(l): at most area(l), cost(l), from the tiles
- built_same(l, Yes(clean(l))) -> {built(l) == l}; built_linked(l): every link of built(l) leads to a building

To do: area and cost of a moved design, the origin, tests.
