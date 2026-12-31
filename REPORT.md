NOT FINISHED: one press is completely proved (score); for 2 to 6 presses the prints are found and tested, not proved.

Session bend2-graphite: the smallest prints for 1 to 6 graphite presses, Serpulo, v160.9.

## Proved (`--verdict` printed ALL PROOFS CHECK on the present text of every file in explore/graphite/verify.txt)
- model/PressFirst.bend, law one_press: `GenUp.AnyUp(Rs.graphite(), PressMade.print(), R.Rate{2n, 2n})`. The 3x2 (6 tiles,
  cost 107) keeps up at every rate up to 2/3 a second for all arrivals that keep the guarantee, every order of the
  neighbours, both timings. With r = rn / (1 + rp) it is never behind by more than 4 graphite. No open argument.
- model/PressSize.bend, law six: a design that is `GenLaw.legal` for graphite at any rate above 0 has at least 6 tiles.
  No open argument. It uses KilnSize's lemmas about any print.
- model/PressBest.bend, law best_one: for every request up to 2/3 a second with enough coal, `GenBest.Best` holds for the
  3x2 in one copy: it works, and nothing that works scores lower, or the same with fewer copies. No open argument.
- tests/model/press.bend: that print is legal, has 6 tiles and costs 107.
Steps in between: PressRound, PressClock (a craft never takes over 90 ticks), PressSums, PressOrder, PressTurns, PressOne,
PressOut, PressIn, PressCraft, PressLoop, PressFeed, PressTick (tick_ok: a tick keeps the invariant), PressAny (runs: all
ticks), PressMade (the compiled print is that plant), PressUp (keeps_up, fractions).

Copied unchanged: GenBlocks, GenLaw, GenRecipes, GenUp, GenCopies, GenBest, GEN.md and tests/model/gen.bend from
claude/bend2-recipe bdcfb3e; KilnSize from claude/bend2-metaglass 82b6d96.

## Found and tested, not proved: tests/fixtures/banks/graphite/README.md
3x2, 5x2, 8x2, 5x4, 6x4, 5x6 (6, 10, 16, 20, 24, 30 tiles; costs 107, 215, 379, 431, 594, 650). Smaller than what the
calculator makes for 2 to 6 presses. All orders of neighbours, lumpy supply with pauses, three building orders, both
timings, and 468 cases in the real game.
Two earlier prints were dropped because they jam for good: k3 when supply pauses (found by bend2-overdrive), k5 even
under supply the law allows. The patterns are in explore/graphite/sim/cases.

## Missing, and where to pick it up
1. Least cost for one press: only a press with one conveyor (106) is left to exclude. That conveyor would be inlet and
   outlet at once, so it can't point at the press. FloorStill.step_good (claude/bend2-floor) is the lemma for it.
2. Two presses (5x2): AnyUp for its print. PressClock, PressSums, PressOrder and PressTurns can be used again.
3. The size limits for 2 to 5 presses against GenLaw.works: session floor is on it (FloorLimit).
4. Costs in the boxes the fixtures' README names as not searched.

Scripts: explore/graphite/proof/chk.sh NAME writes the model/Press*.bend files from their sources and checks one.
explore/graphite/sim: `press-search jams RUNS print.json` for lumpy supply, `sh game/prints.sh print.json` for the game.
