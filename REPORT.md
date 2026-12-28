INTERIM: the best of all designs from one that works, with only the decision for keeps open (branch claude/bend-home)

Based on 79cf0ec and de232f0 (merged). New files: model/Home.bend, REPORT.md.
Seen: `$BEND model/Home.bend --verdict` prints ALL PROOFS CHECK.

Item 2, proved in Bend for requests of any size, without the limit of 15 silicon a second:

    law settle_works: q, d, +n, +some: Pos(num(wanted_of(q))), w: L.works(q, d, n) -> Stands(q, with_rates(d, share_of(q, n)), n)
    law stands_work: q, d, +n, +pos: Pos(n), one: Stands(q, d, n), two: Stands(q, d, n) -> L.works(q, d, n)

A full inlet gets 30 a second, the one that isn't gets use - 30 * (inlets - 1). `rate_table(q, limit)` lists them.

Items 1 and 3, proved:

    law best_of_all: ~G, ~decide: @g @q @limit @d @n -> Keeps_test(q, limit, d, n), +g, +q, +start: L.Answer, ok: L.answers(q, start) -> Best_answer(q)

The same for any rule K in place of L.keeps with four properties: `best_by_rule`. Tests and the full report follow.
