FINISHED: all four pieces of the task check. 0 to 4.5 silicon a second has no open argument left; 4.5 to 6 still needs `Flow.Last`, and 6 to 7.5 that the 7x4 keeps up (AnyUp).

# The best silicon prints up to 7.5 a second (branch claude/bend2-core4, from t3/finish-bend-proof d0d4e92)

w is the silicon a second. "Best" is `RuleNamed.Best(q, d, a, n)`: n copies of d meet the official law `Rule.works` for q, d has a tiles, and no design in any number of copies that meets the law scores lower, or as low with fewer copies. Each law is for every request `{w, c, s}` with coal c >= w and sand s >= 2w. One copy is always enough.

| w | Print | Tiles | Cost | Open |
| --- | --- | --- | --- | --- |
| 0 < w <= 3/2 | 4x2 | 8 | 66 | nothing |
| 3/2 < w <= 3 | 2x6 | 12 | 127 | nothing |
| 3 < w <= 9/2 | 6x3 | 18 | 192 | nothing |
| 9/2 < w <= 6 | 6x4 | 24 | 310 | `last: Flow.Last()` |
| 6 < w <= 15/2 | 7x4 | 28 | 440 | `five: AnyUp(FiveBelt.five(), rate(150n))` |

## Proved

`model/RuleClosed.bend`, everything put together:
- `answers_free(w, c, s, some: 0 < w, le: w <= 9/2, coal, sand) -> Best({w, c, s}, design_for(w), tiles_for(w), copies_for(w))`. No open argument.
- `best_6x3(w, c, s, more: 3 < w, le: w <= 9/2, coal, sand) -> Best({w, c, s}, six_by_three(w), 18, 1)`. No open argument.
- `best_6x4(last, ...)` for 9/2 < w <= 6, 24 tiles; `best_7x4(five, ...)` for 6 < w <= 15/2, 28 tiles.
- `answers(w, c, s, some, le: w <= 15/2, coal, sand, left: Left(smelters(w)))`: as answers_free. `Left` is Unit up to 9/2, then Last, then AnyUp of the 7x4: each w asks only for what its own range needs.

`model/RuleLeak.bend`: `no_tight : Tight.NoTight()`, no open argument. It joins `LeakGiven.set_up` (session cross) and `LeakRun.leak_run` (session leak).

The same before NoTight is put in:
- `model/RuleAnswers.bend`: `design_for`, `tiles_for`, `copies_for` as functions of w; `answers(..., open: Open(w))` and `answer_all(tight, last, five, ...)`.
- `model/RuleCertain3.bend`: `best_6x3(tight, ...)`; `best_three(p, tiles, good, two, claim, tight, ...)` for any print p of 18 tiles with `Good(3n, p)`, `TwoPorts(p)`, `AnyUp(p, rate(90n))`. It asked for NoLeak before.
- `model/RuleCertain4.bend`: `best_6x4(tight, last, ...)`, design written out; `best_four` for any print of 24 tiles with `Good(4n, p)`, `TwoPorts(p)`, `AnyUp(p, rate(120n))`.
- `model/RuleCertain5.bend`: `best_7x4(claim, tight, ...)`, design written out; `best_five` for any print of 28 tiles with `Good(5n, p)`, `TwoPorts(p)`, `AnyUp(p, rate(150n))`.
- `model/RuleStep.bend`: the part they share, for any number of smelters k (`step`, `floor_step`, `more_than`).

`explore/core/answers.py` writes RuleCertain3, 4 and 5. Nothing in this report is only computed.

## Copied unchanged

- claude/bend2-four 9893016: Four*, PhaseEnd, PhaseLink. claude/bend2-three 13b2e6a: FiveBelt.
- claude/bend2-cross c13c59f: Tight, Beside; 69bddcc: LeakGiven and what it needs. claude/bend2-leak ff69d77: LeakRun and what it needs.
- RuleRooms3 is not copied: RuleTop.rooms_over with Rooms3 and Tight gives the same rooms.

## Missing, and where to pick it up

1. `Flow.Last` (none of the ten drawings of `SharedSize.left_22` works): claude/bend2-last has `last_from(rest)`. A proof goes into `RuleClosed.best_6x4` and into `answers` for 9/2 < w <= 6.
2. `AnyUp(FiveBelt.five(), Table.rate(150n))`: claude/bend2-three and claude/bend2-five. It goes into `RuleClosed.best_7x4`. If another print of 28 tiles is proved instead, `RuleCertain5.best_five(p, ...)` takes it as it is.
3. Cost isn't part of these laws. Whether a cheaper print of the same area and copies exists is a separate question.

## Verdicts seen

`bend FILE --verdict` printed ALL PROOFS CHECK on the final text of RuleStep, RuleCertain3, RuleCertain4, RuleCertain5, RuleAnswers, RuleLeak and RuleClosed, and of the tests rulecertain3, rulecertain4, rulecertain5, ruleanswers and ruleclosed.
The copied files were not run on their own here. An earlier run of RuleCertain4 beside other checks was killed for lack of memory; run alone it passed. Each takes 2 to 6 minutes; the largest (RuleClosed) left under 3 GB of 16 free, so run them one at a time.
