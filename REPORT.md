PAUSED (branch claude/bend-search-lim9, work in explore/search-lim9/): limits and a print for k = 8 and 9, by the rate asked for

Marks: PROVED (Bend), COMPUTED (a Rust program went through everything, assumptions at the end), TESTED (samples), UNFINISHED.
Nothing here is PROVED. No print here is "accepted".

# Result
- TESTED: **a k = 8 print in 7x6 = 42 tiles for 10.5 to 11 silicon/s** (45 was known). COMPUTED: above 11/s no print of this box works.
- COMPUTED: k = 8, every rate above 10.5/s: nothing in 41 tiles or less, nor in 21x2 (42), 22x2 (44). UNFINISHED: 11x4 with eight smelters (44).
- COMPUTED: k = 9, every rate above 12/s: nothing in 47 tiles or less, nor in 24x2 (48). UNFINISHED: 12x4, 8x6 (48), 7x7 (49), nine smelters.

# The print: prints/k8-7x6-6.json and k8-7x6-1.json, 42 tiles, cost 769 each (survivors 4, 9, ... cost 715)
      F F G G u H H    A to H smelters, N node, P unlinked phase conveyor: sand inlet from east
      F F G G N H H    o overflow gate: coal inlet from east (so 11/s at most)
      i D D U E E o    U unloader, no item set; in row 3 from below the one between D and E takes sand
      U D D U E E P    u unloader(silicon), outlet north; s sorter(silicon), outlet south
      A A B B U C C    i inverted sorter(silicon), outlet west
      A A B B s C C    Number 1 is the same with i and the U above or below it swapped.
- Found by the search as 40 survivors, all one tiling (results/above/k8-7x6-survivors.txt). Eight smelters, all powered by the print's own node.
- TESTED in sim2 (Float), 60 minutes, 16 random neighbour orders, counters and placement orders for each supply, coal from w and sand from
  2w up to 11 and 30/s, each apart: 960 runs for each print, over w = 10.51, 10.6, 10.75, 10.9 and 11. Nothing leaks. The backlog against w x t
  grew by more than 5 items in 10 runs of number 6 (by 21 at most) and 5 of number 1, none at w = 11. Not looked into: one-time
  slips or a slow loss (results/above/k8-7x6-rates.txt). Fed directly only. NOT done: all orders, drift, by belt, real game.

# Limits (rates: every rate above (k - 1) x 1.5)
A smelter gets coal and sand only from a tile it touches that is neither smelter nor the node; k are needed (small/touch.py, results/touch.txt).
| area | k = 9, above 12/s | k = 8, above 10.5/s |
| --- | --- | --- |
| up to 39 | COMPUTED, touch alone (38: at most 6) | COMPUTED, touch alone (at most 6) |
| 40 | touch alone: 20x2, 10x4 at most 8, 8x5 at most 8 | 20x2 static; 10x4, 8x5 by simulation; with 9 smelters touch alone |
| 41 | no box | no box |
| 42 | touch alone | 21x2 static; 7x6 with 8: 40 survivors; with 9 static |
| 43, 45, 47 | touch alone or no box | 45, 47 not asked |
| 44 | 22x2 touch alone; 11x4 static | 22x2 static and simulation; 11x4 with 9 by simulation; **11x4 with 8 UNFINISHED** |
| 46 | 23x2 static | not asked |
| 48, 49 | 24x2 static; 12x4, 8x6 with 10 static, with 11 touch; **12x4, 8x6, 7x7 with 9 UNFINISHED** | not asked |
"Static": the filter leaves nothing, no timing used. Every number of smelters that fits is covered, an unpowered spare one too. Numbers: results/above/.
claude/bend-search-thin (07f3c89) agrees on 20x2, 21x2 (k = 8) and 24x2 (k = 9). Its assumption about outlets is not made here.

# A fault in the filter others use
`ends` in explore/sat/small/src/main.rs (also at 9428f18) forgets that an open tile may become a bridge linked to an end, so it can drop good
prints. Fixed here, all rows above run after that. Static exclusions of claude/bend-sat2 need a new run; 20x2, 10x4, 8x5, 21x2 I have redone.

# Checks (TESTED)
- The search finds k6-8x4-partial of claude/bend-small. The filter refuses none of 13,875 working prints among 7.5 million random ones.
- Search against every single print of the uncut filter on small boxes: none lost on 4x3, 6x2, 11x2, 9x4 and 1194 of 1588 port choices of 9x2.
  6x3 UNFINISHED: an older version reported four; one of them, looked at, fails in the present program.
- 10x5 of claude/bend-tricks at 13.5/s: drift finished 2 of 10 settings, all orders good (results/drift-k9-10x5.txt). UNFINISHED.

# F1 to F3, R1 to R4: none of F1, F2, F3 assumed. Both inlets may share a block, silicon may pass over an inlet block. No use of port_search.py.

# Assumptions
1. The node is a tile of the print (all that the touch rows use). 2. P10: one inlet an item, a phase conveyor above 11/s; block rules as in
explore/sat/README.md of claude/bend-sat2. 3. Simulated rows: out if it fails in ONE neighbour order and ONE placement order; some runs have no
exact repeat and are judged by 300,000 ticks or more (README.md). Mass drivers are left out by argument (README.md).

# RULE QUESTIONS
- May one placement order rule a print out? Taken as yes. If a print needs to work in only one, the simulated rows are open and the static stay.
- May the grid's node stand beside the print's node and use no link? Taken as yes. If no, fewer prints are left, and no limit falls.

# Stopped, next step
Running: the rate test of the 7x6 and the 6x3 comparison. Next: `sim2 drift` on k8-7x6-6 and why the backlog grows; then
`FEW=4 EVERY=1 ABOVE=1 lim 9 12 4 4 1e9 DIR`, the same for 9 8 6, 8 11 4, 9 7 7 (12x4 perhaps 3 to 10 core hours, 11x4 over 100, from small samples; 8x6 and 7x7 not measured).
