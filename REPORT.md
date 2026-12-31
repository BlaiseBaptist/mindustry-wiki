NOT FINISHED: 1 and 2 kilns are complete, 3 needs one open argument for "best", 4 keeps up (proved) but isn't shown best, 5 and 6 are only tested.

# Metaglass in the kiln, Serpulo

Facts: explore/metaglass/FACTS.md. Prints and the table (size, cost, rate, tests, the calculator's print today):
tests/fixtures/banks/metaglass/. Ours are smaller than the calculator's for 2 to 6 kilns, by 7.2, 16.6, 16, 12 and 5 points.
Model: GenBlocks, GenLaw, GenUp, GenBest of claude/bend2-recipe. Floor files: unchanged from claude/bend2-floor 16ff6b50.

## Proved (verdict ALL PROOFS CHECK seen; the files are in explore/metaglass/verify.txt)

Keeps up: `GenUp.AnyUp(Rs.metaglass(), print, top)`. At every rate up to top, for every arrival pattern of lead and sand that
keeps the guarantee and every neighbour order, it delivers under both timings. No open argument in any of these:
- KilnAny.kiln_any: the 4x2, 8 tiles, cost 131, up to 2 a second.
- KilnPairAny.pair_any: the 2x6, 12 tiles, cost 257, up to 4 a second.
- KilnTrioAny.trio_any: the 6x3 with a titanium outlet belt, 18 tiles, cost 382, up to 6; at most 40.7 items behind.
- KilnFourAny.four_any: the 6x4 with armored supply belts and titanium outlets, 24 tiles, cost 512, up to 8; at most 52.9 behind.

Best answer: `GenBest.Best`. It works, and nothing that works scores lower, or the same with fewer copies:
- KilnBest.one_kiln: for every request up to 2 a second with enough lead and sand, the 4x2 in one copy. No open argument.
- KilnPairBest.two_kilns: above 2 and up to 4, the 2x6 in one copy. No open argument.
- KilnTrioBest.three_kilns(open: Joined()): above 4 and up to 6, the 6x3 in one copy. OPEN ARGUMENT Joined: a print that works,
  whose share needs three kilns, and that has under 18 tiles, isn't one where kilns hang together in the way of
  FloorDeep.Together (hangs). claude/bend2-floor is at work on Together; once it is a law, Joined follows and the argument goes.
- KilnTrioBest.at_least_16: with nothing open, a copy whose share needs three kilns covers at least 16 tiles.
- KilnSize.eight, FloorMetaglass.metaglass_size: at least 8, 12, 16, 20, 26, 30 tiles for 1 to 6 kilns.

Also: tests/model/kiln.bend and kilns.bend: the prints for 1 to 4 kilns are legal at their full rate, and their costs.

## Computed or tested, not proved

- Every print: uneven supply, lumps with long pauses for all inlets and each alone, tiles built in reversed and random orders,
  neighbour orders, both timings, 600 beams of a search for a supply that stops it, and the real game (vendor/server-release.jar)
  block by block on every tick. No failure, no difference. Output: explore/metaglass/results/.
- `split` goes through all states of the simulator for 1 to 3 kilns: never behind for good. For 4 it has not finished; for 5 it is undecided.
- The cheapest prints known for 3 and 4 kilns have plain outlet belts: 380 and 508. Tested only; the proofs are for 382 and 512.
- Nothing smaller: the boxes between the proved limits and our prints that can hold the kilns at all are 8x2, 4x4 (3 kilns); 10x2,
  5x4, 11x2 (4); 13x2 (5); 15x2, 6x5, 16x2, 8x4, 17x2 (6). Searched, none left, but 28 of the 236 placements in 17x2 are still being searched.
- Dropped: the 3x4 for two kilns, which stops for good after a lump of lead (found by bend2-overdrive).

## Missing, and where to pick it up

1. Three kilns: Joined, see above. KilnTrioBest needs only its proof; nothing else changes.
2. Four kilns: 24 tiles is the best found, the limit is 20 (22 with Together). To show it best, exclude 10x2, 5x4 and 11x2 by proof:
   the searches found none there, and no other box under 24 tiles holds four kilns.
3. Five kilns: k5-7x4 has the 28 tiles that are the limit once Together is proved, so its AnyUp would make it the best answer. It has two
   unloaders that hand lead, sand and metaglass from kiln to kiln, and a phase conveyor. The invariant of 1 to 4 kilns (each line
   holds what its feed left) doesn't carry over: an unloader moves items back and forth, so a kiln can lose lead that it
   needs. The same print for silicon isn't proved either (model/FiveBelt.bend on t3/finish-bend-proof).
4. Six kilns: k6-7x5, 35 tiles against a limit of 30, has unloaders too.
5. Least cost: 131 for one kiln is the least in its box by search; only kiln + node + two conveyors (130) is left to exclude by proof.

## How the proofs are made

explore/metaglass/two, three and four write the Bend files (one script a file). For four kilns: KilnFour (the print is a short machine,
step for step), Order (the update order), Gap (how close items on a belt can be; TwoRuns' bound was too wide), Line (supply),
Oven (a kiln's update), Loop (any update of a tick), Tick (tick to tick), Any (for ever, and the claim).
