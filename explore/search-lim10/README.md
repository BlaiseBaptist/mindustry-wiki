# lim10: which boxes are too small, from the flow of items

The question for a box is: which rates can any print of it make for ever? A request of more than 1.5 (K - 1) silicon a second needs
K smelters. `W=` gives the request in thousandths a second; left out it is 1500 (K - 1). Every way to serve a higher rate is, with
all flows scaled down, a solution for that one too, as long as at least K smelters run at all. So a box refuted there is excluded for
every rate above 1.5 (K - 1), and one refuted at a higher W only from W on. A box may hold N > K smelters, each at any speed from
0 to full. An idle one still holds items and unloaders may empty it. So every N from K to (W x H - 2) / 4 has to be refuted
(a tile for the ports and one for a node stay free).

`lim10 box K W H 4 100 0 9999999 N` goes through every way to place N smelters in a W x H box (one for each class under the box's
symmetries). For each it asks whether the other tiles could carry the items at all. The question is a
relaxation: every working print answers it with yes, so a no excludes the tiling. It looks at average flows over a long
run, so timing, neighbor order, counters, supply above need and mixing play no part, and P8, P11 and P12 aren't used.

| Command | What it does |
| --- | --- |
| `lim10 box K W H [threads] [nodes] [from] [to] [all]` | every tiling: refuted, a relaxed solution found, or given up after `nodes` nodes. `all`: N, the smelters in the box (K if left out). MOST=n gives up a tiling after n nodes in all, PURE=1 and LEAK=1 add the assumptions below, FACES=0 lets one outer side of a tile serve several ports, SAVE=dir writes the best print made from a relaxed solution |
| `lim10 certify K W H [threads] [from] [to] [N] \| python3 check.py N W H` | writes the rows and search tree of every tiling, and checks them in whole numbers |
| `lim10 climb K W H SECONDS [threads] [N] [from] [to] [start.json]` | annealing in sim2 over the blocks of the free tiles; only finds prints, excludes nothing |
| `lim10 static W H < list` | compares the rows with the lists of explore/sat/small |
| `lim10 fits print.json...` | puts a real print into the relaxation. It asks for the print's own `want` |
| `lim10 look K W H N` | the fractional solution at the start for tiling N |

`src/geo.rs` boxes and tilings, `src/model.rs` the rows, `src/lp.rs` the solver (HiGHS) and the exact bound,
`src/tree.rs` branch and bound. Needs cmake and clang to build HiGHS: `cargo build --release`.

## Why a "refuted" can be trusted

HiGHS uses floating point, but only its multipliers are used. `lp::bound` rounds them to integers and adds up the
rows in 128-bit integers: that gives an upper limit on theta that holds for every solution, whatever the
multipliers are. Theta is the silicon made over W; every leaf of the tree has a limit below 1. So the solver isn't trusted.
`check.py` does the same again without this program: whole numbers, every split covers all cases, and every placement of N
smelters is the image of a listed tiling. Trusted are the rows themselves, which it takes from the certificate.

## The rows, and the source for each (Mindustry v160.9)

One 0/1 variable per free tile and type; exactly one type per tile. Flows per item (coal, sand, silicon) over each
side, in items a second. Every block that holds items has a fixed capacity, so what enters it on average leaves it.
All capacities are a thousandth above the number given, for rounding.

| Type | Takes in | Hands out | At most |
| --- | --- | --- | --- |
| belt (any of the three) | all sides but its front | front | 12/s: items leave 0.4 tiles apart at 0.0801 a tick, so 5 ticks each (`Conveyor.updateTile`) |
| plastanium | start: all but front; others: only from plastanium | start: plastanium ahead; others: front and sides | 40/s: 10 items, 15 ticks after the last (`StackConveyor`) |
| junction | straight through, four directions apart | | 6 items in 26 ticks each (`Junction`) = 13.85/s |
| sorter, gate ("gate") | any side, on to straight, left or right; at most two in a row (`isSame`, `fromInst`) | | none. All settings are one type here, which allows more than any of them |
| router, distributor | all sides | all sides | one item a tick; 7.5/s in all into routers, sorters and gates (8 ticks each) |
| unloader | smelters (all three items) and plastanium that isn't a start | all sides that accept | 11/s over all items (`speed = 60/11`) |
| bridge, linked | all sides but the link's; links | link, range 4 | 14 items in 74 ticks (`BufferedItemBridge`) = 11.35/s |
| phase conveyor, linked | the same | link, range 12 | 30/s: one item per 2 ticks (`transportTime`) |
| end of either | links only (`checkAccept`) | all sides but those a link comes from (`canDump`) | one item a tick (`dumpAccumulate`) |

- **Smelters.** In minus out: 1.5 coal and 3 sand a second; out: 1.5 silicon. Coal and sand come out only by unloaders.
  A smelter hands silicon to every side that takes it. Smelters take no silicon.
- **Inlets (P10).** One coal and one sand inlet, so this holds up to k = 10. Each is a tile on the edge; both may be one
  tile, and silicon may use it too (R2, R3). Above 11/s the tile is a phase conveyor: coal for W above 11 000, sand above 5500.
  An end there may take 45/s: only what it hands out is limited.
- **One use for each outer side.** The supply of an inlet and the conveyor behind an outlet stand on the tiles just outside, and the
  law (`apart(places_of(site(d)))` in model/Blocks.bend at c997560) lets no two overlap. So a phase end with one outer side isn't two
  inlets, nor an inlet and an outlet. FACES=0 leaves this out.
- **Outlets.** Any edge side of any block that isn't linked onward; at most 12/s each, what one titanium conveyor
  takes. Coal and sand don't leave.
- **Power (P5).** Each smelter and each linked phase conveyor touches a node or has a laser from a node in range, at most 10 lasers a node, one of them
  the grid's. That nodes must also be linked to each other is left out.
- **Without loss.** A block that can't get or hand on anything is replaced by a gate, which allows more. So unlinked
  ends have a link coming in or are an inlet, links go to the same kind, and no two belts face each other.
- **Left out:** mass drivers. They need another one, so two take 18 tiles; with a node and a tile for the inlets
  that needs 60 tiles for ten smelters.

## Cuts (`src/cuts.rs`)

If a smelter runs at all, coal must reach it from the inlet over some chain of blocks, sand too, and silicon must get out. So for any
set of places around it, at least one crossing has blocks that allow it: the smelter's speed is at most the sum of the 0/1
variables over the crossings. Max-flow finds the sets that the fractional solution breaks. They don't change the answer, only
the size of the tree (12,075 nodes to 475 on one 9x6 tiling).

## Two assumptions, each on its own switch

Neither is a theorem, so results are given without them first.

- **One item per store (PURE=1).** If a layout works, its flows can be arranged so that every block that holds items, and each direction
  of a junction, carries only one of coal, sand and silicon. (In sim2 belts may still mix a little: a smelter gives silicon to every
  belt beside it.) Sorters, gates and unloaders hold nothing and stay free.
- **Outlets leak (LEAK=1).** A router, distributor, unloader, end or plastanium tile with an outlet carries no coal or sand: the
  conveyor outside takes whatever it is offered. A perfectly regular order of items might avoid it, so this is not proved.

Evidence: prints for k = 2 and 3 listed by explore/sat/small of claude/bend-sat2 at 9428f18 (6x2: all 1910, 4x3: 969, 6x3: 535).
Each print that the assumptions refuse was run in sim2 at 7 supplies and 4 neighbour orders, at 1.51 and 2.5 (6x2), 1.6 (4x3) and 3.1
(6x3) silicon a second: none runs. All 46 known working prints for k = 1 to 10 satisfy both.

## Tests of the rows

- `cargo test --release`: capacities measured in explore/sim2 under far too much supply never exceed those above.
- `lim10 fits`: 46 working prints with k = 1 to 10, k6-8x4-partial of claude/bend-small among them, satisfy all rows and cuts, with and without the assumptions.
- The lists of claude/bend-sat2 at 9428f18 for k = 2 and 3 at low rates: the rows alone refuse 739 of 3414 prints, and none of those runs in sim2.
- Earlier, at full speed and with older lists: `lim10 static W H < list`, with the lists that explore/sat/small (another author's program) writes with LIST=1. With SIM=1 each refused print
  runs in sim2. In 17,478 listed prints (4x2, 6x2, 4x3 and 9x2; the last two only the first 7000 each) the rows refuse 5,874; none of
  them makes full speed at exact supply. A row that is too strict would show here.
