# Prints for plastanium compressors

Titanium by belt, oil by conduit, plastanium out. Serpulo, v160.9. Each compressor makes 1 plastanium a second.
"Calculator": what the site makes today for the same rate (explore/baseline), width x height x copies x 1.2^(copies - 1).

| compressors | print | tiles | cost | keeps up | calculator: score | calculator: cost | smaller one possible? |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | k1-2x4 | 8 | 346 | proved | 9 (3x3) | 348 | no, proved |
| 2 | k2-4x3 | 12 | 694 | proved | 15 (5x3) | 729 | no, proved |
| 3 | k3-5x4 | 20 | 1054 | tested | 36 (5x3, 2 copies) | 1458 | none found; proved: 16 tiles at least |
| 4 | k4-5x5 | 25 | 1397 | tested | 36 (5x3, 2 copies) | 1458 | none found; proved: 20 tiles at least |
| 5 | k5-6x5 | 30 | 1788 | tested | 48 | 2011 | none found from 25 tiles on; proved: 26 tiles at least |
| 6 | k6-6x6 | 36 | 2216 | tested | 60 | 2479 | none found from 30 tiles on; proved: 30 tiles at least |

(For 2 the last kernel runs are still open.)

"Proved": checked by the Bend kernel, for any arrivals that keep the guarantee, every neighbour order and both timings
(model/PlastFirst.bend, PlastSecond.bend); that nothing smaller works, with large power nodes and all pipes counted
(PlastSize.bend); together PlastBest.bend (up to 1 a second) and PlastTop.bend (over 1, up to 2 a second).
The costs are the least the search found, not proved.

Tests: explore/plast/test.sh (uneven supply, neighbour orders, building orders, lumps with pauses, both timings) and
explore/plast/game.sh (54 cases of 7200 ticks each in the real game: exact, too much and lumpy supply; k4 and k6 54 cases of 3600). All passed.
Of the 1152 neighbour orders of k4-5x5, 768 repeat at full speed for ever under the nominal timing; in the other 384 no repeat
was found, but no compressor paused in 1,000,000 ticks either. k6-6x6: 600 random orders of 1990656, 312 repeat at full speed,
288 show no repeat and no pause in 200,000 ticks.
Search: explore/plast/finder, the program of claude/bend2-finder (a7fe78f0) with a net of pipes added (from claude/bend2-fluids
cd4d5367): `scan.sh`, rows in explore/plast/results.
