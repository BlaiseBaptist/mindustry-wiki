INTERIM.

**k = 10 is withdrawn for now.** `sim2 drift` shows that the 10x6 = 60 print keeps losing
about 0.1 % for ever (exact supply and coal x3). It passed two-hour runs and the real
game, which are too short to show it. A replacement is being searched.

 Task: item distribution tricks,
branch claude/bend-tricks.

## Delivered
- model/DISTRIBUTION.md: 1 every block from the v160.9 source, 2 tricks with drawings,
  3 the smallest prints and what was checked.
- tests/fixtures/banks/tricks/k<k>-<w>x<h>.json: best print for k = 1 to 10.
- The other files there: one print per trick (null-sorter-outlet, null-unloader,
  unloader-triple, unloader-quad, silicon-unloader-outlet, router-outlet, gate-inlet,
  armored-inlet, bridge-hop, junction-crossing, plastanium-feed).
- All are marked "untested": only I have run these files. Blocks with "outside": true
  are the test's feeders, not the print.
- No Bend code and no public signatures: this branch proves nothing.

## Smallest prints
| k | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| box | 4x2 | 6x2 | 6x3 | 6x4 | 7x4 | 7x5 | 8x5 | 9x5 | 10x5 | 10x6 |
| tiles | 8 | 12 | 18 | 24 | 28 | 35 | 40 | 45 | 50 | 60 |

k = 8 was 48. For k = 9 the earlier 9x6 failed some orders; 10x5 is a new print.

## Output I saw
- `$BEND model/Runs.bend --verdict` on the starting commit: ALL PROOFS CHECK.
- `node tests/model-banks.mjs` (real v160.9 server jar, 200 to 600 s measured): every
  file "ok" at full rate, e.g. "k10 10x6: ok, 15.0000 silicon/s (want 15)".
- `sim2 orders --timing nominal`, "full speed for ever" at exact supply, both +50 %,
  coal x3 and sand x1.8.

## Status of each claim
- Proved: nothing here.
- Exhaustively computed, in sim2 with rounded (Nominal) timing: k = 1 to 5 and the nine
  smallest trick prints run at full speed for ever for every neighbour order and
  every start of the unloader counters, at those four supplies.
- Exhaustively computed, in my own simplified static model (one item type per buffer
  tile; no plastanium, armored belt, distributor or mass driver): no print with
  4k + 4 tiles for k = 3 and 4, nor in 6x4 for k = 5.
- Best found only: the areas for k = 4 and 6 to 10. Smaller boxes were searched by
  annealing, which can miss prints.

## Gaps and assumptions
- P8 under Float timing is measured, not proved: 2 simulated hours, 6 to 40 random
  orders. Losses stop within 15 minutes (30 for k = 10).
- P12 for k = 6 to 10: random orders only, 60 to 500 per supply. No failure left.
- sim2 is a restatement of the game by another agent. I checked it only by comparing
  rates with the real jar. I removed one false alarm in a private copy: it calls a
  linked outside phase conveyor beside an outlet a leak.
- Supplies between or beyond the four tested ones are untried.
- The unloader tapping a moving plastanium line is from the source, not run.
