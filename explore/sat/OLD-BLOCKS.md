# Old block list (smelter, conveyor, titanium conveyor, node): minimum areas under P1-P8

Belts outside may feed any edge belt, any number of inlets. Not valid for P9-P12 or the new ports.

| k | exact supply | ample supply | without side belts (bend-fable-whole) |
| --- | --- | --- | --- |
| 1 | 8 | 8 | 8 |
| 2 | 14 | 14 | 14 |
| 3 | 22 | **21** (3x7) | 22 |
| 4 | 28 | **27** (3x9) | 28 |
| 5 | 36 | **35** (5x7) | 36 |
| 6 | 42 | 42 | 42 |
| 7 | 48 | 48 | 48 |
| 8 | 56 | **54** (3x18) | 56 |
| 9 | 64 | **63** (3x21) | 64 |
| 10 | 70 | 68 or **69** (3x23) | 70 |

- **Below these areas**: refuted statically, with DRAT proofs (`proofs/k*.tsv`, `proofs/p8/summary.tsv`).
  Exceptions: exact k=5 has one static 5x7 solution, with a mixed belt, that failed all 60,000 sampled
  configs; ample k=10 has at least 3000 static 4x17 = 68 solutions, all with mixed belts, of which 655
  were run (400 configs each) and none worked. So exact k=5 and ample k=10 are "best found".
- **At these areas**: witnesses in `prints/`, simulated. Nominal: exact repeat at full speed. Float: 50
  million ticks (9.6 days) without a fault, but no repeated state yet, so "for ever" is not proved.
  They also pass 100 of 100 tile orders, +2% and +10% supply, and the drift test (1 craft in 50 loses a tick).
  "Ample" means 5/s per plain and 10/s per titanium inlet. The ample witnesses also pass with 10% less.
- **The old 21 and 27 at exact supply fail.** Nominal accepts 79 of 258 (3x7) and 18 of 70 (3x9) static
  solutions; Float with drift accepts none of them. Silicon enters a feed belt beside a smelter.
- **At ample supply** a solution works when every smelter has separate coal and sand belts and no feed
  belt backs onto a smelter: 16 of 16 (3x7), 3 of 3 (3x9), 1 of 1 (5x7), 30 of 30 (3x18). Mixed belts jam,
  except 3 prints at 3x7 in which the full merge happens to give 1 coal to 2 sand.
- Between: which extra supply is the least that keeps a side belt closed was only measured for one
  smelter (the fixtures): 3/s on plain, 4.5/s on titanium.
