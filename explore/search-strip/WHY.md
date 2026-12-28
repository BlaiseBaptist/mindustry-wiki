# Why the strip works for every number of modules: what is argued, what is checked, what is open

Status words: ARGUED (from model/BLOCKS.md, no Bend proof), CODE (checked by a program for this print), SAMPLED (some orders
only), OPEN. Nothing here is proved in Bend. **S7, the working of the module, is not established, so the family isn't either.**

## The print
Half `H` = pieces/half.txt, 12x5, 10 smelters. Module `M` = `H` and its mirror image with the last column in common: 23x5, 20
smelters. Strip(n) = n copies of `M` side by side: 23n x 5, k = 20n, area 115n = 5.75k, cost 2106n; n <= 5, as 23n <= 128.
`strip make K` builds it. No end pieces exist yet, so only k = 20, 40, 60, 80, 100.

## Statements
**S1 Inlets (P10). ARGUED.** k = 20n needs n coal and 2n sand inlets; `M` has 1 and 2, all phase conveyors on the north side. At
w = 30n silicon/s all are full: coal 30/s, sand 30/s each. A phase conveyor carries no more, so P11 leaves ONE supply per module.

**S2 Lower rates.** For 30n - 1.5 < w < 30n one coal and one sand inlet get the rest: coal from w - 30(n-1) (over 28.5) to 30, and
sand from 2w - 30(2n-1) (over 27) to 30, each separately. All other modules keep full inlets. So `M` must be checked at two kinds of rate:
all full (S7a), and one coal and one sand inlet anywhere in those ranges, either sand inlet being the partial one (S7b, OPEN, never run).

**S3 No item crosses a seam. CODE + ARGUED.** `inert` in src/main.rs says for two neighbouring tiles that neither can ever give to or take
from the other; `glue` refuses a seam where it fails for a row. The seam of Strip is, from north to south: smelter|smelter
(rows 4, 3), node|node (row 2), smelter|smelter (rows 1, 0). Lemmas needed: a smelter refuses silicon and gives only silicon; a node neither
gives nor takes. No bridge, phase link or belt of `M` leads over its own edge.

**S4 A neighbour that never accepts leaves no trace. ARGUED.** Giving in turn skips it and comes back to the same choice (BLOCKS.md,
"Neighbor order"). So the extra neighbours at a seam change nothing for any neighbour order, and the orders of Strip(n), restricted to one module, are
orders of `M` alone. Nodes and smelters at the edge touch no unloader of the other module.

**S5 Power crosses, and nothing else does. CODE for n <= 5.** The nodes at (0,2) and (22,2) of `M` touch those of the next module, and touching nodes
are one network. Inside `M` nodes have 3, 4, 4, 2 links (limit 10, range 6), and all 20 smelters are on. The grid joins the node (0,2) of
the first module. Induction: Strip(n) powered and `M` powered from its node (0,2) give Strip(n+1) powered. Supply is assumed ample.

**S6 Update order: the one thing that can still cross. OPEN.** Copies are placed one after another, so inside each module the order
is that of `M`. But when a conveyor has been empty for 60 ticks, the game moves the LAST building of the whole list into its place: a belt of
module 1, or any belt on the map, can so reorder module n. `M` has three belts (the outlets at the south) and each outlet has one outside.
Two ways out: (a) show S7 for every update order and for every change of it; (b) replace the belts and assume none outside sleeps. After a belt has carried an
item in every 60 ticks it never sleeps again, so with (b) for the start only, finitely many orders matter. S7 was sampled with 8 orders of the tiles.

**S7a The module alone at full inlets. SAMPLED, with losses.** Claim wanted: for every neighbour order, counter start and update order, `M` loses at most
L smelter ticks in T ticks, L <= c + dT, only silicon leaves. Seen (results/module-tests.txt, 100 orders for a, 100 for b, 40 for c): nothing
but silicon left; most orders lose under 20 of 720,000 ticks in the last 600 s of 2400 s, but the worst keep losing: d is 0.27 smelter for a (29.60/s
instead of 30), and b once made only 29.50/s. These runs were made on prints/k20-23x5-*.json. In pieces/half.txt an idle
unloader at (0,2) of version a is a node (S8); that version itself was not run beyond 2 seconds.

**S7b The module with a partial coal and sand inlet. OPEN.** Never run.

**S8 The tile at (0,2) did nothing. ARGUED.** In version a it is an unloader set to silicon that touches two smelters and an unloader; none of them accepts
silicon, so it never moves an item. A node there gives the same run, up to its place in the update list (S6).

**S9 The shared coal inlet is inside `M`, so no induction step sees it.** If a proof wants to check only halves: the inlet at (11,4) hands items in turn, up
to one a tick, to the two underflow gates beside it and the inverted sorter below. Its interface would be: over any long time a half that never refuses coal
gets at least 15/s of the 30/s, whatever the other half does. The half must then work for every coal pattern of 15 to 30/s. This is NOT enough as it stands:
column 11 also has a sorter, an unloader and an outlet belt that touch both halves. So check `M` as a whole.

**S10 Gluing. ARGUED from S3 to S6.** If no item crosses, power is ample and each module keeps an order for which S7 holds, then the state of Strip(n+1) is the pair of
the states of Strip(n) and of `M` after every tick, by induction on ticks. So output(n+1) = output(n) + output(1).

**S11 Losses add up.** If S7 holds with c and d (ticks lost, in smelters) for `M` and c', d' for an end piece, Strip(n) with it makes at least
1.5 (20n + r - nd - d') silicon/s, less a constant number of items: (nc + c')/40 and what the blocks hold. A request w is served only if the whole loss is under
the spare part of its step: 1.5 (nd + d') <= 1.5k - w. With d = 0.27 one module serves up to 29.60/s and five up to 148.0/s, below the last step
(148.5, 150] entirely: then five modules don't pay. With d = 0 for all orders they serve everything. So d must go to 0, or shrink like 1/n.

## End pieces for the other remainders (design only, nothing searched)
Caps E_1 .. E_9: s smelters, the first column equal to column 11 of `H` (with the coal inlet), one sand inlet, an inert outer edge, working at every supply
of P11. For r = 1..9 the end piece is E_r with its outer edge to the modules; for r = 10 it is `H` alone; for r = 11..19 it is E_(r-10) joined to `H` in the
common column, `H` towards the modules, one coal inlet for both and the partial sand inlet in the cap. If E_s has w_s columns (common one included):
area(20n + r) = 5 (23n + e_r) with e_0 = 0, e_r = w_r, e_10 = 12, e_(10+s) = w_s + 11; cost likewise 2106n + the cost of the end piece.
