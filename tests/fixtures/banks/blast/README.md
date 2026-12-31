# Best prints for blast compound

| mixers | print | tiles | cost | blast compound a second | smaller ones | calculator now (tiles, score, cost) |
| ---: | --- | ---: | ---: | ---: | --- | --- |
| 1 | k1-4x2 | 8 | 61 | 0.75 | none, computed | 4x2 (8, 8, 61) |
| 2 | k2-2x6 | 12 | 117 | 1.5 | none, computed | two 4x2 (16, 19.2, 122) |
| 3 | k3-6x3 | 18 | 170 | 2.25 | none, computed | three 4x2 (24, 34.56, 183) |
| 3 | k3-6x3-fast | 18 | 172 | 2.25 | none, computed | the same print with one titanium conveyor: the one of the proof |
| 4 | k4-6x4 | 24 | 257 | 3 | none in 10x2, 5x4, 7x3 and 11x2, computed | 6x7 (42, 42, 535) |
| 5 | k5-7x4 | 28 | 417 | 3.75 | not searched | 7x8 (56, 56, 939) |
| 6 | k6-7x5 | 35 | 712 | 4.5 | not searched | 12x5 (60, 60, 363) |

What is proved of these, and not only computed, is in REPORT.md.
"Computed": explore/finder of claude/bend2-finder searched every smaller box completely, and for 1 to 3 mixers no print of the same size costs less.
For 4 mixers its searches of 8x3 and 6x4 were cut after 10 minutes a row (cheapest so far 281 and 274), so a cheaper print of 24 tiles isn't ruled out.
k4-6x4, k5-7x4 and k6-7x5 are the 6x4, 7x4 and 7x5 of claude/bend2-metaglass with mixers for the kilns, spore pods for lead and pyratite for sand
(in k6-7x5 the other way round; both ways work).

Tested with `sh explore/blast/test.sh` (JAR set), all passed: steady supply for 1200 s, every order of the neighbours; lumps with pauses up to 4000 ticks, each
inlet by itself and several, with the tiles as placed, reversed and in 60 random orders; the search for a supply that breaks it, both timings,
three building orders; and 8 cases of 6000 ticks each in the real game, the same after every tick.

For k6-7x5 test.sh says "leak": the linked phase conveyor that the test puts outside for the supply stands beside the sink of an outlet. It gives
that sink nothing, and the rate is the full 4.5. All its other tests passed.
A 6x6 with six mixers was dropped: it makes 4.5 a second with steady supply, but stops for good when the spore pods pause now and then.

## With its own pyratite

Coal, lead, sand and spore pods come in, one item for each inlet; one pyratite mixer feeds one blast mixer.

| blast + pyratite mixers | print | tiles | cost | blast compound a second | smaller ones | calculator now |
| ---: | --- | ---: | ---: | ---: | --- | --- |
| 1 + 1 | chain1-4x3 | 12 | 142 | 0.75 | none, proved | chain-blast-compound: 6x12, 72 tiles, cost 1251, makes its own sand too |
| 1 + 1 | chain1-6x2 | 12 | 142 | 0.75 | none, proved | the same |

Computed by explore/blast/chain: every print of conveyors, sorters, inverted sorters, overflow and underflow gates, junctions and a power node in 5x2, 4x3 and 6x2
(no routers, no bridges). Both passed every test above. For 2 + 2 mixers a random search (explore/blast/chain/src/bin/anneal.rs, one seed,
90 s for each of 6x4, 8x3, 12x2, 5x5, 9x3, 7x4, 13x2 and 14x2) found nothing that lives through pauses. That says little; two copies of a 12-tile print score 28.8.
