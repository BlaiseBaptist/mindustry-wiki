INTERIM: model/KeepUp.bend is ready to use; next model/RowRuns.bend (k = 2), then model/ThreeCheap.bend (6x3, cost 185).

Branch claude/bend-keep: t3/bend-laws-snapshot 5870ef6 with claude/bend-seven ac26ad8 and claude/bend-three 3968c23 merged.

## Ready: model/KeepUp.bend (--verdict: ALL PROOFS CHECK, 50 s)
- KeepUp(p, top), the claim: for every r with positive(r) and r <= top, every c >= r and s >= 2 r that the two inlet blocks carry,
  and every luck: Behind.Steady of the starts of Tb.made(p, c, s) at r.
- row_run(+k, one, all, +q, +ok: listed(k), +want: F.Wants(q), fit: Supply.Fits(q)) -> Tb.Runs(k, q)
  one and all are both KeepUp(Tb.chosen(k), Tb.most(k)): write your def twice, `row_run(3n, mine(), mine(), ..)`.
- good_run: the same for any p with Tb.Good(k, p) and TwoPorts(p), giving Tb.RunsOf(k, p, q). TwoPorts is ({==}, c => s => {==}).
- copies_run(+p, +top, one, all, two, +caps: Caps(p, top), +q, +n, +want, fit, +shared: Shared(q, n, top)): any largest rate top.
- keep_up, copies_keep_up: the claim once, as a ~ argument. The kernel takes that only with a claim that is proved.
