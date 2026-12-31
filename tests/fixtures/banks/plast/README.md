# Prints for plastanium compressors

Titanium by belt, oil by conduit, plastanium out. Serpulo, v160.9. Each compressor makes 1 plastanium a second.
"Calculator": what the site makes today for the same rate (explore/baseline), width x height x copies x 1.2^(copies - 1).

| compressors | print | tiles | cost | calculator: score | calculator: cost | smaller one possible? |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | k1-2x4 | 8 | 346 | 9 (3x3) | 348 | none found, all boxes searched |
| 2 | k2-4x3 | 12 | 694 | 15 (5x3) | 729 | none found, all boxes searched |
| 3 | k3-5x4 | 20 | 1054 | 36 (5x3, 2 copies) | 1458 | none found, all boxes searched |
| 5 | k5-6x5 | 30 | 1788 | 48 | 2011 | none found, all boxes searched from 25 tiles on |

Tests: explore/plast/test.sh (uneven supply, neighbour orders, building orders, lumps with pauses, both timings) and
explore/plast/game.sh (54 cases of 7200 ticks each in the real game: exact, too much and lumpy supply). All passed.
Search: explore/plast/finder, the program of claude/bend2-finder (a7fe78f0) with a net of pipes added (from claude/bend2-fluids
cd4d5367): `scan.sh`, rows in explore/plast/results.
