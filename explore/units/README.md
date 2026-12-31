# Smaller unit prints

- `UnitLab.java`, `lab.sh`: runs prints in the real game (server-release.jar of v160.9) under uneven supply, in random build orders.
- `UnitRules.java`: compares the rules of [model/UNITS.md](../../model/UNITS.md) with the game after every tick. `MAIN=UnitRules sh lab.sh`
  (`-Dticks`, `-Dtiers`, `-Dseed`).
- `find/`: lists prints in a box whose items can reach where they are needed (Rust, no dependencies). `search.py` goes through the boxes by
  area and lets the game decide.
- `offers.mjs`: what the calculator offers, for all 35 units, whole trees and with bought parts.

A print file: `PRINT name width height unit units-a-minute`, then `B block x y rotation [item:|unit:|link:dx,dy|node:dx,dy,...]` with the lower
left tile, `I item x y direction amount-a-unit` for an inlet (the direction its items travel) and `G x y` for the node the grid links to.

Supply: as in `model/AnySupply.bend`. An inlet brings one item or none in a tick, keeps at most five waiting, and brings at least its
guarantee in every stretch in which it is never full. Patterns: `even`, `flood` (one each tick), `lean:ITEM` (this one just enough, the
others flood), `burst` (every inlet switches by itself between just enough, flood and random, for up to 200 seconds). A print passes if it
doesn't fall further behind in the second half of a run than in the first.
- `fixtures.py`: picks the cheapest print of each case from `results/prints` for `tests/fixtures/units/` and writes [TABLE.md](TABLE.md),
  before and after. All fixtures again: `sh explore/units/lab.sh -Dseeds=6 -Dticks=72000 tests/fixtures/units/*.txt` (about two minutes on one core).
- `UnitTrace.java`: the game's side of `tests/unit-traces.mjs`, which compares `model/UnitMachine.bend` with the game tick by tick.
- `bend/`, `lin.py`, `fix.py`: `model/UnitLane`, `UnitKeeps`, `UnitFair`, `UnitLaw` and `UnitBest.bend` are written from `bend/NAME.txt`, where
  `LE{..}` and `LIN{..}` stand for linear arithmetic. Edit those and run `fix.py NAME`. The .bend files stand by themselves.
- `results/`: search logs (`print box found complete|partial`, partial: the time for that box ran out before all were listed) and all prints that passed.
