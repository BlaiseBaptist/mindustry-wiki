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

# The 40-tile print two(): what a proof needs (nothing here is proved)

    N g F F G G g .     A = (1,0), B = (5,0), C = (3,1), D = (0,2), E = (6,2), F = (2,3), G = (4,3)
    D D F F G G E E     coal comes in at the gate (3,0): C first, then A and, through the coal sorter, B
    D D U C C V E E     sand comes in at P (0,1): D, A and the link L (0,0), which sends to Q (7,0): E first, then B
    P A A C C B B g     U moves between A, C, D, F and V between B, C, E, G, both unset, coal and sand in turn
    L A A g c B B Q     by unloader alone: sand for C, F, G and coal for D, E, F, G

`two.cpp` runs this with everything left open that luck, update order and timing decide.
T is the stock of one ore in steps, begun crafts counted.
- From an empty or a full print, 870 million ticks: guaranteed coal is lost only at T >= 2650, a smelter
  waits for coal only at T <= 1168. Sand: lost at T >= 2113, waited for at T <= 1793.
- From made-up starts (START=1), 630 million ticks: coal still separates (2649 and 2466). Sand doesn't
  (1777 and 2064): with A, B, D, E and all links full, C, F, G nearly empty and the crafts in step.

So coal goes as in Four: the total is enough, once the static bound 2673 for a stall is brought below
2649 by a small fact about how the smelters level out. For sand a second quantity is needed:
- While A, B, D, E are well stocked, each unloader brings a sand to the emptiest of its smelters at
  least every 11 ticks (`turn_comes`, `pull_is` and FiveTurns of claude/bend2-three): 3.67 steps a tick
  against the 3 that C, F and G use. With v the stock of a smelter, cut off at some level, and k the ticks to
  the unloader's next turn for sand, the largest of (F alone), (G alone) and (C, F and G together), each as
  missing stock + 1.5 * (k - 11) per unloader, can't grow.
- While they aren't well stocked nothing is lost, and the total does the work.
- Open: the step from one case to the other. The crafts begun in the four sources (up to 156 steps) and what the
  far smelters hold above the cut are as large as the room between the two cases. I have no fact that closes it.
