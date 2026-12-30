NOT FINISHED: the prints for 1 to 6 graphite presses are found and tested; the Bend proof for one press is under way.

Proved (each file printed ALL PROOFS CHECK on its present text)
- model/PressRound.bend: bounds on what rounding to 24 bits leaves (rounded_over, rounded_upto).
- model/PressClock.bend: a press never takes longer than 90 ticks for a craft, Nominal or Float
  (wound_on, wound_over, calm_on, wound_start).
- model/PressSums.bend: the sums behind one press; the work never lags more than 180 ticks
  (stock_* for each kind of step, paid_*).
- model/PressOrder.bend, model/PressTurns.bend: whose turn it is, by counts instead of lists of orders.

Written, not checked in its present form
- model/PressOne.bend (states and invariant) and model/PressOut.bend (belt out, outside belt, sink)
  were one file that printed ALL PROOFS CHECK. The split into two has not been checked yet.

Tested or computed, not proved
- The six prints in tests/fixtures/banks/graphite (sizes 6, 10, 16, 20, 24, 30): in the simulator with
  uneven supply and in the real game (252 cases of 14,400 ticks, no difference).
- Neighbour orders: all for 1, 2, 3, 5 and 6 presses; for 4 presses only 100 of 2304.
- The invariant of the one-press proof: explore/graphite/proof/trial.py, 1600 runs of 6000 ticks, no
  violation, at most 119 ticks of work behind.

Next step
1. Check PressOne and PressOut: explore/graphite/proof/chk.sh NAME writes the model/Press*.bend files from
   the .src files (pre.py explains the shorthands) and runs bend --verdict. It expects bend in /opt/t.
2. The belt in: one lemma for offering its lead item to the press (taken: stock_give; full: stock_hold;
   not there yet: stock_slide), used for one, two and three items; the empty belt with stock_dry.
3. The press: idle (stock_wait), working (stock_work, wound_on), craft ends (stock_over, wound_over; the
   belt out is empty then by calm_on).
4. The loop over the turns (fuel: len(todo) + f0), the feed (stock_day, stock_load, stock_full), the tick,
   all ticks, and Up.AnyUp for the 3x2 print. Then "nothing smaller works", then two presses.

Also missing: explore/graphite/FACTS.md, the table in tests/fixtures/banks/graphite, the other orders for
4 presses, a test in tests/model, explore/graphite/verify.txt.
