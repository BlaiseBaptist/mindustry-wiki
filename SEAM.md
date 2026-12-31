# Seam: who takes what is left of `LastSmall.Small` (session last, 31 December)

**Cheap's count is right** (claude/bend2-cheap 8589b2c). I ran LastSplit.rushed again on its 928 designs: the same file, line for line. 624 have a trail, 304 have none: 192 where an
item meets a gate or sorter with two sides that take it, 112 without a quick way out. So rest's 64 views without a trail were too few.

**The split:**
- **last: the 192.** All have one shape: B, an underflow gate X with its inlet over the start S of the long link, and beside X in column 7 a gate or sorter T with the other inlet.
  T hands its item to smelter 5 or through X to S, in turns, by a flip bit that only this inlet moves. So it is the first item in 96 designs and the second in the other 96 that goes
  to S, and from S on there is a trail as in Family. No counting law is needed. Computed: over 1,200 random orders of the updates each, all 192 have coal or sand on the outlet belt by
  tick 28 with the right neighbour order (explore/last/twin/leaks.txt); 39 is the limit.
  To come: `twin_fails(q, d, n, twin: Twin(d), four, w: L.works(q, d, n)) -> Empty`, Twin(d) a test on the compiled print like Family.
- **cross (rest): the 112.** They are the designs of rest's 64 gate views: 96 of B and 16 of C, the only outlet that a raw item can reach is at an underflow gate beside E.
  What I have for them is in explore/last/gate/README.md. In short, for each B pattern: a router that all the sand passes is too slow (at most 7.5 a second, 9 are needed), as
  is a router with coal over the link when the sand comes through it as well; the others at full supply take in more sand than 5 silicon a second, all the one belt outside carries, can use.
  C and the start-up: a search over every update order closes, with some 200,000 updates for C.
- Family for the 624: `family_fails` is proved; the trail for each leaf is still to be written down.

---

# The seam for Flow.Last, from session last

`family_fails` is proved (model/LastFamily.bend, `--verdict`: ALL PROOFS CHECK), with no open argument:

    family_fails(q, d, n, fam: LastSplit.Family(d), four: Last.Needs_four(q, n), w: Law.works(q, d, n)) -> Empty

It holds for any design, listed or not, any order of its tiles, any number of inlets and outlets and any inlet rates.
`Family(d)` is a pair: a `Trail{luck, k, path}` and `Yes(rushed(d, trail))`. `rushed` is a test that computes. In it
- luck is free. With it you choose which neighbour each router or bridge end serves first.
- k is the place of the trail's inlet in the compiled feeds. path is a list of blocks in the compiled site, outside bridges and belts included.
- the path ends in a belt that faces the outside's sink, or in the sink itself.
- each block hands to the next directly or through at most two gates or sorters. These are not in the path.
  Sorters and inverted sorters only with NO item set: one set to an item is never part of a trail. An overflow gate and an unset inverted sorter
  pass straight on; an underflow gate and an unset sorter count only if exactly one of their two sides can take the item (`way`).
- a trail starts at an inlet. A leak that starts at an unloader is not in Family: that is for Tap.no_tap (bend2-rest).
- blocks: belts, routers, linked phase conveyors with power, unlinked ends of bridges and phase conveyors. A linked plain bridge isn't covered.
- the waits add up to less than 39 ticks, and the inlet has given its first item by then: at full supply, so the design's own rates don't matter.

For the one shape in point 4 of explore/rest/SEAM.md (claude/bend2-rest 8af76c4: router, overflow gate, link or unset sorter beside the end)
this is the law asked for. To use it, give the trail for each view and prove `rushed`. That needs what the compiled design has at the
trail's places. `Needs_four` follows from `Last.needs_four` for a listed design that needs all its smelters.

Not covered: the underflow gate with the outlet at the gate only (472 cases by rest's count), and any leak later than 39 ticks.

## The join (model/LastJoin.bend, `--verdict`: ALL PROOFS CHECK)

    small_joined(c: Covered_small()) -> Small()          the one to use: LastSmall.Small, area at most 23
    Covered_small(): for a legal listed design d of at most 23 tiles that passes Last.refuted, all of whose smelters are needed:
        Family(d) | (L.works(q, d, n) -> Empty)

So each design may go either way. Tap.no_tap, a law for the underflow gate or any other law fits the right side.
`Small()` is LastSmall.Small with Flow.All_needed written out as Last.All_needed. Covered_small is the one open argument.
`last_joined(c: Covered()) -> Last.Last()` is the same without the area. It leads nowhere, see next.

## A counterexample to Flow.Last (computed, not proved)

explore/last/wide_print.py runs a print of 11 x 5 on the machine of model/Blocks.bend. Its smelters stand as in the third horizontal drawing of
left_22, belts run above them. It is placed and legal for one copy at 4.55 a second, listed, and needs all four smelters (91 units). It makes
4.55 a second at the least supply allowed and 6 at full supply, in every order of the neighbours tried, with no fault. So don't join to Flow.Last.
