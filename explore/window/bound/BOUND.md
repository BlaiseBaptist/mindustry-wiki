# Tiles per smelter with the whole Distribution set: a linear program and its certificates

    python3 make.py  > bound.cert ; python3 check.py bound.cert    area >= 4.6722 k - 1.28
    python3 lanes.py > lanes.cert ; python3 check.py lanes.cert    area >= 4.7410 k - 0.07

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
- **junctions (lanes).** A junction holds each of its four directions apart, so it has two lines, and a line can work
  both ways only if one end hands over one thing and takes another. Only a gate does that. So a junction beside a
  gate can be source and sink on one side (`_j`), if a gate at its far end leads the silicon on (`cross-*`), or
  can bring one item and take the other (`swap-*`, `lines-J`, `both-*`).
- **corners (lanes).** A smelter that touches a tile covers one of the tile's corners. If gates and smelters
  stand on all four sides, one such corner lies beside a gate, which then touches a smelter too (`corner-*`).
- **unset unloader and silicon (lanes).** Such an unloader also pushes coal and sand into any block
  that takes silicon and stores it. By the assumption a sorter must stand between. In a sorter silicon
  goes either straight (one way in for each way out) or sideways (two ways in), so at most 2 (`inputs-*`).

Not used, so the true limit is higher: other shapes, sorter directions and leaks, hop lengths, laser range, box
edges other than inlets, and that unloaders waste moves.

## What the best fractional solution looks like (lanes)

Per smelter: 0.43 gates, 0.10 junctions, 0.07 unloaders for coal and 0.07 that also take silicon out, 0.15
inlets (phase conveyors, most of them starting a chain), 0.07 nodes. Sand and silicon share gates; coal, a sixth
of all items moved, goes round by unloaders. No print does this yet; it says where the slack is.

## Small k

`--table N` asks for the least *whole* numbers (branch and bound, no certificate) and then for a box w x h with
floor(w/2) floor(h/2) >= k:

| k | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `make.py`, no assumption | 6 | 12 | 16 | 20 | 24 | 28 | 34 | 38 | 42 | 46 |
| `lanes.py`, one item per store | 6 | 12 | 16 | 20 | 26 | 30 | 34 | 40 | 44 | 48 |

## The upper side for large k

P10 decides the unit: ceil(k/20) coal inlets, all but one full, so about 20 smelters live on one coal inlet and
two sand inlets. Good small prints (9 smelters in 10x5, 10 in 10x6, from claude/bend-tricks) have a coal inlet each,
so side by side in one print they break P10. One coal inlet has to feed both halves. What stands in the way: a
linked phase or bridge tile takes items from every side but the one its link leaves by, so a smelter beside it
pushes silicon in. Only an armored conveyor refuses its sides, and it carries 11/s, less than the 15/s the
second half needs.

`dense grow` with `DRAIN=1` joins two prints with both coal inlets and then takes the second one down to nothing
while the search adapts. From two 10x6 it made `../candidates/k19-20x6.json` (6.32 tiles a smelter) and
`../candidates/k20-20x7.json` (7.0). Neither passes P12; REPORT.md says how far they get. Units of 19 also can't
be repeated in one print: 38 smelters would need one coal inlet at 30/s and one at 27/s, not twice 28.5/s.
