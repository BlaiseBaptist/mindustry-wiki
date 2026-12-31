# cheap: two smelters on 12 tiles for less than 127

`cargo run --release -- REST [options]` goes through every print of 12 tiles with two smelters, one node and
other blocks of at most REST in cost (8 = up to 126 in all), and keeps those with a path for every item.
The boxes are 6x2 and 4x3, or 2x6 and 3x4 with `turned`. 12x1 has no room for a smelter. Nothing here is proved.

- `fast`: no sand inlet on a plain conveyor (requests over 2 silicon a second).
- `orders N TOP`: N random orders of the tiles for each print. For each it looks for evidence as `CheapTest.Proof`
  has it, for requests up to TOP silicon a minute (180, 120, 660/7). NONE means none was found. TRIES in the
  environment sets how long the last kind of search goes on.
- `leaks`, `trail`, `load`, `sig`: is there a path out for coal or sand, the shortest one, what has to pass the
  busiest router for 2 silicon (1 for each item; no limit follows from it, see REPORT.md), and the blocks with their neighbors.
- `jam`: of the prints without a path out for coal or sand: do they stop at full supply, and stay so whatever comes?
- `rushed`: of the prints with a path out: is there a trail as LastSplit.rushed asks for?
- `every`, `every rows`: the others in every order that matters: does full supply end them; with coal full and sand late, how far gets sand ahead of coal?
- `nets`: their blocks with neighbors.
- `gates`, `part K M`: only prints with an overflow or underflow gate; only every M-th drawing.

`parts.py` writes model/CheapParts.bend. `src/sim.rs` is the simulator of explore/cost (claude/bend2-cost ca560b8).

`set_sorter.py` and `set_sorter_real.py`: which views left over for four smelters (claude/bend2-rest) have a trail, and would a law for sorters
with an item set give more? The second runs `rushed` itself, on a tree of claude/bend2-last. results/one_inlet_trails.txt.gz: its answer for all 928.
