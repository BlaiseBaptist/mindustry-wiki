INTERIM - branch claude/bend-search-lim10 (work in explore/search-lim10/): limits for k = 10

# Result so far
| area | boxes | any print | with "one item per store" (an assumption, below) |
| --- | --- | --- | --- |
| 42 to 48 | 21x2, 7x6, 22x2, 11x4, 23x2, 24x2, 12x4, 8x6 | EXCLUDED | excluded |
| 50 | 25x2, 10x5 | EXCLUDED | excluded |
| 52 | 26x2, 13x4 | relaxed solutions exist in a few tilings of 13x4 | EXCLUDED, all tilings |
| 54, 55 | 27x2, 9x6, 11x5 | - | running |
Boxes of 43, 45, 47, 49, 51 and 53 tiles can't hold ten smelters. So k = 10 needs at least 52 tiles, 54 with the assumption. Best print: 60.

# Method
A relaxation over average item flows with real capacities (every row with its reason in explore/search-lim10/README.md), refuted tiling by
tiling; `lim10 certify ... | check.py` writes and checks certificates for up to 50 tiles, and for 26x2 with the assumption.

# The three false assumptions F1 to F3 of port_search.py
None is made here: unloaders empty plastanium that isn't loading (F1); an inlet up to 11/s may be any block that takes
items, also a bridge end (F2); above 11/s it may be a phase conveyor with or without a link (F3). Nothing had to be redone.
R2 and R3 (ports may coincide) came after the first runs; everything was redone with them.
