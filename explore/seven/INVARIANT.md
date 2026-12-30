# How to prove seven smelters on a tree of phase ends (plan, nothing here is proved)

Units: one smelter tick. A smelter has n sand (at most 10) and r ticks left before the last of its
craft (0 to 39). A sand is worth 20, a coal 40. T = 20 * (all sand in smelters, ends and links) + sum of r.

model/Four*.bend uses only T: an item is refused only when T is nearly F (all full, r = 0), and a
smelter without sand means T <= F - 180 + 39 * (smelters). That leaves 24 for four smelters, but for
seven it is F + 93, so T alone can't tell a starving print from a full one. For coal it still can:
F - 400 + 273 < F, with 127 to spare.

Second fact, for sand, for each phase end P with its group g of smelters:

    U(g) = 20 * (free sand places in g) - (sum of r in g)
    U(g) <= 8   or   U(g) + (T - F) <= 39 * (smelters outside g) - 200 + a few

(A first version, "T >= F - s implies U(g) <= b", is false: tree.py finds runs where T has risen past
F - s while U is still coming down. The sum in the second half allows for that.)

Why it should stay true, for groups of 4 and 3:
- P is empty: its 10 free places give the second half, by arithmetic.
- P isn't empty and g has room: P hands over one item a tick. U falls by 20 and rises by at most 4,
  and T rises by at most 20 every second tick (leave the outside link out of T: it can take several at once).
- g has no room: U(g) <= 0, and one tick of work adds at most 4 before and after P's turn.
Why it is enough: a smelter with at most 1 sand gives U(g) >= 180 - 39 * |g|, 24 or 63, so the first
half fails and T <= F - 200 + 39 * (smelters outside g) - U(g), well below any refusal.

If P also feeds a link L to the next end, L counts in g with a smaller weight, 8 a free place, so
that U(g) still stays below 24: L sends one item every second tick.

Tested (tree.py, 4+3 and 3+4 smelters, 3.5 million random ticks with uneven supply at the full rate):
guaranteed items were lost only at T >= F - 24; a stall for sand came only at T <= F - 176, for
coal at T <= F - 568. The corrected second fact held in 1.9 million
more ticks. 
Unloaders don't fit this argument.

Which split: with 3 smelters at the root end and 4 at the far end, L can count in full (20 a place):
the first half then slips by at most 26 (L's item, the work, P's turn), and the root group has 63 to
spare; the far group has no link, slips by at most 8 and has 24. With 4 at the root end the link needs the smaller weight.
