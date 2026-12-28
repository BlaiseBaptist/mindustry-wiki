# search-thin: low boxes, every k

A box of height h is read column by column. What a set of finished columns still asks of the rest is a state; the columns
are the letters. Prints that pass necessary conditions are then the words of an automaton, and the least length for k
smelters is a shortest path. Only necessary conditions are used, so "no word" excludes a box and "a word" proves nothing.

## What k is
k is the silicon a print makes for ever, over 1.5/s, rounded up; not the smelters in it. "No word" reads: no print of this
box makes k x 1.5 silicon/s. A print that does has at least k smelters that are fed, have power and whose silicon leaves, since
none makes more than 1.5/s. Any k of them are the `S` of a word; every other smelter, idle, unpowered or running, is
four `M`. That is a relaxation: a smelter takes coal and sand only, gives silicon to neighbours and anything it holds to an
unloader, is no port and no node; `M` does all of that, and no condition speaks against a print for what an `M` does.
`thin compare W H N SEED SECONDS spare` tests this on drawings in which some smelters can't be served.

## Conditions (all necessary)
- Tiling: k served smelters of 2x2, all other tiles one block of the Distribution set, a node or empty.
- Coal and sand: each of the k is reached from an inlet by both. Silicon of each of them reaches an outlet.
- Inlets: exactly as many as R4 allows, each on the edge; one block may be several ports (R2), silicon may pass over an inlet
  block (R3). An outside side of a tile brings one item, except to a phase conveyor (two outside links in line). An inlet
  above 11/s is a phase conveyor, linked or not; asked only where every rate above (k-1) x 1.5 needs it: sand k >= 5, coal k >= 9.
- No smelter is fed from outside.
- Outlets carry coal and sand only where the block keeps them in (`O` modes, read from the source): junction, sorter,
  inverted sorter and overflow gate let some items go straight along the edge or turn aside; an underflow gate fed from behind gives to its sides
  first. Blocks that hand out in turn: see "assumed".
- Power: at least one node (`--nodes 2` from k = 14), each of the k within reach by column distance only.

## Cells
`n` node or empty, `S s` smelter, `M` mover (every block that hands items on to neighbours: belts, junction, router,
distributor tile, sorters, gates, plastanium, unlinked mass driver), `U` unloader, `E` unlinked bridge or phase end,
`B>` linked bridge or phase start (up to 12 tiles, exact), `O<side><coal><sand><silicon>` a mover that is an outlet,
`Ou` unloader outlet, `Oe` end as outlet. `+c`, `+s`: coal, sand inlet. Side: 0 or e, 1 or n, 2 or w, 3 or s.

## What the relaxation loses
- No rates, capacities, timing, neighbour orders or jams. "Reaches" is one path, not a flow.
- `M` is a superset of its blocks (a conveyor counts as open on all sides, a sorter as set right for all).
- An unloader may bring any item its neighbours hold. Links have range 12 for both kinds.
- Power: no connection between nodes, no count of a node's links, no rows in the reach.
## What is assumed, not relaxed
- A tile that keeps items, serves its neighbours in turn and is an outlet can't also carry coal or sand (it would leak).
  `OPEN=1` drops this and every other rule about leaks; that is weaker (3x2 passes for k = 1), and needs no assumption.
- Linked mass driver pairs are not covered. Smelters beyond k are (see above).

## Speed-ups, each keeping a print of the best length
States keep only what still matters. A state is dropped if another completes with everything it completes with
(`View::beats`), if its reflection is there, or if even a perfect rest can't add enough smelters (`cap`, from an automaton with
fewer conditions). A run over a beam comes first, a full run after it; "most smelters" is always from a full run.

## Bounds for every k and certificates
`thin rate H P Q --out FILE` lists states with an excess e: none can be left behind by Q smelters per P columns. The file gives,
if every column from a listed state leads to a listed state (or one as good) with excess at least e + Q n - P or to none,
Q k <= P (L - 1) + W. `check FILE` tests that closure for every column. It is a separate crate with its own reading of the
rules, and shares no code with `thin`. Inlets are unlimited there, and of any kind, so the bounds hold for every k and split.

## Commands
    cargo build --release
    target/release/thin exact 2 20 --cfg mid          # table; --cfg small k<=4, mid 5-8, big 9-10, two 11-20 (with --nodes 2 from 14)
    target/release/thin find 2 10 --beam 3000         # witnesses by beam search: upper ends for the relaxation only
    target/release/thin rate 4 5 6 --items csi --out FILE
    target/release/thin brute 8 4 7 4                 # every drawing of one box by brute.rs, no automaton
    target/release/thin compare 9 2 3 1 40            # automaton against brute.rs on random drawings
    (cd check && cargo build --release) && check/target/release/check certs/h2.txt 4
    (cd try && cargo build --release) && try/target/release/try witnesses.txt OUTDIR SECONDS THREADS   # sampling in sim2
    python3 real.py target/release/thin PRINT.json...   # real prints must pass
