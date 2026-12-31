# Sources of the pulverizer proofs

`chk.sh gen` writes `model/Pulv*.bend` from here, `chk.sh NAME...` also checks the files named with `--verdict`.

`model/PressRound.bend` and `model/PressOrder.bend` are copied unchanged from `claude/bend2-graphite` a67eb18a.
`pre.py`, `clock.py` and `clock.bend` come from the same commit; the last two are changed for the pulverizer.

- `PulvClock.bend` (ALL PROOFS CHECK): what a working tick does to a craft, for both timings. `wound_over`: when a craft ends, the next
  one takes at most 40 ticks (41 under Float) and does not end in its first 39. `wound_on`: a tick inside a craft. `calm_on`: with
  waiting ticks left the craft does not end. It says nothing about belts, so it holds for every print with pulverizers.
- `PulvSums.bend` (ALL PROOFS CHECK): how far the work lags what is asked for, from the scrap in the pulverizer, on its belt and at
  the inlet. One law for each thing that happens (`stock_slide`, `stock_give`, `stock_work`, `stock_over`, `stock_day`, ...). No
  machine in it. `try_sums.py` runs the same sums on 400 random runs (tested, not proved).
- `PulvTurns.bend` (ALL PROOFS CHECK): each of the five blocks with turns has exactly one a tick, in any order.
- `PulvOne.bend` (ALL PROOFS CHECK): the states of the 3x1 and what is true of them all the time.
- `PulvCraft.bend` (ALL PROOFS CHECK): the pulverizer's own turn in the 3x1. `oven_turn`: idle, without power in the first tick, at
  work, or at the end of a craft, the state after it is a good one again. `goes_out`: sand goes through the unset sorter onto the belt below.
- `PulvIn.bend`, `PulvOut.bend` (ALL PROOFS CHECK): the turns of the belt that brings scrap (`give_scrap`: the sorter hands it to the
  pulverizer while that has less than ten) and of the belt that takes sand.
- `PulvLoop.bend`, `PulvFeed.bend`, `PulvTick.bend` (ALL PROOFS CHECK): all turns of a tick in any order (`loop`), the inlet's six rounds
  (`fills`), and the whole tick (`tick_ok`).
- `PulvAny.bend`, `PulvSold.bend`, `PulvToil.bend` (ALL PROOFS CHECK): all ticks. `PulvSold.runs`: under Nominal timing the sand sold
  is never more than 160 ticks of work behind. `PulvToil.runs`: under Float the pulverizer's full ticks of work are never more than 80
  behind. The two are made from one text (`ticks` in both sources).
- `PulvGate.bend` (ALL PROOFS CHECK): `gate_four`: a sorter or gate with a neighbour on every side, for any order of neighbours. For any print.
- `PulvMade.bend`, `PulvSize.bend`, `PulvUp.bend` (ALL PROOFS CHECK): the print, what it compiles to for every order, and the rates.
- `PulvFirst.bend` (ALL PROOFS CHECK): **`one_pulverizer : AnyUp(sand, the 3x1, 3/2 a second)`**, with no open argument.
- `PulvBest.bend` (ALL PROOFS CHECK): **`best_one`**: for every rate above 0 and up to 3/2 a second, one 3x1 is the best answer. The size
  limit comes from `FloorSand.sand_size`; the 27 `Floor*.bend` files and `KilnSize.bend` are copied unchanged from `claude/bend2-floor` e92e5fc3.

Laws for two pulverizers and more; none of them knows a print:

- `PulvShare.bend` (ALL PROOFS CHECK): how far each of two pulverizers lags that get their scrap by turns from one belt.
- `PulvSplit.bend` (ALL PROOFS CHECK): the same, by how much scrap is on its way and for whom its first is.
- `PulvExit.bend` (ALL PROOFS CHECK): two pulverizers that share one belt out through a sorter never hold more than two sand together
  (`holds_few`), so neither ever stops because it is full.
- `try_two.py` runs the whole invariant of the 4x1 on random arrivals (tested, not proved).
