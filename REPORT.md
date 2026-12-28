INTERIM: the best of all designs, given a design of the class's shape for every rival (branch claude/bend-home)

Based on 79cf0ec and de232f0 (merged). New files: model/Home.bend, REPORT.md.
Seen: `$BEND model/Home.bend --verdict` prints ALL PROOFS CHECK.

Item 2, proved in Bend for requests of any size, without the limit of 15 silicon a second:

    law settle_works: q, d, +n, +some: Pos(num(wanted_of(q))), w: L.works(q, d, n) -> Stands(q, with_rates(d, share_of(q, n)), n)
    law stands_work: q, d, +n, +pos: Pos(n), one: Stands(q, d, n), two: Stands(q, d, n) -> L.works(q, d, n)

A full inlet gets 30 a second, the one that isn't gets use - 30 * (inlets - 1). `rate_table(q, limit)` lists them.

Item 3, the statement so far:

    law best_with_shapes: ~G, ~decide: .. -> Keeps_test(q, c, d, n), +g, +q, +at, +reach, +links, +start: L.Answer,
      ok: L.answers(q, start), shapes: Shapes(q, class_of(q, at, reach, links, score_limit(start)), score_limit(start)) -> Best_answer(q)

Item 4, the open decision (`Keeps_test`): for a design d that fits class c, has settled rates and is legal,
L.keeps(Filed, q, d, n) or its negation. `runs` isn't asked for.

Still to prove (work in progress): `shapes`, that is moving, and targets and links out of reach (item 1).
