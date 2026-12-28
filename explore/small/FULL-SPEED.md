# Exclusions that ask for full speed

A request needs j smelters of a copy as soon as it is above 1.5 (j - 1) silicon/s. "No print of this box makes j x 1.5/s" says
nothing about requests from there up to 1.5 j. Read from the reports and programs on 28 Dec. "Redo": at the law's rate.

| result, and where | needed | boxes, full speed only | state now |
| --- | --- | --- | --- |
| claude/bend-sat2 explore/sat/small `runs` (every smelter at full speed), results/new/floor-boxes.txt | 4 | 11x2 | redone, stands (none works at any rate) |
| the same | 6 | 8x4, 17x2 | 8x4 FALSE for 7.5 to 7.95/s; 17x2 see REPORT.md |
| the same | 7 | 9x4, 6x6, 19x2 | redone here, stands (3 placement orders) |
| the same | 8 | 7x6 (42), 22x2, 11x4 (44) | redo |
| claude/bend-search-second, cuts at k x 1.5/s | 6 | every box of 26 to 34; the cuts use the full rate | 8x4 FALSE as above; up to 31 proved in Bend up to `touches`; 16x2 stands by our static filter |
| the same | 7 | every box of 30 to 39 | up to 35 proved up to `touches`; 36 and 38 redone here |
| claude/bend-search-lim9 results/small-boxes.txt | 9 | 11x4 (44), 23x2 (46), 24x2 (48), and 12x4, 8x6 with ten smelters: filter with 13.5/s in total | redo from 12/s up |
| the same, rows "out" by touch (results/touch.txt) | 9 | 38 to 43, 45, 47: fewer than nine can be fed | rate free, stands |
| the same, nine and more smelters for j = 8 | 8 | up to 41 | rate free where fewer than eight can be fed (all but 40 = 10x4, 8x5 with eight) |
| claude/bend-search-lim10, average flows at 15/s | 10 | 42 to 52 (54 with its assumption) | redo from 13.5/s up |
| claude/bend-search-cheap (cheaper prints of 12, 18, 24 tiles) | 2, 3, 4 | cost, not area | redo: a cheaper print may serve the lower part of the range |
| best prints of claude/bend-tricks, pattern2, window2, search-mid11, mid16, plane, strip | all | upper limits only: they aimed at full speed | nothing false; smaller prints for part of a range were never looked for |

Not affected, no rate in them: SharedSize.bend and FloorTight.bend (counting and `touches`); explore/shared lonely.py and
blocks (threshold 1.5 (k - 1) already); claude/bend-sat2's STATIC rows (rerun for the lowest rate); claude/bend-search-thin (reach only,
`k` rounded up; it also excludes 19x2 for seven).
So for 3, 4 and 5 smelters needed the limits 18, 24 and 28 rest on no rate: 18 and 28 on `touches` alone, 24 also on the candidates of
11x2, each of which stops for good or lets coal or sand out.

A second warning: the filter `small` of claude/bend-sat2 (9428f18) and of t3/bend-laws-snapshot still has one rule that is not monotone
(`ends` in the leak rule) and so drops candidates: 849 of 799,419 in 8x4. All its STATIC rows (1 to 8 smelters needed) were rerun without
that fault: still no candidate, also with one more smelter that may idle. The SIM rows for 8 smelters must be redone with `search/`.
