# How to prove seven smelters on a tree of phase ends (plan, nothing here is proved)

Units: one smelter tick. A smelter has n sand (at most 10) and r ticks left before the last of its
craft (0 to 39). A sand is worth 20, a coal 40. T = 20 * (all sand in smelters, ends and links) + sum of r.

model/Four*.bend uses only T: an item is refused only when T is nearly F (all full, r = 0), and a
smelter without sand means T <= F - 180 + 39 * (smelters). That leaves 24 for four smelters, but for
seven it is F + 93, so T alone can't tell a starving print from a full one. For coal it still can:
F - 400 + 273 < F, with 127 to spare.

Second fact, for sand, for each phase end P with its group g of smelters:

    U(g) = 20 * (free sand places in g) - (sum of r in g)
    T >= F - s   implies   U(g) <= b,   for a small b (0 <= b < 24)

Why it stays true, for groups of 4 and 3:
- P is empty: 10 places are free in P, so U(all) <= s - 200, and U(g) <= s - 200 + 39 * (smelters outside g),
  that is s - 83 for the group of 4 and s - 44 for the group of 3.
- P isn't empty and g has room: P hands over one item a tick, so U falls by 20 and rises by at most 4.
- g has no room: U(g) <= 0.
Why it is enough: a smelter with at most 1 sand gives U(g) >= 180 - 39 * |g|, that is 24 or 63.

If P also feeds a link L to the next end, L counts as a member of g with 20 * (free places in L);
it passes on one item every second tick, so U still falls: -20 + 10 + 4 a tick.

To check first: the slack s (links' beat, items under way) and b, with random runs as in
explore/four/invariant.py of claude/bend2-four. Unloaders and belts don't fit this argument.
