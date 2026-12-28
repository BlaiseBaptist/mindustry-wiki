# A floor on the area of a print with k running smelters

This is the proof on paper. `model/FloorTight.bend` proves the counting and the
geometry in Bend; the facts about item flow and power are arguments of its
laws, and this file says where each comes from in the rules.

There are two bounds, because the rules changed while this was written:

- Sections 1 to 6: **the old block list** (smelters, plain and titanium
  conveyors, nodes; rules P1 to P8). Bend: `floor`. With routers, unloaders,
  bridges and the other blocks of P9 this bound is false, because its facts
  `fed` and `tapped` no longer hold.
- Section 7: **the new block list** (P9, P10, P11) with the first port rule,
  where an inlet could push straight into a smelter. Bend: `floor_shared`.
  It is still true, but section 8 is stronger.
- Section 8: **the new block list with ports inside the print** (the
  corrected P9, P10 to P12). Bend: `floor_ports`, `floor_ported`. This is the
  bound to use now.

## 1. The bound (old block list)

For every print allowed by the port rules in which k smelters run,

    width * height >= f(k) = 4k + 2k + ceil(k / 2) + ceil((k + 1) / 14)

where width and height are those of the tight box. The four terms are the
tiles of the smelters, their inlet belts, the belts that carry silicon out,
and the power nodes. These four kinds of tile are disjoint and no two blocks
overlap, so their tiles add up to at most the area of the box.

| k    | 1 | 2  | 3  | 4  | 5  | 6  | 8  | 13 | 14  |
|------|---|----|----|----|----|----|----|----|-----|
| f(k) | 8 | 14 | 21 | 27 | 34 | 40 | 53 | 86 | 93  |

## 2. The facts used, and why the port rules give them

A belt pushes only into the tile it faces (P6). So the items on a belt t
have one destination, `sink(t)`: follow the belts from t until one stands on
the edge of the box and points out of it (Out), or faces a smelter (Into that
smelter), or faces nothing, a node, or a belt pointing back at it (Stuck). A
chain still going after as many steps as the print has tiles is a cycle
(Stuck).

- **placed.** Each running smelter is a smelter of the print.
- **fed.** Each running smelter s has two belts t with sink(t) = s. A smelter
  needs coal and sand. Both enter only on inlet belts (P1, P2) and an inlet
  carries one item (P3), so some coal inlet and some other, sand, inlet
  deliver to s. An inlet delivers only to its sink. Merging the two on one
  belt does not break this: both inlet belts still have sink s.
- **tapped.** Each running smelter s is behind or beside a belt t with
  sink(t) = Out. By P4 the silicon of a running smelter must leave the box,
  or it fills up and stops. It leaves s only into an adjacent belt (P6), a
  belt takes items from behind and from its sides but not from the tile it
  faces, and what a belt takes goes to its sink.
- **lit.** Each running smelter touches a node or is in a node's link list
  (P5; two smelters side by side do not pass power to each other).
- **limited, grid.** A node lists at most 10 links, and the node the grid
  attaches to lists at most 9, because the grid's link counts (P5, and the
  measurement: with 10 listed links the grid does not attach).
- **apart, distinct.** Blocks do not overlap and the running smelters are
  different blocks.

P8 (the print must also run under Float timing) only removes prints, so a
bound for all prints that meet the facts above still holds. None of the facts
excludes a belt that runs beside a smelter without facing it.

## 3. The counting

Each count pairs running smelters with tiles of the print. Summed by smelter
it is at least (smelters) * (what each needs); summed by tile it is at most
the sum of what each tile can serve (`swap`, `tallied`). A tile serves a
smelter through a cell that the smelter covers, and since smelters do not
overlap, a cell serves at most one of them (`strike_le`).

- Smelters: k of them stand in the print, 4 tiles each.
- Inlet belts: a belt has one sink, so it serves one smelter. Each of the k
  needs 2, so at least 2k belts have a smelter as sink.
- Outgoing belts: section 4 shows a belt with sink Out serves at most 2
  smelters, so there are at least ceil(k / 2). They are not inlet belts,
  because a sink is Out or a smelter, not both.
- Nodes: a node has 4 sides and at most 10 links, each reaching at most one
  smelter. With n nodes, k <= (4 sides + listed links) summed, and the
  listed links are at most 10n - 1 because the grid takes one slot. So
  k + 1 <= 14n.

## 4. Two smelters per outgoing belt

A belt has three cells it can take silicon from: behind it and on both
sides. That alone gives ceil(k / 3) (`floor_tap`). The stronger claim:

> If a smelter s of the print is behind or beside a belt t of the print with
> sink(t) = Out, then s covers one of the two cells diagonally behind some
> belt u of the print with sink(u) = Out.

A belt has two such cells and a cell is covered by one smelter, so each
outgoing belt is charged for at most two smelters.

Proof. A smelter is 2 by 2, so along each axis it covers a cell together
with the cell before it or the cell after it.

1. s covers the cell behind t. Across t's direction, s also covers the cell
   to the left or to the right of that one. Both are diagonally behind t.
   Take u = t.
2. s covers the cell beside t, say on side L. Along t's direction, s also
   covers the cell behind that one or the cell in front of it. The first is
   diagonally behind t: take u = t.
3. Otherwise s covers the cell beside t and the cell F diagonally in front
   of t on side L. Then t does not point out of the box: F lies as far
   forward as the cell t faces, which would be outside the box, and s is
   inside. So t pushes into a tile, and since sink(t) = Out that tile is a
   belt u that does not point back at t, and sink(u) = Out. Look at where u
   points:
   - the same way as t, or away from side L: the cell beside t is diagonally
     behind u, and s covers it. This u is the belt wanted.
   - towards side L: u faces F, which s covers. Either u points out of the
     box, which is impossible as before, or u feeds s and sink(u) is s, not
     Out. Contradiction.

In Bend this is `slot_back` (1), `slot_side` (2 or the hypothesis of 3),
`no_exit_diag`, `ahead`, `turn_b` and `turn` (the three ways u can point, for
each of the 4 directions of t and both sides), `no_exit_near` and `eats` (the
contradiction), and `slotted` puts them together. `slot_check.py` tests the
claim on random prints (about 300,000, no counterexample); it was written
before the proof.

## 5. How close the bound is

`Prints.bend` checks every argument of `floor` on five prints and compares
their area with f(k). `fill_search.py` looks for prints that meet the
arguments at a given size.

| k | f(k) | smallest print meeting the facts | smallest print known to run |
|---|------|----------------------------------|-----------------------------|
| 1 | 8    | 4x2 = 8                          | 4x2 = 8                     |
| 2 | 14   | 7x2 = 14                         | 7x2 = 14                    |
| 3 | 21   | 7x3 = 21                         | 11x2 = 22 (not simulated)   |
| 4 | 27   | not found (search unfinished)    | 14x2 = 28                   |

So the bound is exact for k = 1 and 2. For k = 3 the counting cannot give
more than 21, because a 7x3 print meets every fact used; but in that print a
coal belt runs under another smelter, which hands it silicon, and a 7x3 print
of another agent jammed in the game. Raising the bound to 22 needs a fact
about silicon landing on side belts, which depends on timing (P8) and is not
a counting fact: a side belt that is kept full works.

In general the 2-row strip (the 7x2 repeated) gives 7k, or 7k + 1 for odd k,
against f(k) of about 6.57k. For k = 3 and 4 a 2-row print cannot do better
than 22 and 28, because f(k) is odd there and a 2-row box has even area.

Under P10 (one coal inlet up to k = 20) the old block list allows only k = 1:
`fed` needs a coal inlet per smelter. So with the old blocks and P10 the only
prints are copies of a one-smelter print, and 4x2 = f(1) = 8 is exact.

For a request that needs k smelters split over c equal copies, each copy runs
at least ceil(k / c) smelters, so the score is at least
c * 1.2^(c - 1) * f(ceil(k / c)). This corollary is not in Bend.

## 6. What the bound does not use

- Inlets must stand on the edge of the box, and so must the last belt of an
  outgoing chain. The bound counts tiles only, not where they are.
- Laser range, belt capacity (a plain belt carries less than 2 smelters need
  of sand), and timing.
- Titanium or plain belts: both count as one tile.

## 7. The new block list (P9, P10, P11), first port rule

This section was written before the port rule was corrected. Its bound still
holds, because the corrected rule only forbids more; section 8 replaces it.

With the whole Distribution category, almost nothing of section 2 is left:

- An inlet may push straight into a smelter on the edge of the box, and a
  belt outside may take silicon straight from one (P9 ports). So one smelter
  needs no belt at all.
- Unloaders move coal and sand from smelter to smelter, routers and
  distributors split a line, bridges and mass drivers jump over blocks. So
  smelters share inlets, and by P10 they must: ceil(k / 20) coal inlets and
  ceil(k / 10) sand inlets.
- A smelter hands silicon to any neighbour that takes it, and an unloader
  can lift it out, so no fact like `tapped` is forced.

What is still forced:

1. **Smelter bodies**: 4k tiles (`placed`, as before).
2. **Nodes**: ceil((k + 1) / 14) tiles (`lit`, `limited`, `grid`, as
   before). None of the new blocks carries power to a smelter.
3. **Helpers.** Coal enters a smelter only from a neighbouring block that
   holds items and hands them on, or straight from a coal inlet. Smelters
   hand on only silicon and nodes hold nothing, so that neighbour is a tile
   of a block that moves items (a "helper": belt, router, sorter, gate,
   junction, bridge end, unloader, distributor, mass driver). An inlet pushes
   into one block. So the running smelters with no helper next to them
   number at most the coal inlets, ceil(k / 20). Every other running smelter
   touches a helper tile (`helped`), and a tile has four sides, each covered
   by at most one smelter. With h smelters touching helpers there are at
   least ceil(h / 4) helper tiles.

Smelters, helper tiles and nodes are different tiles, so (`floor_shared`)

    width * height >= 4k + ceil(h / 4) + ceil((k + 1) / 14),

and with h >= k - ceil(k / 20) from P10 (this last step is on paper only):

    g(k) = 4k + ceil((k - ceil(k / 20)) / 4) + ceil((k + 1) / 14)

| k    | 1 | 2  | 3  | 4  | 5  | 6  | 8  | 10 | 20 |
|------|---|----|----|----|----|----|----|----|----|
| g(k) | 5 | 10 | 14 | 18 | 22 | 27 | 35 | 44 | 87 |

`floor_shared` is stated for the footprint of a print: smelters and nodes as
themselves, and each tile of any other block drawn as a conveyor. A 2x2
distributor is four such tiles and a mass driver nine; each of their tiles
still has at most four sides.

Throughput, on paper only. An unloader moves about 11 items/s and a smelter
uses 3 sand/s, so one unloader set to sand passes sand on for at most 3
smelters; a chain fed at one end with one coal and one sand unloader per gap
has at most 4 smelters. Port capacity (30/s on a phase conveyor) fixes the
number of inlets (P10) but not a number of tiles: the inlets are outside the
box. These limits shape the layouts but give no extra term in g.

### How close g is

Footprints checked in `Prints.bend` (none run in the game by me):

| k | g(k) | candidate           | notes |
|---|------|---------------------|-------|
| 1 | 5    | 3x2 = 6             | smelter and node; ports straight into the smelter. A box that holds a 2x2 block and one more tile has area 6 at least, so 6 is exact for the facts used. |
| 2 | 10   | 5x2 = 10            | A, then a column with an unloader and the node, then B. Both inlets enter A. |
| 3 | 14   | 8x2 = 16            | the same chain, A u B u C. 7x2 = 14 fails: one smelter would touch no helper that has a supply. |

The measured unloader chain (three smelters from one coal and one sand inlet)
shows the idea works in the game; I did not have that print and do not know
its size. For large k the chain needs 6k - 2 tiles against g(k) of about
4.3k. The slack is the unused half of each helper column and the fact that a
helper in a chain touches two smelters, not four. Two things g does not see:
a helper must itself be supplied (from an inlet, another helper, a link, or
a smelter it unloads), and four smelters around one tile leave gaps
elsewhere.

## 8. Ports inside the print (corrected P9, with P10 to P12)

The correction: every inlet and every outlet is a block of the print that
moves items, standing on the edge of the box. Nothing outside feeds a smelter
or takes silicon from one. So a print has, besides its smelters and nodes,

    p(k) = ceil(k / 20) + ceil(k / 10) + 1

port tiles at least: the coal inlets and sand inlets of P10 and one outlet.
I take them to be different tiles, as the correction counts them ("one coal
inlet tile, one sand inlet tile, one outlet tile").

### What is proved in Bend

`floor_ports` (counting only; `ported` says the listed port tiles are
different tiles of the footprint that move items):

    width * height >= 4k + p + ceil((k + 1) / 14)

With p = 3 this is 4k + 4 up to k = 10: 8, 12, 16, 20, 24, 28 for k = 1 to 6.
`two_need_twelve`, `three_need_sixteen` and `four_need_twenty` are the same
law with the lists written out, so that the number appears in the statement.

`floor_ported` adds two more counts of helper tiles and takes the largest:

    helpers >= max(p, ceil(k / 3), ceil(k * load / (1 + d)))

- ceil(k / 3), from `served`. Each running smelter has a helper tile next to
  it that gives it more sand than it takes back. No tile does that on all
  four sides: an inlet has the outside on one side; a belt, sorter, gate,
  router or junction has the tile that feeds it; a bridge end never hands
  items towards its link; an unloader only moves sand between its
  neighbours, so one of them gives more than it gets. The footprint draws
  each helper turned to that side, and the law counts the other three.
  This passes p only from k = 10 (45 tiles instead of 44).
- The rate term, from `rated`: if every running smelter moves `load` units a
  second through helper tiles and no tile passes more than 1 + d, there are
  enough tiles. I found no honest value for d: sorters and gates pass items
  in the same tick, so they have no rate of their own. The prints below are
  checked with load 0. The unloader's 11 items/s limits layouts (see the
  9 by 2) but gives no term that holds for every print.

Not in Bend: a tile on the edge of the box touches at most two smelters
(with smelters on both sides along the edge, a third would need one of their
cells). Counted with `served` it gives helpers >= ceil((k + p) / 3), one tile
more than above from k = 7. I did not formalise it.

P12 (every neighbour order, every counter state) needs nothing here: both
laws are about where tiles stand, so they hold whatever the order.

### Small k: what stops 4k + 4

`port_search.py` tries every way to stand k smelters, a node and helpers in
a box, with rules that every working print must meet (they are listed at the
top of the script, each from the v160.9 source or `model/DISTRIBUTION.md`
on t3/bend-laws-snapshot). "None" is therefore a lower bound. The rows for
exactly three helpers and the boxes that cannot hold the smelters are now
proved in Bend (below); the rest is computed only.

With exactly three helpers (area 4k + 4) they are the three ports and items
can only move between tiles that touch: an unlinked bridge end takes nothing
from outside, so it could only be the outlet, and then the ingredient it
carries leaves the print; an unloader takes nothing from outside either. So
each smelter must touch a tile joined to each port. A port touches at most
two smelters, so for k >= 3 the three ports are joined in one group on the
edge. Such a group touches at most three smelters, and when it touches three
they do not tile a box with it:

**Note on the search column:** This search assumes that an unloader takes only from smelters, that an inlet up to 11/s is never a bridge end, and that an inlet above 11/s is always a phase conveyor end. Law.works allows all three, so 'none' here does not cover every legal print.

| k | Bend | search                                   | best print (coordinator) | least area |
|---|------|------------------------------------------|--------------------------|------------|
| 1 | 8    | 4x2 passes                               | 4x2 = 8                  | 8, exact   |
| 2 | 12   | 6x2 and 4x3 pass                         | 6x2, 4x3 = 12            | 12, exact  |
| 3 | 18   | 8x2, 4x4: none. 17 is prime. 9x2, 6x3 pass | 9x2, 6x3 = 18          | 18, exact  |
| 4 | 22, not 23 | 10x2, 5x4, 7x3: none. 11x2 passes. 23 is prime | 6x4 = 24     | 24 (see below) |
| 5 | 26, not 27 | 24 to 27: none. 14x2 and 7x4 pass  | none sent to me          | 28 at least (26 computed only) |
| 6 | 28   | not searched                             | 7x5 = 35                 | 29 to 35   |

(A box of prime area is one tile wide and cannot hold a smelter. That three
joined tiles on the edge touch at most three smelters was also checked by
brute force in every box up to 8 by 8; so from k = 4 there are four helpers
at least, which gives 29 for k = 6.)

The 11x2 that passes for k = 4 is `A A x B B C C y D D z` with two cells in
each of x, y, z. B and C touch one column each, so coal, sand and silicon for
two smelters must cross the other two by phase links that carry all three
items mixed. I could not rule that out with rules that are certain, and I
did not find a print that does it. The coordinator reports that
claude/bend-blocks tried all 136 candidates in 11x2 in every neighbour order
and each fails, so the least area for four smelters is 24. That run is not
mine and not part of the Bend proof here.

### In Bend: model/FloorSmall.bend

    three_need_eighteen      three running smelters: area >= 18
    four_need_twenty_two     four: area >= 22
    four_not_twenty_three    four: area is not 23
    five_need_twenty_six     five: area >= 26
    five_not_twenty_seven    five: area is not 27

The `not` theorems need only the smelters: they stand apart inside the box,
and the kernel finds no way to stand them in any box of that area.

The `need` theorems take the arguments of `floor_ports`, three port tiles c,
s, o, and one fact about item flow, `routed`:

    if at most three tiles of the print move items, then for every running
    smelter there is a route to c, one to s and one to o; a route is a list
    of tiles of the print that move items, each touching the one before,
    the first touching the port (or the port itself touches the smelter),
    the last touching the smelter.

**Open:** `routed` is an open assumption for `Law.works`. The reason given for
it says that an unlinked bridge end cannot be an inlet. Under `Law.works` it
can (an outside bridge feeds it), so items may reach a smelter over a link
instead of over touching tiles. `clear` also assumes that the coal, sand and
outlet tiles are different, which `Law.works` does not ask. Until both are
settled, 18, 22 and 26 are not proved for `Law.works`.

This is the paragraph above ("with exactly three helpers ... items can only
move between tiles that touch") as a statement about tiles. It is assumed,
not derived: the tile model has no bridges or unloaders, and the 9 by 2
shows the "if" is needed, since there unloaders carry coal and sand from
smelter to smelter. For four and five smelters the theorems also take
`edged`: each port is in the first or last row or column of the box (P9).
Without it the claim is false in this model: a 4 by 5 with the ports in the
middle row feeds four smelters.

The proof, for k smelters and an area of at most 4k + 4:

1. `floor_ports` gives area >= 4k + 4, so the area is 4k + 4, and its
   counting leaves at most three tiles that move items (`few`).
2. So `routed` applies. A tile on a route moves items; if it stood on none
   of c, s, o it would be a fourth port tile for `floor_ports`, which needs
   4k + 5 tiles (`spot_port`). So every route runs over the ports only, and
   each smelter touches a port that is joined through ports to c, one
   joined to s and one joined to o (`feds_of`, by induction on the route).
3. What is left is a claim about numbers: corners of k smelters and three
   unit tiles in a box of 4k + 4 tiles, apart from each other, the ports on
   the edge, each smelter fed as in step 2. The box is moved to the origin
   (`*_peel_*`) and the kernel runs through every case (`*_l_*`, one run
   for each box and each corner of the first smelter).

Not in Bend: four smelters in 22 tiles and five in 26. Those boxes (11 by 2
and 13 by 2) leave room for five tiles that move items, so `routed` says
nothing and the rules for bridges and unloaders in `port_search.py` would
have to be stated tile by tile.

The footprints of the measured prints are in `Prints.bend` under the names
`ported_*`; each passes the arguments of `floor_ports`, and the 6 by 2 also
those of `floor_ported`.
