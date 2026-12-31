NOT FINISHED: the table is there; no Bend file of GenAuto is written yet, so nothing here is proved.

Session recipe, branch claude/bend2-genauto, from t3/finish-bend-proof 9bb36629. Goal: GenAuto.sound, one law that proves "keeps up" for
many prints of any recipe from a certificate.

## Done: which prints it can cover (explore/genauto/TABLE.md)
133 prints of eleven sessions and of silicon, each with its class and what is missing. Computed and tested, not proved:
- classify.py follows every item through a print and works out the sums of explore/auto/DESIGN.md for the recipe.
- check.py tests the invariants on random runs: 38 prints of class 1, 16 runs of 9000 ticks each, all held (check.txt).

## Found on the way
- The silicon invariants work for any recipe with these numbers: T ticks a craft, n of an item, capacity C, c made. An item is worth T / n
  steps, an outlet entry g rounds of 5 ticks. The outlets need the sum of 5 g c to be at most T; what waits stays under T (T + 4).
- With the game's floats a craft of 30 or 90 ticks is now and then one tick shorter (kiln, centrifuge, presses). An outlet without time to
  spare isn't covered then.

## Next, and where to pick it up
1. Port model/Auto*.bend of claude/bend2-auto (a0d42327, about 21,000 lines, 70 files) from Blocks to GenBlocks. 24 of its files name no item or number of
   silicon. To change: two supply lines become a list of lines; 40, 20, 10 and 1720 become the maker's numbers; the outlet counts c items a craft.
   Its phase conveyor files have only had the quick check there so far.
2. Makers without an item, by GenWet. 3. Unloaders: first what the certificate has to hold. 4. Longer lines. 5. Shared blocks.
