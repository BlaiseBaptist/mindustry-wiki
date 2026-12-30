NOT FINISHED: work in progress on pyratite in the pyratite mixer, 1 to 6 mixers. No print is proved yet.

Kernel verdict (`--verdict`) seen: `model/PyraClock.bend` (a craft takes at least 80 steps under Float).

Only `--check-only` seen, the verdict is still owed:
- `model/PyraLine.bend`: what a visit does to a belt with items of one kind, for any print.
- `model/PyraTable.bend`, `model/PyraBelt.bend`: every state such a belt can be in, as a checked list, with the visits until it takes another item.
- `model/PyraOut.bend` (`scan_finds`): a maker finds the neighbour that takes its product, for every order.
- `model/PyraGate.bend` (`gate_gives`): an item given to a sorter or gate, said by where it goes.
- `model/PyraOne.bend`: begun. The 4x2 for one mixer (cost 89) in short, and that its three offers go into the mixer below 10 items.

Computed, not proved (search over all designs, small power node only, claude/bend2-finder): nothing smaller works than
8 tiles for one mixer, 12 for two, 18 for three, 24 for four. For six nothing below 32 found. See `explore/pyratite/results`.

Tested: `tests/fixtures/banks/pyratite/k1-4x2.json` and `k2-4x3.json` (every order, both timings, uneven supply, real game).

Next step: in PyraOne.bend the visits of the update loop. The invariant, with N/D the work asked per tick, Q = 40 D for lead
and sand and 80 D for coal, r the steps left of the craft, w the visits until the inlet belt takes an item, for each item:
  lag <= Q (stock + on belt) + D r + C + credit, and lag + N w <= Q (stock + on belt) + D r + C + 5 Q;
  lag <= B always; outlet visits left <= r; every block at most once in the update order, belts asleep only when empty.
C = 0 for coal and about 100 D to 280 D for lead and sand, B = 719 D. It is not yet tested on random states.
The sand belt of this print is a plain conveyor, so PyraBelt needs its list too (1576 states: look rows up in chunks).
Then: nothing below 8 tiles (FloorTouch.limit from claude/bend2-floor with 4 ports), two mixers, FACTS.md, PRINTS.md, more tests.
