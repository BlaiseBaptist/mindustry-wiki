NOT FINISHED: paused at Blaise's wish. The law GenAuto.sound is not proved yet.
- Verdict ALL PROOFS CHECK seen (newest of this session): GenAutoMeal, Melt, Craft, Cooks, Level, Hop: a maker's turn, for any recipe.
- Quick check only: GenAutoDoze, Rolls, Visit, VisitMake, VisitEnd (every kind of block is updated, except a line's head). VisitMake
  has an open argument `lack`: a maker without enough items means that a line is short. GenAutoGauge (session auto) is to give it.
- GenAutoFill has no verdict: the kernel says "no model for fill_is~enter" (a template law that is not used there).
- Was running and is stopped, without a result: the verdicts of those five files.
- Unfinished drafts, unchecked, straight from the porting script: explore/genauto/drafts (Turn, Work, the head's part of Visit).
- Next: GenAutoWork (makers that did a step <= GenLaw.worked, only for Float with toils); with auto's Gauge the head's update and
  Turn; then Day, Ride, Any, Dress, Sites. auto has Night, Gauge, Morn, Intake, Fed, Start, Keep, Ports.

Session recipe, branch claude/bend2-genauto, from t3/finish-bend-proof 9bb36629. Goal: GenAuto.sound, one law that proves "keeps up" for
many prints of any recipe from a certificate.

## Done: which prints it can cover (explore/genauto/TABLE.md)
133 prints of eleven sessions and of silicon, each with its class and what is missing. Computed and tested, not proved:
- classify.py follows every item through a print and works out the sums of explore/auto/DESIGN.md for the recipe.
- check.py tests the invariants on random runs: 38 prints of class 1, 16 runs of 9000 ticks each, all held (check.txt).

## Done: the definitions (explore/genauto/DESIGN.md has the map)
- GenAutoCert, GenAutoDoor, GenAutoOk (`ok(recipe, print, cert)`), GenAutoSpot, GenAutoTally, GenAutoInv (`Inv`, and the statement `Sound`).
  They hold no proof. `Sound` is open and nothing uses it.
- tests/model/gen-auto.bend: the kernel works out `ok` = True for nine prints of eight recipes, False for six wrong ones.
- certs.py: of 35 dry prints of class 1 and 1* `ok` is True for 24, and for the others False as it should; three of class 1 wait for
  phase conveyors (2) or a maker beside two outlets (1).
- compare.py: sim.py and GenBlocks agree after every tick in 140 runs of 400 ticks of 35 prints (tested, not proved).
- GenMoves, GenLuck, GenPhaseEnd, GenPhaseLag are copies from claude/bend2-genphase 5ce69d50.
- GenAutoPay: the arithmetic of an outlet, proved.

## Found on the way
- The silicon invariants work for any recipe with these numbers: T ticks a craft, n of an item, capacity C, c made. An item is worth T / n
  steps, an outlet entry g rounds of 5 ticks. The outlets need the sum of 5 g c to be at most T; what waits stays under T (T + 4).
- With the game's floats a craft of 30 or 90 ticks is now and then one tick shorter (kiln, centrifuge, presses). An outlet without time to
  spare isn't covered then.

## Next, and where to pick it up
1. The belt proofs on these definitions: craft clock, doors, head, maker, outlet, then the tick and all ticks. They follow model/Auto*.bend of
   claude/bend2-auto (deba92aa); explore/genphase/port.py of claude/bend2-genphase does part of the rewriting. Session auto does the phase conveyors.
2. Makers without an item, by GenWet. 3. Unloaders: first what the certificate has to hold. 4. Longer lines. 5. Shared blocks.
