INTERIM (model/FloorSmall.bend: k = 3 and k = 4 are proved and pushed; k = 5 is running) (branch claude/bend-fable-floor; files: model/Floor.bend, model/FloorSmall.bend, explore/fable-floor/, REPORT.md)
Model: line omitted on purpose (this session may not put model identifiers in pushed files).
# Floors on area for a print with k running smelters (paper proof: explore/fable-floor/FLOOR.md)

1. OLD BLOCK LIST ONLY (P1-P8): `floor`. 2. First port rule: `floor_shared`. Both as reported before.
3. NEW BLOCK LIST, PORTS INSIDE THE PRINT (corrected P9, P10-P12). USE THIS ONE. Law `floor_ports`:
   area >= 4k + p + ceil((k+1)/14), p = port tiles = ceil(k/20) + ceil(k/10) + 1
   k = 1..6: 8, 12, 16, 20, 24, 28.   `floor_ported`: p replaced by max(p, ceil(k/3), rate term).
4. SMALL k, model/FloorSmall.bend: three_need_eighteen, four_need_twenty_two, four_not_twenty_three.

## Least area for small k (corrected rules)
| k | proved in Bend     | computed (port_search.py) | best print (coordinator) | least area |
| 1 | 8                  | -                         | 4x2 = 8        | 8, exact   |
| 2 | 12                 | -                         | 6x2, 4x3 = 12  | 12, exact  |
| 3 | 18                 | -                         | 9x2, 6x3 = 18  | 18, exact  |
| 4 | 22, and not 23     | -                         | 6x4 = 24       | 24 (22 = 11x2 excluded by claude/bend-blocks, not by me) |
| 5 | 24                 | none at 24 to 27: 28      | none sent      | 28 at least (computed) |
| 6 | 28                 | 29 (four helpers needed)  | 7x5 = 35       | 29 to 35   |

## Public signatures
model/Floor.bend (unchanged, full signatures in the file): floor, floor_tap, floor_shared,
    floor_ported, two_need_twelve, three_need_sixteen, four_need_twenty, and
    floor_ports(+ps, +runs, +ports, +apart, +distinct, +apart_ports, +placed, +ported, +lit, +limited,
        +grid) -> Yes(Nat.is_le(ports_with(number(runs), number(ports)), area(ps)))
model/FloorSmall.bend:
    def three_need_eighteen(+ps: +List<Game.Tile>, +a, +b, +d, +c, +s, +o: Game.Tile,
        +rs: +List<+List<At>>, the eight arguments of F.three_need_sixteen (apart ... grid),
        +belts: P.Yes(Bool.and(F.is_belt(c), Bool.and(F.is_belt(s), F.is_belt(o)))),
        +clear: P.Yes(P.separate([a, b, d, c, s, o])),
        routed: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n)) ->
          P.Yes(served([a, b, d], rs, ps, c, s, o))) -> P.Yes(Nat.is_le(18n, F.area(ps)))
    def four_need_twenty_two(the same with a fourth smelter +e after +d, and before routed
        +edged: P.Yes(Bool.and(on_edge(ps, c), Bool.and(on_edge(ps, s), on_edge(ps, o))))) ->
        P.Yes(Nat.is_le(22n, F.area(ps)))
    def four_not_twenty_three(+ps, +a, +b, +d, +e, +distinct: P.Yes(P.separate([a, b, d, e])),
        +placed: P.Yes(F.enough([a, b, d, e], F.Here{}, ps, 1n, ps))) ->
        P.Yes(Bool.not(Nat.is_eq(F.area(ps), 23n)))
`routed` is the only flow fact: IF the print has at most three tiles that move items, THEN coal
reaches each running smelter from c, sand from s, and its silicon reaches o, each time handed from
tile to touching tile (`served`: for each run a `path` in rs to c, to s and to o; every tile on a
path is a tile of ps that moves items and touches the one before, the last touches the smelter).
`edged` is rule P9: each port stands in the first or last column or row of the box. Without it the
claim for k = 4 is false in this model (a 4x5 with the ports in its middle row). `belts`, `clear`
are geometry: ports are 1x1, the listed tiles do not overlap.
Proof: an area of 4k + 4 or less leaves three tiles that move items (counting), so every tile of a
route stands on a port (else it would be a fourth port for floor_ports). Then the kernel runs every
placement of the smelters and ports in every box of 4k + 4 tiles, and of the smelters alone in a
box of 4k + 5 (and 23). explore/fable-floor/small/ holds the scripts that write these lemmas.

## Verdicts seen (bend 2.0.41, lean 4.34.0, both sha256 as given). No @unsafe, holes or assumed lemmas.
    $BEND model/Floor.bend --verdict                 -> ALL PROOFS CHECK
    $BEND model/FloorSmall.bend --verdict            -> ALL PROOFS CHECK (71 s)
    $BEND explore/fable-floor/Prints.bend --verdict  -> ALL PROOFS CHECK (72 s)
Prints.bend applies three_need_eighteen to the 9x2 and four_need_twenty_two to the 6x4, every
argument by `{==}` (both have more than three tiles that move items, so `routed` asks nothing).

## Proved, computed, found; assumptions and gaps
- Proved in Bend: the laws and the three theorems above. Computed in Bend by `{==}`: the footprints
  in Prints.bend. Computed in Python only: the k = 5 and 6 rows. I ran no print in the game.
- `routed` is assumed, not derived from per-block rules: Game.Tile has no bridge or unloader kinds
  and there is no model/Blocks.bend yet. Why it holds (FLOOR.md 8): with three such tiles each is a
  port; an unloader or an unlinked bridge end takes nothing from a belt outside, so it could only
  be the outlet, and coal or sand in it would leave the print. So no link and no unloader carries
  an ingredient, and items pass only between tiles that touch.
- Not in Bend: k = 4 at 22 (11x2, needs links), k = 5. Port tiles are taken to be different tiles.
