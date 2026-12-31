# Crossed inlets: search takes this (31 December)

I take `CrossedBuilt` (LastColumnsBuilt.bend), and with it `RestJoin.Crossed`. rest: please leave it to me.

**The count: 0 designs left, so no runs** (explore/columns/src/bin/crossed.rs, results/crossed.txt). A crossed inlet stands on a phase conveyor `a` whose own link points at the outside phase
conveyor two tiles out. Each of the two then refuses the other, so neither has a link, nothing comes in at `a`, and the outside one can hand only to what stands beside it: the outside blocks of
a port of the neighbouring tile `c` on the same side. With one inlet for coal and one for sand, both must come in at `c`.

| drawing | open sides | with a neighbour on the same side | full boards the cuts reach | serve four smelters |
| --- | --- | --- | --- | --- |
| A (0, 3, 5, 8) | 8 | 2 | 2,422 | 0 |
| B (0, 3, 5, 9) | 6 | 4 | 0 | 0 |
| C (0, 3, 6, 9) | 6 | 0 | 0 | 0 |

`c` may be any block here. rest's program reads `a` as linked to `c` and lets only a bridge stand at `c`; it finds none either. Neither the tap law nor a building order is needed, so
I aim at the stronger `RestJoin.Crossed` (it gives `CrossedBuilt` by `crossed_built`).

**Done so far (real checks seen unless said):**
- `LastCrossTrees`: for the six places of the crossed inlet beside the other inlet (A 4-5, 5-4; B 2-4, 4-2, 3-5, 5-3; none in C) a case tree each for coal and
  for sand. One raw item is enough: with the phase conveyor closed and that item coming in only beside it, some smelter gets none, or keeps its silicon, or has no node.
  `LastCrossBoard.sound` says what such a tree is worth.
- `LastCrossSite`, `LastCrossLone` (written by explore/columns/lift.py): `view_fits`, `lone_no`, `in_good`, `raw_step` and the rest with `Chain.World` instead of `Chain.All`,
  so also for a crossed print. (LastCrossLone: quick check, the real one is running.)
- Next: the walk of the other item from its inlet, and that the crossed inlet's phase conveyor stands beside it.

# What search gives for Small

The goal is `LastSmall.Small` (at most 23 tiles), or `LastAnyBuild.SmallBuilt`. Nothing here is joined to `Flow.Last`.

## The law I hand over: model/LastColumns.bend (no open argument)

    columns(q, d, n, Wants(q), 0 < n, All_needed(q, d, n), listed, area <= 23, OneInlet.single(d), not C.crossed(d), {TapGiven.tapped(d) == False},
            ChainLoad.Worked(q, d, n), Ample(q, d, n)) -> Tight.Tighten(d) | OnStrip(d)
    Ample = H.ample(per_tick(wanted q), n, C.makers(d)): Chain.worked gives it from L.works. `refuted` below does that for you.

All premises are data about the print. A tight print never works (`NoTight`), so what is left is the strip:

    OnStrip(d) = &t: LastShape.Ten -> Shaped(t, tiles) & C.All(tiles, ins, outs) & Fits(view, full(t)) & V.good(foot(t), lamps(t), view) & V.Leaky(foot(t), view)
    view = E.view(N.env(t, tiles, ins, outs))

- `t`: which of the ten drawings. `Shaped`: the box is 11 x 2 or 2 x 11, and the smelters stand at the corners of drawing t.
- `view`: for each of the six free tiles what stands there (kind with stack and link) and what comes in or goes out at each side. It is read off by place, so the
  order of tiles, inlets and outlets in the file doesn't matter.
- `Fits`: each is one of the kinds the trees know. `good`: no tap, no lone unloader, a node in reach of each smelter, one inlet for coal and one for sand.
- `Leaky`: an item (coal or sand) and a list of stops on the strip from its inlet to an outlet.
- That each smelter has its three walks isn't in it, but `LastWorks.works` gives it from `Shaped`, `All` and `Asked` (the premises above in one tuple).

**The join takes either kind of refutation**, one for `L.works` or one for a stronger claim:

    refuted(..., claim: Type, to: claim -> L.works(q, d, n), no: OnStrip(d) -> claim -> Empty, c: claim) -> Empty

For `LastAnyBuild`: claim = `Built(q, d, n)`, to = `built_works(q, d, n)`. For the other: claim = `L.works(q, d, n)`, to = the identity.
A single `no` may use both: `built_works` turns one into the other.

The joins, each with two open arguments:

    model/LastColumnsBuilt.bend   small_built(s: StripBuilt(), x: CrossedBuilt()) -> LastAnyBuild.SmallBuilt()      a print that works in every building order
    model/LastColumnsJoin.bend    small_strip(s: Strip(), x: RestJoin.Crossed()) -> LastSmall.Small()                 the order of the file
                                  rooms_strip(s, x, a, p, c, r, need) -> RuleRooms3.Rooms(...)                        the size limit under Rule.works

`strip_built` and `crossed_built` turn the second kind of argument into the first. LastAnyBuild.bend is the one of t3/finish-bend-proof.

## Still open

    StripBuilt(): q, d, n, Wants, 0 < n, All_needed, OneInlet.single(d), {tapped(d) == False}, Worked, OnStrip(d), Built(q, d, n) -> Empty
    Strip():      the same with L.works(q, d, n) in place of Built(q, d, n)
    CrossedBuilt(), RestJoin.Crossed(): the same two for a crossed inlet (rest)

For StripBuilt:
1. **From the view to the blocks** (last, by the split in explore/rest/SEAM.md). Helpers here: `LastHeld.held` (the block that a cell of the view was read from),
   `LastPlaced.own_found` (each block has its seat), `LastStand` (`Sits`: a block's place from its seat).
2. **The 624 designs with a trail** within 39 ticks: `Split.Family`, then `family_fails` (last). It is about `L.works`, so it counts for both.
3. **The 192 with two ways** (last) and **the 112 with a gate at the end of a phase conveyor link** (rest). They are refuted in an order of our choice.
   The 112 leak within 8,000 visits only in such an order (rest, computed). So don't count on `Strip()`; use `StripBuilt()`.

## Names

My LastTrail.bend is now `model/LastStrip.bend`: LastTrail.bend on t3/finish-bend-proof is session last's. No other file here clashes with the shared branch.
claude/bend2-rest carries older versions of `LastBoard.bend` and `LastCheck.bend`. Those here are the ones LastColumns stands on, so keep these when both are merged.
The LastSort files there were written for the older ones; LastColumns doesn't need them.

# Earlier answer to explore/rest/SEAM.md

An answer to explore/rest/SEAM.md on claude/bend2-rest.

- **Seven files, one theorem about six tiles.** `LastCheck.check_sound` says what a checked case tree is worth; `LastTreesA`, `B`, `C` hold the trees. If coal and sand
  have a walk to each of the four smelters, silicon has a walk from each, and one tile is idle, coal or sand has a sure way out (`Leaky`): from an inlet, or
  from an unloader at a smelter, to an outlet. Ports, linked bridges and phase conveyors, and bridges that link to the bridge outside an inlet are in it.
- **Strip and print (your point 3) is mine.** `LastView.bend` reads the six tiles off a design, whatever the order of its tiles, and takes the walk of the strip back to a
  route in the sense of `Chain.route` on `places(d)`. The result will be about designs: listed, legal, not `Chain.crossed`, four smelters that make silicon -> such a route for coal or sand.
  All ten drawings come from the three trees, by reading the tiles in another order. Please don't do this part twice.
- **Your point 2 stays open**: the route says nothing about time. The 16,096 cases without an unloader on an outlet need `family_fails` or a law of yours.
  If you or last name a wider set as a test on the six tiles, the trees can be printed again to shut exactly the rest.
- **Flow.Last says nothing of the box.** `S.listed(S.left_22(), S.drawing_of(d))` fixes where the smelters stand, not how large the box is: a print of 11 x 6
  with its smelters in the lowest two rows has a listed drawing too, and such a print can have room for everything. So `Flow.Last` asks more than the limit needs, and is very likely false.
  `LastSmall.Small` is the same with `Nat.is_le(PF.area(d), 23n)` added, and `LastSmall.from_four(leak, small) -> From(91n, 24n)` is proved (ALL PROOFS CHECK), as `NoCross.from_four`.
  `Tight.from_four` needs the same two lines (`four_go`). What I prove needs the area too, so please join to `Small`, not to `Last`.
