INTERIM (rules P1-P12, ports on the print's own blocks) — branch claude/bend-pattern2, code in explore/pattern

Best prints so far (text: explore/pattern/found; JSON for four supplies: explore/pattern/json):
k: 1 4x2=8 | 2 6x2=12, 4x3=12 | 3 9x2=18 | 4 6x4=24 | 5 7x4=28 (given) | 6 7x5=35 (given)
   7 8x5=40 (given) | 10 10x6=60, one coal and one sand inlet, all ports on the north and south side
All pass explore/sim2 under random neighbour orders and counters at exact, coal x3, sand x1.8, +50% and
flooded supply without pauses that come back; all ran at full speed in the real game, 600 s
(results/real.txt). k=7 had not been in the game before. Evidence for P12, not proof.
WITHDRAWN: the 9x6 for k=9 and the earlier 10x6 (pauses keep coming back in a few percent of the
orders), kept in explore/pattern/rejected.
THE REPEATING UNIT: the 10x6 is a brick lattice of 2x2 smelters and 2x1 service pairs with period 4,
exactly 6 tiles a smelter. A copy flipped top to bottom continues it without a seam, so strips
k x 6 grow at 6k tiles. Being searched now: 20x6 with ONE coal and two sand inlets (score 0.990).
