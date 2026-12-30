NOT FINISHED: work in progress, saved before a usage limit. Fixtures, the list of chains and long game runs are missing.

## Proved (`--verdict` printed ALL PROOFS CHECK on the final text)
- `model/LinkLaw.bend` `join`: if the upper print is late by at most l however the room below comes and goes, and the lower one reaches its aim for
  every link late by at most l, then the two joined do. No open arguments except these two promises (`Gives`, `Takes`), which are its hypotheses.
- `model/LinkCraft.bend`, `LinkStock.bend`, `LinkMill.bend` `tick`: a crafter with any inputs and links keeps its invariant, so its own lateness is bounded
  (LinkCraft and LinkStock were seen as imports of LinkMill, not run alone).
- `model/LinkHerd.bend` `keeps`: any number of crafters feeding one crafter keep its rate up to a constant, at every moment, for all raw supplies on time.
- `model/LinkChains.bend` `silicon_keeps`, `glass_keeps`, `glass_two_keeps`, `pyratite_keeps`: that, for the three simplest chains, up to full load.
- `model/LinkSize.bend` `nine`, `eight`, `eight_more`: tiles of one box, for either node size: silicon and metaglass above 1.5/s 9, metaglass up to 1.5/s 8,
  pyratite 8. Hypotheses: 4 crafter tiles, the pulverizers, a node, one side a port (`Holds`). More copies are ruled out by reasoning only.
- `model/LinkEven.bend`, `LinkPrint.bend` `works_even`: a print that meets Rule.works is late by at most one constant in every stretch.
- `model/LinkNot.bend`: `not_on_time`: a pulverizer with scrap on time gives its first sand later than AnySupply.Fair allows, so "the output of a proved
  print is an arrival pattern the next accepts" is false as it stands. `loses`, `loses_rate`: a crafter whose supply is late by more than its store covers
  makes 4 n where 5 n are due after n rounds, though the supply is never later than 3 items. (A crafter of 10 ticks with a store of 3.)

These chain proofs are about crafters that touch (rules in LinkCraft). They are NOT about prints of Blocks: ports, gates and belts are not in them.

## Tested in the real game (40 supplies and build orders of 1200 s each, no failure; not proved)
Designs in `explore/chains/best.txt`, today's from `explore/chains/measure.mjs`:
| chain | today | found |
| --- | --- | --- |
| silicon 1.5 | 4x5, cost 386 | 3x3, cost 181 |
| metaglass 1.5 | not measured (1/s: 3x5) | 4x2, cost 187 |
| metaglass 2 | 4x5, cost 451 | 3x3, cost 246 |
| pyratite 0.75 | 3x6, cost 297 | 4x2, cost 145 |
| metaglass 3 | not measured | 5x3, cost 372 |
| metaglass 4 | not measured | 4x4, cost 432 |
Costs are the finder's count. Two machines of silicon (6x3) and pyratite (5x3): every candidate passed short tests and failed for some build order
in long ones (1 of 30 to 40), so there is no result for them yet; the 4x4 for pyratite hasn't had the long test.

## Next
1. Two machines of silicon and pyratite: search bigger boxes with the long test. Make fixtures (.b64 and ports) and check them with dumper/Sim.java.
2. List the Serpulo chains the calculator offers and their layouts; define in Bend when a chain print is best.
3. A small test in tests/model/, `explore/chains/verify.txt`, last verdicts, the final call.
