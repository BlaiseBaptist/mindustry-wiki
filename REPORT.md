INTERIM - search-mid16 (k = 16 to 20), branch claude/bend-search-mid16, folder explore/search-mid16

No print accepted yet. Scores of the search (0 = no pause in 40 test cases, 0.5 and more = smelters missing), full speed:
k=16 12x8 0.10, 13x7 0.16; k=17 11x9 0.16; k=19 20x6 0.06 (repair of k19-20x6). Searches for lower rates (above 1.5(k-1)) have begun.

## k19-20x6 (from claude/bend-window2)
- It was tested there with sand 28.5 + 28.5; P10 wants 30 + 27. At 30 + 27 and exact supply 132 of 160 random orders pause.
- No single choice decides it: smelters at both far ends run short by under 1.5 % (results/k19-20x6-why.txt).
- A lower request doesn't cure it (sampled): at 27.01 silicon/s, everything exact, 14 of 14 orders lose about 40 silicon in 4 million
  ticks and go on losing. When a store is full for a moment an item is refused, and with coal and sand both exact it is never made up.

## What spreads one full coal inlet (measured in sim2, results/capacities.txt; 24 random orders each)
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
