# Metaglass in the kiln: the best print for 1 to 6 kilns

One copy each, score = tiles. Lead and sand come from outside, one inlet each. Rates in metaglass a second.

| kilns | rate | print | tiles | cost | best score? | keeps up? | calculator today | ours smaller by |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 2 | k1-4x2 | 8 | 131 | proved (KilnBest.one_kiln) | proved (KilnAny.kiln_any) | 4x2, score 8, cost 131 | 0 |
| 2 | 4 | k2-2x6 | 12 | 257 | proved (KilnPairBest.two_kilns) | proved (KilnPairAny.pair_any) | two 4x2, 19.2, 262 | 7.2 |
| 3 | 6 | k3-6x3 | 18 | 380 | proved but for one open argument (KilnTrioBest.three_kilns); 8x2, 4x4 searched, none | tested; k3-6x3-fast (382) proved (KilnTrioAny.trio_any) | three 4x2, 34.56, 393 | 16.56 |
| 4 | 8 | k4-6x4 | 24 | 508 | limit 20 proved; 10x2, 5x4, 11x2 searched, none | tested; k4-6x4-fast (512) proved (KilnFourAny.four_any) | 8x5, 40, 1228 | 16 |
| 5 | 10 | k5-7x4 | 28 | 767 | limit 26 proved; 13x2 searched, none | tested | 8x5, 40, 1228 | 12 |
| 6 | 12 | k6-7x5 | 35 | 1132 | limit 30 proved; 15x2, 6x5, 16x2, 8x4 searched, none; 11x3, 17x2 not | tested | 8x5, 40, 1316 | 5 |

- The limits (8, 12, 16, 20, 26, 30 tiles) are FloorMetaglass.metaglass_size from claude/bend2-floor 16ff6b50; small and large power nodes
  are allowed. Every print has a power node of its own.
- k3-6x3-fast and k4-6x4-fast are the same layouts with titanium outlet belts: 2 and 4 dearer, and the proof is about them.
- "searched" is a computer search (explore/metaglass/exbox.sh, results/), not a proof.
- k6-7x5 is the silicon print explore/six/k6-7x5.json of claude/bend2-six with kilns, and lead for coal. The searches here found no other
  for six: the 6x6 of results/six leaks raw items in every order tried, and makes 11 a second at best.
- For ten kilns the silicon print 10x6 (cost 1644) works with kilns too: 60 tiles instead of the calculator's 14x5, 70. Tested for uneven supply only.

What was tested, for every print (explore/metaglass/test.sh, lumps.sh, irregular.sh; output in explore/metaglass/results/):
- every order of the neighbours, or thousands of random ones, both timings; supply of 1, 1.01, 1.5 times what is needed, twice the lead, twice the sand;
- uneven arrivals, and lumps with long pauses, all inlets and each by itself, with the tiles built as placed, reversed and in random orders;
- a search for a supply that puts the print behind for good (`adversary`, 600 beams): none found. For k1, k2, k3, k3-fast and both k4 `split` shows exactly that there is none;
- the real game (vendor/server-release.jar), block by block on every tick: no difference to the simulator.

`"nowhere": true` marks a phase conveyor without a link. A file made of the print must store "linked to nowhere" for it, or the
game links it to a neighbour when it is pasted.
In k6-7x5 the simulator reports "leak": the phase conveyor that the test puts outside for the sand stands beside the sink of the outlet at (2, 4).
It is linked, so it gives that sink nothing, and the rate is the full 12.
