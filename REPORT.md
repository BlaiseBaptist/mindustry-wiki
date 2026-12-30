FINISHED for the task as set: rules, smaller tier 1 and 2 prints, and the proof for one factory with one tier 1 unit. Nova is only half proved.

Session "units": unit factories on Serpulo, game v160.9.

## Proved (`bend FILE --verdict` printed ALL PROOFS CHECK for all seven files in `explore/units/verify.txt`)
- `one_factory` (`model/UnitBest.bend`): for u = dagger, crawler, flare, mono, risso or retusa and every request r with
  r x (time + 18 ticks) <= 1 unit: `works(u, r, print(u))` and `Best(u, print(u))`. The print is 4x3: the factory, one conveyor for each item, a small node.
  - works: it is legal, and for all guarantees that are enough (amount x r at each inlet), all arrivals that keep them (`AnySupply.settles`)
    and any update order in any tick, r x ticks <= units out + c. c doesn't depend on the arrivals; it is 3 units + r.
  - Best: no legal print of u in any number of copies has a lower score, or the same score in fewer copies, or both the same at a lower total cost.
- `twelve_tiles`: every legal print of every tier 1 unit, nova too, covers at least 12 tiles.
- `least_cost`: every legal print costs at least the factory + 8 + 1 for each item (dagger 260).
- `keeps_up`: the running half alone, for any unit whose numbers pass `fits`.
- No open arguments, no @unsafe, no holes.

What the law says and leaves out (`model/UnitLaw.bend`):
- Legal: everything inside the box, nothing overlaps, a factory with the plan, an inlet block at the edge for each item, and a power node of the
  print's own, small or large. The size limit uses that node. Rivals only have to be legal, not to run, so the limit is stronger than needed.
- The run assumes a free exit, full power and unit limit not reached. The exit must not face west: there the first walking unit takes 14 ticks more.
- `UnitMachine.bend` is my model of the game, not derived from `Machine.bend`. It is compared, not proved, to be the game (below).

## Tested against the game
- `model/UNITS.md`: the rules (capacity, hand-over, blocked exits, unit limit, times); 32.3 million machine ticks, no difference
  (`explore/units/UnitRules.java`). Rules marked *read* there were only read in the source.
- `tests/unit-traces.mjs`: `UnitMachine.bend` on the proved prints, 432,000 ticks, no difference. It found that the update order changes while a
  print runs (idle conveyors sleep); the law was changed to allow every order.
- 66 smaller prints in `tests/fixtures/units/`, each at 8 or more supply patterns and build orders, 72,000 ticks: all pass.

## Smaller prints (`explore/units/TABLE.md`, before and after)
- 238 offers of the calculator for tier 1 and 2: 199 beaten by score, 6 more by cost at the same score, 33 not. Scores fall to 59% on average.
- Whole trees at 1 a minute: mace 75 -> 35, pulsar 80 -> 35, horizon 70 -> 30, minke 90 -> 36, atrax 48 -> 30, poly 48 -> 35, nova 40 -> 18, risso 55 -> 24.
- Bought parts: tier 1 20-30 -> 12 (nova 15), tier 2 44-50 -> 24.
- Tiers 3 to 5: listed only. Factories and reconstructors fill 13-56% of those boxes, so there is much to gain.

## Computed only
- "Nothing smaller" for nova (3x5) and for everything but the six proved units: the lister found none in smaller boxes, with its own choice of blocks
  (small nodes only, no large ones). Boxes marked partial in `results/search*.log` were not listed to the end.

## Missing, and where to pick it up
- Nova: 12 tiles are proved, its print has 15. To show: 3 inlets, a node and a factory don't fit in 12 tiles (4 blocks beside a 3x3 in 3 tiles), nor in
  13 or 14. `keeps_up` already covers its running; `plain` and `print` need a box for three conveyors.
- Prints with two or more factories, reconstructors or smelters have no law yet. `UNITS.md` has the hand-over rules for it.
- Whole trees at high rates (mace, atrax, horizon at 3.9 and more; nova 3 to 5.8; risso and minke from 1.4) need search with 2 factories per tree.
- The calculator doesn't use the new prints.
