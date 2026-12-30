NOT FINISHED: one kiln is complete (best score proved); its least cost and two or more kilns are not proved.

# Metaglass in the kiln, Serpulo

Proved (verdict ALL PROOFS CHECK seen on the committed text):
- model/KilnClock.bend: a craft takes 30 ticks under Nominal and never longer under Float.
- model/KilnRuns.bend: the 4x2 in the general model (GenBlocks) is a short machine, step for step.
- model/KilnLine.bend, model/KilnTick.bend: one tick of that machine keeps the invariant, for any arrivals that
  keep the guarantee, every neighbour order and both timings.
- model/KilnAny.bend, law kiln_any: `GenUp.AnyUp(Rs.metaglass(), chosen(), R.Rate{2n, 0n})`. The 4x2 (8 tiles, cost
  131) keeps up at every rate up to 2/s and delivers under both timings. No open argument.
- model/KilnSize.bend, law eight: a design that is `GenLaw.legal` for metaglass at any rate above 0 covers at least 8
  tiles, with small or large nodes. From the rules alone: a kiln, a node of its own, inlets for lead and sand, an outlet.
- model/KilnBest.bend, law one_kiln: for every request up to 2/s with enough lead and sand, `GenBest.Best` holds for the
  4x2 in one copy: it works, and nothing that works scores lower, or the same with fewer copies. No open argument.
  Also kiln_size: `GenBest.Size` with the constant 8. GenBest and GenCopies are from claude/bend2-recipe 319b239.
- tests/model/kiln.bend: that print is legal for 2/s from 2 lead and 2 sand, and costs 131.

Computed or tested, not proved:
- Prints for 1 to 5 kilns in tests/fixtures/banks/metaglass/ (8, 12, 18, 24, 28 tiles), tested by
  explore/metaglass/test.sh: uneven supply, neighbour orders, both timings, and the real game.
- Dropped: the 3x4 for two kilns (cost 256). It stops for good when the lead comes 4 items early and then pauses
  about a second: a kiln puts metaglass on the empty lead belt, and nothing takes it off (found by bend2-overdrive).
  Seen in both simulators and the real game. No law-allowed pattern did it (3000 tried): AnySupply gives no pause for
  a lump. The other five prints survive all lumps tried, in the game too (explore/metaglass/lumps.sh). bend2-overdrive's
  tool also stops the 6x4, but only since its plain.py makes the armored conveyor a titanium one.
- Searches found nothing smaller for 1 to 5. Six kilns: 16x2 and 8x4 gone through, none; 7x5 and 17x2 not finished after 20 minutes each, 6x6 and 9x4 running.
- Costs 131 and 257 (2x6) are the least in their boxes. 380 and 537 are only the best found: the cost
  searches for 6x3 and 6x4 ran out of time. Raw output: explore/metaglass/results/.

Next steps:
1. Number of kilns: metaglass delivered is at most what the kilns craft, so a share above 2/s needs two kilns, and then
   12 tiles. FloorNeed.needs (claude/bend2-floor) counts work through the recipe's toils, and metaglass has none.
   Way: port model/Yield.bend (the budget through a tick) from Blocks to GenBlocks.
2. Least cost for one kiln: only kiln + node + two conveyors (130) is left to exclude in 8 tiles.
3. Two kilns (2x6, shape of TwoAny), then 6x3 (ThreeAny). Collect the six-kiln searches, write the table.
