# Boxes searched

Made by tools/summary.py from the tables; README.md says what a row leaves out. Computed, not proved.
**none**: searched completely, no print at any load above K - 1. A cost: the cheapest print that passed everything tried; **≤** where the
search was cut or parts stayed open, so that a cheaper one may exist. A load: what it is for, in machines' worth. "to" is for every load up to it.
Seconds are for all searches of the box, on 4 cores.

## graphite, 1 machine

| box | tiles | searched | to 1.00 | at 1.00 | to 0.75 | at 0.75 | to 0.50 | at 0.50 | to 0.25 | at 0.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x2 | 6 | completely | 107 | 107 | 107 | 107 | 107 | 107 | 107 | 107 | 0.4 |

## graphite, 2 machines

| box | tiles | searched | to 2.00 | at 2.00 | to 1.75 | at 1.75 | to 1.50 | at 1.50 | to 1.25 | at 1.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x3 | 9 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 5x2 | 10 | completely | 215 | 215 | 215 | 215 | 215 | 215 | 215 | 215 | 0.8 |

## graphite, 3 machines

| box | tiles | searched | to 3.00 | at 3.00 | to 2.75 | at 2.75 | to 2.50 | at 2.50 | to 2.25 | at 2.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7x2 | 14 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 5x3 | 15 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 8x2 | 16 | completely | 379 | 379 | 379 | 379 | 379 | 379 | 379 | 379 | 2.4 |
| 4x4 | 16 | completely | 381 | 381 | 381 | 381 | 381 | 381 | 381 | 381 | 1.6 |

## graphite, 4 machines

| box | tiles | searched | to 4.00 | at 4.00 | to 3.75 | at 3.75 | to 3.50 | at 3.50 | to 3.25 | at 3.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 9x2 | 18 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 6x3 | 18 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 10x2 | 20 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 5x4 | 20 | completely | 431 | 431 | 431 | 431 | 431 | 431 | 431 | 431 | 1.6 |

## graphite, 5 machines

| box | tiles | searched | to 5.00 | at 5.00 | to 4.75 | at 4.75 | to 4.50 | at 4.50 | to 4.25 | at 4.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7x3 | 21 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 11x2 | 22 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 12x2 | 24 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 8x3 | 24 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 6x4 | 24 | completely | 591 | 591 | 591 | 591 | 591 | 591 | 591 | 591 | 1.1 |

## metaglass, 1 machine

| box | tiles | searched | to 1.00 | at 1.00 | to 0.75 | at 0.75 | to 0.50 | at 0.50 | to 0.25 | at 0.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x2 | 6 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 4x2 | 8 | completely | 131 | 131 | 131 | 131 | 131 | 131 | 131 | 131 | 0.6 |

## metaglass, 2 machines

| box | tiles | searched | to 2.00 | at 2.00 | to 1.75 | at 1.75 | to 1.50 | at 1.50 | to 1.25 | at 1.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x3 | 9 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 5x2 | 10 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 6x2 | 12 | completely | 257 | 257 | 257 | 257 | 257 | 257 | 257 | 257 | 1.9 |
| 4x3 | 12 | completely | 258 | 256 | 258 | 256 | 258 | 258 | 258 | 258 | 5.2 |

## metaglass, 3 machines

| box | tiles | searched | to 3.00 | at 3.00 | to 2.75 | at 2.75 | to 2.50 | at 2.50 | to 2.25 | at 2.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7x2 | 14 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 5x3 | 15 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 8x2 | 16 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 4x4 | 16 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 9x2 | 18 | completely | 436 | 436 | 436 | 436 | 436 | 436 | 436 | 436 | 84.7 |
| 6x3 | 18 | completely | 380 | 380 | 380 | 380 | 380 | 380 | 380 | 380 | 71.1 |

## phase, 1 machine

| box | tiles | searched | to 1.00 | at 1.00 | to 0.75 | at 0.75 | to 0.50 | at 0.50 | to 0.25 | at 0.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x2 | 6 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 4x2 | 8 | completely | 338 | 338 | 336 | 336 | 336 | 336 | 336 | 336 | 2.8 |

## phase, 2 machines

| box | tiles | searched | to 2.00 | at 2.00 | to 1.75 | at 1.75 | to 1.50 | at 1.50 | to 1.25 | at 1.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x3 | 9 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 5x2 | 10 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 6x2 | 12 | completely | 667 | 667 | 667 | 667 | 667 | 667 | 667 | 667 | 1.4 |
| 4x3 | 12 | completely | 668 | 666 | 668 | 666 | 668 | 668 | 668 | 668 | 4.8 |

## phase, 3 machines

| box | tiles | searched | to 3.00 | at 3.00 | to 2.75 | at 2.75 | to 2.50 | at 2.50 | to 2.25 | at 2.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7x2 | 14 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 5x3 | 15 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 8x2 | 16 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 4x4 | 16 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 9x2 | 18 | completely | 1082 | 1082 | 1082 | 1082 | 1082 | 1082 | 1082 | 1082 | 70.1 |
| 6x3 | 18 | completely | 1077 | 1077 | 1077 | 1077 | 1077 | 1077 | 1077 | 1077 | 130.8 |

## pyratite, 1 machine

| box | tiles | searched | to 1.00 | at 1.00 | to 0.75 | at 0.75 | to 0.50 | at 0.50 | to 0.25 | at 0.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x2 | 6 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 4x2 | 8 | completely | 89 | 89 | 89 | 89 | 89 | 89 | 89 | 89 | 2.7 |

## pyratite, 2 machines

| box | tiles | searched | to 2.00 | at 2.00 | to 1.75 | at 1.75 | to 1.50 | at 1.50 | to 1.25 | at 1.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x3 | 9 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 5x2 | 10 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 6x2 | 12 | completely | none | none | none | none | none | none | none | none | 4.4 |
| 4x3 | 12 | completely | 169 | 169 | 169 | 169 | 169 | 169 | 169 | 169 | 6.8 |

## pyratite, 3 machines

| box | tiles | searched | to 3.00 | at 3.00 | to 2.75 | at 2.75 | to 2.50 | at 2.50 | to 2.25 | at 2.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7x2 | 14 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 5x3 | 15 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 8x2 | 16 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 4x4 | 16 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 9x2 | 18 | in part | 354 | 354 | 354 | 354 | ≤ 354 | ≤ 354 | ≤ 354 | ≤ 354 | 903.1 |
| 6x3 | 18 | in part | ≤ 298 | ≤ 298 | ≤ 298 | ≤ 298 | ≤ 298 | ≤ 297 | ≤ 298 | ≤ 297 | 969.9 |

## silicon, 1 machine

| box | tiles | searched | to 1.00 | at 1.00 | to 0.75 | at 0.75 | to 0.50 | at 0.50 | to 0.25 | at 0.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x2 | 6 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 4x2 | 8 | completely | 66 | 66 | 66 | 66 | 66 | 66 | 66 | 66 | 0.7 |

## silicon, 2 machines

| box | tiles | searched | to 2.00 | at 2.00 | to 1.75 | at 1.75 | to 1.50 | at 1.50 | to 1.25 | at 1.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x3 | 9 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 5x2 | 10 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 6x2 | 12 | completely | 127 | 127 | 127 | 127 | 127 | 127 | 127 | 127 | 2.8 |
| 4x3 | 12 | completely | 128 | 128 | 128 | 128 | 128 | 128 | 128 | 126 | 4.7 |

## silicon, 3 machines

| box | tiles | searched | to 3.00 | at 3.00 | to 2.75 | at 2.75 | to 2.50 | at 2.50 | to 2.25 | at 2.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7x2 | 14 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 5x3 | 15 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 8x2 | 16 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 4x4 | 16 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 9x2 | 18 | completely | 241 | 241 | 241 | 241 | 241 | 241 | 241 | 241 | 88.9 |
| 6x3 | 18 | completely | 185 | 185 | 185 | 185 | 185 | 185 | 185 | 185 | 68.7 |

## surge, 1 machine

| box | tiles | searched | to 1.00 | at 1.00 | to 0.75 | at 0.75 | to 0.50 | at 0.50 | to 0.25 | at 0.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 4x3 | 12 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 5x3 | 15 | completely | 243 | 243 | 243 | 243 | 243 | 243 | 243 | 243 | 15.3 |

## surge, 2 machines

| box | tiles | searched | to 2.00 | at 2.00 | to 1.75 | at 1.75 | to 1.50 | at 1.50 | to 1.25 | at 1.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 5x4 | 20 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 7x3 | 21 | completely | none |  |  |  |  |  |  |  | 0.0 |
| 8x3 | 24 | in part | ≤ 532 | ≤ 532 | ≤ 532 | ≤ 532 | ≤ 530 | ≤ 530 | ≤ 530 | ≤ 530 | 963.0 |
| 6x4 | 24 | in part | ≤ 488 | ≤ 486 | ≤ 488 | ≤ 488 | ≤ 488 | ≤ 486 | ≤ 488 | ≤ 488 | 961.1 |
