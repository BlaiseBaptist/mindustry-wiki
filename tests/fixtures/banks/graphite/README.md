# Prints for 1 to 6 graphite presses

Coal in, graphite out, no power. Serpulo, v160.9. Every print makes 2/3 graphite a second for each press.
"Calculator" is what the site makes today for the same rate (explore/baseline on t3/finish-bend-proof), scored as
width x height x copies x 1.2^(copies - 1).

| presses | graphite/s | print | tiles | cost | calculator: score | calculator: cost | is a smaller one possible? |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 2/3 | k1-3x2 | 6 | 107 | 6 (3x2) | 107 | no: proved (model/PressBest.bend, best_one) |
| 2 | 4/3 | k2-5x2 | 10 | 215 | 14.4 (3x2, 2 copies) | 214 | no: proved (model/PressBest2.bend, best_two) |
| 3 | 2 | k3-8x2 | 16 | 379 | 25.92 (3x2, 3 copies) | 321 | smaller boxes don't fit 3 presses that all touch another block |
| 4 | 8/3 | k4-5x4 | 20 | 431 | 28 (4x7) | 624 | the same |
| 5 | 10/3 | k5-6x4 | 24 | 594 | 36 (4x9) | 796 | the same |
| 6 | 4 | k6-5x6 | 30 | 650 | 40 (4x10) | 956 | the same |

So the calculator's print is as good for one press, and ours are smaller for 2 to 6. For 2 to 6 the last column is a
count of places by computer, not a proof.

## Cost

Searched through all fillings of the box (press-search): 3x2 107, 5x2 215, 8x2 379 and 4x4 for three presses (none up
to 64 besides the presses), 5x4 431, 6x4 594, 5x6 650. The finder
(claude/bend2-finder a7fe78f, explore/finder/results/SUMMARY.md), written apart from this search, went through these and
all other boxes up to the same size and gives the same six costs; 10x2, 12x2, 8x3, 15x2 and 10x3 hold no print at all.

## Tests

In explore/graphite/sim (a simulator that matches the game tick by tick) and in the real game's server:
- every order of the neighbours and start of the unloaders: 1, 4, 288, 2304, 144, 96 orders; all keep the full rate;
- lumpy supply, 15,000 runs each of: dry pauses then bursts (more than the law asks), and lumps within the law; 20,000
  runs with changing habits within the law. Building order as in the file, reversed and random, both timings, items
  handed over directly or from a belt. No print jams;
- steady supply from 1 to the most an inlet carries, and uneven supply: `press-search robust 36000 96`;
- the game: 468 cases of 14,400 ticks, lumpy supply included, equal to the simulator after every tick.

No print has a bridge or phase conveyor, so nothing can link by itself when it is pasted.

## Two prints that were dropped

Earlier versions of two of these jam for good, in the game too (explore/graphite/sim/cases):
- k3-8x2 with the coal belt pointing up into a sorter: when coal pauses, a press puts graphite on the empty belt and
  nothing takes it off. Found by session bend2-overdrive. It did not jam in 46,000 runs within the law.
- k5-6x4 with a router (cost 591): one press stops for good, also under supply the law allows (40 of 6000 runs).
Of all prints at cost 591 none survived; at 594 all 64 did. For three presses 96 of 128 at the same cost survived.
