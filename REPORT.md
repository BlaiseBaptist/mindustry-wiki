FINISHED

# Session yield: how much silicon a print can hand out

Files: model/Yield.bend, tests/model/yield.bend. Merged snapshot: 4020251
(model/Law.bend, model/Blocks.bend and their tests are its text, unchanged).

`bend <file> --verdict` printed `ALL PROOFS CHECK` for model/Yield.bend,
tests/model/yield.bend, model/Law.bend, model/Blocks.bend, tests/model/law.bend
and tests/model/blocks.bend, all after the merge. Yield.bend takes about 20 s and 1.1 GB.

## Public laws, all proved in Bend

    powered(d: B.Design) -> Nat          the text of Final.bend
    yield(+q, +d, +n, wants: Wants(q), some: Yes(0 < n), works: L.works(q, d, n))
      -> Enough(q, Nat.mul(n, powered(d)))
    throughput(+d, +t: M.Timing, +l: B.Luck, +n, clean: CleanInlets(inlets_in(d)))
      -> 40 * made_s(n, B.init(B.Job{d, t, l})) <= n * powered(d)
    throughput_legal(+d, +q, legal: Yes(B.legal(d, q)), +t, +l, +n)   the same bound
    powered_always(+d, +t, +l)           timing and luck don't change the count
    coal_used, sand_used                 silicon <= coal in, 2 * silicon <= sand in
    thrift(+q, +d, +n, works: L.works(q, d, n)) -> Supply.Fits(q)
    starved(+q, short: Supply.Short(q)), possible(+q)   the new Supply.possible
    unlit                                a smelter without power is left as it is

- throughput is stronger than asked: the constant is 0.
- Thrift was proved before it moved to session final; it is here to use.
- Best.bend and Final.bend are not imported. wanted, Wants, Enough, lit_ovens,
  lit_plant and powered are restated. Bend treats two copies of a definition as
  different, so Final.bend has to import these from Yield.bend. With that,
  `+q => +d => +n => wants => some => w => Y.yield(q, d, n, wants, some, w)` has type
  Yield(Y.powered), and thrift likewise Thrift: checked with --verdict in a scratch file.
- Final.bend at 73fb445 has a helper, legal_of, that needs works_works1 now.

## Lemmas for other sessions

Side{timing, weight} weighs coal, sand, silicon or craft progress. For each block's update
and each weight: roll_ok (belts), hub_ok, cross_ok, span_ok, lifting_ok, haul_ok, oven_ok;
hand_ok for sorters and gates; together update_ok, run_ok, tick_ok, ledger. feeds_ok: the
feeds add at most the weight they bring. step_marks and craft_marks: a craft takes at
least 40 updates, under Nominal and with Float rounding.

## Gaps

- Conservation is proved one way: no block creates items. That none are lost is not
  proved, and the model does drop items when it faults.
- throughput is about B.init, so the file's update order. For Law.start with a Built
  order only yield applies, through built_works; the bound itself is not stated there.
- throughput needs inlets of coal and sand only; B.legal gives that. supplied_clean
  gives it for the other supply rates of Law.supplied.
- made_s counts what a tick reports: nothing in a tick that ends in a fault.
- Nothing is assumed: no holes, no @unsafe.

## Computed and tested
- Computed in the proofs: a 4x2 print has 1 powered smelter, and 0 without the grid.
- Only tested: that print makes 27 silicon in 1200 ticks under Nominal and under Float
  (limit 30), and 0 without power (main of tests/model/yield.bend, JavaScript build).
- model/Best.bend failed its check on the earlier snapshot: it calls Objective.no_worse
  with too few arguments. Not touched.
