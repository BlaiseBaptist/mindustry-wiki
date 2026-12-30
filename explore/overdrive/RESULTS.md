# Results: overdrive and own power

All prints passed 48 hard tests of 24,000 ticks (see README.md), including uneven supply, and ran in the real game (6 hard tests
of 6,000 ticks each) without a difference to the simulator. That is tested, not proved, and nobody has shown that smaller ones
can't exist. Score = tiles for one copy.

## Generators against today's calculator

Calculator: explore/baseline/results.json on t3/finish-bend-proof (b5a7ef9).

| Generator | Number | Fuel | Power/s | Print | Tiles | Cost | Calculator: print x copies | Score | Cost |
|---|--:|---|--:|---|--:|--:|---|--:|--:|
| combustion-generator | 1 | coal | 60 | 3x1 | 3 | 60 | 1x3 x 1 | 3 | 49 |
| combustion-generator | 2 | coal | 120 | 2x2 | 4 | 100 | 2x3 x 1 | 6 | 97 |
| combustion-generator | 3 | coal | 180 | 3x2 | 6 | 189 | 3x3 x 1 | 9 | 143 |
| combustion-generator | 4 | coal | 240 | 4x2 | 8 | 281 | 3x3 x 1 | 9 | 183 |
| combustion-generator | 5 | coal | 300 | 3x3 | 9 | 272 | 5x3 x 1 | 15 | 232 |
| combustion-generator | 6 | coal | 360 | 5x2 | 10 | 309 | 5x3 x 1 | 15 | 272 |
| combustion-generator | 7 | coal | 420 | 4x3 | 12 | 407 | not measured | | |
| combustion-generator | 8 | coal | 480 | 7x2 | 14 | 453 | not measured | | |
| combustion-generator | 10 | coal | 600 | 4x4 | 16 | 556 | 8x3 x 1 | 24 | 455 |
| differential-generator | 1 | pyratite | 1080 | 4x3 | 12 | 350 | 4x3 x 1 | 12 | 347 |
| differential-generator | 2 | pyratite | 2160 | 7x3 | 21 | 687 | 4x3 x 2 | 28.8 | 694 |
| rtg-generator | 1 | thorium | 270 | 3x2 | 6 | 337 | 3x2 x 1 | 6 | 334 |
| rtg-generator | 2 | thorium | 540 | 5x2 | 10 | 670 | 3x2 x 2 | 14.4 | 668 |
| rtg-generator | 3 | thorium | 810 | 4x4 | 16 | 1053 | 3x2 x 3 | 25.92 | 1002 |
| rtg-generator | 4 | thorium | 1080 | 5x4 | 20 | 1375 | 5x5 x 1 | 25 | 1329 |
| steam-generator | 1 | coal | 330 | 4x2 | 8 | 182 | 2x4 x 1 | 8 | 145 |
| steam-generator | 2 | coal | 660 | 6x2 | 12 | 280 | 4x4 x 1 | 16 | 298 |
| steam-generator | 3 | coal | 990 | 6x3 | 18 | 474 | 6x4 x 1 | 24 | 446 |
| steam-generator | 4 | coal | 1320 | 5x5 | 25 | 659 | 8x4 x 1 | 32 | 594 |

No print passed the tests for 6 RTGs (6x5 passed only 90%) or 3 differential generators. The calculator refuses solar panels
and the thorium and impact reactor; hand-made prints for them are in tests/fixtures/power.

## Overdriven machines against plain ones

p = projector, pp = projector with phase fabric, d = dome. Rate: what lasts, for silicon with a dome less the silicon the dome
uses. The score doesn't count what overdrive costs to run: 0.15 phase fabric a second for pp, 0.2 phase fabric and 0.2 silicon
for d, and much more power. A print is "better" by score only. (a, b] = more than a, up to b.

**silicon**

| Machines | Rate/s | Print | Tiles | Cost | Plain score at that rate | Better |
|---|--:|---|--:|--:|---|---|
| 1 + pp | 3.34 | 4x3 | 12 | 355 | 18.0 | overdriven |
| 2 + p | 4.48 | 4x4 | 16 | 412 | 18.0 | overdriven |
| 2 + pp | 6.69 | 6x3 | 18 | 476 | 28.0 | overdriven |
| 3 + p | 6.71 | 6x4 | 24 | 512 | 28.0 | overdriven |
| 2 + d | 7.23 | 8x3 | 24 | 838 | 28.0 | overdriven |
| 4 + p | 8.95 | 8x4 | 32 | 653 | 35.0 | overdriven |
| 3 + pp | 10.03 | 9x3 | 27 | 695 | 40.0 | overdriven |
| 3 + d | 10.94 | 9x4 | 36 | 953 | 45.0 | overdriven |
| 5 + p | 11.19 | 10x4 | 40 | 785 | 45.0 | overdriven |
| 4 + pp | 13.38 | 9x5 | 45 | 824 | 50.0 | overdriven |
| 4 + d | 14.65 | 7x5 | 35 | 1184 | 67.2 (2 x 28) | overdriven |

Overdriven is better for rates in: (3.00, 4.48], (4.50, 14.65]; not looked at above 14.65.

**graphite**

| Machines | Rate/s | Print | Tiles | Cost | Plain score at that rate | Better |
|---|--:|---|--:|--:|---|---|
| 1 + p | 0.99 | 5x2 | 10 | 397 | 10.0 | equal |
| 1 + pp | 1.49 | 6x2 | 12 | 405 | 20.0 | overdriven |
| 2 + p | 1.99 | 4x4 | 16 | 520 | 20.0 | overdriven |
| 2 + pp | 2.97 | 4x4 | 16 | 540 | 24.0 | overdriven |
| 3 + p | 2.98 | 5x4 | 20 | 717 | 24.0 | overdriven |
| 2 + d | 3.30 | 6x4 | 24 | 963 | 24.0 | equal |
| 4 + p | 3.98 | 7x4 | 28 | 791 | 30.0 | overdriven |
| 3 + pp | 4.46 | 5x5 | 25 | 724 | 48.0 (2 x 20) | overdriven |
| 3 + d | 4.95 | 9x3 | 27 | 1015 | 48.0 (2 x 20) | overdriven |

Overdriven is better for rates in: (1.33, 2.98], (3.33, 4.95]; not looked at above 4.95.

**metaglass**

| Machines | Rate/s | Print | Tiles | Cost | Plain score at that rate | Better |
|---|--:|---|--:|--:|---|---|
| 1 + p | 2.98 | 4x3 | 12 | 421 | 12.0 | equal |
| 1 + pp | 4.46 | 7x2 | 14 | 458 | 18.0 | overdriven |
| 2 + p | 5.97 | 4x4 | 16 | 570 | 18.0 | overdriven |
| 2 + pp | 8.92 | 4x4 | 16 | 570 | 28.0 | overdriven |
| 3 + p | 8.95 | 6x4 | 24 | 690 | 28.0 | overdriven |
| 2 + d | 9.90 | 6x4 | 24 | 940 | 28.0 | overdriven |
| 3 + pp | 13.38 | 7x4 | 28 | 938 | 57.6 (2 x 24) | overdriven |

Overdriven is better for rates in: (4.00, 9.90], (10.00, 13.38]; not looked at above 13.38.

**pyratite**

| Machines | Rate/s | Print | Tiles | Cost | Plain score at that rate | Better |
|---|--:|---|--:|--:|---|---|
| 1 + p | 1.12 | 4x3 | 12 | 375 | 12.0 | equal |
| 1 + pp | 1.67 | 4x3 | 12 | 375 | 20.0 | overdriven |
| 2 + p | 2.24 | 6x3 | 18 | 454 | 20.0 | overdriven |
| 2 + pp | 3.34 | 6x3 | 18 | 488 | 40.0 | overdriven |
| 2 + d | 3.71 | 6x4 | 24 | 844 | 40.0 | overdriven |

Overdriven is better for rates in: (1.50, 3.71]; not looked at above 3.71.

## In short

- Overdrive would change the silicon answer if it were allowed, from just above 3/s on, and even with a projector alone
  (4x4 at 4.47/s against 18, 6x4 at 6.71/s against 28, 8x4 at 8.95/s against 35).
- Graphite, metaglass and pyratite are the same: up to two plain machines nothing overdriven is better, soon after it is.
- One machine with a projector alone only equals two plain ones (graphite, metaglass, pyratite; not looked at for silicon).
- No print was found for 3 overdriven pyratite mixers; that is where the search stopped, not a limit.
