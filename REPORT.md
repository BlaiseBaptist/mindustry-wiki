PAUSED, not finished - search-lim10, branch claude/bend-search-lim10 (work in explore/search-lim10/): limits for k = 10

The question: can any print of a box serve ANY rate above 13.5 silicon/s (what 9 smelters make) for ever? The print may hold any number of
smelters, each at any speed. "Excluded" means no, for every such rate. Earlier versions asked for 15/s at full speed; everything was redone.

# Proved (kernel): nothing.

Paused on 28 Dec 2026. Was running: 9x6 with ten smelters under A and B. Next step: go on with it from tiling 1576 ("To go on" below).

# Results for k = 10
"Certified": computed, and checked by the separate check.py. "Computed": the search ran to the end, no certificate written. "Unfinished": it didn't.
| tiles | boxes | result | assumptions | status |
| --- | --- | --- | --- | --- |
| 42 to 50 | 21x2, 7x6, 22x2, 11x4, 23x2, 24x2, 12x4, 8x6, 25x2, 10x5 | EXCLUDED | none of A, B | certified |
| 52 | 26x2 | EXCLUDED | none of A, B | certified |
| 52 | 13x4 | OPEN: relaxed solution in 15 of 1910 tilings with ten smelters; none with 11 or 12. R at most 15 | none of A, B | computed |
| 52 | 13x4 | EXCLUDED | A and B (A alone leaves one tiling, 1862) | computed |
| 54 | 9x6 | OPEN: ten smelters: 1573 of the first 1576 tilings (of 4545) refuted, 3 given up (1570, 1571, 1573). 11 or more excluded, so R at most 15 | A and B | unfinished |
Not searched, unfinished: 27x2 (54), 11x5 (55), 14x4, 28x2, 8x7 (56), 29x2 (58), and all from 60 up.
Fewer than 42 tiles can't hold ten smelters, a port and a node. All other sizes below 60 hold at most nine smelters.
So a request above 13.5/s needs at least 52 tiles, with A and B 54. Best known print: 10x6 = 60 (tests/fixtures/banks/tricks, not mine).
R (largest rate): nothing above 13.5 in the excluded boxes. 15 in the open ones is only what ten smelters make at full speed; in 13x4 the relaxation
still has solutions at 15/s. I have no sharper limit and no print.

# Assumptions
- A: one item per store. If a layout works, its flows can be arranged so that each block that holds items carries one item. Not a theorem.
- B: a router, distributor, end, unloader or plastanium tile with an outlet carries no coal or sand (the same as search-thin's). Not a theorem.
- Always: long-run average flows, capacities from the v160.9 source (README.md has the reason for each row), one inlet per item (R4). Mass
  drivers are left out: two take 18 tiles, so with ten smelters they need 60. Trusted by hand: the rows.
- Certificates: for every row above marked "none", except 13x4, check.py (separate, whole numbers) passed: results/above-13.5/certificates.txt.

# Other k (computed, no certificates), above (k-1) x 1.5/s, without A and B, all numbers of smelters
- Excluded: k=4: 9x2, 10x2, 5x4. k=5: 11x2, 12x2, 6x4, 13x2. k=6: 14x2, 7x4, 15x2, 6x5, 16x2. k=8: 19x2, 20x2, 10x4, 8x5, 21x2.
  This agrees with bend-sat2 (9428f18) by another method, and covers spare smelters that never work, which it doesn't.
- Relaxed solutions, so open here: k=4 11x2 (4 of 19 tilings; sat2 measured rate 0, so mine is weaker), k=6 8x4 (9 of 54; bend-small has a print),
  k=8 7x6 (14 of 219, 2 given up). Unfinished: k=8 11x4 with eight smelters (stopped near tiling 673, 115 with solutions). k=3, 17x2 for k=6 and 22x2 for k=8 weren't run.
- search-thin (07f3c89) agrees. Mine goes further at height 4 for k = 10: 12x4 is excluded, and without B.

# Only tested or sampled
- 46 known working prints for k = 1 to 10 satisfy all rows, A and B. Of 3414 listed prints for k = 2 and 3 (sat2's program) none that
  the rows, A or B refuse runs in sim2 at 1.51, 1.6, 2.5 or 3.1/s (7 supplies, 4 orders). Capacities measured in sim2 never exceed mine.
- F1, F2, F3: none assumed, nothing to redo. sat/small's old copy was only a cross-check of my rows; repeated with 9428f18.

# Failed
- No print found; prints/ is not there. Fill-ins of relaxed solutions for 13x4 leaked sand (up to 11.3/s; one gave 0 in another order). My annealer
  (`climb`) finds k = 2 and 3 but not the known 8x4 for k = 6 (96 % at best), so its failures mean nothing.

# To go on
- In explore/search-lim10 (`cargo build --release`): `PURE=1 LEAK=1 MOST=3000 target/release/lim10 box 10 9 6 4 100 1576 4545 10`; PURE=1 is A, LEAK=1 is B.
  Results so far: results/above-13.5/both-10-9x6-10.txt. Then 27x2, 11x5, 14x4, 28x2, 8x7, 29x2 with 10, 11, ... smelters (last argument).
- The 15 tilings of 13x4: lines "found" in results/above-13.5/plain-10-13x4-10.txt. results/full-speed/ is the old question (15/s).

# RULE QUESTIONS
- May two supplies, or a supply and an outlet, use the same outer side of a tile? model/Blocks.bend (c997560) lets nothing on the site overlap, so I
  say no. If yes (FACES=0): 40 instead of 15 tilings of 13x4 stay open; the boxes excluded without A and B stay excluded.
