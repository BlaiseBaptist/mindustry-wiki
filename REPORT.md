NOT FINISHED, PAUSED on 31 December 2026 for three days. Nothing is running.
Proved: the best print for one machine of all five recipes; for two centrifuges, cultivators and spore presses; two cryofluid mixers keep up in the 5x3.
Open for two mixers: that no single print under 15 tiles works (argument `small`). Nothing is proved from three machines on (slag: two).
Was running: a quick search for six mixers under 45 tiles. 8x5, 10x4, 7x6 and 14x3 gave none (32, 102, 90 and 49 places ran out of time); 11x4 was stopped.
For five mixers 9x4 and 13x3 gave none (32 and 24 out of time). A search for three mixers with phase conduits gave none up to 22 tiles. None of this is complete.
All tests of the new prints for five (8x5) and six (9x5) passed. All verdicts were seen; no proof was half done.
Next step: 11x4 with `python3 explore/fluids/places.py cryofluid 6 x 5 4 1 11,4`, then `small` ("Missing", 1), then the final call, which is still owed.

Session fluids, branch claude/bend2-fluids, issue #75: the recipes with a liquid in or out. Serpulo, v160.9.
Score = width x height x copies x 1.2^(copies - 1), then fewer copies. Costs are shown but not proved least.

## Proved (each file: `bend FILE --verdict` printed ALL PROOFS CHECK; list in explore/fluids/verify.txt)
"Keeps up" = every arrival pattern that keeps the guarantee, every order of neighbours, the game's float timing. "Best" = nothing that keeps up scores less.
- One machine, best: `FluidBest.best_one` (melter 2x2, spore press 4x2, cryofluid mixer 4x2), `FluidPodBest.best_pod` (centrifuge and cultivator 4x2).
  Sizes: `FluidSize.any_print`, `FluidPodSize.any_pod`. Keeps up: `FluidFirst.one_maker`, `FluidPodFirst.one_pod`.
- Two centrifuges or cultivators, best: `FluidTwinBest.best_two`, 6x2, above one machine's rate up to 4 coal or 1.2 spores a second.
- Two spore presses, best: `FluidDuoBest.best_two_presses`, 4x3, for more than 200/11 = 18.18 and up to 36 oil a second.
  Keeps up: `FluidDuoFirst.two_presses`. Size: `FluidDuoSize.two_presses_size` (12 tiles or more).
  Not covered: from 18 (what one press makes) to 18.18, where the bound on the float timing isn't sharp enough.
- Two cryofluid mixers keep up: `FluidMixFirst.two_mixers`, 5x3, up to 24 a second, nothing open.
  `FluidMixSize.two_mixers_size`: a single print for more than 12 a second has 12 tiles or more.
  `FluidMixBest.best_two_mixers`: the 5x3 is best, WITH THE OPEN ARGUMENT `small`: no single print under 15 tiles keeps the request.
- Useful for others: `FluidLone.sums` (a print with one machine makes at most gain + 32 parts of a craft a tick), `FluidRise` (a float step adds at most 32).

What the laws take for granted is at the top of GenLiquids and GenPour: a liquid source gives as much as the pipes ask, and what a machine makes runs off at once.

## Only computed or tested
- Prints for 1 to 6 machines, table in tests/fixtures/banks/fluids/README.md; every score is at most the calculator's, from two machines on lower.
  Slag 4, 6, 8, 12, 14, 19.2; oil 8, 12, 18, 24, 30, 35; cryofluid 8, 15, 24, 30, 40, 45; spores and coal 8, 12, 18, 24, 30, 35.
- All 37 pass explore/fluids/test.sh; the real game agrees with the simulator on every tick in 195 cases.
- "Nothing smaller" from three machines on (slag: two) is only the search's word, over what explore/fluids/search/README.md lists.
  Cryofluid with five and six was only looked for at chosen places. The cheapest print with four mixers was not settled: the search ran out of time.
- The oil and cryofluid prints that are proved cost 145 and 393; the table's have a router for the overflow gate, cost 142 and 390, and are only tested.

## Missing, and where to pick it up
1. `small` for two mixers: single prints of 12 tiles (6x2, 4x3) and 14 (7x2); 13 can't hold a mixer. The search has none, with phase conduits too. A way to prove it:
   - Each mixer needs three neighbour tiles: one that brings titanium, one with water, one that drains. None of them is the node. The law allows one titanium inlet,
     one water source, one drain.
   - 6x2: with mixers as high as the box, one of them has at most two such tiles. 4x3: the only place with three each uses all four free tiles, none is left for the node.
   - 7x2: only columns 1-2 and 4-5 are possible. Then one of the three goods has its one tile for the first mixer (or for the second) in an outer column and must come
     from, or go to, the other outer column by a phase conveyor or conduit. But the far end never gives back towards where its link comes from, and the near end
     neither gives to the mixer nor takes from the side its link goes to. So that mixer gets nothing, or can't drain.
   - In Bend: FloorWork (`lonely`) and FloorSite have "nothing hands to it, so it never works" for one place. New: the same for a group of places that only
     hand to each other, and the crossing of the gap for GenLiquids.drinks_ok and GenPour.drained.
2. Two melters, and coal and spores from the 4x3 up: left to GenAuto.sound (claude/bend2-genauto), as agreed. It isn't proved yet, so these aren't either.
3. Three and more presses or mixers: neither GenAuto's table nor these files cover them yet.

## Files
model/LIQUIDS.md: how liquids move, with file and line. explore/fluids/FACTS.md: the five machines. explore/fluids/proof: sources, `pre.py` writes the Bend files,
`mix.py` makes the mixers' files from the presses'. tests/model/fluids.bend, gen-wet.bend, gen-pour.bend. Copied unchanged: Gen* (bend2-recipe
095e9b7), explore/sim2 (bend2-sims 3ce209f), Press* (bend2-graphite 00a7d5c), Floor* (bend2-floor 16ff6b50), KilnSize (bend2-metaglass 23907d07).
