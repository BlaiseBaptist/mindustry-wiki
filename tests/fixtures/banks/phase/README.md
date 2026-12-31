# Phase fabric in the phase weaver: the best print for 1 to 6 weavers

Serpulo only. One copy each, score = tiles. A weaver makes 0.5 phase fabric a second from 5 sand and 2 thorium a second.
One inlet for each item, every inlet and outlet is a distribution block of the print, and every print has its own power node.

| weavers | rate | print | tiles | cost | fewest tiles? | keeps up? | calculator today | ours smaller by |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 0.5 | k1-4x2 | 8 | 338 | proved (WeaverSize.eight) | proved for any arrivals (WeaverAny) | 4x2: 8, cost 338 | 0 |
| 2 | 1 | k2-6x2 | 12 | 667 | proved (FloorPhase, claude/bend2-floor) | tested | two 4x2: 19.2, cost 676 | 7.2 |
| 2 | 1 | k2-4x3-proved | 12 | 674 | proved (FloorPhase) | see REPORT.md | two 4x2: 19.2, cost 676 | 7.2 |
| 3 | 1.5 | k3-6x3 | 18 | 1077 | limit 16 proved; 16 and 17 tiles searched, none | tested | three 4x2: 34.56, cost 1014 | 16.56 |
| 4 | 2 | k4-6x4 | 24 | 1357 | limit 20 proved; 20 to 22 tiles searched, none | tested | four 4x2: 55.3, cost 1352 | 31.3 |
| 5 | 2.5 | k5-7x4 | 28 | 1792 | limit 26 proved; 26 and 27 tiles searched, none | tested | 7x8: 56, cost 2457 | 28 |
| 6 | 3 | k6-7x5 | 35 | 2362 | limit 30 proved; see below | tested | 10x7: 70, cost 2823 | 35 |

- "searched" is a complete computer search of the boxes (explore/finder of claude/bend2-finder a7fe78f0; for 4, 5 and 6 weavers run here,
  tables in explore/phase/results/), not a proof. Small power nodes only in the searches; the proved limits allow large ones too.
- Three weavers: 18 tiles are proved least only if the open argument `Together` of FloorDeep (claude/bend2-floor 16ff6b50) holds. Both 18-tile
  prints of the search need an unloader that draws items out of one weaver for the others. A 6x3 without it (cost 998) needs two inlets for
  sand, which rule P10 doesn't allow here, so it isn't in the table.
- Costs 338 and 667 are the least of their boxes in that search (small node). k2: a 4x3 costs 668. The costs of k4, k5 and k6 are only the best found.
- k4, k5 and k6 are the metaglass prints of claude/bend2-metaglass 58a1dcb8 with weavers for kilns and thorium for lead (explore/phase/adapt.py).
- Six weavers use 30 sand a second, all that one phase conveyor brings. More weavers need a second inlet for sand or a second copy.

What was tested (explore/phase/test.sh; output in explore/phase/results/):
- 600 s at full rate; lumps with long pauses, all inlets together and each by itself; every order of the neighbours, or random ones when there
  are too many; tiles built as placed, reversed and in random orders;
- a search for a supply that puts the print behind (`adversary`), both timings, three building orders: none found;
- the real game (vendor/server-release.jar 160.9), 21 cases of 6000 ticks a print, every block compared after every tick: no difference.

`"to": null` marks a phase conveyor without a link. A file made of the print must store "linked to nowhere" for it, or the game links
it to a neighbour when it is pasted. Tiles with `"outside": true` are the belts the tests put around the print, not part of it.
