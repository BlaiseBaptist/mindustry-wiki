INTERIM: session "handover", branch claude/bend-crossed (paused on request)

# Crossed: the lists of every maker, with no condition on crossed inlets

From t3/bend-laws-snapshot b1cb308efbaca2c91175b6c0acfd0d84bb0aac4a with claude/bend-chain 8ee8a43 merged; later the snapshot
a53d84931ae872dd098896c4c8259cbff46bf9e2 merged, whose model/Chain.bend is used unchanged. New: model/Crossed.bend, tests/model/crossed.bend.
Law.bend and Blocks.bend are unchanged. C = Chain, F = Final, L = Law, Y = Yield, X = Crossed.

## Proved in Bend, no open argument, no condition on `crossed` (model/Crossed.bend)
1. lists: L.works(q, d, n) -> C.maker(d, i) -> X.Lists(d, i)
   The coal, sand and silicon list of maker i. X.short2 is C.short with two additions, only at a crossed inlet: one more kind of step
   (a leap: from the phase conveyor on the inlet, or the outside one it aims at, to a block that covers the port's place or one of the
   4 places beside it), and a silicon list may also end at a block on an outlet that stands on or beside such an inlet.
   lists_legal is the same from B.legal(d, q).
2. fewlists: C.movers(d) <= 3 -> L.works(q, d, n) -> C.maker(d, i) -> X.FewLists(d, i)
   Each of the three lists then has one of the thirteen shapes of C.shapes().
3. share_makers: Y.Wants(q) -> 0 < n -> L.works(q, d, n) -> F.share_needs(q, n) <= C.makers(d)
4. contacts: L.works(q, d, n) -> C.maker(d, i) -> X.Contacts(d, i)
   Three blocks of the print, each a mover: one touches the maker and hands it coal, one hands it sand, one takes its silicon
   (they can be the same block). Given as Some side of B.touching(mover, smelter), and of B.touching(smelter, mover) for silicon.
5. all_needed: s <= F.share_needs(q, n), Y.Wants(q), 0 < n, L.works(q, d, n) -> s <= C.makers(d)
   With s = SharedSize.smelters_of(d) this is the condition of Flow.all_makers on claude/bend-flow: each smelter is then a maker.
What 1 does not say: that a crossed inlet brings nothing in. The lists allow the leap; whether it can feed a design is left open.

## Computed
tests/model/crossed.bend: 1 and 4 apply to `met` (tests/model/chain.bend), a design with a crossed inlet; one list is accepted and one
refused by short2, decided by the checker. No crossed design that really needs the leap was built.

## Unfinished
- `touches` of SharedSize.bend is not proved here. Session shared goes on with it in model/Flow.bend on claude/bend-flow; 4 and 5 are
  meant for it. Its smelters with exactly one free cell are handled there from the trails and need nothing from here.
- Not linked: that the mover in `contacts` is the second block of the list in `lists`. To go on in model/Crossed.bend: hands2 of the first step,
  where a leap onto a smelter has to be turned into a side contact.
- With at most three movers, no bound is proved on how many makers one mover can touch.

## Verdicts
`$BEND <file> --verdict` printed ALL PROOFS CHECK for model/Crossed.bend, tests/model/crossed.bend, model/Chain.bend and
tests/model/chain.bend. The other .bend files are the snapshot's, unchanged; a run over all of them was stopped by the pause, so they
are not checked again here.
