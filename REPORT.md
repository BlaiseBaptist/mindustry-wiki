NOT FINISHED, PAUSED: the phase conveyor half of GenAuto.sound (session auto, branch claude/bend2-genphase); GenAuto.sound is not proved.
- Verdict ALL PROOFS CHECK seen: GenAuto Thru, Tie, Ties, Kin, Paid, Tall, Scene, Firm, Inlet, Hop, Level, Exit, Phase, Sold, Feed, Goes, Shut, Sell,
  Drop, Fire, Count, Fuel, End, Step, Put, State, List, Ok, Pair, Entry; GenEnter. Seen before the merge 929809f7 (recipe's newest): repeat at the end.
- Quick check only: GenAutoDawn (dawns_are: the start of every line from evening to morning). Its verdict was running and was stopped.
- Running, stopped without a result: whether `limit` in GenAutoCert may be P (P + 5) and not P (P + 4), with 5n in `small` and in GenAutoMelt.few_num/few_go.
  By hand: if an outlet is fully used (share = P) and a craft may end a tick early or late, P (P + 4) doesn't last over a night. Nothing here is changed yet.
- Next: decide on that with certs.py (must give the same table), then GenAutoNight and GenAutoGauge (port2.py makes the raw text; not begun),
  then Morn, Intake, Fed, Start, Keep, Ports. Recipe has the other files (explore/genauto/DESIGN.md).

# Report of session recipe (claude/bend2-genauto)

NOT FINISHED: the check `ok`, the certificate and the invariant are there as definitions; the law GenAuto.sound is not proved yet.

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
