NOT FINISHED: work in progress. One kiln keeps up is written, the size limit and two or more kilns are not.

# Metaglass in the kiln, Serpulo

Proved (verdict ALL PROOFS CHECK seen on the committed text):
- model/KilnClock.bend: a craft takes 30 ticks under Nominal and never longer under Float.
- model/KilnRuns.bend: the 4x2 in the general model (GenBlocks) is a short machine, step for step.
- model/KilnLine.bend, model/KilnTick.bend: one tick of that machine keeps the invariant, for any arrivals that
  keep the guarantee, every neighbour order and both timings.

Written, `--check-only` passes, verdict NOT seen yet:
- model/KilnAny.bend, law kiln_any: `GenUp.AnyUp(Rs.metaglass(), chosen(), R.Rate{2n, 0n})`. The 4x2 (8 tiles, cost
  131) keeps up at every rate up to 2/s and delivers under both timings. No open argument.

Computed or tested, not proved:
- Prints for 1 to 5 kilns in tests/fixtures/banks/metaglass/ (8, 12, 18, 24, 28 tiles), tested by
  explore/metaglass/test.sh: uneven supply, neighbour orders, both timings, and the real game.
- Searches found nothing smaller for 1 to 5. Six kilns: 16x2 and 8x4 gone through, none; 7x5 and 17x2 still running.
- Costs 131 and 257 (2x6) are the least in their boxes. 256 (3x4), 380 and 537 are only the best found: the cost
  searches for 4x3, 6x3 and 6x4 ran out of time. Raw output: explore/metaglass/results/.

Next steps:
1. Size limit for one kiln: `GenBest.Size` (claude/bend2-recipe) with the constant 8. FloorTouch/FloorSeen on
   claude/bend2-floor give 8 and 12 tiles from the geometry. But FloorNeed.needs counts work through the recipe's
   toils, and metaglass has none, so it says nothing here. Missing: metaglass delivered is at most what the kilns
   craft. Way: port model/Yield.bend (the budget through a tick) from Blocks to GenBlocks.
2. Legality of the 4x2 by {==}, small tests in tests/model/, then Best for requests up to 2/s.
3. Two kilns (2x6, shape of TwoAny), then 6x3 (ThreeAny). Collect the six-kiln searches, write the table.
