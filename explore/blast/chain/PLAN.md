# A print with two kinds of machine keeps up: how the proof goes, and what of it holds for any two kinds

The example is the 4x3 of model/BlastChainPlant.bend: P the pyratite mixer makes what B the blast mixer takes, P and B touch.
The law is `chain_any` (model/BlastChainAny.bend). invariant.py ran the invariant below for 17 runs of 12000 ticks before it was proved.

## The invariant between two ticks

The request asks N units of work a tick of each machine, a step of a machine is J >= N units, a craft is 80 steps.

- nP, nB: the steps made so far. kP, kB: the crafts. rP, rB: steps left. One function `walk` gives crafts, progress and steps left from
  the number of steps, for both machines (BlastChainClock): so to compare the two machines it is enough to compare nP and nB.
- lagP = Sa - nP J <= 719 J and lagB = Sa - nB J <= 801 J, Sa all that was asked so far. The sum of all that: constants 719 and 801
  ticks of work, and 14 blast compounds for the sales.
- Each raw item: what lies in the machine, on its belt and outside covers the lag of the machine that takes it (PyraIn.In, one for each belt).
- Between the machines: kP = kB + y + e (y waits in P, e lies in B). While something waits in P, B has enough for 800 ticks (Pot).
  B without it: kP = kB, so nP <= nB + 81, and lagB <= lagP + 82 J. P full: kP >= kB + 10, so nP >= nB + 721, and lagP is small.
  So the machine that waits for the other is never the one that is furthest behind by more than that.
- B keeps no blast compound between ticks (it goes through the sorter at once), so what is sold is kB less what is on the outlet belt.

## What holds for any two kinds

As it stands, with crafts of 80 ticks, one item of P for a craft of B, room for 10 of each:
- BlastChainStore.bend and BlastChainClock.bend, the whole files.

For any two kinds, without a word changed:
- BlastChainRuns.bend: `step_sum`, `work_end` (sums over a run). BlastChainClose.bend: `work_done` (any constant K), `front1` to `front3`,
  `above`, `four_settle` (four inlets with any rates), `less_none`.
- BlastChainSteps.bend: `scan_none` (a search among neighbours that finds nothing).
- BlastChainBoth.bend: all up to `start_lacks`, and BlastKind.bend (no machine of a kind, no work of that kind). ChainLaw.crews of
  claude/bend2-chains2 says more (enough machines of each kind): use that one.
- What a request is and which machines can take part: ChainLaw.bend and ChainWays.bend.

The same shape, with other numbers:
- another craft time: gen_clock.py and gen_store.py have 80 written in; two different times need two `walk`s, and "81 steps ahead" and
  "721 steps ahead" become sums over the two times.
- m items of P for a craft of B: kP = m kB + y + e, and the lag of B grows by m crafts of P.
- `sold_end` and `sold_done`: 319 = 79 + 80 x 3 (three items on the outlet belt), 14 = (801 + 319) / 80.

Only for this print: Plant, Order, Steps, Loop, Mix, Feed, Whole, Next, Start. The generators (gen_*.py) take the belts from tables (LN in
gen_loop.py, INL in gen_whole.py: which belt, which item, which machine, which speed), so another print with one machine of each kind that touch, and a
belt for each inlet, needs new tables and new `Steps`. A belt between P and B is not covered: then `Pot` needs the belt's items too.

## Order of the files

Plant, Order, Clock, Steps, Store, Loop, Mix, Feed, Whole, Next, Runs, Start, Close, Any, One. Each gen_X.py writes model/BlastChainX.bend
(gen_any.py writes Close, Any and One); names.py and ../fill.py fill in the arithmetic.
