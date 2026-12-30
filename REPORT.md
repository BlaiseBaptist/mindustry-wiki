FINISHED: all three parts have a result. The proofs are about crafters that hand over directly; no fixture is proved print by print (see Missing).

## Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the final text of each file in explore/chains/verify.txt and of tests/model/links.bend)
- **Joining in general**, `LinkLaw.join`: the link owes num/den items a tick. If the upper print is late by at most l/den items however the room below comes
  and goes (`Gives`), and the lower one reaches its aim for every link late by at most l (`Takes`), then joined it reaches its aim. The two promises
  and the raw supplies (`Fed`, `Set`) are the hypotheses; nothing else is open. That the lower print blocks the upper one is allowed.
- **It applies**, `LinkUse.gives`, `takes`, `crafters`: every crafter meets both promises, with lateness base + num * (13 + over). So one crafter feeding
  another keeps up, and what comes out is an upper promise again, so chains of any length can be joined step by step.
- `LinkHerd.keeps`: any number of crafters feeding one keep its rate up to a constant, at every moment, for all raw supplies on time.
- `LinkChains.silicon_keeps`, `glass_keeps`, `glass_two_keeps`, `pyratite_keeps`: that for the three simplest chains, up to full load
  (silicon 1.5/s, metaglass 1.5 and 2/s, pyratite 0.75/s).
- **False as the task put it**, `LinkNot.not_on_time`: the output of a print that keeps up isn't an arrival pattern in the sense of AnySupply.Fair; a pulverizer
  with scrap on time gives its first sand too late. `loses`, `loses_rate`: the lateness does matter: a crafter whose supply is never more than 3 items
  late, but later than its store covers, makes 4n where 5n are due after n rounds (a crafter of 10 ticks with a store of 3).
- `LinkPrint.works_even`: a print that meets Rule.works is late by at most one constant in every stretch of time, so Rule.works gives an upper promise
  for a receiver that always has room. For a receiver that blocks this is open: Rule.works says nothing about blocked outlets.
- **Size**, `LinkSize.floor`: 2 * tiles >= 2 * (crafter tiles + pulverizers + node) + port sides. So `nine` for silicon and metaglass above 1.5/s, `eight` for
  metaglass up to 1.5/s, `eight_more` for pyratite. Holds with small or large nodes. Hypothesis: the box has these parts (`Holds`).
- **Best**, `ChainRule.works`, `best`: raw items in, final item out, everything between free; then score, copies, cost. `nine_best`, `eight_best`, `pyratite_best`:
  no number of copies scores below 9, 8, 8. Bounds on size only, not on cost. `silicon_best` shows the rule can be met, in a model without tiles.

## Tested, not proved (explore/chains/README.md, fixtures in tests/fixtures/chains)
Real game, each 40 runs of 1200 s with uneven supplies and shuffled build orders, no failure; and dumper/Sim.java with steady supply gives exactly the asked rate.
| chain | today: size, score, cost | better: size, score, cost | proved least score |
| --- | --- | --- | --- |
| silicon 1.5 | 4x5, 20, 386 | 3x3, 9, 181 | 9 |
| silicon 3 | 5x8, 40, 961 | two 3x3, 21.6, 362 | - |
| metaglass 1.5 | 3x5, 15, 341 | 4x2, 8, 187 | 8 |
| metaglass 2 | 4x5, 20, 451 | 3x3, 9, 246 | 9 |
| metaglass 3 | 4x7, 28, 594 | 5x3, 15, 372 | - |
| metaglass 4 | 7x5, 35, 979 | 4x4, 16, 432 | - |
| pyratite 0.75 | 3x6, 18, 297 | 4x2, 8, 145 | 8 |
| pyratite 1.5 | 4x8, 32, 847 | 6x3, 18, 287 | - |
The README lists the Serpulo chains the calculator offers and how it lays them out. `invariant.py`: 27 million ticks of random crafters, no failure.

## Missing, and where to pick it up
1. The fixtures use sorters and gates as inlet, splitter and outlet. That such a print behaves as the crafters of LinkHerd is tested only. Blocks has no
   pulverizer; with a model that has one (claude/bend2-recipe, bend2-sims) show `LinkLaw.Gives` and `Takes` for the print, then use `join`.
2. The least cost at the least size: the finder found nothing cheaper, which is no proof.
3. Above one machine the best size is open. Two smelters in one box: nothing survived the long test in 6x3, 5x4 and 7x3, and no layout was found in 8x2, 4x4, 5x3.
4. Plastanium, surge and blast chains: only today's sizes were measured. No better print was looked for.

The kernel checks a template (`~`) only where it is used. LinkLaw's early verdicts therefore didn't cover `join`; LinkUse uses it, and passes.
