PAUSED, unfinished: the 6x3 of cost 185 (k = 3) is NOT proved. The general law and Table.Runs(2n, q) are.

Branch claude/bend-keep: t3/bend-laws-snapshot b1cb308 with claude/bend-seven ac26ad8, claude/bend-three be5d9af and
claude/bend-two ace3864 merged. From claude/bend-more dc0dbf0 only SixByFourHalf.bend and SixByFourBelts.bend were copied: the
whole branch conflicts in Table.bend. Law.bend, Blocks.bend and Table.bend are not changed.

## Proved: the row for k = 2, model/RowRuns.bend (--verdict: ALL PROOFS CHECK, 68 s)
- runs_two(+q, +want: Y.Wants(q), fit: Supply.Fits(q)) -> Tb.Runs(2n, q). No other argument, no assumption.
- two_keeps() -> KeepUp(Tb.chosen(2n), Tb.most(2n)), from TwoRuns.two_keep_up. Pattern for other rows: same_two, steady_as.

## Ready: model/KeepUp.bend (--verdict: ALL PROOFS CHECK, 50 s)
- KeepUp(p, top), the claim: for every r with positive(r) and r <= top, every c >= r and s >= 2 r that the two inlet blocks carry,
  and every luck: Behind.Steady of the starts of Tb.made(p, c, s) at r.
- row_run(+k, one, all, +q, +ok: listed(k), +want: Y.Wants(q), fit: Supply.Fits(q)) -> Tb.Runs(k, q)
  one and all are both KeepUp(Tb.chosen(k), Tb.most(k)): write your def twice, `row_run(3n, mine(), mine(), ..)`.
- good_run: the same for any p with Tb.Good(k, p) and TwoPorts(p), giving Tb.RunsOf(k, p, q). TwoPorts is ({==}, c => s => {==}).
- copies_run(+p, +top, one, all, two, +caps: Caps(p, top), +q, +n, +want, fit, +shared: Shared(q, n, top)): any largest rate top.
- keep_up, copies_keep_up: the claim once, as a ~ argument. The kernel takes that only with a claim that is proved.
- Tests, ALL PROOFS CHECK each: tests/model/keepup.bend (SevenRuns.seven_runs from row_run; a largest rate of 3 for the 6x3; supplies
  below the use or above the caps, and sand before coal, are refused), tests/model/rowruns.bend, tests/model/sevenruns.bend.
- Hint: if the kernel says `out of fuel` where a start is only written differently, prove the two starts equal by {==} in a def of
  its own and rewrite with it (RowRuns.steady_as).

## Unfinished: KeepUp(Tb.chosen(3n), Tb.most(3n)), the 6x3 of cost 185
- Proved in Bend about this print: nothing yet. model/ThreeCheap.bend does not exist, so there is no Runs(3n, q).
- Computer-checked by tests only, no proof: the invariant in explore/three-cheap/INVARIANT.md (538 runs of 5,000 ticks and 168,394
  single ticks from made-up states, none breaks it). The simulator equals B.step over 304,000 ticks.
- To go on, in a new model/ThreeCheap.bend: coal and sand as in ThreeRuns.bend (session three), both outlets by SixByFourHalf.Half.
  Missing: the compiled parts for every luck, the state and its facts, what a visit to each smelter, belt and gate keeps, the update
  loop (Order.run_is), the feeds (Arrive.fill_is, Stock.line_fed), the end of a tick (Half.half_starts), the start, and Behind.Steady
  (Behind.counted_by, sells_by). Then row_run(3n, ..) gives Runs(3n, q), as in RowRuns.bend.
- When a smelter's silicon is refused, the proof needs Oven.Stuck; ThreeRuns.a_sent drops it, so keep it there.

## What was checked
- ALL PROOFS CHECK in the present tree: SixByFourHalf, SixByFourBelts, ThreeRuns (ThreeRuns is session three's, not a finished
  result), Arith and Arrive in model/; Inventory, Generate, Delivery, Ceiling, Objective, Optimize, Probe, PROOF and Search at the root;
  the drive.bend files in explore/, explore/fable-flow/trace.bend, explore/shared/idle.bend.
- KeepUp, RowRuns, SevenRuns and their tests checked on this branch earlier; no file they use changed since, not run again.
- Do not check: LAWS.bend and Serving.bend ("The code is incomplete"), explore/fable-floor/small/hand.bend, explore/two/head.bend
  (errors). None of them is from this task.
- A run over all 129 files was stopped after 20 by the pause: the others were not seen here.
