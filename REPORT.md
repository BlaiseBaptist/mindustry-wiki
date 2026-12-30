NOT FINISHED. `Last` is proved for every design that fails a computable test (`Last.refuted`). That every listed design fails it is open.

Session last (branch claude/bend2-last). New: model/LastFrame.bend, model/Last.bend, tests/model/last.bend, tests/model/last_run.bend,
explore/last/. No existing file changed, no file copied from another branch. No @unsafe, hole or assumed lemma.

## Proved: part (b), a law for every tile order in place of the run (model/LastFamily.bend)
    family_fails(q, d, n, fam: LastSplit.Family(d), four: Last.Needs_four(q, n), w: L.works(q, d, n)) -> Empty      no open argument
Family(d): an inlet and a trail of blocks to an outlet, each handing its first item on, all within 39 ticks (SEAM.md says how to use it).
Any design, tile order and inlet rates. Files: LastSplit, LastLead, LastQuiet, LastTrail, LastWay (one tick), LastTick (39 ticks),
LastStart (the start of any print), LastFamily. Verdict seen for each: ALL PROOFS CHECK. Generators: explore/last/gen/trail/.
Computed only: 208 of the 328 run-only candidates have such a trail.
LastJoin.bend: last_joined(c: Covered()) -> Last(). OPEN ARGUMENT Covered: a legal listed design, all smelters needed, that passes `refuted`
is in Family or something else shows that it never works. What it still needs: `covered` from search, the way from print to view from rest,
and a law for

## Proved (model/Last.bend; S = SharedSize, F = Final, L = Law, Y = Yield)
    Last() = @q @d @n -> Y.Wants(q) -> 0 < n -> All_needed(q, d, n) -> L.works(q, d, n) -> Yes(S.listed(S.left_22(), S.drawing_of(d))) -> Empty
    All_needed(q, d, n) = Yes(1 + 30 * (smelters_of(d) - 1) <= F.units(M.split(q, n - 1)))        as in Flow, in the units of 0.05/s
    Rest() = Last() with one more premise: {refuted(d) == False}
    last_from(rest: Rest()) -> Last()                                                             OPEN ARGUMENT: rest
    last_refuted(q, d, n, want, pos, all, w: L.works(q, d, n), listed, ok: Yes(refuted(d))) -> Empty      no open argument
Rule.works implies L.works (works_steady), so both carry over to the official law. That step isn't written out here; works_steady asks
for the Rule.works fact twice.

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
tests/model: six designs in shuffled tile orders, mirrored and turned, each refuted for every request, copy count and inlet rate:
three by an end, two starved, one by a run of 33 ticks. Each costs the kernel a few seconds; strips needed 25 s or more.

## Computed, not proved (Last.refuted compiled by Bend and run; explore/last/README.md)
- All 1,528 candidates of claude/bend-strips are refuted: 1,168 starved (624 of them also by an end), 32 by an end only, 328 by a run only.
- Again all 1,528, with the same counts, with tiles shuffled and the drawing mirrored or turned at random (one random placement each).
- 1,000 candidates with one to three random changes: 947 may be built, all 947 are refuted.
- 2,100 random designs with smelters at x = 0, 3, 5, 8, where the search has no candidate: 1,695 may be built, all are starved.
- The table's prints with four and five smelters are let through, as they must be.
So no listed design is known that the test lets through. I looked for one and found none. That is no proof.

## Missing, and where to pick it up
1. `Rest`: no listed design that works passes the test. Six free tiles with some 60 block settings each, times ports, links and
   tile orders, are too many for the kernel one by one. It needs two things:
   a. A proof that any other listed design is starved. Today this rests on the search of explore/shared and explore/strips.
      Handover.marks give the certificate; what is missing is a case split over the free columns. The outermost smelter touches one gap
      of two tiles, which must bring coal and sand and take silicon.
   b. For the 328, a law instead of a run, as a run is for one tile order. They are chains: bridge end after bridge end, then a router
      or gate before the outlet (208 of the 328 by a static check that isn't in Bend); in the other 120 the leak depends on timing.
      `placed`, `Room` and `seen` in LastFrame are written for one end and one belt. Allow a list of blocks in place of the one belt.
2. The kernel has checked six designs, not all candidates. With tests.py this is a few seconds each for the 1,200, but for one tile order each.
3. SharedSize.least_go asks for `last` only where the flow fact holds too; that is the task of other sessions.

## Verdicts seen on the final text (`bend FILE --verdict`: ALL PROOFS CHECK)
model/LastFrame.bend, model/Last.bend (80 s), tests/model/last.bend (95 s), tests/model/last_run.bend (90 s).
