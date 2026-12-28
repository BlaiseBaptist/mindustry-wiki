PAUSED, not final (branch claude/bend-search-cheap; all work is in explore/search-cheap)

# Least total cost at the least area, at the full rate of k x 1.5 silicon/s
| k | area | cheapest that passed | was | cheaper totals |
| --- | --- | --- | --- | --- |
| 2 | 12 | 127 | 127 | none works |
| 3 | 18 | **185** | 192 | none works |
| 4 | 24 | **277** | 335 | none works |
| 5 | 28 | **440** | 442 | none works up to 380; 381 to 439 open (in 7x4: 391 to 439) |
| 7 | 40 | 667 (the known print) | 667 | OPEN: no total excluded; candidates below |

"None works" is an exhaustive computation under the assumptions below, not a formal proof. It holds for the full rate only.

Status: PROVED: nothing. COMPUTER-CHECKED: the exclusions for k = 2, 3, 4 (all cheaper totals) and k = 5 (up to 380), and the prints 127, 185, 277, 440. UNFINISHED: k = 5 above that, all of k = 7.
Stopped while running: k = 5, 7x4 up to 395 (575 of 892 inlet choices begun), and the search near the k = 7 print. Next step: test candidates/, then rerun those two.

## Proved
Nothing in Bend. That a smelter more than k is too dear is arithmetic: 3 x 55 + 8 = 173 > 127, 4 x 55 + 8 = 228 > 185, 5 x 55 + 8 + 32 = 315 > 277.

## Exhaustively computed (rate: exactly 1.5k/s; all lower rates above 1.5(k-1) are OPEN)
Every tiling by smelters, inlet side, block, setting, link and outlet choice. `results/finished-searches.txt` lists the runs.
- k = 2, 6x2 and 4x3, up to 126: no print works. Three ways agree: with the static filter; every fill simulated without any
  filter (6x2 1,162,736 fills, 4x3 296,384 fills); the lazy search without filter.
- k = 3, 6x3 and 9x2, up to 184: none, in each of 201 placement orders. Without the filter: not finished.
- k = 4, 6x4, 8x3 and 12x2, up to 276: none, in each of 31 placement orders. Without the filter: not run.
- k = 5: 7x4 up to 390 and 14x2 up to 380: none, in ONE placement order each.
  With a sixth smelter (k = 5's rate asked, one may idle or be dark): nothing up to 442 passes the static filter, both boxes.
- k = 7: 8x5 and 10x4 not finished at any useful cost; 20x2 finished up to 455 (nothing). No limit follows for 40 tiles. An eighth smelter was not searched (it costs at least 480).
- Ties, up to symmetry: k = 2 two; k = 3 forty at 185; k = 4 eight at 277 (`results/*-ties.jsonl`).

Assumptions: sim2's game rules, Float timing and feeds; one coal and one sand inlet; plain inlets up to 4/s, titanium and bridge 11/s, phase
30/s; titanium outside at outlets from k = 3; no mass drivers; "keeps pausing" = over 10% of a smelter's time lost in ticks 5,000 to
10,000 or over 1% in the second half of 50,000; blocks that a cheaper one replaces without a difference are left out (README.md).

## Which filter, and F1 to F3
The filter came from explore/sat/small on claude/bend-sat2 WITH the repair for plastanium emptied by an unloader (b4e267e), not from the
snapshot's older copy, so that bug doesn't apply; its later changes (9428f18) count shared inlet tiles, which this search always did, and sharpen refusals.
Check (`cheap sound`): of the known good prints for k = 2 to 10 no version with open tiles is refused, except by the "dearer than its equal" rule. So 127, 185 and 277 stand at the full rate.
- F1 (an unloader takes only from smelters): not assumed. F2 (an inlet up to 11/s is never a bridge end): not assumed. F3 (above 11/s a phase END): not assumed, linked ones are tried.
Nothing had to be redone for them, and nothing rests on port_search.py.

## Prints (explore/search-cheap)
"44 of 44" = original `sim2 drift --ticks 10000000000 --limit 20000`, ALL orders and counters, direct and by belt: exact; coal alone, sand alone and
both at 1.01 to 1.2 (alone also 1.5, sand 1.8); each and both at the inlet's full supply (`settings.sh`). Rate served: exactly 1.5k/s; lower rates not tested.
| file | area | cost | rate | drift | real game |
| --- | --- | --- | --- | --- | --- |
| prints/k2-6x2-cost127-1, -2.json | 12 | 127 | 3/s | 44 of 44 each | a 127 print passed (reported by the starting thread; which twin: not known here) |
| prints/k3-6x3-cost185-1.json | 18 | 185 | 4.5/s | 44 of 44 | passed (reported by the starting thread) |
| prints/k4-6x4-cost277-1.json | 24 | 277 | 6/s | 44 of 44 | passed (reported by the starting thread) |
| prints/k5-7x4-cost440-1.json | 28 | 440 | 7.5/s | 44 of 44 | NOT tested, so not "accepted" |
The other ties: k = 3 passed this search's own drift check with at most 2,000 runs for the orders; k = 4 only the first order for 50,000 ticks.

## Only tested in part
k = 7: UNFINISHED. candidates/ holds 4 prints (costs 618, 664) from the stopped run near the 667 print. Its log was lost, so whether
they passed or were left open is unknown. Treat them as untested; next: `./settings.sh SIM2 candidates/*.json`.

## Failed
- failed/k7-8x5-cost612-some-orders-pause.json: an interim report gave 612 for k = 7. Wrong: at the exact supply it keeps pausing in 2,654,208 of about 31.9 million orders.
- k = 2, 4x3, cost 126: jams at the exact supply after 30.7 million ticks, and at 1.02.

## RULE QUESTIONS
Outlets with plain conveyors outside from k = 3, and plain inlets above 4/s: only the strict reading (titanium, no) was searched; no numbers for the other.

## Unfinished, and how to go on (in explore/search-cheap, after `cargo build --release`)
- k = 5, 7x4: `STAGES=3 cheap lazy 5 7 4 395`, then 400 and so on; 14x2: `STAGES=3 cheap lazy 5 14 2 439`.
- k = 7: `NEAR=<print> FREE=3 STAGES=5 cheap lazy 7 8 5 666 out.jsonl`; from below `STAGES=3 cheap lazy 7 8 5 440`.
- Without filter: `BRUTE=1 LOOSE=1 ALL=1 STAGES=3 cheap lazy 3 6 3 184`. Lower rates: a rate per print is not built in (rates are NEED x 1.5).
