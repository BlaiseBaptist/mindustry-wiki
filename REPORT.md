INTERIM - search-mid16 (k = 16 to 20), branch claude/bend-search-mid16, folder explore/search-mid16

No print accepted yet. Closest: 17 smelters in 11x9 = 99 and 16 in 12x8 = 96 run nearly or fully at a few orders but still
pause or leak in many; 10x9 and 10x10 stop at 15 of 16. The search is running (annealing with sim2 as judge, code grown from explore/search-mid11).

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
