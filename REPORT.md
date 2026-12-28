INTERIM (model/FloorSmall.bend: k = 3 is proved and pushed; k = 4 and k = 5 under way) (branch claude/bend-fable-floor; files: model/Floor.bend, model/FloorSmall.bend, explore/fable-floor/, REPORT.md)
Model: line omitted on purpose (this session may not put model identifiers in pushed files).

# Floors on area for a print with k running smelters (paper proof: explore/fable-floor/FLOOR.md)

1. OLD BLOCK LIST ONLY (P1-P8), law `floor`: area >= 4k + 2k + ceil(k/2) + ceil((k+1)/14).
2. New block list, first port rule, law `floor_shared`: area >= 4k + ceil(h/4) + ceil((k+1)/14).
3. NEW BLOCK LIST, PORTS INSIDE THE PRINT (corrected P9, P10-P12). USE THIS ONE. Law `floor_ports`:
   area >= 4k + p + ceil((k+1)/14), p = port tiles = ceil(k/20) + ceil(k/10) + 1
   k = 1..6: 8, 12, 16, 20, 24, 28.   `floor_ported`: p replaced by max(p, ceil(k/3), rate term).
4. SMALL k, model/FloorSmall.bend (new): `three_need_eighteen`. k = 4 and 5 are not in Bend yet.

## Least area for small k (corrected rules)
| k | proved in Bend | computed (port_search.py)       | best print (coordinator) | least area |
| 1 | 8              | -                               | 4x2 = 8        | 8, exact   |
| 2 | 12             | -                               | 6x2, 4x3 = 12  | 12, exact  |
| 3 | 18 (new)       | -                               | 9x2, 6x3 = 18  | 18, exact  |
| 4 | 20             | none at 20, 21; 23 is prime: 22 | 6x4 = 24       | 24 (22 excluded by claude/bend-blocks) |
| 5 | 24             | none at 24 to 27: 28            | 28 (coordinator) | 28, bound computed |
| 6 | 28             | 29 (four helpers needed)        | 7x5 = 35       | 29 to 35   |

## Public signatures
model/Floor.bend (unchanged since the last report; `floor`, `floor_tap`, `floor_shared` as before):
    def floor_ports(+ps: +List<Game.Tile>, +runs: +List<Game.Tile>, +ports: +List<Game.Tile>,
        +apart: Yes(P.separate(ps)), +distinct: Yes(P.separate(runs)),
        +apart_ports: Yes(P.separate(ports)), +placed: Yes(enough(runs, Here{}, ps, 1n, ps)),
        +ported: Yes(enough(ports, Port{}, ps, 1n, ps)), +lit: Yes(enough(runs, Power{}, ps, 1n, ps)),
        +limited: Yes(capped(ps)), +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
        Yes(Nat.is_le(ports_with(number(runs), number(ports)), area(ps)))
    floor_ported (adds +load, +d, +served, +rated), two_need_twelve, three_need_sixteen, four_need_twenty
model/FloorSmall.bend:
    def three_need_eighteen(+ps: +List<Game.Tile>, +a, +b, +d, +c, +s, +o: Game.Tile,
        +rs: +List<+List<At>>, the eight arguments of F.three_need_sixteen (apart ... grid),
        +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
        +clear: P.Yes(P.separate([a, b, d, c, s, o])),
        routed: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)) ->
          P.Yes(served([a, b, d], rs, ps, c, s, o))) -> P.Yes(Nat.is_le(18n, F.area(ps)))
    def served(runs, +rs, +ps, +c, +s, +o) -> Bool   # every run has a `path` in rs to c, to s, to o
    def path(rest: +List<At>, +ps, +mx, +my, +x, +y) -> Bool   # At{x, y}: the corner of a tile
`routed` is the only flow fact: IF the print has at most three tiles that move items, THEN coal
reaches each running smelter from c, sand from s, and its silicon reaches o, each time handed from
tile to touching tile (`path`: every tile on the way is a tile of ps that moves items and touches
the one before; the last one touches the smelter). `belts` and `clear` are geometry: the ports are
1x1 and the six listed tiles do not overlap.
How it is proved: an area of 16 or less leaves three tiles that move items (counting, as in
floor_ports), so every tile of a route stands on a port (else it would be a fourth port). Then the
kernel runs loops over every box of 16 tiles and every placement of three smelters and three
ports in it, and finds none where each smelter touches a port joined to each port; and none of
three smelters in a box of 17. Lemmas `*_use_*` read one placement out of the loops, `*_peel_*`
move the box to the origin. explore/fable-floor/small/ holds the scripts that write these lemmas.

## Verdicts seen (bend 2.0.41, lean 4.34.0, both sha256 as given). No @unsafe, holes or assumed lemmas.
    $BEND model/Floor.bend --verdict                 -> ALL PROOFS CHECK
    $BEND model/FloorSmall.bend --verdict            -> ALL PROOFS CHECK (11 s)
    $BEND explore/fable-floor/Prints.bend --verdict  -> ALL PROOFS CHECK
Prints.bend applies three_need_eighteen to the 9x2 footprint (every argument `{==}`; it has five
tiles that move items, so `routed` asks nothing) and checks `served` and `path` on the 4x2.

## Proved, computed, found; assumptions and gaps
- Proved in Bend: the laws above and three_need_eighteen. Computed in Bend by `{==}`: the footprints
  in Prints.bend. Computed in Python only: the search column. I ran no print in the game.
- `routed` is assumed, not derived from per-block rules: Game.Tile has no bridge or unloader kinds
  and there is no model/Blocks.bend yet. Why it holds (FLOOR.md 8): with three such tiles each is a
  port; an unloader or an unlinked bridge end takes nothing from a belt outside, so it could only
  be the outlet, and coal or sand in it would leave the print. So no link and no unloader carries
  an ingredient, and items pass only between tiles that touch.
- The kernel stops a single evaluation after a while ("out of fuel"): the loops for k = 4 need to
  be cut into pieces that are checked one by one. That is what I am doing now.
- Port tiles are taken to be different tiles. The rate term of floor_ported has no honest value.
