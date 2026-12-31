NOT FINISHED, PAUSED. Session pyratite, branch claude/bend2-genunload: lines for prints with unloaders (explore/genunload). Recipe's report follows.
- Proved here: nothing. (Pyratite with one and two mixers is proved on claude/bend2-pyratite, see the report there.)
- Computed in floating point: least.py finds the least constants of a set of lines, each item alone. KEPT for 17 systems, listed in
  explore/genunload/single-items.txt (e.g. graphite k3, pulverizer k3, slag k3 and k4, all three items of both pyratite k3 prints).
- That the model's steps cover the real print is not tested yet (trace.py is planned), nor are several items of a print together.
- NOT KEPT there means: no constants for those lines, not that the print fails. ERR/OPEN: stopped, out of time, or a head not modelled.
- Was running, now stopped: that sweep (slag k5, graphite k5, pyratite k4 and more fail), and a wider set of lines, one for every set of
  makers (RICH=2 in lines.py). The last edit of lines.py and least.py (skip impossible steps for good) has not been run.
- Next: run that edit, RICH=2 on the failures, then items together, trace.py, the table of the 45 prints; then report. Bend after that.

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
