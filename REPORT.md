INTERIM - branch claude/bend-search-lim10 (work in explore/search-lim10/): limits for k = 10

The question: which rates above 13.5 silicon/s (9 smelters' worth) can a print of a box serve for ever, with any number of smelters, each at
any speed? Earlier versions of this file asked for 15/s with every smelter at full speed; that was too narrow. All boxes were redone.

# Excluded for EVERY rate above 13.5/s, without assumptions (computed)
| tiles | boxes |
| --- | --- |
| 42 to 48 | 21x2, 7x6, 22x2, 11x4, 23x2, 24x2, 12x4, 8x6 |
| 50 | 25x2, 10x5 |
| 52 | 26x2; NOT 13x4, see below |
Fewer than 42 tiles can't hold ten smelters, a port and a node; boxes of 43, 45, 47, 49, 51 and 53 tiles hold at most nine smelters.
So every request that needs ten smelters needs at least 52 tiles. Best print known: 10x6 = 60 (at 15/s).

# Open
- 13x4 = 52: 1895 of 1910 tilings with ten smelters and all with 11 or 12 are refuted. 15 tilings have a relaxed solution, some even at
  15/s, so I have no upper limit on R there. With the assumption "one item per store" only one tiling is left (1862). No print found.
- 9x6 = 54: 11 or more smelters refuted under both assumptions; ten smelters: running. 27x2, 11x5, 14x4, 28x2, 8x7, 29x2: queued.

# Assumptions (explore/search-lim10/README.md)
"One item per store" and "a holding block with an outlet leaks what else it holds" aren't theorems. Tested: 46 working prints satisfy
both; of the listed prints for k = 2 and 3 that they refuse none runs in sim2 at 1.51, 1.6, 2.5 or 3.1/s. The table doesn't use them.

# Method
A relaxation over average item flows with real capacities, a reason from the source for every row, refuted tiling by tiling.

# The three false assumptions F1 to F3 of port_search.py
None is made here: unloaders empty plastanium that isn't loading (F1); an inlet up to 11/s may be any block that takes
items, also a bridge end (F2); above 11/s it may be a phase conveyor with or without a link (F3). Nothing had to be redone.
R2 and R3 (ports may coincide) came after the first runs; everything was redone with them.
explore/sat/small's old copy served only as a cross-check of my rows, never for an exclusion; the check was repeated with 9428f18.

# RULE QUESTIONS
- May two supplies, or a supply and an outlet, use the same outer side of a tile? model/Blocks.bend at c997560 says no (nothing on the
  site may overlap); I follow it. If yes, 40 instead of 15 tilings of 13x4 stay open; nothing else in the table changes (it was run both ways).
