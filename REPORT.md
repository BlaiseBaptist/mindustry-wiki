NOT FINISHED: paused on request.
- Real check passed: `family_fails` (624 designs with a trail); LastBuiltTo.built_fails; final laws `dN_never` in all four frames for groups 00 and 01 of the 192 designs with two ways (LastEnd0..3_00, _01).
- Real check passed for the runs only (LastTwo0): groups 02 to 08 and 10 to 14.
- Quick check only, no --verdict yet: LastFromView, Places, Tail, Tiles, Cells, Phase, Slots, Plan, Built, Whole (from a listed view of drawing B to the written-out plan).
- Stopped while running: the real checks of group 02 (LastEnd2_02, LastEnd3_02). Unchecked: LastTwo0_09, 15, 16 and LastTwo1_02, LastEnd0..3_02.
- To restart them: explore/last/built/batch (ends.sh FRAME GROUP for each line of endjobs, two at a time, about 18 minutes each; ends.log has what passed).
- Next: `safe` for the end's stored link, then ports (dry, either, Outs) and the table from view to `dN_never`; then drawing C, whose inlets enter phase conveyors, and the 624 under SmallBuilt.

Before the pause: `family_fails` (624 designs with a trail) is proved. For the 192 with two ways the goal is now `SmallBuilt`: all fail in an order of our choice (computed), the proofs by running are begun (LastCanon). See SEAM.md.

Session last (branch claude/bend2-last). New: model/Last*.bend, tests/model/last*.bend, explore/last/. No existing file changed. 30 strip files (LastBoard, LastView, LastShape, LastEnds and others) are copied unchanged from claude/bend2-rest c4f3f68e. No @unsafe, hole or assumed lemma.

## Proved: part (b), a law for every tile order in place of the run (model/LastFamily.bend)
    family_fails(q, d, n, fam: LastSplit.Family(d), four: Last.Needs_four(q, n), w: L.works(q, d, n)) -> Empty      no open argument
Family(d): an inlet and a trail of blocks to an outlet, each handing its first item on, all within 39 ticks. Not through a sorter with an item set (SEAM.md).
Any design, tile order and inlet rates. Files: LastSplit, LastLead, LastQuiet, LastTrail, LastWay (one tick), LastTick (39 ticks),
LastStart (the start of any print), LastFamily. Verdict seen for each: ALL PROOFS CHECK. Generators: explore/last/gen/trail/.
Computed only: 208 of the 328 run-only candidates have such a trail.
LastCovered.bend: small_joined(c: Covered_small()) -> Small(), the last case for at most 23 tiles, which is all the size limit needs.
OPEN ARGUMENT Covered_small: a legal listed design of at most 23 tiles, all smelters needed, that passes `refuted`, is in Family or never works.
last_joined(c: Covered()) -> Last() is the same for boxes of any size.
## Computed: a counterexample to Last() (= Flow.Last), so `last_holds` can't be expected to hold
It says nothing of the size of the box. explore/last/wide_print.py runs an 11 x 5 print with a listed drawing and belts above the smelters. It is
legal at 4.55 silicon a second, needs all four smelters, and makes 4.55 at the least supply and 6 at full supply. No fault: 4 supplies
with 4 neighbour orders each over 30,000 ticks, more over 6,000. Not proved: that it runs for ever.
Uneven supply (explore/last/wide_json.py, sim2 of t3/finish-bend-proof): `adversary`, supply that never falls behind its rate, asked for 4.55: no failure
in 9.6 million (Nominal) and 15.8 million ticks (Float), nor with tiles reversed and in three random orders (5.7 million each). So Flow.Last looks false under
the official law as well. But don't build this print: after long pauses of coal alone it stays at 4.45 a second for good (`lumps`: 6 of 8 building orders at 6 coal and
11 sand, 3 of 8 at 4.55 and 9.1). With overflow gates 8 of 8 fail. Prove Small instead.

## Proved (model/Last.bend; S = SharedSize, F = Final, L = Law, Y = Yield)
    Last() = @q @d @n -> Y.Wants(q) -> 0 < n -> All_needed(q, d, n) -> L.works(q, d, n) -> Yes(S.listed(S.left_22(), S.drawing_of(d))) -> Empty
    All_needed(q, d, n) = Yes(1 + 30 * (smelters_of(d) - 1) <= F.units(M.split(q, n - 1)))        as in Flow, in the units of 0.05/s
    Rest() = Last() with one more premise: {refuted(d) == False}
    last_from(rest: Rest()) -> Last()                                                             OPEN ARGUMENT: rest
    last_refuted(q, d, n, want, pos, all, w: L.works(q, d, n), listed, ok: Yes(refuted(d))) -> Empty      no open argument
Rule.works implies L.works (works_steady), so both carry over to the official law. That step isn't written out here.

`refuted(d)` looks at nothing but the design, and holds for any blocks, tile order, inlet rates, mirror image and turn. It is one of:
- `starved(d)`: Handover's certificate leaves at most three smelters that get coal and sand and are rid of their silicon.
- `leaky_in`: an unlinked bridge or phase end hands its first item straight to an outlet belt, and past it at most three smelters can
  craft. This is the general argument, with no run in it. The end takes no silicon. If a raw item arrives it goes to the belt and
  out: a fault, and faults never end. If none arrives, three smelters are too few. Laws: LastFrame (what one block's update leaves
  alone in the others), bad_faults, paid_good, end_ample, leaky_fails.
- `spills_by`: one of five neighbour orders ends in a fault within 1,024 ticks at full supply (spills_fails). This covers longer ways out.
Also proved:
    refuted_fails, quick_fails(q, d, n, four: Needs_four(q, n), ok, w: L.works(q, d, n)) -> Empty          for any design, not only listed ones
    four_stand(d, listed) -> Yes(4 <= S.smelters_of(d));   needs_four: a listed design with all smelters needed needs four a copy
    share_four, three_do: a share of 91 units or more needs four smelters (strips had this in the old units)
    end_off, cut_off, run_off, begun, onward: the same refutations from a compiled design written out in stages, for the kernel
tests/model/last.bend, last_run.bend: six shuffled, mirrored or turned designs, each refuted for every request, copy count and inlet rate.

## Computed, not proved (Last.refuted compiled by Bend and run; explore/last/README.md)
- All 1,528 candidates of claude/bend-strips are refuted: 1,168 starved (624 of them also by an end), 32 by an end only, 328 by a run only.
- Again all 1,528, with the same counts, with tiles shuffled and the drawing mirrored or turned at random (one random placement each).
- 1,000 candidates with one to three random changes: 947 may be built, all 947 are refuted.
- 2,100 random designs with smelters at x = 0, 3, 5, 8, where the search has no candidate: 1,695 may be built, all are starved.
- The table's prints with four and five smelters are let through, as they must be.
So no listed design of at most 23 tiles is known that the test lets through. That is no proof.

## In progress: 192 of the 304 designs without a trail (SEAM.md has the split with cross)
Confirmed: claude/bend2-cheap's count of 304. In the 192 an inlet's first or second item goes into the long link, by a flip bit. Computed: all leak by tick 28 in every
order tried. The law for it (`twin_fails`) isn't written yet: a trail law with the bit and the inlet belt's exact state up to its second item.

## Missing, and where to pick it up
1. `Covered_small` in LastCovered.bend, the one open argument of `small_joined`. SEAM.md says how other laws plug in. Its parts:
   a. Every other listed design is starved or leaks: search (`covered`), then rest (from the print to the view on the strip).
   b. For the designs with a trail: give the trail for each view and prove `rushed`.
   c. No law yet: an underflow gate beside a phase end, the outlet at the gate only (rest counts 472 cases, all later than 39 ticks). It lets
      a raw item out once both smelters beside it are full of it: count what comes in against what two smelters use.
2. From Small to the official law: RuleRooms4.rooms_four on claude/bend2-rest.

## Verdicts seen on the final text (`bend FILE --verdict`: ALL PROOFS CHECK)
LastSplit, LastLead, LastQuiet, LastTrail, LastWay, LastTick, LastStart, LastFamily, LastCovered (all under model/, 30 to 105 s each).
LastGiven.bend, and tests/model/last_family1.bend and last_family2.bend: two shuffled designs refuted by family_fails (100 s each).
model/LastFrame.bend, model/Last.bend (80 s), tests/model/last.bend (95 s), tests/model/last_run.bend (90 s).
