# Prints for 1 to 6 machines with a liquid in or out

Serpulo, v160.9. Score is width x height x copies x 1.2^(copies - 1), "2 x k3-4x2" is two copies of that print.
"Calculator" is what the site makes today for the same number of machines (explore/baseline). One machine is proved: nothing scores less
(`model/FluidBest.bend`, `model/FluidPodBest.bend`). From two on the prints are found by a search (explore/fluids/search/README.md says over what) and tested.
The table comes from `python3 explore/fluids/table.py`.

### Slag (melter)

| machines | slag/s | print | tiles | cost | score | calculator: score | calculator: print, cost |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 12 | k1-2x2 | 4 | 122 | 4 | 4 | 1 x 2x2, 124 |
| 2 | 24 | k2-3x2 | 6 | 261 | 6 | 9.6 | 2 x 2x2, 248 |
| 3 | 36 | k3-4x2 | 8 | 426 | 8 | 17.28 | 3 x 2x2, 372 |
| 4 | 48 | k4-4x3 | 12 | 540 | 12 | 27.65 | 4 x 2x2, 496 |
| 5 | 60 | k5-7x2 | 14 | 737 | 14 | 41.47 | 5 x 2x2, 620 |
| 6 | 72 | 2 x k3-4x2 | - | 852 | 19.2 | 59.72 | 6 x 2x2, 744 |

### Oil (spore-press)

| machines | oil/s | print | tiles | cost | score | calculator: score | calculator: print, cost |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 18 | k1-4x2 | 8 | 75 | 8 | 8 | 1 x 4x2, 77 |
| 2 | 36 | k2-4x3 | 12 | 142 | 12 | 19.2 | 2 x 4x2, 154 |
| 3 | 54 | k3-6x3 | 18 | 263 | 18 | 34.56 | 3 x 4x2, 231 |
| 4 | 72 | k4-6x4 | 24 | 370 | 24 | 55.3 | 4 x 4x2, 308 |
| 5 | 90 | k5-6x5 | 30 | 429 | 30 | 82.94 | 5 x 4x2, 385 |
| 6 | 108 | k6-7x5 | 35 | 525 | 35 | 119.44 | 6 x 4x2, 462 |

### Cryofluid (cryofluid-mixer)

| machines | cryofluid/s | print | tiles | cost | score | calculator: score | calculator: print, cost |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 12 | k1-4x2 | 8 | 176 | 8 | 9 | 1 x 3x3, 183 |
| 2 | 24 | k2-5x3 | 15 | 390 | 15 | 21.6 | 2 x 3x3, 366 |
| 3 | 36 | k3-6x4 | 24 | 621 | 24 | 38.88 | 3 x 3x3, 549 |
| 4 | 48 | k4-6x5 | 30 | 866 | 30 | 62.21 | 4 x 3x3, 732 |
| 5 | 60 | 2 x k3-6x4 | - | 1242 | 57.6 | 93.31 | 5 x 3x3, 915 |
| 6 | 72 | 2 x k3-6x4 | - | 1242 | 57.6 | 134.37 | 6 x 3x3, 1098 |

### Coal (coal-centrifuge)

| machines | coal/s | print | tiles | cost | score | calculator: score | calculator: print, cost |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 2 | k1-4x2 | 8 | 100 | 8 | 8 | 1 x 2x4, 125 |
| 2 | 4 | k2-4x3 | 12 | 195 | 12 | 19.2 | 2 x 2x4, 250 |
| 3 | 6 | k3-6x3 | 18 | 287 | 18 | 34.56 | 3 x 2x4, 375 |
| 4 | 8 | k4-6x4 | 24 | 383 | 24 | 30 | 1 x 5x6, 455 |
| 5 | 10 | k5-6x5 | 30 | 476 | 30 | 40 | 1 x 8x5, 605 |
| 6 | 12 | k6-7x5 | 35 | 572 | 35 | 57.6 | 2 x 6x4, 760 |

### Spores (cultivator)

| machines | spores/s | print | tiles | cost | score | calculator: score | calculator: print, cost |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 0.6 | k1-4x2 | 8 | 70 | 8 | 8 | 1 x 2x4, 95 |
| 2 | 1.2 | k2-4x3 | 12 | 135 | 12 | 19.2 | 2 x 2x4, 190 |
| 3 | 1.8 | k3-6x3 | 18 | 197 | 18 | 34.56 | 3 x 2x4, 285 |
| 4 | 2.4 | k4-6x4 | 24 | 263 | 24 | 30 | 1 x 5x6, 335 |
| 5 | 3 | k5-6x5 | 30 | 326 | 30 | 40 | 1 x 8x5, 455 |
| 6 | 3.6 | k6-7x5 | 35 | 392 | 35 | 48 | 1 x 8x6, 503 |

Not all of these are the least in their box: cryofluid with four was only looked for with a shortcut (`SLACK=1`), so a smaller or cheaper one is possible, and
for five and six no print was found yet. Six melters: every box up to 18 tiles, and 19x1, was gone through and has none; two copies score 19.2.

## Tests

- explore/fluids/test.sh, both timings, for every print: steady supply over 32 orders of building and of neighbors; up to 600 orders of the neighbors at full speed;
  uneven supply that the law allows, and lumps with pauses: always back at full speed.
- The real game (server-release.jar 160.9), compared after every tick with explore/sim2: 175 cases, 5 for each of the 35 prints: as placed, reversed and mixed orders,
  exact supply and half as much again, from belts and handed over, 3,600 to 14,400 ticks. None differs.
- Water, oil and slag come from a source that gives a little every tick, at most 600/s for one pipe. A real pipeline must bring as much: see model/LIQUIDS.md.
