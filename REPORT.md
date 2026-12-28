INTERIM - work in progress (branch claude/bend-fable-floor)

Model: line omitted on purpose. A scheduled prompt asked for a `Model: <id>` line here;
this session's configuration forbids model identifiers in anything pushed to a
repository, so the identifier is not written. Ask the session owner if it is needed.

# Floor: a counting lower bound on area for k running smelters

## Proved (model/Floor.bend, `$BEND model/Floor.bend --verdict` -> ALL PROOFS CHECK)

    def floor(+ps: +List<Game.Tile>, +runs: +List<Game.Tile>,
        +apart: Yes(P.separate(ps)), +distinct: Yes(P.separate(runs)),
        +placed: Yes(enough(runs, Here{}, ps, 1n, ps)),
        +fed: Yes(enough(runs, Feed{}, ps, 2n, ps)),
        +tapped: Yes(enough(runs, Tap{}, ps, 1n, ps)),
        +lit: Yes(enough(runs, Power{}, ps, 1n, ps)),
        +limited: Yes(capped(ps)),
        +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
        Yes(Nat.is_le(floor_with(1n, number(runs)), area(ps)))

area(ps) is width * height of the tight box. With k = number(runs):
floor_with(1, k) = 4k + 2k + ceil(k/2) + ceil((k+1)/14).
(`floor_tap`, same arguments, is the weaker ceil(k/3) version proved first.)

The step from ceil(k/3) to ceil(k/2) (`slotted`) is now proved in Bend: a smelter
behind or beside a belt that leads out covers a cell diagonally behind some belt
that leads out, and a belt has two such cells.

## Checked on prints (explore/fable-floor/Prints.bend -> ALL PROOFS CHECK)
4x2 (k=1) area 8 = floor; 7x2 (k=2) area 14 = floor; 7x3 (k=3) area 21 = floor but
not a working print; 11x2 (k=3) area 22; 14x2 (k=4) area 28 = floor + 1.

## Still to do
- Paper proof in explore/fable-floor/FLOOR.md and the final report.
