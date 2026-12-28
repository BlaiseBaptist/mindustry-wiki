FINISHED - branch claude/bend-window2, work in explore/window/. No Bend code or signatures added.

Setup: bend 2.0.41 and lean 4.34.0, sha256 matched. At the start `bend model/Runs.bend --verdict` printed
ALL PROOFS CHECK (not rerun since; I changed nothing in model/). Game source v160.9 (160c049), taken by git clone
before the curl note came; kept outside the repo.

## 1. Lower limit for every k, whole Distribution set (P9-P12)
Linear program over contacts, item rates, inlets and power. Independent exact checker: bound/check.py; format and
the reason for each row: bound/BOUND.md. Output of the checker:
  bound.cert  OK: area >= 4.6722 k - 1.28   no assumption on mixing
  lanes.cert  OK: area >= 4.7410 k - 0.07   IF every storing block but smelters carries one item type (unproved)
Proved by the checker: that the rows imply the bound. Argued from the game source, NOT proved: that every working
print satisfies the rows. For big requests a theorem can use 4.6722 once those rows are proved in Bend.
(An earlier push said 4.7633. That was wrong: it forgot that a junction can carry items both ways.)

## 2. Prints that passed (explore/window/prints/)
- k5-7x4 = 28 tiles. Exhaustively computed with 'sim2 drift' (claude/bend-blocks, 35f7f5e), 10^10 ticks: all 18432
  orders end in an exact repeat without pauses, at supply 1, 1.2, 1.5, coal x3, sand x1.8, --via direct and belt.
- k9-13x4 = 52 tiles. drift over all 3.0*10^14 orders, none left open, same settings, but only 10^6 ticks (3*10^6 at
  coal x3 with sand x1.8): last pause at tick 26400, no repeat shown, so not "for ever". direct and belt gave equal
  numbers, as both inlets are phase conveyors. Real game: full speed in 8 runs of 1200 s. claude/bend-tricks has
  k=9 in 10x5 = 50, which is smaller.

## 3. Withdrawn
- My k8 9x5 = 45 (commit 9669339): with coal x3 and sand x1.8 about 1 % of the orders lose 0.14 silicon/s for ever.
  Cause: the coal inlet serves smelter (3,3) before (5,2) in every failing order, together with an unlucky ranking in
  unloader (2,3) or (4,2). If the best list's 9x5 is this file, replace it by the one on claude/bend-tricks, which had
  no pause at that supply in 3000 drift runs of 3*10^6 ticks (1.3 of its 3.1*10^12 orders left open).
- My first k9 9x6 = 54: most orders pause. A later 9x6 passes some supplies only; 13x4 replaces it.

## 4. Upper side for large k: best found only, NOT settled
P10 makes about 20 smelters share one coal inlet. Best candidates (explore/window/candidates/), neither passes P12:
- k19-20x6, 6.32 a smelter. sim2, random orders, pauses after the first 1000 s: 0 of 400 orders with both items 5 %
  or more in surplus (x1.05, x1.5, coal x3 + sand x1.8), 6 of 400 at coal x3 with exact sand, 84 of 400 with exact
  coal. Real game: full speed in 4 surplus runs, 1 item short in 600 s at exact supply. drift did not finish.
  It can't be repeated in one print under P10: k=38 needs coal inlets of 30/s and 27/s, not 2 x 28.5/s.
- k20-20x7, 7.0 a smelter: 75 of 100 orders pause, 3 of 4 real-game runs fall short.
- 20 smelters in 20x6 (6.0) reached 97.9 % of full speed with a small leak.
So I have no confirmed pattern for large k. The gap is 4.67 (lower) to more than 6 (upper).

## 5. Old block set (belts and nodes, any number of inlets): density floor 6.75
Exhaustively computed by two automata, not Bend-proved: w=2: 4A >= 27k; w=3: 4A >= 27k - 4; w=4: 28A >= 208k - 144;
w=5: 12A >= 88k - 148; w=6: 4A >= 28k - 24; w>=7: A >= 7k - 28 (edge count); w=2 and 5 use laser range.
A 3-wide layout has this density, but both designs I tried jammed in the real game, so 6.75 is a floor, not a print.

## Gaps
Rows of the program not proved in Bend; one item per store unproved; k=9 not shown for ever; no large-k pattern.
Slip: commit 0490ccf added 2 MB of build output (dense/target2). Untracked now, still in the history.
