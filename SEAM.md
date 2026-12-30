# The seam for Flow.Last, from session last

`family_fails` is proved (model/LastFamily.bend, `--verdict`: ALL PROOFS CHECK), with no open argument:

    family_fails(q, d, n, fam: LastSplit.Family(d), four: Last.Needs_four(q, n), w: Law.works(q, d, n)) -> Empty

It holds for any design, listed or not, any order of its tiles, any number of inlets and outlets and any inlet rates.
`Family(d)` is a pair: a `Trail{luck, k, path}` and `Yes(rushed(d, trail))`. `rushed` is a test that computes. In it
- luck is free. With it you choose which neighbour each router or bridge end serves first.
- k is the place of the trail's inlet in the compiled feeds. path is a list of blocks in the compiled site, outside bridges and belts included.
- the path ends in a belt that faces the outside's sink, or in the sink itself.
- each block hands to the next directly or through at most two gates or sorters. These are not in the path.
- blocks: belts, routers, linked phase conveyors with power, unlinked ends of bridges and phase conveyors. A linked plain bridge isn't covered.
- the waits add up to less than 39 ticks, and the inlet has given its first item by then: at full supply, so the design's own rates don't matter.

For the one shape in point 4 of explore/rest/SEAM.md (claude/bend2-rest 8af76c4: router, overflow gate, link or unset sorter beside the end)
this is the law asked for. To use it, give the trail for each view and prove `rushed`. That needs what the compiled design has at the
trail's places. `Needs_four` follows from `Last.needs_four` for a listed design that needs all its smelters.

Not covered: the underflow gate with the outlet at the gate only (472 cases by rest's count), and any leak later than 39 ticks.

## The join (model/LastJoin.bend)

    last_joined(c: Covered()) -> Last.Last()
    Covered(): for a legal listed design d that passes Last.refuted, all of whose smelters are needed:  Family(d) | (L.works(q, d, n) -> Empty)

So each design may go either way. Tap.no_tap, the underflow gate or any other law fits the right side.
`Last.Last()` is `Flow.Last()` with `Last.All_needed` written out. Covered is the one open argument.
