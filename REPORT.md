NOT FINISHED: one and two mixers are proved the best answer (score and copies); three to six mixers are only tested, their proof is left to the general law.

# Pyratite in the pyratite mixer (session bend2-pyratite)

## Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the final text; nothing left open)
- `PyraAny.pyra_any : GenUp.AnyUp(pyratite, 4x2 print of 8 tiles and cost 89, 3/4 a second)`: for every rate up to 3/4, every arrival
  pattern that keeps the guarantee, every neighbour order: under Nominal timing the pyratite is delivered, under Float the mixer does
  the work for it, never behind by more than one constant.
- `PyraBest.one_mixer : GenBest.Best`: up to 3/4 a second one copy of the 4x2 scores lowest of all answers, in any number of copies.
- `PyraSize.eight`: no legal print that makes pyratite has fewer than 8 tiles (small and large power nodes).
- `tests/model/pyra.bend`: both prints keep the rules (GenLaw.legal) for these rates, not with less supply; sizes and costs.

- `PyraPairAny.pyra_pair_any : AnyUp(pyratite, 4x3 of 12 tiles and cost 174, 3/2 a second)`: the same with two mixers. Under Float the work of
  both is counted together.
- `PyraPairBest.two_mixers : GenBest.Best`: for every rate that needs two mixers (over 3/4) and up to 3/2 a second one copy of the 4x3
  scores lowest. The size limit is `FloorPyratite.pyratite_size` (copied unchanged from claude/bend2-floor 16ff6b50).
- `PyraFile.one_file`, `two_file : GenFiles.BestFile`: the same two answers as blueprint files.
- Least cost is not proved for either: a 4x3 of cost 169 passed every test but has no proof (left to GenAuto.sound).

## Tested or computed (explore/pyratite/PRINTS.md)
Files in tests/fixtures/banks/pyratite. All passed: supply in lumps with long pauses with 42 to 62 building orders, neighbour orders, a search for bad
supply under both timings, and 13 cases of 6000 ticks in the real game.

| mixers | print | tiles | cost | proved size limit | calculator now (score) |
| --- | --- | --- | --- | --- | --- |
| 1 | 4x2 | 8 | 89 | 8 | 9 |
| 2 | 4x3 | 12 | 174 (169 tested) | 12 | 21.6 |
| 3 | 6x3 | 18 | 298 | 16 | 40 |
| 4 | 6x4 | 24 | 380 | 20 | 40 |
| 5 | 7x4 | 28 | 563 | 26 | 40 |
| 6 | 7x5 | 35 | 592 | 30 | 40 |

The finder of claude/bend2-finder went through all smaller boxes with small nodes and found nothing (for six: 8x4 only by random search).

## Missing, and where to pick it up
- Three mixers and more have no proof that they keep up. Their prints have unloaders, which feed one mixer from another: class 3 of
  explore/genauto/TABLE.md. The search for a law that covers them goes on in claude/bend2-genunload.
- Sizes between the limit and the best print for three to six.

## How the proof goes
PyraBelt and PyraSlow list every state of a belt with items of one kind (up to 1576) with the visits until it takes the next item. PyraIn
and PyraSums give the invariant of an inlet belt: how far the mixers are behind is at most what is in stock and on the belt, plus the steps left.
PyraPairExit: the way out is free again before the mixers offer the next time. PyraPairInv is the invariant for two mixers; one file for each
kind of visit, PyraPairLoop puts them together, then PyraPairNext (one tick), PyraPairRuns (all ticks), PyraPairStart (it is the official model).
Text is written by explore/pyratite/gen_*.py and fill.py. A trap: with a big table put in, the kernel must not compare `On.slow()` with its
number inside the table check, or it runs the whole check; PyraAny.slow_ok exchanges them by an equation. PyraRise scans the slow table in pieces, since
the scan in one piece runs out of fuel. Kernel times: PyraAny and PyraBest 21 minutes each, PyraPairAny 26, PyraPairBest and PyraFile 35.

Copied unchanged: GenLaw, GenRecipes, GenUp, GenBlocks, GenBest, GenCopies from claude/bend2-recipe 272aa5a; Floor*, KilnSize from claude/bend2-floor
16ff6b50; GenFile, GenFiles, GenPlace, GenGenerate from t3/finish-bend-proof 4bacee4e; explore/sim2 from t3/finish-bend-proof 2fedf1b.
