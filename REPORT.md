PAUSED, unfinished: the 32-tile prints at 8.0 silicon a second (branch claude/bend-eight)
The goal is not reached: KeepUp is not proved for either print. Runs show that it is false at exactly 8.0 in Float for the cheaper one.

Based on a53d849, with claude/bend-keep fc38b71 and claude/bend-more 5e2f5d4 merged. Law, Blocks, Table and KeepUp are unchanged.

## Proved in Bend: model/SixRuns.bend (--verdict: ALL PROOFS CHECK), no open arguments
- low() is k6-8x4-eight, cost 497; top() is k6-8x4-eight-top, cost 548. So low is the cheaper one.
- low_good() -> X.Good(6n, low()), top_good() -> X.Good(6n, top()): 32 tiles, cost, format, six powered smelters, legal rates, ports.
  Good says nothing about keeping up.

## Computed only (explore/eight/sim, Rust), not proved
The machine equals the compiled B.step in the whole state: 36,000 ticks a print with random cases, and 80,000 on the cases below.
1. No failure at 8.0 in runs of this length. About 3,000 runs a print of 100,000 to 1,000,000 ticks, Float included, exact and larger supply,
   random orders; at most 2,375 smelter-ticks behind, nearly all of it from the start.
2. Neither print has spare time. Asked for 9.0 with 11 coal and 30 sand, both make 8.00000 a second in every order tried (Nominal
   and Float, 732 and 671 runs). Smelters A and B, fed through the silicon sorter, do one craft in 60 ticks: 11 unloader turns.
3. In Float 11 turns take a little more than 60 ticks (1 part in 125,829,120). So low falls behind for ever at exactly 8.0:

   | low, Float, the real unloader | most behind after each eighth of 400,000,000 ticks |
   | --- | --- |
   | 8 coal, 16 sand | 2542 2698 2822 3448 3778 4083 4730 5044 |
   | 11 coal, 30 sand | 1246 1449 1674 1918 2534 3158 3978 4167 |

   Orders and counters: lines 1 and 2 of explore/eight/sim/cases.txt. 400,000,000 ticks are 77 days, so shorter runs miss it.
4. top is NOT settled. It has failing orders when the drift is made about 111 and 1,101 times faster (slow=10, slow=100): lines 3 and 4
   of cases.txt, with supplies above the use, from 843 to 895 and from 833 to 880 in 60,000,000 ticks at slow=10. 2 of 145
   orders at slow=100 with larger supply, none of 36 with full and none of 152 with exact supply. One more run at slow=100 got
   to 4001 behind and was not looked into. A run at the real speed was stopped before it ended.
5. A little below 8.0 no failure was seen: 7.99 and 7.999 a second, Float, larger supply, 20 to 26 runs of 2,000,000 ticks each.
   At 8.3 both fall behind at once.

What it means: a proof at a largest rate just under 8.0 (KeepUp.copies_run takes any top) may still be possible. At exactly 8.0
it is false for low, by these runs, and doubtful for top.

## Unfinished, and where to go on
- top at the real unloader time: `eight PLANTS again 1600000000 < cases.txt` in explore/eight/sim (about 15 minutes or more).
- The largest rate that both timings keep, then an invariant for it: not begun. Goes in model/SixRuns.bend and explore/eight/.
- That KeepUp is false for low at 8.0 is computed, not proved.
- tests/model/sixruns.bend is not written.

## Bend files on this branch
- Verdict seen here, ALL PROOFS CHECK: model/SixRuns.bend, model/FourUp.bend, explore/eight/sim/drive.bend, explore/three/sim/drive.bend.
- Does not check: explore/two/head.bend, merged as it was.
- The other files that came with the two merges were not checked again here: Arrive, Behind, Craft, Drift, KeepUp, Luck, Moves,
  Order, Oven, Quad, RowRuns, SevenRuns, Stock, ThreeRuns and TwoRuns in model/, fourup, keepup, rowruns, sevenruns and tworuns in
  tests/model/, explore/two/show.bend, explore/more/sim/drive.bend, explore/seven/sim/drive.bend. The snapshot's own files neither.
