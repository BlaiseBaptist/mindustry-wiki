# An area floor by counting

A print under the port rules P1-P7 with k running smelters lies in a box of
W by H tiles. This note shows

    W * H >= floor(k) = 6k + ceil(k/3) + ceil(k/14)      (model/Floor.bend: bound)
    W + H >= k + 2                                       (model/Floor.bend: edge_bound)

and f(k), the least W * H with 2 <= W, H <= 128 meeting both, is the floor.
`floor.py` tabulates it and checks the hand-built prints below.

"Running" means crafting forever at the nominal rate (P4): over any long
enough time the smelter takes in 1.5 coal and 3 sand per second and gets rid
of 1.5 silicon per second, within a constant.

## Which tiles can serve several smelters

Each running smelter j needs five things. Give every tile one *role*.

1. **Body** (4 tiles). Its own 2x2 smelter. Different smelters, different tiles.
2. **Coal inlet** (1 tile). A belt passes items only to the tile it faces
   (P6), a smelter never passes coal or sand on, and a node takes nothing. So
   from an inlet, coal follows one fixed path of belts to the first tile that
   is not a belt facing onward. Coal may not leave the box (P4); a path that
   ends at a node, at the box edge or in a loop fills up and the inlet then
   carries nothing in the long run. So **an inlet's items reach at most one
   smelter.** Smelter j eats coal for ever, so some coal inlet with a positive
   long-run rate ends at j: call it coal(j). Then j != j' gives
   coal(j) != coal(j').
3. **Sand inlet** (1 tile). The same. An inlet carries one item (P3), so it is
   never both a coal and a sand inlet.
4. **Silicon belt** (1/3 tile). A smelter holds at most 10 silicon and only
   unloads to adjacent belts that accept it (P6). A belt whose front is a
   smelter can take at most 3 silicon ever (the smelter refuses silicon, so
   the belt jams), so some adjacent belt whose front is not a smelter takes
   silicon from j for ever. A 1x1 tile has four side neighbours; a 2x2 smelter
   next to it (not overlapping) contains exactly one of them, two smelters
   different ones, and the front one is not a smelter: **a silicon belt
   touches at most 3 smelters.** It is never an inlet: silicon on an inlet's
   path reaches that path's smelter, which refuses it, and the inlet jams.
   An outlet carries silicon too, so outlets are silicon belts.
5. **Node** (1/14 tile). A smelter has power only from a node that touches it
   (at most 4 smelters around a 1x1 node, as above) or links to it (at most 10
   links, P5). **A node powers at most 14 smelters.**

A tile has one block, so a smelter tile can't be a belt or a node; the
argument above keeps inlets and silicon belts apart. So one role per tile.

## Counting

Weighted pigeonhole (`pigeon`): marks of weight v sitting on points of a list
`dom`, with no point carrying more than its own weight, weigh at most as much
as `dom`. Used three ways:

- `area`: the cells of the tiles, on the cells of the box, at most 1 per cell,
  so tiles covered <= W * H.
- `served`: demands of one role on tiles of that role. 4k <= 4 * bodies,
  k <= coal inlets, k <= sand inlets, k <= 3 * silicon belts,
  k <= 14 * nodes, so silicon belts >= ceil(k/3) and nodes >= ceil(k/14)
  (`up_le`).
- `edge_bound`: inlet tiles on the edge cells, at most 1 per cell. The edge of
  a W by H box has 2W + 2H - 4 cells, so 2k <= 2W + 2H - 4.

Roles to area (`needs_fit`): a body tile is a smelter (4 cells), every other
active tile covers at least 1 cell, so tiles covered >= 4k + k + k + ceil(k/3)
+ ceil(k/14).

## Hand-built prints

    k = 1 (oven, 4x2, area 8)      k = 2 (pair, 7x2, area 14)
      C S S O                        C S S O S S C        C, D: coal, sand inlet (east/west
      D S S N                        D S S N S S D        facing the smelter), O: outlet,
                                                          N: node touching both smelters
The pair's outlet points south out of the box and takes silicon from both
sides; its inlets are fed from outside across the west/east and north/south
edges, never through their front. A row of m pairs (and an oven for odd k) is
a print of width 7m (+4) and height 2 for k <= 36 (width <= 128): area 7k for
even k, 7k + 1 for odd k. Not simulated: model/Machine.bend still has the old
ports. The oven is the repository's proved 4x2.

| k | floor | f(k) | best known | gap |
|---|---|---|---|---|
| 1 | 8 | 8 | 8 | 0 |
| 2 | 14 | 14 | 14 | 0 |
| 3 | 20 | 20 | 22 | 2 |
| 4 | 27 | 27 | 28 | 1 |
| 6 | 39 | 39 | 42 | 3 |
| 10 | 65 | 65 | 70 | 5 |
| 20 | 129 | 129 | 140 | 11 |
| 36 | 231 | 231 | 252 | 21 |
| 128 | 821 | 861 | none | |
| 254 | 1628 | 16384 | none | |

The floor tends to 6.40k; the pairs give 7k. Where the gap comes from: in the
pairs each silicon belt serves 2 smelters (the floor allows 3) and each node
2 (the floor allows 14). For k >= 37 one height-2 row no longer fits in 128,
and we have no layout; from k = 120 the edge bound, not the tiles, sets f
(below that f exceeds floor by at most 5, because W*H must factor).
No print has more than 254 running smelters (253 counting an outlet).

## What the floor leaves out

The outlet's edge tile (+1 on the edge count), belt throughput, belts that
only carry items between an inlet and its smelter, the grid's link slot, laser
range, and that silicon belts in a height-2 print touch at most 2 smelters.
Each would raise the floor; none is proved here.
