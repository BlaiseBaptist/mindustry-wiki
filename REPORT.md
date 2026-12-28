INTERIM (model/FloorSmall.bend under way: the computed column for k = 3, 4, 5 moved into Bend; everything below stands) (branch claude/bend-fable-floor; files: model/Floor.bend, explore/fable-floor/, REPORT.md)
Model: line omitted on purpose (this session may not put model identifiers in pushed files).

# Floors on area for a print with k running smelters (paper proof: explore/fable-floor/FLOOR.md)

1. OLD BLOCK LIST ONLY (smelter, conveyor, titanium conveyor, node; P1-P8), law `floor`:
   area >= 4k + 2k + ceil(k/2) + ceil((k+1)/14)                      k = 1..4: 8, 14, 21, 27
2. New block list, first port rule (inlets could feed smelters), law `floor_shared`:
   area >= 4k + ceil(h/4) + ceil((k+1)/14), h = smelters touching a block that moves items.
3. NEW BLOCK LIST, PORTS INSIDE THE PRINT (corrected P9, P10-P12). USE THIS ONE. Law `floor_ports`:
   area >= 4k + p + ceil((k+1)/14), p = port tiles = ceil(k/20) + ceil(k/10) + 1
   k = 1..6: 8, 12, 16, 20, 24, 28.   `floor_ported`: p replaced by max(p, ceil(k/3), rate term).

## Least area for small k (corrected rules)
| k | proved in Bend | computed (port_search.py) | best print, from the coordinator | least area |
| 1 | 8  | -                               | 4x2 = 8        | 8, exact             |
| 2 | 12 | -                               | 6x2, 4x3 = 12  | 12, exact            |
| 3 | 16 | no 8x2 or 4x4; 17 is prime: 18  | 9x2, 6x3 = 18  | 18, exact (computed) |
| 4 | 20 | none at 20, 21; 23 is prime: 22 | 6x4 = 24       | 22 or 24             |
| 5 | 24 | none at 24 to 27: 28            | none sent      | 28 at least          |
| 6 | 28 | 29 (four helpers needed)        | 7x5 = 35       | 29 to 35             |
What stops 4k + 4 from k = 3: with three helper tiles they are the ports, items move only between
tiles that touch, and three joined tiles on the edge touch at most 3 smelters, never tiling a box.
k = 4 at 22: one footprint (11x2) passes my rules; it would need phase links carrying coal, sand
and silicon mixed. I could not exclude it with certain rules and found no print for it.

## Public signatures (model/Floor.bend); `floor`, `floor_tap`, `floor_shared` are unchanged
    def floor_ports(+ps: +List<Game.Tile>, +runs: +List<Game.Tile>, +ports: +List<Game.Tile>,
        +apart: Yes(P.separate(ps)), +distinct: Yes(P.separate(runs)),
        +apart_ports: Yes(P.separate(ports)), +placed: Yes(enough(runs, Here{}, ps, 1n, ps)),
        +ported: Yes(enough(ports, Port{}, ps, 1n, ps)), +lit: Yes(enough(runs, Power{}, ps, 1n, ps)),
        +limited: Yes(capped(ps)), +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
        Yes(Nat.is_le(ports_with(number(runs), number(ports)), area(ps)))
    def floor_ported(the same, with +load: Nat, +d: Nat after ports, and after ported
        +served: Yes(enough(runs, Serve{}, ps, 1n, ps)),
        +rated: Yes(Nat.is_le(Nat.mul(number(runs), load), Nat.mul(1n+d, sum(ps, Belts{}, ps))))) ->
        Yes(Nat.is_le(ported_with(number(runs), number(ports), load, d), area(ps)))
    def two_need_twelve(+ps, +a, +b, +c, +s, +o, the arguments of floor_ports for runs [a, b] and
        ports [c, s, o]) -> Yes(Nat.is_le(12n, area(ps)))   # also three_need_sixteen, four_need_twenty
    def ports_with(+k: Nat, p: Nat) -> Nat                  # 4k + p + ceil((k+1)/14)
## Verdicts seen (bend 2.0.41, lean 4.34.0, both sha256 as given). No @unsafe, holes or assumed lemmas.
    $BEND model/Floor.bend --verdict                 -> ALL PROOFS CHECK
    $BEND explore/fable-floor/Prints.bend --verdict  -> ALL PROOFS CHECK
## Proved, computed, found
- Proved in Bend: all five laws (counting, and for `floor` the geometry of two smelters per belt).
- Computed in Bend (Prints.bend, `ported_*`, every argument by `{==}`): footprints of the measured
  prints 4x2, 6x2, 4x3 (area = bound), 9x2, 6x3 (bound + 2), 6x4 (bound + 4).
- Computed in Python, not Bend: the search column above. Its rules are necessary conditions read
  from the v160.9 source (downloaded with curl, kept outside the repo) and DISTRIBUTION.md.
  I ran no print in the game. The prints are the coordinator's (t3/bend-laws-snapshot, 975e802).
## Assumptions and gaps
- The laws take the flow and power facts as arguments; FLOOR.md section 8 says why each holds.
  Port tiles are taken to be different tiles, as the correction counts them.
- Not in Bend: the exclusion of 16 for k = 3 and everything else in the search column; "a tile on
  the edge touches at most two smelters" (it would add one tile from k = 7 only).
- The rate term has no honest tile rate (sorters and gates pass items in the same tick), so
  throughput gives no proved term. P12: the laws are about where tiles stand, so they hold for
  every neighbour order and counter state.
- The search skips mass drivers (18 tiles a pair), bridge range, phase power and mixed items.
