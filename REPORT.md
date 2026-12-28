INTERIM - branch claude/bend-window2 (work in explore/window/)

Setup: bend 2.0.41 and lean 4.34.0, sha256 matched. Game source v160.9 (commit 160c049), taken by git clone
before the curl note came; kept outside the repo. `bend model/Runs.bend --verdict` printed: ALL PROOFS CHECK

## Lower limit for large k, whole Distribution set (P9-P12)
A linear program over contacts, item rates, inlet counts and power; exact certificates, checked by the small
independent explore/window/bound/check.py (format and the reason for every row: bound/BOUND.md):
  area >= 4.6722 k - 1.28   no assumption about how items are mixed         (bound.cert)
  area >= 4.7410 k - 0.07   if every storing block carries one item type    (lanes.cert)
The arithmetic is proved by the checker. That working prints satisfy the rows is argued from the game source,
not proved in Bend. (An earlier push said 4.7633: it forgot that a junction can carry items both ways.)

## Prints (upper side), in explore/window/prints/
Found by explore/window/dense (annealing with explore/sim2 as judge); one coal and one sand inlet:
  k=9: 13x4 = 52 (5.78 a smelter)   k=5: 7x4 = 28 (equals the known best)
k=9 evidence: sim2, Float timing, 1000 random neighbor/counter orders x 5 supplies (exact, coal x3, sand x1.8,
both, x1.5) fed directly and 100 x 5 through real belts, 1500 s, no pause after the first 1000 s; real game, 1200 s
(second half measured), 4 supplies x 2 tile orders, all full speed. A sample of the orders: evidence, not proof.
The k=5 print had 1000 orders x 5 supplies x 2 feeds, 300 s, no pause after 100 s.
WITHDRAWN, do not use:
  k=8: 9x5 = 45 (pushed in 9669339 as good). With coal x3 and sand x1.8, 20 of 1500 random orders stay short for
  ever (11.857 of 12 silicon/s, the same after 4000 s and 6000 s). The 100 orders tried before had missed it.
  k=9: the first 9x6 = 54 (fails most orders). Searches for a robust k=8 and for larger k are running.
Slip: commit 0490ccf added build output (dense/target2, 2 MB). It is untracked now but stays in the history.

## Old block set (smelters, plain/titanium belts, nodes; any number of inlets): density floor 6.75
Exhaustively computed (two automata), not Bend-proved: a box of short side w with k smelters has
  w=2: 4A >= 27k (with laser range)   w=3: 4A >= 27k - 4   w=4: 28A >= 208k - 144
  w=5: 12A >= 88k - 148 (range)       w=6: 4A >= 28k - 24  w>=7: A >= 7k - 28 (edge count)
A 3-wide layout has exactly this density (4 smelters per 9 columns). It runs in my own simulator for chosen
rates, but in the real game the two designs I tried JAMMED (3 of 4 smelters ran), so 6.75 is a floor, not a
confirmed print. It needs many inlets, so P10 excludes it anyway.
