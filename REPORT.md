NOT FINISHED: paused on request; three kernel runs are missing.
- Proved (`--verdict` said ALL PROOFS CHECK): all PlastOil files except PlastOilAny and PlastOilFirst. So: no answer scores less than
  12 tiles (PlastOilBest.oil_floor), and the 4x3 is the best answer if it keeps up (Runs) and its press finishes its crafts (Presses).
- Only the quick check (`--check-only`) so far: PlastOilAny, PlastOilFirst (it proves Runs and Presses), tests/model/plastoil.bend.
  Until their kernel runs pass, "Proved" below does not yet count for keeps_up, press_gives and best.
- Was running, stopped without a result: the kernel on PlastOilFirst; PlastOilAny and the test were waiting behind it.
- Next step: `bend FILE --verdict` on those three, one at a time, and once more on PlastOilMade (a comment in PlastOilBest, which
  it imports, changed during its run). Then correct this top, push and send the final report.

# Plastanium with its own oil (session bend2-plast, issue #75)

Titanium and spore pods in, plastanium out; a spore press hands its oil to the compressor beside it.

## Print
tests/fixtures/banks/plastoil/k1-4x3.json: 4x3, 12 tiles, cost 411, one compressor, one press, up to 1 plastanium a second.
The calculator gives the same print (score 12, cost 411). At a lower rate no smaller print is possible (oil_twelve below).

## Proved (files in explore/plastoil/verify.txt)
- PlastOilBest.oil_floor: whatever rate is asked for, no answer in any number of copies scores less than one copy of 12 tiles.
  oil_twelve: no copy has fewer. Any pipes, springs, small or large nodes. No open argument.
- PlastOilFirst.keeps_up (`GenUp.AnyUp`): the 4x3 keeps up at every rate up to 1 plastanium a second. Any arrivals on its two
  inlets that keep the guarantees, every neighbour order, both timings.
- PlastOilFirst.press_gives (`GenGifts.AnyGive`): its press finishes 5 crafts for every 2 plastanium, under the game's floats.
- PlastOilFirst.best: so for every rate over 0 and up to 1 a second one copy of the 4x3 is `GenGifts.Best`: it works and nothing
  scores lower, or the same with fewer copies. NO OPEN ARGUMENT about the print or a rival; what it takes are facts about
  the request: rate not zero (`want`), enough titanium and pods (`fit`), rate at most 1 (`le`), and `water`: which taps for
  liquids from outside the print has (it has none).
- PlastOilBest.listed: with titanium and pods from outside the compressor and the press are the only machines that can take part.
- As GEN.md defines it, under the game's floats the law counts the compressor's work (60 ticks a plastanium).
- tests/model/plastoil.bend uses the laws on plain numbers: 1 a second, and a third of one.

## Not proved
- The least cost: 411 is what the search and a count by hand give. `GenGifts.Cheapest` is not proved.
- More than 1 a second (two compressors, or two copies): nothing claimed.

## Tested (tests/fixtures/banks/plastoil/README.md)
- Real game: 55 cases of 7200 ticks, no tick differs. Lumps with long pauses, each inlet by itself, tiles as placed, reversed and in
  62 random orders, both timings: no failure with 2.51 and 2.55 pods a second.
- With exactly 2.5 pods a second two tests count 5 of 120 ticks as lost, though the output is full: rounding in the game's floats
  with the tank at the bottom. The laws hold there too, with a fixed shortfall that does not grow.

## How the proof is built
The compressor half follows PlastTick/PlastAny (own work, claude/bend2-plast), the press half FluidTick/FluidAny. PlastOilMetal*
and PlastOilPods* carry each half through the shared plant, PlastOilLoop and PlastOilTick join them, PlastOilAny is the induction
over all arrivals, PlastOilMade shows that the print compiles to that plant, PlastOilUp and PlastOilFirst read off the laws.
explore/plastoil/join/all.sh writes these files.

## Files not mine
- ChainWays, ChainLaw, ChainCrew: claude/bend2-chains2 35ea4c77, unchanged.
- PlastClock to PlastFirst: claude/bend2-plast 9167460c, unchanged.
- PlastOilSize is made from BlastChainSize (claude/bend2-blast 54f41ad9), PlastOilCrew from ChainLaw, by explore/plastoil/*.py.
