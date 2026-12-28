PAUSED - search-mid16 (k = 16 to 20), branch claude/bend-search-mid16, folder explore/search-mid16

**Proved: nothing. Searched to the end: nothing.** No box is excluded at any rate. No print is accepted.
Running when paused: k=16 18x5, k=20 13x9 (full speed), k=16 10x9 at 22.8/s, k=17 10x10 at 24.3/s. Next step: the full
settings for the two prints below ("Pick up").

## Prints (computer-checked by samples only, NOT accepted)
| k | File in prints/ | Area | Cost | Rate tested | Random tests |
| --- | --- | --- | --- | --- | --- |
| 16 | k16-12x8.json | 96 | 1969 | 24/s only | 0 of 120 fail |
| 19 | k19-20x6.json (repaired k19-20x6 of claude/bend-window2) | 120 | 2072 | 28.5/s only | 0 of 120 fail |

- The 120 tests (`mid16 test 120 200`): sim2, Float timing, random neighbor orders and counters, 90 direct and 30 by belt; every third at
  least rates, all full, sand full or coal full, the rest at random rates for each inlet. Half began empty with 240,000 ticks of
  warm-up, half with full smelters and 30,000. Passed = at most 5 silicon lost in the 200 s after it, no coal or sand out.
- **sim2 drift: FAILED its strict rule** at the first setting tried (exact, direct; results/accept/). In 12 runs of 3 million
  ticks each, all 12 still paused in the second half (at most 677 smelter-ticks a run for k=16, 147 for k=19). No other setting was run.
- Longer runs (results/follow.txt, direct). Exact, 40 million ticks, 2 orders each: silicon still falls behind slowly (k=16: 113 to 136
  and 97 to 115; k=19: 162 to 200 and 158 to 168). Coal refused: 0 for k=16; 24 and 0 for k=19, none in the last half.
  3 million ticks, 4 orders each: level with 2 % of the spare rate on all inlets or on coal alone, and with all full. With coal exact and sand
  full, one k=16 order went from 90 to 146.
- Argued, not proved: silicon missing = coal refused + coal in store, and stores are limited, so at exact coal the loss is bounded if
  refusals stop. That the refusals stop for ever is open.
- Not done: all orders; the named rates 1.01 to 1.5, coal x3, sand x1.8 and each item alone; the real game; any rate below full speed.
  So R and the steps of area by rate are open for every k.

## Boxes tried (all unfinished; annealing can miss prints)
Score of the best plan: 0.5 or more = 0.5 + smelters' worth missing; below = how much 40 fixed test cases fall short.
No plastanium, distributor or mass driver, one item type to an inlet. P10 split: one sand inlet at 30/s, the other the rest.
| k | Full speed (box: score, plans tried where known) |
| --- | --- |
| 16 | 13x7: 0, but 14 of 67 random tests fail (1.4 million); 18x5: 1.5 (2.0 million); 10x10: 1.5; 15x6: 2.0 (2.2 million); 10x9: 2.1, once 1.5 (2.5 million); 11x8: 2.1 (2.8 million) |
| 17 | 11x9: 0.22 (0.9 million); 10x10: 0.8 |
| 18 | 13x8: 0.9 (1.6 million); 17x6: 2.2 (2.1 million); 10x10: 2.5 |
| 19 | 17x7: 0, but 18 of 100 to 166 random tests fail (1.0 million); 14x8: 2.1 (1.8 million) |
| 20 | 20x6: 0.5 (1.1 million); 13x9: 2.1; 14x8: 3.0 |

Lower rates, barely tried: k=16 10x9 at 22.8/s 0.9; k=17 10x10 at 24.3/s 1.4; k=18 13x8 at 25.8/s 0.7; k=20 14x8 at 28.8/s 2.4.
Not tried: 11x10 and other boxes; the 20x6 with 97.9 % of claude/bend-window2; the range of rates of any final print.

## k19-20x6 as it came (computer-checked by samples)
- It had sand 28.5 + 28.5; P10 wants 30 + 27. There, at exact supply, 132 of 160 random orders pause. No single choice decides it:
  smelters at both ends run short, by 1.3 % or less (results/k19-20x6-why.txt).
- At 27.01/s, all exact, 14 of 14 orders went on losing silicon for 4 million ticks (about 20 to 110 each). A lower rate is not automatically easier.

## RULE QUESTIONS
- P10 "all but one full": I used 30 + the rest. With an even split k=16 would need 24 + 24, k=19 28.5 + 28.5. Final prints were not tried so.
- P8 at exact supply: is a loss that stays bounded but takes tens of millions of ticks to settle allowed? I took it as allowed.

## Pick up (in explore/search-mid16; build sim2 and this folder with cargo build --release)
- Settings of the prints: `target/release/mid16 accept 1000000000 3000000 12 prints/k16-12x8.json` (stops at the first failure);
  range of rates: `target/release/mid16 range 120 200 5 prints/k16-12x8.json`; long runs: `mid16 follow` (see src/main.rs).
- Searches: best plan of each box in candidates/ (13x7 and 17x7 are closest). To go on from one:
  `mkdir -p pool; (echo "cost 0"; cat candidates/k16-13x7.json; echo ====) > pool/k16-13x7.pool`, then `./rounds.sh list1 900 1 1`.

## What spreads one full coal inlet (computer-checked by samples in sim2, results/capacities.txt; 24 random orders each)
| Path | items/s |
| --- | --- |
| phase conveyor, 1 to 3 links in a row | 30.0 |
| phase end into three sinks, or into three phase conveyors that start beside it | 10.0 each, 30.0 in all |
| phase end into one router or one gate with three sinks behind it | 30.0 |
| phase end into a distributor with six sinks | 5.0 each, 30.0 in all |
| phase end into a junction | 13.3 |
| phase end into a titanium belt | 11.2 |
| bridge line, fed by a phase end or belts; two bridges beside one end | 11.1 each |
| plastanium line loaded by one phase end | 20.0 (by one titanium belt 9.8) |
| unloader out of a full smelter | 11.0 |

Chain of smelters, everything into the first: one plain unloader between neighbors runs 3 at full speed (of 4: 100, 89,
82, 73 %); two of them side by side, or one for coal and one for sand, run 4. One plain unloader amid three smelters runs all three.
