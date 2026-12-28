INTERIM - branch claude/bend-search-lim10 (work in explore/search-lim10/): limits for k = 10

Every line means "no print of this box makes 10 x 1.5 = 15 silicon/s for ever", whatever number of smelters it holds
(each may idle or run slower). The boxes of 46 tiles and more were first searched with exactly ten smelters; 11, 12
and 13 were added on 28 Dec, each smelter with a speed from 0 to 1 and the speeds adding up to 10.

# Result so far
| tiles | boxes | any print | with "one item per store" (an assumption, below) |
| --- | --- | --- | --- |
| 42 to 48 | 21x2, 7x6, 22x2, 11x4, 23x2, 24x2, 12x4, 8x6 | EXCLUDED | excluded |
| 50 | 25x2, 10x5 | EXCLUDED | excluded |
| 52 | 26x2, 13x4 | 11, 12 smelters: running; 10 in 13x4: relaxed solutions exist | EXCLUDED |
| 54 | 9x6 | open | relaxed solution found with ten smelters (none with 11 or more): OPEN, no print found |
| 54, 55 | 27x2, 11x5 | open | not finished |
Fewer than 42 tiles can't hold ten smelters, a port and a node. Boxes of 43, 45, 47, 49, 51 and 53 tiles hold at most
nine smelters. So k = 10 needs at least 52 tiles, 54 with the assumption. Best print: 60 (10x6).

"One item per store": each block that holds items, and each direction of a junction, only ever carries one item. Not a
theorem. 48 known static 1-smelter prints break it and run at exact supply; all 48 fail at 2 % more or in another order.

# Method
A relaxation over average item flows with real capacities (every row with its reason in explore/search-lim10/README.md),
refuted tiling by tiling. `lim10 certify | check.py` writes and checks certificates; the checker takes the rows as given.

# The three false assumptions F1 to F3 of port_search.py
None is made here: unloaders empty plastanium that isn't loading (F1); an inlet up to 11/s may be any block that takes
items, also a bridge end (F2); above 11/s it may be a phase conveyor with or without a link (F3). Nothing had to be redone.
R2 and R3 (ports may coincide) came after the first runs; every k = 10 box was redone with them.
