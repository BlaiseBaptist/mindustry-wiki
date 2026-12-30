# Results: overdrive and own power

All prints passed 48 hard tests of 24,000 ticks (see README.md), including uneven supply. That is tested, not proved, and
nobody has shown that smaller ones can't exist. Score = tiles for one copy.

## Generators against today's calculator

Calculator values: explore/baseline/results.json on t3/finish-bend-proof (b5a7ef9), filled in by `table.py`.
All prints below also ran in the real game, 6 hard tests of 6,000 ticks each, without a difference to the simulator.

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

## Silicon, overdriven

p = projector, pp = projector with phase fabric, d = dome. Rate: what lasts, for the dome less the silicon it uses.
Plain: best known print or prints that reach this rate.
All eight also ran in the real game, 6 hard tests of 6,000 ticks each, without a difference to the simulator.

| Machines | Rate/s | Print | Tiles | Plain score |
|---|--:|---|--:|--:|
| 1 + pp | 3.34 | 4x3 | 12 | 18 |
| 2 + p | 4.47 | 4x4 | 16 | 18 |
| 2 + pp | 6.69 | 6x3 | 18 | 28 |
| 3 + p | 6.71 | 6x4 | 24 | 28 |
| 2 + d | 7.23 | 8x3 | 24 | 28 |
| 4 + p | 8.95 | 8x4 | 32 | 35 |
| 3 + pp | 10.03 | 7x4 | 28 | 40 |
| 4 + d | 14.65 | 7x5 | 35 | 67.2 |

Overdrive would change the silicon answer if it were allowed, from just above 3/s on. The phase fabric that pp and d use,
and the power (not counted by the score), come from outside.

Not finished: graphite, metaglass and pyratite with overdrive; silicon with 5 and 6 smelters or 3 and a dome.
