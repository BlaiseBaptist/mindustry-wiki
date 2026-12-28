INTERIM: the general law and Table.Runs(2n, q) are proved; next model/ThreeCheap.bend (6x3, cost 185).

Branch claude/bend-keep: t3/bend-laws-snapshot b1cb308 with claude/bend-seven ac26ad8, claude/bend-three 3968c23 and
claude/bend-two ace3864 merged. Wants and Enough moved from Final to Yield there; SevenRuns.bend and its test follow.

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
