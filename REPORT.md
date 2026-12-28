FINISHED: from one design that works to the best of all designs, with only the decision for `keeps` open (branch claude/bend-home)

Based on 79cf0ec, with de232f0 (claude/bend-every) merged. New files: model/Home.bend, tests/model/home.bend, REPORT.md.
Seen: `$BEND model/Home.bend --verdict` and `$BEND tests/model/home.bend --verdict` each print ALL PROOFS CHECK.
Also seen for model/Every.bend, tests/model/every.bend and tests/model/law.bend. No holes, no @unsafe, no assumed lemmas.

## The theorem (item 3), proved in Bend

    law best_of_all: ~G: Data, ~decide: @g @q @limit @d @n -> Keeps_test(q, limit, d, n),
      +g: G, +q: Rate.Request, +start: L.Answer, ok: L.answers(q, start) -> Best_answer(q)
    Best_answer(q) = &a: L.Answer -> L.answers(q, a) & Top(q, a)

`Top`: no positive number of copies of any design with L.works beats the answer; for Blank, no design works at all.
`start` is Blank if nothing is wanted, else one (design, copies) that works. Limit: `limit_of(d, n)` = O.span(area(d), n);
beyond it, in area or in copies, every rival loses. The class is `home_class(q, limit)`, listed by `candidates(q, limit)`.

## What is open (item 4)

    Keeps_test(q, limit, d, n) = Yes(E.fits(home_class(q, limit), d)) -> Yes(settled(q, d, n)) -> Yes(L.legal(d, share_of(q, n)))
      -> L.keeps(Filed, q, d, n) | (L.keeps(Filed, q, d, n) -> Empty)

Only for designs of the finite class, legal, with inlet rates fixed by q and n (`settled`). `runs` isn't asked for: it follows.
The proof only ever asks for q itself and limit = limit_of(start). I have no proof that this decision exists.

## A general rule in place of L.keeps

    law best_by_rule: ~K(q, d, n), ~strict, ~settles, ~same, ~G, ~decide: .. -> Rule_test(K, q, limit, d, n), +g, +q, start, ok: Start_by(K, q, start) -> Best_by(K, q)

A new rule K must have these four properties, and no others:
1. strict: K(q, d, n) -> L.keeps(Filed, q, d, n).
2. settles: Yes(L.legal(d, share_of(q, n))) -> K(q, d, n) -> K(q, rates_settled(q, d, n), n).
3. same: Same(d, e) -> K(q, d, n) -> K(q, e, n). `Same`: equal legality for each share, equal supplies on offer, and equal
   first states for each supply, timing and luck. It covers moving, dead targets and dead links.
4. decide: Rule_test, the form of Keeps_test with K for L.keeps.

Build order isn't needed: the class lists the tiles in every order, and the law uses the file's.
Two cases to keep apart: with K = L.keeps (`Lawful`) the result is the best of ALL designs that work, which is best_of_all.
With a stricter K it is the best of the designs that also keep K. A design that works but breaks K may still beat it.
For L.keeps, 1 to 3 are proved: lawful_strict, lawful_settled, lawful_same. For the stricter supply rule now being studied they are not.

## Items 1 and 2, proved in Bend

    def tidy: q, d, +k, +limit, +rates, +ok: Yes(L.legal(d, M.split(q, k))), +small: Yes(E.area(d) <= limit) -> Tidy_of(tidy_class(q, limit, rates), d)
    law settle_by: ~K, ~strict, ~settled_too, q, d, +n, +some: Pos(num(wanted_of(q))), +ok: legal, k: K(q, d, n) -> Stands_by(K, q, with_rates(d, share_of(q, n)), n)
    law home_of: ~K, ~strict, ~settles, ~same, +q, +limit, +e, +m, +pos, +small, +few, +ok, k: K(q, e, m) -> Home(K, q, limit, e, m)
    law stands_work: q, d, +n, +pos: Pos(n), one: Stands(q, d, n), two: Stands(q, d, n) -> L.works(q, d, n)

1. `tidy`: each legal design has a twin of equal area and cost that runs the same, with its tight box at 4, 4, targets and links
   below width + 8 and height + 8, and at most most_links(q, limit) links a tile. Nothing is assumed about its targets or links.
2. No limit of 15 silicon a second. With several inlets for an item, a full one gets 30 a second and the one that isn't full gets
   use - 30 * (inlets - 1). `rate_table(q, limit)` lists these, so the table is finite for every q. No extra assumption.

## Computed, and limits

- Computed in tests/model/home.bend: settled rates for k2-4x3 and for five inlets at 40 silicon, a far target pulled in, Blank for nothing wanted.
- The tests use best_by_rule with two more rules: "in at most three copies" (decision open) and one that no design keeps (decision given).
- best_of_all is checked with a decision that can't be called (G = Empty), as no real one exists yet.
- The class is finite but far too large to run through: most_links is a crude bound. This is a proof, not a fast program.
- Left: a decision (Keeps_test, or the four properties for a stricter rule), and for each q with silicon wanted one start, that is a proof of L.works.
