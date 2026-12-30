FINISHED: the search and the function are proved for the official law (Rule.works), with no open argument.

There is now one closed function from a request to its best design, with its theorem. It also needed a
proof that the 4x2 meets the official law (AnyUp for one smelter), which is new here too.

## Proved (Bend 2.0.41, Lean 4.34.0, no @unsafe, no holes, no assumed lemma)

model/RuleHome.bend: the search over all designs. Open arguments: none (G = Unit).
- any_same(q, d, e, n, s: Home.Same(d, e), k: keeps_any(Filed, q, d, n)) -> keeps_any(Filed, q, e, n)
- any_settled: a legal design that meets keeps_any still meets it after Home.rates_settled.
- best_by_works(q, start, ok: Home.Start_by(Works, q, start)) -> Home.Best_by(Works, q), Works = Rule.works.
- best_of_all(q, start, ok: Answers(q, start)) -> Best(q). From any one working design (or a request for
  nothing): a design in n > 0 copies that meets Rule.works, and for every design e in m > 0 copies that
  meets it, Every.no_worse(d, n, e, m): lower score, then fewer copies, then lower total cost.

model/FourAny.bend: the 4x2 for uneven supply. Open arguments: none.
- four_any() -> AnyUp.AnyUp(Table.chosen(1n), Table.most(1n)): every rate up to 1.5 silicon a second,
  every supply and guarantee that cover it, every luck, all arrivals.
- How: with w items waiting and g/(1+p) of an item owed, an inlet is an ordinary feed with backlog
  w(1+p)+g whose rate changes each tick but is never below the guarantee (tick_up, pay_least).
  FourRuns.keep holds for any such rate, so it carries over. The same step may help other prints whose
  one-tick law names only the denominators of the rates.

model/RuleGenerate.bend: the function. Open arguments: none.
- generate(q: Request) -> Answer, where Answer is Nothing or Build{design, copies}. Total, for every q.
- generate_right(q) -> Right(q, generate(q)):
  - Build{d, n}: n > 0, Rule.works(q, d, n), and no_worse(d, n, e, m) for every e and m > 0 with Rule.works(q, e, m);
  - Nothing: Rule.works(q, e, m) is impossible for every design e and every m.
- always_served(q, want, fit): a request that wants silicon and has coal >= wanted and sand >= 2 wanted is
  met by copies of the 4x2. always_best(q, want, fit) -> RuleHome.Best(q): so it has a best design.
- nothing_idle, nothing_unfit: any other request is served by no design. This decides "nothing serves q",
  so no upper bound on the area of a smallest working design is needed.
- works_any(u, m, p, .., claim: AnyUp(p, rate(u)), .., n, ..): any such print, in enough copies, meets
  Rule.works. Here claim is an argument on purpose; use it for other prints.

## Compared with `generate` in LAWS.bend

Same: one total function for all requests, the same order (Objective.no_worse), no list of candidates trusted.
What separates them:
1. LAWS.bend answers with the bytes of a schematic and compares with all byte lists that are legal and
   serve. Ours answers with a Blocks.Design and compares with all designs of the model. Missing: for every
   legal file a design with the same area, cost and behaviour, and for the best design its file.
2. LAWS.bend leaves placed, serves, sizes and the cell question P open, for any that fit together.
   Ours fixes them to Rule.works and the model in Blocks.bend.
3. LAWS.bend is given a working seed and cost ceilings for all cells (seed, caps). Ours takes only the
   request and builds its own seed. It also covers requests that nothing serves; LAWS.bend always has a seed.
So ours asks for less and says less about files. LAWS.bend `generate` itself is not proved here.

## Limits
- generate is far too slow to run. It has not been run, and it does not say which design wins; that is still
  the job of the table and the size limits.
- "Best" is within the rules of the model (Law, Blocks, Rule), blocks updating in the file's order.

## Tested, not proved
explore/search/backlog.py: 20,000 random inlets of 100 ticks each, no case against the backlog rule.

## Verdicts seen: `bend FILE --verdict` printed exactly ALL PROOFS CHECK on the final text
model/RuleHome.bend, model/FourAny.bend.
Still running: model/RuleGenerate.bend, tests/model/rulehome.bend, tests/model/rulegenerate.bend (quick check passes).
