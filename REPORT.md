INTERIM - work in progress (branch claude/bend-fable-floor)

Model: line omitted on purpose. A scheduled prompt asked for a `Model: <id>` line here;
this session's configuration forbids model identifiers in anything pushed to a
repository, so the identifier is not written. Ask the session owner if it is needed.

# Floor: a counting lower bound on area for k running smelters

## Proved so far (model/Floor.bend, `$BEND model/Floor.bend --verdict` -> ALL PROOFS CHECK)

    def floor_tap(+ps: +List<Game.Tile>, +runs: +List<Game.Tile>,
        +apart: Yes(P.separate(ps)), +distinct: Yes(P.separate(runs)),
        +placed: Yes(enough(runs, Here{}, ps, 1n, ps)),
        +fed: Yes(enough(runs, Feed{}, ps, 2n, ps)),
        +tapped: Yes(enough(runs, Tap{}, ps, 1n, ps)),
        +lit: Yes(enough(runs, Power{}, ps, 1n, ps)),
        +limited: Yes(capped(ps)),
        +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
        Yes(Nat.is_le(floor_with(2n, number(runs)), area(ps)))

area(ps) is width * height of the tight box. With k = number(runs):
floor_with(2, k) = 4k + 2k + ceil(k/3) + ceil((k+1)/14).

Arguments (all are Bool checks on the tile list, so they can be run on a print):
- apart, distinct: blocks do not overlap; the running smelters are distinct.
- placed: every running smelter is a smelter of the print.
- fed: at least 2 belts of the print end in it (its coal inlet and its sand inlet;
  a belt has one exit, so no belt ends in two smelters).
- tapped: a belt that leads out of the box has the smelter behind or beside it.
- lit: a node touches it or lists a link to it.
- limited, grid: a node lists at most 10 links, and one slot in the print is free
  for the grid.

## Checked on prints (explore/fable-floor/Prints.bend -> ALL PROOFS CHECK)
- 4x2, k = 1: all arguments hold by computation, area 8 = floor.
- 7x2, k = 2 (hand-built, NOT simulated): all arguments hold, area 14 = floor.

## Still to do
- Strengthen ceil(k/3) to ceil(k/2) (a belt that leads out serves at most 2 smelters).
- Paper proof in explore/fable-floor/FLOOR.md, comparison with larger layouts.
