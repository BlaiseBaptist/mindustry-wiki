PAUSED (unfinished), on the law that splits a print in two parts. The report below is from before it.
- Proved, each file printed ALL PROOFS CHECK: RandSide, RandRefs, RandFrame, RandAsk, RandGive, RandScan, RandMoves, RandMore (one block's update), RandLone, RandStill, RandJoin, RandStep (one visit), RandRound (all visits of a tick), RandPour (all feeds).
- Condition: each block points only at its own part or at blocks that refuse. A sleeping belt of one part can still reorder the other's list; the law allows for that (RandLone.Stir).
- Not proved: RandJars (what the outlets give) does NOT check yet; so far only a slip in its generator source (% inside a case body) is known. The law for whole ticks isn't written.
- Running: nothing.
- Next: fix RandJars, then RandSplit (a tick, then many ticks), a counterexample to the plain claim, tests; then two separators sorted 4x3, disassemblers, a size limit for three.
- Files are made from explore/random/gen/*.src with mac.py and b.sh (its paths point to /root/w/n).

NOT FINISHED: for one separator everything is proved, and for two with mixed outlets; the sorted print for two, three and more, and that the disassembler prints keep up, are only tested.

# Separators and disassemblers: machines that draw at random what they make (session bend2-random)

## What "keeps up" means (explore/random/LAW.md)
A law for **every sequence of draws**, not for the average: RandLaw.works. For all arrivals that don't fall behind their guaranteed rate, all neighbour orders, both
timings and all draws, up to one constant: the machines do the work asked for, all they draw comes out, sorted outlets give only what they are for. An average would
allow prints that some sequence stops for a while, and every sequence comes again and again. RandMean.mean goes from this law to a rate of one item; open arguments
`worked` (this law for the run) and `luck` (the item's share of the draws up to d; law of large numbers, left outside).

## Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the final text; list in import order: explore/random/verify.txt)
No open arguments. Large and small power nodes, any pipes, any goal and sorting unless named. w: crafts a second, 12/7 for one separator.
- RandSize.eight, twelve: every legal print of separators has 8 tiles or more, of disassemblers 12 or more.
- RandTwoSize.two_separators: every legal print with two separators or more has 12 tiles or more.
- RandWork.needs: if n copies serve a request, the separators in them have the ticks for it (one tick of work a tick each).
- RandBest.eight_best, twelve_best; RandBestTwo.two_best: a print of 8 (12 for disassemblers; 12 for a request above 12/7) tiles that works in one copy is the best
  answer: no print in any number of copies scores lower, or the same with fewer copies. Costs aren't compared.
- RandMixedAny.mixed_any, mixed_best_any: the mixed 4x2 in n copies serves every request up to n x 12/7 if there is 4 slag a second for each copy, and it is the best
  answer for every request up to 12/7. So one separator with mixed outlets is complete.
- RandSortedAnyG.sorted_any, sorted_best_any, G = 0 copper, 1 lead, 2 graphite, 3 titanium: the same for the 4x2 sorted for that item.
- RandPairAny.pair_any, pair_best: the mixed 6x2 (two separators) in n copies serves every request up to n x 24/7 with 8 slag a second a copy, and it is the best
  answer for every request above 12/7 and up to 24/7.
- No sequence of draws jams these prints: from every state they get into, the machines work on in the next tick, whatever is drawn (the tables behind these laws).
Verdicts seen, with time and peak memory (each also checks its imports, so all files of verify.txt are covered): RandSortedAny0 1779 s, 1 1825 s,
2 1830 s, 3 1857 s, RandPairAny 1795 s, 3.3 GB each; RandMixedAny 239 s, RandBestTwo 254 s, RandMean 31 s, RandTwoSize 43 s, RandWork 44 s, RandPeek 82 s,
tests/model/random.bend 232 s, 2.5 GB or less. Run them one after another, or three at a time with 15 GB.

## Taken for granted
As in GenLiquids: a machine that a source reaches always has its liquid. The game's float amounts of slag are not in the model (tested in the game instead).

## Prints and tests, not proved (tests/fixtures/banks/random/README.md: sizes, costs, rates, searches, tests)
- 14 prints for 1 to 6 separators and 1 to 4 disassemblers. All are smaller than what the calculator makes now. Score, ours / calculator, sorted: separators
  8/12, 12/24, 20/30, 28.8/44, 48/52, 48/64; disassemblers 15/28, 24/67.2, 57.6/120.96, 57.6/193.5. Mixed ones are smaller still from 3 separators on (18, 24, 30, 35).
- They also cost less, but for three disassemblers with sorted outlets: 1536 in two copies, against 1236 in three.
- Simulator: every print and goal, 12 orders, both timings, nine kinds of luck, three of scrap supply, 20,000 ticks: no machine stands still. Real game: 288 runs of
  6,000 ticks and 78 of 12,000 with uneven scrap agree with the simulator on every tick.
- Search over whole boxes with small nodes only, to a cost where the README says so. Large nodes were not searched.

## Missing, and where to pick it up
- **Two separators, sorted (4x3, 12 tiles).** RandBestTwo.two_best makes it the best as soon as it keeps up. Its machines share nothing: 25,738 states, about 165 x 165.
  Prove that such a print runs as two one-machine prints side by side, then use the RandSorted tables. A table of its own is too large.
- **Three separators or more.** The mixed 6x3 has 1,089 states with 64 draws each, some 100 times the largest table checked. Also needs a size limit for three.
- **The disassembler keeps up.** RandBest.twelve_best makes the mixed 4x3 the best once it does. Scrap comes at any tick, so one table can't do it: over 1.2 million
  states after 53 ticks and still growing. Split it: the scrap belt and stock as in the kiln proofs (KilnOne), the output with RandTable. That the sorted
  one needs its 15 tiles (5x3) is only computed: the search of 4x3 was complete, with small nodes, and found none.
- **Cost.** No law here says that no cheaper print of the same size exists.

## Files from other branches, unchanged
explore/sim2 from claude/bend2-sims 3ce209f. GenBlocks, GenLaw, GenLiquids, GenRecipes from claude/bend2-recipe ab3fac92. KilnSize from claude/bend2-metaglass 23907d07.
How the tables are made: explore/random/table/table.mjs and finals.py (the header says how). A table is checked in pages of a few lines (RandTable.Page), which keeps
the checker at 3 GB; checked in one piece it needs more than 13.
