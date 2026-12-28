# Four smelters in 11x2: how every candidate fails

    python3 ../shared/skeletons.py 4 22 > sk.txt
    (cd leak && cargo build --release)
    ORDERS=24 leak/target/release/strips-leak sk.txt 0 1 > leak.txt    # 5 minutes; "I N" instead of "0 1" is part I of N
    python3 dry.py leak.txt; python3 patterns.py leak.txt
    BEND=.../bend python3 designs.py leak.txt                          # writes designs/, 1.5 minutes
    BEND=.../bend ./check.sh                                           # the kernel on designs/, 6 minutes

x runs from 0. Up to a mirror the ten drawings are three: smelters at x = 0,3,5,8; 0,3,5,9; 0,3,6,9.
A box two tiles high leaves six tiles, one of them the node, and every tile has one open side, so it is
one port at most. The outermost smelter touches the two tiles of one gap column only. Those two bring its
coal and its sand, take its silicon, and carry what the smelters across need. So coal or sand and silicon
share a block, and somewhere on their common way stands an outlet.

`../shared` leaves 42 skeletons and 1,528 designs (13,936 with the starts of sorters and gates). At full supply:

- 12,392 leak. In each of 24 sampled tile orders one of 8 neighbour orders lets coal or sand out within 500 ticks.
  One such run is enough for L.works: it asks for every neighbour order and every supply up to
  what the inlet carries, and a leak is a fault that ends deliveries for ever.
- 1,544 are dry: nothing is ever delivered. 1,532 of them have a plastanium conveyor that neither faces another
  one nor is faced by one, so it accepts nothing; in 12 links reach an unlinked end from both sides, so it gives to
  neither smelter beside it. The flood is too generous there. For these no order matters.

Sampled: the tile orders. Tried in full: designs, settings, ports.

`designs/` has 28 of them with Bend proofs for every request, number of copies and rate of the design's own inlets: the
soonest to leak of each of the 23 leaking skeletons (tick 16 to 49) and five dry ones. Each is one order of the tiles. In all 23 the
order that serves the outside first leaks as soon as any of the 1,024 orders tried for the blocks between the smelters.
