INTERIM (rules P1-P12, ports on the print's own blocks) — branch claude/bend-pattern2, code in explore/pattern

Best prints so far (text in explore/pattern/found, JSON with four supplies in explore/pattern/json):
k=1 4x2=8, k=2 6x2=12 or 4x3=12, k=3 9x2=18, k=4 6x4=24.
Each ran at full speed in the REAL game (v160.9, 600 s, second half) with exact, coal-flooded,
sand-flooded and both-flooded supply (results/real.txt), and in explore/sim2 for an hour under
5 supplies x 40 neighbour orders; my own simulator adds 200 runs with random stale unloader
counters. That is evidence for P12, not proof.
8 and 12 are the counting floor 4k+4, so they are least. k=3: 16 not reached in millions of trials
over all 7 packings (8x2, 4x4); 17 can't hold it. k=4: 20 fails for 5x4 (no packing connects) and
was not reached for 10x2 (one packing). "Not reached" is a heuristic search, not a proof.
Searches for k >= 5 and for tiling modules are running.
