FINISHED (branch claude/bend-fable-floor; files: model/Floor.bend, explore/fable-floor/, REPORT.md)

Model: line omitted on purpose: this session's configuration forbids model identifiers in
anything pushed to a repository. Ask the session owner.

# Two floors on area for a print with k running smelters (paper proof: explore/fable-floor/FLOOR.md)

OLD BLOCK LIST ONLY (smelter, conveyor, titanium conveyor, node; P1-P8), law `floor`:
  area >= f(k) = 4k + 2k + ceil(k/2) + ceil((k+1)/14)          k = 1..4: 8, 14, 21, 27
NEW BLOCK LIST (P9-P11), law `floor_shared`, with h = running smelters that touch a block that
moves items; P10 gives h >= k - ceil(k/20) (this step on paper):
  area >= 4k + ceil(h/4) + ceil((k+1)/14);  g(k) = 4k + ceil((k - ceil(k/20))/4) + ceil((k+1)/14)
  k = 1..6: 5, 10, 14, 18, 22, 27

## Public signatures (model/Floor.bend)
    def floor(+ps: +List<Game.Tile>, +runs: +List<Game.Tile>,
        +apart: Yes(P.separate(ps)), +distinct: Yes(P.separate(runs)),
        +placed: Yes(enough(runs, Here{}, ps, 1n, ps)), +fed: Yes(enough(runs, Feed{}, ps, 2n, ps)),
        +tapped: Yes(enough(runs, Tap{}, ps, 1n, ps)), +lit: Yes(enough(runs, Power{}, ps, 1n, ps)),
        +limited: Yes(capped(ps)), +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
        Yes(Nat.is_le(floor_with(1n, number(runs)), area(ps)))
    def floor_tap(same arguments) -> Yes(Nat.is_le(floor_with(2n, number(runs)), area(ps)))
    def floor_shared(+ps: +List<Game.Tile>, +runs: +List<Game.Tile>, +inner: +List<Game.Tile>,
        +apart: Yes(P.separate(ps)), +distinct: Yes(P.separate(runs)),
        +apart_inner: Yes(P.separate(inner)), +placed: Yes(enough(runs, Here{}, ps, 1n, ps)),
        +helped: Yes(enough(inner, Help{}, ps, 1n, ps)), +lit: Yes(enough(runs, Power{}, ps, 1n, ps)),
        +limited: Yes(capped(ps)), +grid: Yes(Nat.is_le(1n, sum(ps, Spare{}, ps)))) ->
        Yes(Nat.is_le(shared_with(number(runs), number(inner)), area(ps)))
    def floor_with(+d: Nat, +k: Nat) -> Nat   # 4k + 2k + ceil(k/(1+d)) + ceil((k+1)/14)
    def shared_with(+k: Nat, h: Nat) -> Nat   # 4k + ceil(h/4) + ceil((k+1)/14)
    def area(+ps: +List<Game.Tile>) -> Nat    # width * height of the tight box

## Verdicts seen (bend 2.0.41, lean 4.34.0, both sha256 as given)
    $BEND model/Floor.bend --verdict                 -> ALL PROOFS CHECK
    $BEND explore/fable-floor/Prints.bend --verdict  -> ALL PROOFS CHECK
model/Runs.bend (untouched) also checks. Two copies of Floor.bend broken on purpose printed
SOME PROOFS FAIL. No @unsafe, holes or assumed lemmas.
## Proved, computed, found
- Proved in Bend: both laws, including the geometry behind ceil(k/2): a smelter behind or beside
  a belt that leads out covers a cell diagonally behind some belt that leads out (`slotted`).
- Computed in Bend (Prints.bend, every argument by `{==}`). Old list: 4x2 k=1 (8 = f), 7x2 k=2
  (14 = f), 7x3 k=3 (21 = f, not a working print), 11x2 k=3 (22), 14x2 k=4 (28 = f + 1).
  New list, as footprints: 3x2 k=1 (6 = g + 1), 5x2 k=2 (10 = g), 8x2 k=3 (16 = g + 2).
- Tested only: slot_check.py (random prints, no counterexample). Found by search:
  fill_search.py gave the 7x3; its runs for 9x3 (k=4) and 17x2 (k=5) did not finish.
- I ran no print in the game or a simulator. Known to run, from the repo and the measurements
  sent to this task: 4x2, 7x2, 14x2, and an unloader chain of 3 (size unknown to me).
## How far the bounds are from the best layouts
Old list: f is exact for k = 1, 2; k = 3: 21 vs 22; k = 4: 27 vs 28; strips give 7k (+1, k odd)
vs ~6.57k. With P10 the old list allows only k = 1 (`fed` needs a coal inlet per smelter).
New list: g = 5, 10, 14 vs candidates 6, 10, 16 for k = 1, 2, 3 (6 is exact for k = 1: no box
of area 5 holds a 2x2 block). A chain needs 6k - 2 vs g ~ 4.3k; the gap is open.
## Assumptions and gaps
- All arguments are facts about item flow and power taken from the rules, not derived from a
  machine model; FLOOR.md sections 2 and 7 give the reason for each.
- New list: `floor_shared` is about footprints (other blocks drawn as conveyor tiles). It rests
  on: only blocks that move items hand coal or sand to a smelter; an inlet pushes into one
  block; only nodes power smelters. I did not read the game source (this session's GitHub
  access is this repository only) and model/DISTRIBUTION.md was not on claude/bend-tricks yet.
- Throughput (unloader 11/s, ports 30/s) and P8/P11 are discussed on paper, not in the bounds.
- Link lists are read as the links a node holds; laser range and inlet positions are not used.
