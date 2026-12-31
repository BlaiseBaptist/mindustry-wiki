NOT FINISHED: everything is written, but the real verdict on SwapBuilt.bend (four_built) is still running; it has only passed the quick check.

Renaming is harmless (branch claude/bend2-rename, from t3/finish-bend-proof). No new law has an open argument.

## Proved

`model/SwapAny.bend`, law `any_names`: for every request q, design d and number of copies n, every order us of d's tiles
and every order os of its outlets (`LastAnyBuild.rearranged`, `outlets_mixed`):

    simple(tiles_of d)  and  L.works_built(q, d, n)   give   L.works_built(q, Lb.laid(d, us, L.inlets(d), os), n)

`simple` means at most one power node and no plastanium conveyor. It is a check a program can run, not an assumption.

`model/SwapBuilt.bend`, law `four_built`: the 6x4 with four smelters has cross's `Built`:

    Y.Wants(q), Supply.Fits(q), Tb.Covers(q, 120n * n)   give   Lb.Built(q, Tb.design_of(Pr.four(), q, n), n)

These are the conditions of `BuiltBig.four_any_order`. So the 6x4 works at every such rate, in whatever order its blocks
and those outside its ports are built, and in whatever order the file lists its tiles, inlets and outlets.

On the way:
- `SwapLaw.tile_swap`: two tiles next to each other in the file change places.
- `SwapOutlet.outlet_swap`: the same for two outlets.
- `SwapFeeds.flip_tick`, `serves_same`, `busy_same`, `silicon_ever`: a coal and a sand feed into two different bridges
  or phase conveyors commute, for ever, at any rates.
- `SwapFour.four_inlets`: the 6x4 with its inlets in the other order, at any two rates of its inlets.

The route is swaps of two neighbours: one running plant with places z and z+1 exchanged is the other, and `B.step` keeps
that (`SwapStep`). `SwapAny.sort` chains the swaps to any order.

`model/LastAnyBuild.bend` and `model/LastSmall.bend` are unchanged copies from claude/bend2-rest, commit aaad06ca.

## Where the order of the file does show

- Two power nodes. A node's settings drop the links other nodes made to it, so if a link is named from one end only,
  the order of the nodes decides whether the smelter has power (`tests/model/rename.bend`, a 4x2; both orders are legal).
  With every link named from both ends this should not matter, but it needs a second relation between the two plants,
  because the rows of links differ while they are made. Left out, as agreed.
- Plastanium conveyors. The game decides which load and unload while placing them, so they are left out as well.
- Inlets. Two feeds that wake sleeping belts in one tick put them into the update order one after the other. In the 4x2
  with slow feeds the update order then differs after 122 ticks (`tests/model/rename_ports.bend`).

## Missing

- Inlets in another order, for prints other than the 6x4. Open: the machine can run differently, and whether the law can
  then fail is not known. No print is known where it makes a difference. For a print whose two inlets feed bridges or
  phase conveyors, start from `SwapFeeds` and copy `SwapFour`.
- `BuiltRule` for the 6x4. Only `Built` is proved. `any_names` speaks of `Law`; the same steps would have to be done for
  `Rule.works_in`.
- `Built` for other prints of the table. Their tiles and outlets are covered by `any_names`, their inlets are not.

## Only computed

`explore/rename/four_ports.bend`: the 6x4 with its inlets exchanged against the renumbered original, 1500 ticks, no
difference. It is now also proved. The programs in `explore/rename/` write `Swap*.bend` files or looked for counterexamples.

## Verdicts seen (`bend FILE --verdict`, ALL PROOFS CHECK, on the final text)

Swap, SwapStep, SwapNear, SwapParts, SwapSite, SwapStart, SwapInit, SwapBegin, SwapKind, SwapRun, SwapLegal, SwapLaw,
SwapOuter, SwapOutlet, SwapFeeds, SwapFour, LastAnyBuild. SwapAny: seen before a comment line was added, running again. Still running: SwapBuilt,
tests/model/rename_any.bend.
