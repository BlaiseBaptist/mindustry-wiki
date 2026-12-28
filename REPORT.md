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
  k=8: 9x5 = 45 (5.63 a smelter; best before: 48)   k=5: 7x4 = 28 (equals the known best)
k=8 evidence: sim2 Nominal, full speed for ever in 100 random neighbor/counter orders x 5 supplies (exact, coal x3,
sand x1.8, both, x1.5); Float timing, 40 orders x 5 supplies x 2 feeds, 6000 s, no pause after the first 1000 s;
real game, 1200 s, 4 supplies x 2 tile orders, all full speed. Not all 1.7e13 orders were tried: evidence, not proof.
k=9: my 9x6 = 54 fails most neighbor orders and is withdrawn. Searches for k=9 and for larger k are running.

## Old block set (smelters, plain/titanium belts, nodes; any number of inlets): density floor 6.75
Exhaustively computed (two automata), not Bend-proved: a box of short side w with k smelters has
  w=2: 4A >= 27k (with laser range)   w=3: 4A >= 27k - 4   w=4: 28A >= 208k - 144
  w=5: 12A >= 88k - 148 (range)       w=6: 4A >= 28k - 24  w>=7: A >= 7k - 28 (edge count)
A 3-wide layout has exactly this density (4 smelters per 9 columns). It runs in my own simulator for chosen
rates, but in the real game the two designs I tried JAMMED (3 of 4 smelters ran), so 6.75 is a floor, not a
confirmed print. It needs many inlets, so P10 excludes it anyway.
