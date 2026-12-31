# Prints for separators and disassemblers

Serpulo, v160.9. Slag comes in by a conduit (and scrap by belt for the disassembler); a power node of its own is in each print.
Two kinds, because the machines draw at random what they make (explore/random/LAW.md):

- **sorted**: an outlet gives only the wanted item, or never gives it. That is what the calculator makes today. The files have one
  goal in the sorters; the same print with another item there serves another goal.
- **mixed**: an outlet gives whatever comes. Good for a core, or for sorting further on. Smaller.

Score: width x height x copies x 1.2^(copies - 1). "Calculator" is what the site makes today (explore/baseline).

| machines | crafts/s | sorted print | score | cost | mixed print | score | cost | calculator: print | score | cost |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| separator 1 | 12/7 | 4x2 | **8** | 68 | 4x2 | **8** | 65 | 4x3 | 12 | 118 |
| separator 2 | 24/7 | 4x3 | **12** | 132 | 6x2 | **12** | 125 | 6x4 | 24 | 254 |
| separator 3 | 36/7 | 10x2 (or 7x3: 21, cost 190) | 20 | 215 | 6x3 | 18 | 182 | 10x3 | 30 | 312 |
| separator 4 | 48/7 | 4x3, 2 copies | 28.8 | 264 | 6x4 | 24 | 243 | 11x4 | 44 | 415 |
| separator 5 | 60/7 | 10x2, 2 copies | 48 | 430 | 6x5 | 30 | 301 | 13x4 | 52 | 572 |
| separator 6 | 72/7 | 10x2, 2 copies | 48 | 430 | 7x5 | 35 | 362 | 16x4 | 64 | 630 |
| disassembler 1 | 4 | 5x3 | 15 | 384 | 4x3 | **12** | 383 | 7x4 | 28 | 412 |
| disassembler 2 | 8 | 6x4 | 24 | 768 | 6x4 | 24 | 764 | 7x4, 2 copies | 67.2 | 824 |
| disassembler 3 | 12 | 6x4, 2 copies | 57.6 | 1536 | 4x3, 3 copies | 51.84 | 1149 | 7x4, 3 copies | 120.96 | 1236 |
| disassembler 4 | 16 | 6x4, 2 copies | 57.6 | 1536 | 6x4, 2 copies | 57.6 | 1528 | 7x4, 4 copies | 193.5 | 1648 |

So ours are smaller for every number of machines. Bold: no print of any size scores lower. Proved in Bend (REPORT.md has the exact laws and what is
still running or open):

- size: a print with separators has 8 tiles or more, one with two separators or more has 12 or more, one with disassemblers 12 or more
  (model/RandSize.bend, model/RandTwoSize.bend). A request that takes two separators can't be served for a lower score than 12 (model/RandBestTwo.bend);
- that the print keeps up, for every sequence of draws: the 4x2 for one separator, and the mixed 6x2 for two. The others are tested only.

One inlet of scrap is as much as these prints have, and it carries 11/s: enough for two disassemblers (8/s), not for three (12/s). A 9x4 for
three passed the simulator only because it fed 12/s into one sorter, so it isn't here; with two inlets none of its variants kept up.

## What was searched

`explore/random/search` goes through all fillings of a box up to a cost ("cap"), with small nodes only; the best print of a box
is the cheapest that passed the tests.

- Complete, nothing there: separator 2 sorted 6x2; separator 3 sorted 4x4, 8x2, 6x3, 9x2; separator 3 mixed 4x4, 8x2; separator 4 sorted 8x3, 11x2,
  12x2, 13x2, 14x2, 6x4; disassembler 1 sorted 4x3; disassembler 2 mixed 7x3.
- Up to a cost only, or stopped for time: separator 3 sorted 5x4 (60 beyond the machines); separator 4 sorted 5x5, 7x4, 9x3; separator 5 sorted
  10x3, 9x4; separator 6 sorted 10x4, 9x5, 7x6; separator 6 mixed 9x4, 6x6; disassembler 2 sorted 8x3. A smaller print may be there.
- Not searched: three or more disassemblers with two inlets of scrap.
- disassembler 2 in 8x3: designs were found, but each has a machine that stands still at times.

## Tests

- Simulator (`explore/random/check`): every print, sorted ones with each of the four goals; 12 orders of tiles and neighbours, both timings,
  nine kinds of luck (the game's own numbers, always the same item, runs of one item, all machines alike or each its own), and for scrap an even
  belt, a flood and lumps of up to 600 ticks. 20,000 ticks each. No machine stood still after the start, no outlet gave what it isn't for, and at
  most 1 item waited in a machine.
- The real game (`explore/random/check/src/bin/game.rs`, `explore/sim2/game`): 288 runs of 6,000 ticks and 78 of 12,000 with the game's own draws, uneven
  scrap, several neighbour orders, counters and clocks. The game was in the same state as the simulator after every tick.
