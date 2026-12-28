INTERIM - branch claude/bend-window2 (work in explore/window/)

Setup: bend 2.0.41 and lean 4.34.0, sha256 matched. Game source v160.9 (commit 160c049) is readable.
`bend model/Runs.bend --verdict` printed: ALL PROOFS CHECK

## Now working on: density with the whole Distribution set (P9-P11)
Lower limit by adjacency plus throughput, and the best pattern. No result yet.

## Old block set (smelters, plain/titanium belts, nodes; any number of inlets): closed
Lower bound, exhaustively computed, not Bend-proved: a box of short side w with k smelters has
  w=2: 4A >= 27k (with laser range)   w=3: 4A >= 27k - 4   w=4: 28A >= 208k - 144
  w=5: 12A >= 88k - 148 (range)       w=6: 4A >= 28k - 24  w>=7: A >= 7k - 28 (edge count)
so the density is at least 6.75 tiles per smelter for every box size.
It is reached: 3 wide, 4 smelters per 9 columns (6.75), with side belts kept full:
    ##^V##^V}
    ########.      # smelter  ^ silicon out  V } A { inlets  . node
    A}##AA##{
In the simulator under Float timing, 14 periods (127x3, k = 56, 381 tiles) run at full speed for
chosen rates and belt kinds, with either feeder. The state set closed with no leak (forever.rs)
for 1, 2 and 14 periods with the Ports.bend feeder; with a real feeder belt, only for 1 period of
some designs. NOT run in the real game. It needs many inlets, so P10 excludes it.
