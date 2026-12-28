# Tiles per smelter with the whole Distribution set: a linear program and its certificates

    python3 make.py  > bound.cert ; python3 check.py bound.cert    area >= 4.6722 k - 1.28
    python3 lanes.py > lanes.cert ; python3 check.py lanes.cert    area >= 4.7633 k - 0.27

`k` = smelters that run at full speed. `make.py` and `lanes.py` need scipy to find the multipliers.
`check.py` needs nothing but Python and trusts none of it.

**What is proved.** The arithmetic: `check.py` shows with exact fractions that the rows imply the
bound. **What is argued:** that every working print satisfies the rows. The arguments are below, from the
v160.9 source; they are not in Bend. `lanes.cert` also needs the assumption **one item per store**:
every block that holds items, smelters excepted, only ever holds one item type. `bound.cert` doesn't.
Why the assumption is plausible: under P11 either item may be in surplus, the surplus fills a shared
store, and the other item can't pass. I have no proof that no clever print avoids this (an exact 1:2
mix would never jam), so the two results are stated separately.

## Certificate format

    bound RHO CONST            the claim: area >= RHO k + CONST
    cost  NAME=TILES ...       tiles each unknown stands for (k=4: a smelter is 2x2)
    row   NAME M CONST V=C ... the row  CONST + sum(C * V) >= 0  and its multiplier M >= 0

All unknowns are >= 0. The checker forms `cost - RHO k - sum(M * row)` and accepts when no
coefficient is negative and `-sum(M * CONST) >= CONST of the claim`. To recheck in Bend or Lean one
needs only sums of fractions; to make it a theorem one also has to prove the rows for a print.

## The unknowns

Counts of tiles by what they do, of contacts (a tile and a smelter, or two tiles, sharing a side), and
average flows in items a second over a long run. An average exists or a subsequence has one.

| Tile | Meaning |
| --- | --- |
| `L`, `E`, `I` | linked bridge, phase or plastanium loading tile; its unlinked end; an end that is an inlet |
| `V` | belts: `Vf` faces a smelter, `Vo` hands coal or sand to a mover, `Vi`/`Vs` carry silicon |
| `Mt`, `Mr` | mass driver that shoots, that receives (9 tiles) |
| `D..` (make), `G_..`, `R`, `J` (lanes) | tiles that pass items on: sorters and gates `G`, routers `R` (a distributor is 4), junctions `J` |
| `U`, `N`, `Us`/`Uq` | unloader for coal and sand; one that also takes out silicon; one for silicon only |
| `node` | power node |

In `lanes.py` a last letter `c`, `s`, `i` is the item in the block. Contact names start with `o`, `p`,
`a`, `h`, `g`; flows with `c`, `s`, `f`, `q`.

## Why each group of rows holds

- **nodes.** Two consumers that touch don't share power, so each of the k smelters and all nodes hang
  on the grid by links or by touching a node. A node has at most 10 links and 4 sides; counting
  joins of a connected graph gives 14 node >= k + 1.
- **need.** A smelter burns 1.5 coal and 3 sand a second. What it gets from other blocks counts only
  up to that (`contact-*`); the rest an unloader has to move into it, whatever goes on from there.
  Nothing outside touches a smelter, and smelters pass nothing to each other.
- **silicon.** No smelter accepts silicon, so every smelter touches a block that takes it.
- **inlets.** P10: ceil(k/20) coal and ceil(k/10) sand, all but one of each full. A full one brings
  30/s, so it is a phase conveyor (`small-*`: at most one other). It stands on the edge, where a third
  smelter would overlap the first two (`edge-*`).
- **sides.** A 1x1 tile has 4. A linked bridge takes nothing from the side of its link; an end gives
  nothing to the side its link comes from; a belt has one front; a belt that carries silicon can't
  face a smelter (it would jam); an unloader needs one side to take from. A receiving side can't be a
  giving side, except in splitters.
- **heads.** Every chain that ends in an `E` starts at a tile that got its items from an inlet, an
  unloader or a contact with another mover, and that contact uses a side of the giver.
- **clusters.** Splitters are the only blocks that can hand coal or sand to a smelter and take its
  silicon through the same side. d connected tiles have at most 4d - 2(d - 1) free sides; one takes
  items in from a block that is no splitter and another leads silicon out to one.
- **rates.** Unloader 11 moves a second in all. Phase link 30, plastanium 40, belt 11, mass driver 36.
  An end dumps at most once a tick.
- **sorters and gates one by one (lanes).** "No three in a row": an item passes at most two. So what a
  gate hands its smelters enters, and their silicon leaves, at that gate or at a gate beside it
  (`reach-*`, `edges-*`, `match-*`; the letters after `G_` are the gate's own coal source, sand source
  and sink, then the numbers of silicon unloaders, gates and smelters beside it, then what the
  smelters get).
- **unset unloader and silicon (lanes).** Such an unloader also pushes coal and sand into any block
  that takes silicon and stores it. By the assumption a sorter must stand between. In a sorter silicon
  goes either straight (one way in for each way out) or sideways (two ways in), so at most 2 (`inputs-*`).

Not used, so the true limit is higher: shapes (which tiles can really meet), sorter directions and
leaks, hop lengths, laser range, box edges other than inlets, and that unloaders waste moves.

## What the best fractional solution looks like (lanes)

Per 6 smelters: one tile that takes sand and lets silicon out, with a gate on either side that serves 3
smelters each; coal goes round by unloaders set to coal (11/s is enough for 7 smelters). Per smelter:
0.50 gates, 0.14 unloaders, 0.07 nodes, 0.05 inlets. The three-smelter gates can't be built
beside such a middle tile (their corners overlap), so 4.76 itself isn't reachable.
