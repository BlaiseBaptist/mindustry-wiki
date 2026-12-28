INTERIM: the best of all designs, given a home for every rival (branch claude/bend-home)

Based on 79cf0ec and de232f0 (merged). New files: model/Home.bend, REPORT.md.
Seen: `$BEND model/Home.bend --verdict` prints ALL PROOFS CHECK.

Item 3, the statement (`best_with_homes` in model/Home.bend):

    ~G: Data   ~decide: @g:G -> @q -> @c -> @d -> @n -> Keeps_test(q, c, d, n)
    +g: G  +q: Rate.Request  +c: E.Class
    start: L.Answer   ok: L.answers(q, start)   homes: Start_homes(q, start, c)
    -> Best_answer(q)

- The limit is O.span(area, copies) of the start (`limit_of`). Rivals with more tiles or copies lose to the start.
- `homes`: each working rival within the limit has a design of class c with the same area and cost that Stands.
- `Best_answer` holds an answer and the proof that no working design in any number of copies beats it.
  Where nothing is wanted that is Blank, and nothing works.

Item 4, the open decision (`Keeps_test`): for a design d that fits class c, has settled rates and is legal,
L.keeps(Filed, q, d, n) or its negation. `runs` isn't asked for.

Still to prove (work in progress):
- Stands gives L.works at the same rates (today the answer's evidence is Stands, twice).
- `homes` itself: rates for several inlets an item, moving, targets and links out of reach.
