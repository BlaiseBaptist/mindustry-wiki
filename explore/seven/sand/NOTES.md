# The sand of two(): the second quantity exists. Computed and tested, not proved in Bend.

`sh run.sh` runs every check (about 3 minutes). Rate 10.5/s, one tick = one visit of every block, a craft = 40 steps, an item = 20.
y_x = 20 items - steps done (- 1 before the visit). lag = steps that are owed. T = all y + 20 (L + Q). pi = sand before P and in P. U', V' = visits of rest left.

## The form (inv.py)
Always: count `lag <= T + pi`; the main lines; what holds for b and e when Q is nearly empty (sb) and when Q is full (BF).
- Main lines: 40 lag <= constant + weights of c, f, g - clocks of U and V, for F, C, G, FG, S3 (all three), UP, VP (two and a quarter of the third).
- A line for every source: lag - y_x + clock <= 1601 for a, d (U) and b, e (V). It is never the only empty one, since its unloader fills it.
And one of two modes:
- open: `lag <= T + z1(phase)`, or pi < 60.
- full: the line W (with P); the stock line N2: 2(b + e + 20(L + Q)) + a + d + c + f + g + 4V' >= 1650 - zN(phase), a tick costs 13, a gift to L brings 40;
  the source table AD (phase, class -> least a, d, a + d; 5006 rows); the source table BE (576 rows, 10 directions, with H = a+d+c+f+g - 900).
What the main lines need from the sources, at their unloader's turn only: a and d hold 7 items each and 15 together; one of b, e holds 8, and the other 7
(or 5, if a+d+c+f+g > 900). With less than that the constants creep up until F passes z0 - 20.

## What was checked
- check.py (Z3): all 136 cases of visit and mode keep every line, given the two source tables. The constants have room: SHIFT 50 to 120 all work.
- sources_ad.cpp, sources_be.cpp: the two tables are closed under every visit in any order. This is exhaustive over their states, not a sample.
- runs.cpp: the whole invariant after every single visit: 2.3e9 states of runs from empty (they never reach the full mode), and 1.7 million runs from random
  states inside the full mode, 5.4e8 states in it, with hostile choices. No failure.

## What failed, and why (don't repeat)
- One main line with weights 111: a tie in items can hide 39 steps. The lines for one, two, three smelters must lie 20, 71 and 125 apart.
- Main lines without a line for the sources: then z0 must be 1687 or more and nothing fits. The source lines let every constant drop by 45 to 120.
- One straight line for a and d (3(a+d) + 2v + ...): a gift at 9 items lies mostly above any cut, so the line loses what P gave.
- A table for a and d by phase alone: only 95 each. With "full or not" as class: 114, 6 items. More directions, a mark for who was served last, or the levels
  of c and f don't help. What helps: the class of items (8 or less, 9, 10) for each, and whether the crafts are 30 steps or more apart.
- Letting the main lines live with a source of 6 items: they miss by 4 to 10 steps with every set of weights tried (least.py, least4.py).
- "No state that can lead to 6 items" as an extra condition holds too (12221 states), but it isn't a few boxes.
- Starting `full` with P below 3 items, or pi at 40: a and d fall to 6 items. L may wait in the open mode while P holds less than 3.
- b and e without a stock line: 4 to 6 items. The line must count far stock too, else it can't be kept while L and Q are full.
