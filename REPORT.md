FINISHED. Task: item distribution tricks and the most compact prints (claude/bend-tricks).

## Results
| k | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| box | 4x2 | 6x2 | 6x3 | 6x4 | 7x4 | 7x5 | 8x5 | 9x5 | 10x5 | 10x6 |
| tiles | 8 | 12 | 18 | 24 | 28 | 35 | 40 | 45 | 50 | 60 |
| cost | 69 | 127 | 187 | 335 | 440 | 502 | 667 | 802 | 868 | 994 |

Files: tests/fixtures/banks/tricks/k<k>-<w>x<h>.json, plus 11 single-trick prints there.
model/DISTRIBUTION.md: 1 every block, 2 the tricks, 3 the prints and their checks.
Tiles marked "outside": true are the test's feeders, not the print.
"untested" in the files means that nobody but me has run them.

## Proved in Bend
Nothing on this branch, so there are no signatures. `$BEND model/Runs.bend --verdict` on
the starting commit printed ALL PROOFS CHECK; I changed no Bend file.

## Computed only
- Real v160.9 server jar, tests/model-banks.mjs: all ten files "ok" at full rate, e.g.
  "k10 10x6: ok, 15.0000 silicon/s (want 15)". 24 to 96 random-order runs each: 0 fail.
- P8 and P12 by `sim2 drift` (another agent's simulator), all orders: no returning pauses
  for k = 1, 2, 3, 5, 6 (5 supplies, both feeds), k = 7 (4 supplies, direct feed), k = 9 at
  +50 % and coal x3. k = 4: settled by claude/bend-blocks, not rerun by me.
- The nine smallest trick prints: full speed for ever for all orders with rounded
  (Nominal) timing; the two unloader prints for 100 random orders.
- No print with 4k + 4 tiles for k = 3, 4 and in 6x4 for k = 5: exhaustive, but only in my
  simplified static model (one item type per buffer; no plastanium, armored belt,
  distributor or mass driver).

## Unfinished
- k = 8, 9 and 10, all orders. k = 8 and 10 and two supplies of k = 9 have only samples
  (6 to 16 `drift` runs each, none with returning pauses). Missing: `drift --limit 20000`
  to the end; 5 minutes a case were too few (40 for k = 8 at exact supply).
  Also belt feeds for k = 7 to 10 and +20 % for k = 7, 8, 10.
- Least area is best found only for k = 6 to 10. Annealing, which can miss prints, found
  nothing in 17x2 (k=6), 7x6, 11x4 (k=8), 8x6, 12x4 (k=9), 9x6, 11x5, 8x7 (k=10). Nearest:
  11x5 for k = 10, full rate at exact supply but 14.75/s with coal x3:
  `GGHHNII1PJJ / GGHHUIIFFJJ / <36UEEUFFUi / AABBEECCUDD / AABBPWCC3DD`
  (coal from north at 8, sand from south at 4; marks as in DISTRIBUTION.md).
- The annealer isn't in the repo. DISTRIBUTION.md part 3 says how it works.

## Assumptions
- sim2 matches the game; I compared only rates with the real jar.
- In a private copy I turned off one false alarm of sim2 (a linked outside phase conveyor
  beside an outlet). The `drift` runs used the unchanged tool.
- Supplies other than those named are untried. The unloader that taps a moving plastanium
  line is from the source, not run.
- Two prints passed short tests and failed `drift` (an older 10x6, a k = 4 of cost 332).
  Both are gone from the files; don't revive them from the history.
