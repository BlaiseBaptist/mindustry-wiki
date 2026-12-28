INTERIM

# Chain: the ways items take, as lists of blocks

Branch `claude/bend-chain`, from the snapshot c997560 with `claude/bend-handover` merged.
**The statement below is fixed; it is NOT proved yet.** Proved so far: the search behind it finds only genuine lists and misses none (`reach_sound`, `reach_start`, `reach_closed`).
Known exception, being worked out: a phase conveyor on a fast inlet whose own link points at the spot two tiles outside that inlet.
Tested, not proved: the lists that `coal_list`, `sand_list` and `way_out` find pass `brought` and `carried` for every smelter of the filed prints for k = 1 to 7 and of the other prints of `tests/model/law.bend`.

## The form (C = model/Chain.bend)

    C.Goal() = @q @d @n -> L.works(q, d, n) -> C.Chains(q, d, n)
    C.Chains(q, d, n) = Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d))) & (@i -> Yes(C.maker(d, i)) -> C.Chained(d, i))
    C.Chained(d, i) = (&xs -> Yes(C.brought(d, Coal, i, xs))) & (&xs -> Yes(C.brought(d, Sand, i, xs))) & (&xs -> Yes(C.carried(d, i, xs)))

- `xs : List<Stop>`, `Stop{at, dir, deep}`. `at`: the block's number in `C.places(d)`, the print's tiles in the design's order (moved by 4, 4), then the blocks outside. `dir`: the way the item moves through a sorter, gate or junction, East for others. `deep`: 1 or 2 for the first or second sorter or gate in a row, else 0.
- `brought` lists are read backwards: smelter i first, the inlet block last. `carried` lists are read forwards: smelter i first, the outlet block last.
- `C.step(places, item, a, b)`, a Bool: both blocks can carry the item (`carries`), and one of: b touches a, a gives to that side and b takes from it (`gives`, `takes`); b is the end of a's link; b is an unloader that draws the item from a smelter or plastanium conveyor a; a is a plastanium conveyor that faces b (`by_stack`). Sorters and gates are blocks of the list. Only kinds, positions, rotations, set items and links are read.
- Changed since the first push: `carries` is new (an unloader only carries its set item; a plastanium conveyor must face one or be faced by one), and so is `by_stack`.
- `stays`: every block of a list is the print's own. The one exception is a bridge or phase conveyor outside that feeds an inlet, if one of the print's own bridges links to it.
- `takes` and `gives` are the most a block can do: plastanium takes and gives on every side.
