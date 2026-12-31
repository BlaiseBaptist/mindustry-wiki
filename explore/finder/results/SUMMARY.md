# Boxes searched

Made by tools/summary.py from the tables; README.md says what a row leaves out. Computed, not proved.
**none**: searched completely, no print at any load above K - 1. A cost: the cheapest print that passed everything tried; **≤** where the
search was cut or parts stayed open, so that a cheaper one may exist. A load: what it is for, in machines' worth. "to" is for every load up to it, "at" for
that one alone. **"hardy" is the one to build:** for every load, and lumps with long pauses don't stop it for good either.
Seconds are for all searches of the box, on 4 cores.

## graphite, 1 machine

| box | tiles | searched | hardy 1.00 | to 1.00 | at 1.00 | to 0.75 | at 0.75 | to 0.50 | at 0.50 | to 0.25 | at 0.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x2 | 6 | completely | 107 | 107 | 107 | 107 | 107 | 107 | 107 | 107 | 107 | 0.5 |

## graphite, 2 machines

| box | tiles | searched | hardy 2.00 | to 2.00 | at 2.00 | to 1.75 | at 1.75 | to 1.50 | at 1.50 | to 1.25 | at 1.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x3 | 9 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 5x2 | 10 | completely | 215 | 215 | 215 | 215 | 215 | 215 | 215 | 215 | 215 | 2.0 |

## graphite, 3 machines

| box | tiles | searched | hardy 3.00 | to 3.00 | at 3.00 | to 2.75 | at 2.75 | to 2.50 | at 2.50 | to 2.25 | at 2.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7x2 | 14 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 5x3 | 15 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 8x2 | 16 | completely | 379 | 379 | 379 | 379 | 379 | 379 | 379 | 379 | 379 | 5.3 |
| 4x4 | 16 | completely | 381 | 381 | 381 | 381 | 381 | 381 | 381 | 381 | 381 | 4.2 |

## graphite, 4 machines

| box | tiles | searched | hardy 4.00 | to 4.00 | at 4.00 | to 3.75 | at 3.75 | to 3.50 | at 3.50 | to 3.25 | at 3.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 9x2 | 18 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 6x3 | 18 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 10x2 | 20 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 5x4 | 20 | completely | 431 | 431 | 431 | 431 | 431 | 431 | 431 | 431 | 431 | 4.9 |

## graphite, 5 machines

| box | tiles | searched | hardy 5.00 | to 5.00 | at 5.00 | to 4.75 | at 4.75 | to 4.50 | at 4.50 | to 4.25 | at 4.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7x3 | 21 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 11x2 | 22 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 12x2 | 24 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 8x3 | 24 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 6x4 | 24 | completely | 594 | 594 | 594 | 594 | 594 | 594 | 594 | 594 | 594 | 4.5 |

## graphite, 6 machines

| box | tiles | searched | hardy 6.00 | to 6.00 | at 6.00 | to 5.75 | at 5.75 | to 5.50 | at 5.50 | to 5.25 | at 5.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 5x5 | 25 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 13x2 | 26 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 9x3 | 27 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 14x2 | 28 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 7x4 | 28 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 15x2 | 30 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 10x3 | 30 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 6x5 | 30 | completely | 650 | 650 | 650 | 650 | 650 | 648 | 648 | 648 | 648 | 46.8 |

## metaglass, 1 machine

| box | tiles | searched | hardy 1.00 | to 1.00 | at 1.00 | to 0.75 | at 0.75 | to 0.50 | at 0.50 | to 0.25 | at 0.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x2 | 6 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 4x2 | 8 | completely | 131 | 131 | 131 | 131 | 131 | 131 | 131 | 131 | 131 | 1.5 |

## metaglass, 2 machines

| box | tiles | searched | hardy 2.00 | to 2.00 | at 2.00 | to 1.75 | at 1.75 | to 1.50 | at 1.50 | to 1.25 | at 1.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x3 | 9 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 5x2 | 10 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 6x2 | 12 | completely | 257 | 257 | 257 | 257 | 257 | 257 | 257 | 257 | 257 | 3.0 |
| 4x3 | 12 | completely | 258 | 258 | 256 | 258 | 256 | 258 | 258 | 258 | 258 | 12.3 |

## metaglass, 3 machines

| box | tiles | searched | hardy 3.00 | to 3.00 | at 3.00 | to 2.75 | at 2.75 | to 2.50 | at 2.50 | to 2.25 | at 2.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7x2 | 14 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 5x3 | 15 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 8x2 | 16 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 4x4 | 16 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 9x2 | 18 | completely | 436 | 436 | 436 | 436 | 436 | 436 | 436 | 436 | 436 | 135.7 |
| 6x3 | 18 | completely | 380 | 380 | 380 | 380 | 380 | 380 | 380 | 380 | 380 | 106.4 |

## phase, 1 machine

| box | tiles | searched | hardy 1.00 | to 1.00 | at 1.00 | to 0.75 | at 0.75 | to 0.50 | at 0.50 | to 0.25 | at 0.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x2 | 6 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 4x2 | 8 | completely | 338 | 338 | 338 | 336 | 336 | 336 | 336 | 336 | 336 | 5.0 |

## phase, 2 machines

| box | tiles | searched | hardy 2.00 | to 2.00 | at 2.00 | to 1.75 | at 1.75 | to 1.50 | at 1.50 | to 1.25 | at 1.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x3 | 9 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 5x2 | 10 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 6x2 | 12 | completely | 667 | 667 | 667 | 667 | 667 | 667 | 667 | 667 | 667 | 4.9 |
| 4x3 | 12 | completely | 668 | 668 | 666 | 668 | 666 | 668 | 668 | 668 | 668 | 10.5 |

## phase, 3 machines

| box | tiles | searched | hardy 3.00 | to 3.00 | at 3.00 | to 2.75 | at 2.75 | to 2.50 | at 2.50 | to 2.25 | at 2.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7x2 | 14 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 5x3 | 15 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 8x2 | 16 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 4x4 | 16 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 9x2 | 18 | completely | 1082 | 1082 | 1082 | 1082 | 1082 | 1082 | 1082 | 1082 | 1082 | 116.2 |
| 6x3 | 18 | completely | 1077 | 1077 | 1077 | 1077 | 1077 | 1077 | 1077 | 1077 | 1077 | 225.9 |

## pyratite, 1 machine

| box | tiles | searched | hardy 1.00 | to 1.00 | at 1.00 | to 0.75 | at 0.75 | to 0.50 | at 0.50 | to 0.25 | at 0.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x2 | 6 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 4x2 | 8 | completely | 89 | 89 | 89 | 89 | 89 | 89 | 89 | 89 | 89 | 6.2 |

## pyratite, 2 machines

| box | tiles | searched | hardy 2.00 | to 2.00 | at 2.00 | to 1.75 | at 1.75 | to 1.50 | at 1.50 | to 1.25 | at 1.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x3 | 9 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 5x2 | 10 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 6x2 | 12 | completely | none | none | none | none | none | none | none | none | none | 11.1 |
| 4x3 | 12 | completely | 169 | 169 | 169 | 169 | 169 | 169 | 169 | 169 | 169 | 12.1 |

## pyratite, 3 machines

| box | tiles | searched | hardy 3.00 | to 3.00 | at 3.00 | to 2.75 | at 2.75 | to 2.50 | at 2.50 | to 2.25 | at 2.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7x2 | 14 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 5x3 | 15 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 8x2 | 16 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 4x4 | 16 | completely | none |  |  |  |  |  |  |  |  | 0.1 |
| 9x2 | 18 | completely | 354 | 354 |  | 354 |  | 354 |  | 354 |  | 756.0 |
| 6x3 | 18 | completely | 298 | 298 |  | 298 |  | 298 |  | 298 |  | 1673.4 |

## silicon, 1 machine

| box | tiles | searched | hardy 1.00 | to 1.00 | at 1.00 | to 0.75 | at 0.75 | to 0.50 | at 0.50 | to 0.25 | at 0.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x2 | 6 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 4x2 | 8 | completely | 66 | 66 | 66 | 66 | 66 | 66 | 66 | 66 | 66 | 1.4 |

## silicon, 2 machines

| box | tiles | searched | hardy 2.00 | to 2.00 | at 2.00 | to 1.75 | at 1.75 | to 1.50 | at 1.50 | to 1.25 | at 1.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3x3 | 9 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 5x2 | 10 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 6x2 | 12 | completely | 127 | 127 | 127 | 127 | 127 | 127 | 127 | 127 | 127 | 5.0 |
| 4x3 | 12 | completely | 128 | 128 | 128 | 128 | 128 | 128 | 128 | 128 | 126 | 8.9 |

## silicon, 3 machines

| box | tiles | searched | hardy 3.00 | to 3.00 | at 3.00 | to 2.75 | at 2.75 | to 2.50 | at 2.50 | to 2.25 | at 2.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 7x2 | 14 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 5x3 | 15 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 8x2 | 16 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 4x4 | 16 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 9x2 | 18 | completely | 241 | 241 | 241 | 241 | 241 | 241 | 241 | 241 | 241 | 168.0 |
| 6x3 | 18 | completely | 185 | 185 | 185 | 185 | 185 | 185 | 185 | 185 | 185 | 108.9 |

## surge, 1 machine

| box | tiles | searched | hardy 1.00 | to 1.00 | at 1.00 | to 0.75 | at 0.75 | to 0.50 | at 0.50 | to 0.25 | at 0.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 4x3 | 12 | completely | none |  |  |  |  |  |  |  |  | 0.1 |
| 5x3 | 15 | completely | 243 | 243 | 243 | 243 | 243 | 243 | 243 | 243 | 243 | 29.9 |

## surge, 2 machines

| box | tiles | searched | hardy 2.00 | to 2.00 | at 2.00 | to 1.75 | at 1.75 | to 1.50 | at 1.50 | to 1.25 | at 1.25 | seconds |
| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 5x4 | 20 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 7x3 | 21 | completely | none |  |  |  |  |  |  |  |  | 0.0 |
| 8x3 | 24 | completely | 532 | 532 |  | 532 |  | 530 |  | 530 |  | 1751.1 |
| 6x4 | 24 | in part | 488 | ≤ 488 |  | ≤ 488 |  | ≤ 488 |  | ≤ 488 |  | 5934.6 |
