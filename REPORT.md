INTERIM - branch claude/bend-search-lim10 (work in explore/search-lim10/): limits for k = 10

# Result so far
**No print for k = 10 fits in 42, 44, 46 or 48 tiles** (21x2, 7x6, 22x2, 11x4, 23x2, 24x2, 12x4, 8x6), under the rules as of R1 to R4.
Boxes of 43, 45, 47, 49 and 51 tiles can't hold ten smelters. In 50 tiles (10x5, 25x2) 2 of 1582 tilings are still open;
in 13x4 = 52 about 1 in 100 of those tried. No relaxed solution was found in any box so far. Best print: 10x6 = 60.

# Method
A relaxation over average item flows with real capacities, refuted tiling by tiling by branch and bound; each leaf is
bounded again in exact integers. explore/search-lim10/README.md has every row with its reason in the v160.9 source.

# Kinds of claim
- Proved (Bend): nothing.
- Exhaustively computed: the exclusions above, given the rows in the README.
- Tested: 44 prints from this and other branches satisfy the relaxation.
