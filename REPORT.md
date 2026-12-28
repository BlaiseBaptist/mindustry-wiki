FINISHED. Session "every": exact search over all designs of a finite class (model/Every.bend, tests/model/every.bend).
Merged: 4020251 (final law, still the same in 79cf0ec; Law.bend, Blocks.bend and their tests are that commit's, unchanged). Works below is `L.works` of it.
`--verdict` printed exactly `ALL PROOFS CHECK` for: model/Every, model/Law, model/Blocks, tests/model/every, tests/model/law, tests/model/blocks.
No @unsafe, no holes, no assumed lemma. The claim for ALL designs is not proved: `nothing_beats` has an open argument, see Gaps.

## Laws (proved in Bend; M.Yes(b) is b == True, Pos(n) is 0 < n)
`Class{at, area, reach, links, rates}`: tight box starts at (at, at), holds at most `area` tiles; targets and links point at most `reach`
past it; at most `links` links a tile; inlet rates from the list. `fits(c, d)`: d is of the class, its header is its box, some coal comes in.
1. `in_designs(q, c, d, +e: Nat, M.Yes(fits(c, d)), M.Yes(B.legal(d, M.split(q, e)))) -> F.In(B.Design, d, designs(q, c))`
   The list is complete: all blocks, rotations, items, targets, links, inlets, outlets, grids and tile orders; several ports in one
   block; targets and links also on blocks that ignore them. For at = 0 it is the class at the origin.
2. `few_copies(q, c, d, n, M.Yes(fits(c, d)), M.Yes(B.legal(d, M.split(q, n - 1)))) -> M.Yes(n <= most_copies(q, d))`
   The bound comes from legality, not from the score: each copy's coal inlets must fit in its share of the coal supply.
3. `best(~Works: Request -> Design -> Nat -> Type, ~decide_works: @q -> @d -> @n -> Works(q, d, n) | (Works(q, d, n) -> Empty),
   ~legal_of: @q -> @d -> @n -> Works(q, d, n) -> M.Yes(B.legal(d, M.split(q, n - 1))) & Works(q, d, n), +q, +c) -> Answer(Works, q, c)`
   Answer: a (d, n) with fits, 0 < n, Works and `Unbeaten`, or a proof that nothing of the class works.
   `Unbeaten(Works, q, c, d, n) = @e -> @m -> M.Yes(fits(c, e)) -> Pos(m) -> Works(q, e, m) -> no_worse(d, n, e, m)`, any m.
   no_worse: score, then fewer copies, then lower total cost. For L.works use `~works_legal` as legal_of.
4. `best_of_all(-Works, -q, +c, +d, +n, Unbeaten(Works, q, c, d, n), M.Yes(span(area d, n) <= area_limit(c)), +e, +m, Pos(m),
   twin: M.Yes(area e <= area_limit(c)) -> Twin(Works, q, c, e, m)) -> no_worse(d, n, e, m)`   (larger boxes lose unseen)
5. `one_more_rate(+rs: +List<Rate>) -> exs r. Pos(num r) & r equals none of rs`
6. `new_rates_work(q, d, +n, Pos(n), 2 * wanted(q) <= 30, L.works(q, d, n), L.works(q, d, n)) -> L.works(q, repriced(q, n - 1, d), n)`
   `repriced` gives each inlet its use, or min(supply, 30) if it got more than 11 a second. Evidence is asked twice: it can't be copied.
7. `any_rates(q, +at, +limit, +reach, +links, +d, +n, Unbeaten(L.works, q, C, d, n), M.Yes(span(area d, n) <= limit), Pos(num wanted(q)),
   2 * wanted(q) <= 30, +e, +m, Pos(m), M.Yes(shaped(C, e)), L.works(q, e, m), L.works(q, e, m)) -> no_worse(d, n, e, m)`
   with C = Class{at, limit, reach, links, rate_table(q, limit)}. `shaped` is fits without the rates.
8. `any_header(+q, d, +n, L.works(q, d, n)) -> L.works(q, headed(d), n)`: a wrong width or height in the header changes nothing.
9. `nothing_beats`: as 7, for every e, but instead of shaped it takes `home: M.Yes(area e <= limit) -> Home(q, C, e, m)`;
   Home: some f with shaped(C, f), L.works(q, f, m) twice, and the area and cost of e.

## Part 3: rates
- A finite list leaves out infinitely many legal rates (law 5). The budget can't bound them: test `endless_rates` proves one
  layout legal at coal rate 1/(1+k) for every k, at the same score and cost. So under B.legal alone the gap stays open.
- The statement that closes it: if a design works, it works with its inlets' rates replaced by ones from a finite table that depends on
  the request and the number of copies only. For L.works it is law 6 (rule P11 makes it true), and law 7 is the result.
- It is proved only for requests of at most 15 silicon a second in total (30 sand): then P10 allows one inlet an item.

## Gaps
- No decision for L.works is given here, so `best` has not been instantiated with a real one.
- Home/Twin is an argument, not proved: moving to the origin (session placing), and targets or links beyond reach and links.
- Requests over 15 silicon a second: several inlets an item, rates not proved to be reducible to a table.

## Tests
- Checked by the kernel: k2_4x3, a print with one block as three ports, and one with dead settings are legal and in the list; `best`
  instantiated with a stand-in (Works := B.legal) and with L.works & Empty; `any_rates` applied to k2_4x3.
- Computed by the checker: `search` with a stand-in decision picks the right one of three designs, and none when none works.
- Only run (compiled to JavaScript, not in the repository): the 1-tile class without rates lists 58241 designs, and `best` with the
  B.legal stand-in returns none. Nothing larger was run: the list grows far too fast to be used as it is.
