PAUSED - search-mid11 (k = 11 to 15), branch claude/bend-search-mid11, folder explore/search-mid11

NO PRINT IS ACCEPTED YET, for any k or rate. Nothing here is proved, and no drift run was completed on a candidate, none ran in the
real game. The best candidates (all UNFINISHED; "sampled" = random neighbor orders and counter starts in sim2, Float timing):

| k | rate w (silicon/s) | smallest candidate | area | cost | status |
| --- | --- | --- | ---: | ---: | --- |
| 11 | 16.5 | prints/k11-13x5-near.json | 65 | 1060 | FAILS: 1 of 60 orders at exact coal, sand x1.05, by belt |
| 11 | 15.1 | prints/k11-12x5-partial-near.json | 60 | 990 | DOES NOT RUN: paused in most sampled runs; one phase end takes coal and sand |
| 12 | 18.0 | prints/k12-14x5-near.json | 70 | 1114 | sampled only, passed; no drift |
| 13, 14, 15 | any | none | - | - | open |

k = 12, 14x5 (5.83 tiles a smelter, below the 6k = 72 to beat): no pause in ticks 60,000 to 78,000 in 60 orders at each of 14
supplies, direct and by belt, in both build orders of the supplies. Supplies (coal x, sand x; 99 = all the block carries): 1/1,
99/99, 1.02/1.02, 1.1/1.1, 1/99, 99/1, 1.05/1.05, 1.01/1.01, 1.2/1.2, 1.5/1.5, 3/1.8, 1/1.05, 1.05/1, 1.02/1.5. The search's own check,
which starts looking after 200 s instead of 1000 s, still saw pauses in a few of 240 runs, probably from filling up.
Not run for it: drift, --supply 1.01 to 1.1 for coal or sand alone except 1.05, rates below 18/s, the real game.
An early try at a drift on k = 11 (2.6e17 orders, 40 runs of 20 million ticks, exact supply) still had pauses in the second half in 15
runs: the first smelter slips come at tick 2.8 million, far beyond what sampling sees. The k = 12 print may do the same.
Lower rates: my `range` command gives wrong answers (it calls 14x5 bad at 18/s, where the direct test passes). Its output is thrown
away, so no range of w is known for any print.

## Boxes tried: annealing only, so none is excluded (every box is OPEN; logs in results/logs, list in results/searches.txt)
"Short" is the best score: smelters' worth of silicon missing; "near" ran but paused in some orders.
| k | box = area | rate | time | best |
| --- | --- | ---: | ---: | --- |
| 11 | 11x6 = 66 | 16.5 | 12 min | near |
| 11 | 13x5 = 65 | 16.5 | 26 min | near, see above |
| 11 | 16x4 = 64 | 16.5 | 4 min | about 1 short |
| 11 | 9x7 = 63 | 16.5 | 4 min | ran at two orders, paused in most |
| 11 | 12x5 = 60 | 16.5 / 15.1 | 11 / 7 min | 0.6 short / near, fails most orders |
| 12 | 14x5 = 70 | 18.0 | 23 min | near, then the print above (from two 7x5 side by side) |
| 13 | 15x5 = 75 | 19.5 | 7 min | 0.8 short |
| 14 | 16x5 = 80 | 21.0 | 17 min | 0.05 short, not checked further |
| 15 | 17x5 = 85 | 22.5 | under 7 min | 1 short, stopped |
Searches before the last seven had a bug (nearly working plans were rejected unseen), so their "none" says even less.

## Assumptions and changes
- P10: coal in one inlet, sand 30/s in one and 2w - 30 in the other; more supply goes to the second. Other splits: NOT tested.
- explore/search-mid11/sim2 is a copy of explore/sim2: two supplies may stand behind each other on one port, `prime` part-fills smelters
  for the search's short runs, `drift` also counts silicon. Its tests passed before the last two changes, not run since.
- The search leaves out plastanium, distributor, mass driver.

## RULE QUESTIONS
1. Does the build order of the outside supplies count, like neighbor order in P12? When coal and sand share one phase end (R2), the order in
   which the supplies outside were placed decides who gets a free place: 11x6 for k = 11 ran in one order and jammed in the other. I
   demand both orders. In no box did it change the smallest area.
2. May both sand inlets be one block fed by two links (R2)? I allow it; no candidate above uses it.

## Running when paused, and next step
Nothing is running; the last run (the join for k = 12) had just ended. Queued: the same join for k = 13 (8x5 + 7x5), 14 (8x5 + 8x5, 9x5 + 7x5),
15 (9x5 + 8x5), and 12x5 at 15.1/s. In explore/search-mid11: `cargo build --release`, then
`./target/release/mid11 grow 480 1 1 seeds/k7-8x5.json seeds/k6-7x5.json` (and so on), `polish 600 5 1 20 prints/k12-14x5-near.json`,
`accept prints/k12-14x5-near.json 20000 10000000000 results/k12.txt` (drift at every supply; written but never run), and mend `range` first.
