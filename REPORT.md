FINISHED

# Session two: the k = 2 print of the table (p_k2_cost127, 2x6) keeps up, for every luck and supply

Proved in Bend: Behind.Steady for this print at every rate its row serves and every supply that holds the use.
NOT proved here: L.runs, L.keeps and Table.Runs(2n, q) themselves. A later message gave that last step, the
same for all prints, to model/KeepUp.bend (branch claude/bend-keep, not pushed yet when this was written).
model/SevenRuns.bend on claude/bend-seven does it for k = 7 from a claim of the form of row_keeps_up below.

## Proved: model/TwoRuns.bend and tests/model/tworuns.bend
`--verdict` prints ALL PROOFS CHECK for both (29 s and 57 s). No holes, no @unsafe, no assumed lemma.

law two_keep_up: for +r: R.Rate, +top: R.Le(r, R.Rate{3n, 0n}), +c: R.Rate, +s: R.Rate,
    +coal: R.Le(r, c), +sand: R.Le(R.scale(2n, r), s), +l: B.Luck
  H.Steady(start_at(c, s, M.Nominal{}, l), start_at(c, s, M.Float{}, l), r)
law row_keeps_up (in the test): for +r, +top: R.Le(r, Tb.most(2n)), +c, +s, +h: Enough2(r, c, s), +l
  H.Steady(start2(c, s, M.Nominal{}, l), start2(c, s, M.Float{}, l), r)
start_at(c, s, t, l) = L.start(L.Filed{}, Job{two_fed(c, s), t, l}); start2 has Tb.made(Tb.chosen(2n), c, s).
Enough2 = M.Both(r <= c, 2 r <= s). No upper bound on the supply is needed.
Steady says: under Nominal the work is never more than a constant behind the request, and the silicon never
more than a constant (400 ticks of work) behind the work; under Float the first again. Order: L.Filed only.

Used on the way, for any state, luck, timing and update order:
- step_eq(+x: Run) -> B.step(emb(x)) == emb(mstep(x)); init_eq: B.init of the job == emb(run0(t, l, c, s))
- silicon_eq, coal_eq, sand_eq, dial_eq, work_eq: the short machine reports what the model reports
- run_ok: the invariant Loop after all updates of a tick, in any order; tick_ok: State after a tick
- run_behind(~t, +e, +g, +x, +i: aimed(t, e, g, x)), run_sells: Behind and Sells, by counted_by and sells_by

model/Behind.bend is session three's, unchanged; it fits this print as it stands.
Legality for every request is in model/Table.bend (session codec), not here.

## Supply rule
Of the supply the proof uses only that it adds at least what is asked (feed_c, feed_s: `use`), and the law's
own feed for how arrivals enter the belt. Their core, feed_x.if, takes any backlog after the arrivals.
Not done: a lemma stated for arbitrary arrivals of 0 or 1 item; the law's feed isn't derived from one.

## Does gen.py carry over to a second print?
The method does, the script does not: explore/two/gen.py is written anew on its pattern.
- Kept: a short state, one closed form per block visit equal to B.visit, then the loop, feeds, tick, step_eq
  and init_eq. The lemmas on Which, perm and mscan carry over.
- Tied to the 4x2: one smelter at index 0, both inlet belts facing it, silicon entering the outlet at its start.
- New: gates (a give goes through one or two and may turn a flip bit), two smelters on one outlet belt, a side
  entrance to that belt. scan2 and emit_pick (a search over two neighbours) hold for any print.
- The invariant is new, has no deadlines and no list of rates: explore/two/INVARIANT.md. tail/*.py write its
  proof. The belts, feeds, ovens and order parts should fit other prints with new constants (not tried).

## Why this print
It is the table's row for k = 2. Coal and sand never share a belt, the gates hold nothing, silicon passes
them only to the outlet and turns no flip bit, and only four pairs of neighbour orders matter.

## Tested, not proved (explore/two)
- compare.sh: the Python machine equals model/Blocks.bend in 24 runs of 3,000 ticks.
- ghost.py: a first form of the invariant after every block update, 260 runs of 2,500 ticks (part of them on
  k2_6x2). whole.py: the form that is proved, 270 runs of 2,000 ticks, 100 of them at rates within 5 % above
  the use. Both timings, random requests and orders. No violation; two broken versions fail, as they should.
