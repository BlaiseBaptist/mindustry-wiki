# lim10: which boxes are too small, from the flow of items

`lim10 box K W H` goes through every way to place K smelters in a W x H box (one for each class under the box's
symmetries). For each it asks whether the other tiles could carry the items at all. The question is a
relaxation: every working print answers it with yes, so a no excludes the tiling. It looks at average flows over a long
run, so timing, neighbor order, counters, supply above need and mixing play no part, and P8, P11 and P12 aren't used.

| Command | What it does |
| --- | --- |
| `lim10 box K W H [threads] [nodes] [from] [to] [all]` | every tiling: refuted, a relaxed solution found, or given up after `nodes` nodes. `all`: smelters in the box if more than K, of which only K need run |
| `lim10 fits print.json...` | puts a real print into the relaxation; theta 1 means all rows allow it |
| `lim10 look K W H N` | the fractional solution at the start for tiling N |

`src/geo.rs` boxes and tilings, `src/model.rs` the rows, `src/lp.rs` the solver (HiGHS) and the exact bound,
`src/tree.rs` branch and bound. Needs cmake and clang to build HiGHS: `cargo build --release`.

## Why a "refuted" can be trusted

HiGHS uses floating point, but only its multipliers are used. `lp::bound` rounds them to integers and adds up the
rows in 128-bit integers: that gives an upper limit on theta that holds for every solution, whatever the
multipliers are. Theta is the share of full speed that all smelters reach; every leaf of the tree has a limit
below 1. So the solver isn't trusted. Trusted are the rows below, the list of tilings and this program.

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
  tile, and silicon may use it too (R2, R3). Above 11/s the tile is a phase conveyor: both from k = 8, sand from k = 4.
  An end there may take 45/s: only what it hands out is limited.
- **Outlets.** Any edge side of any block that isn't linked onward; at most 12/s each, what one titanium conveyor
  takes. Coal and sand don't leave.
- **Power (P5).** Each smelter and each linked phase conveyor touches a node or has a laser from a node in range, at most 10 lasers a node, one of them
  the grid's. That nodes must also be linked to each other is left out.
- **Without loss.** A block that can't get or hand on anything is replaced by a gate, which allows more. So unlinked
  ends have a link coming in or are an inlet, links go to the same kind, and no two belts face each other.
- **Left out:** mass drivers. They need another one, so two take 18 tiles; with a node and a tile for the inlets
  that needs 60 tiles for ten smelters.

## The assumption "one item per store" (PURE=1)

With `PURE=1` the rows also say that a block that holds items, and each direction of a junction, only ever carries
one of coal, sand and silicon. Sorters, gates and unloaders hold nothing and stay free. This is an **assumption**, not a consequence of
the rules: when either item can be in surplus (P11, R1), the surplus fills a shared store and blocks the other, but an
unset unloader that feeds a belt beside a second, pure supply might get away with it. So results are given with and without it.

Evidence for it: all working prints of tests/fixtures/banks and of the other branches satisfy it. Of the prints that explore/sat/small
lists for k = 2 (6x2, and 7000 for 4x3), 48 break it and run at exactly the needed supply; all 48 fail in sim2
with 2 % more supply or another neighbor order. For k = 1 (4x2) and the first 7000 for k = 3 (9x2) none that breaks it runs even at exact supply.

## Tests of the rows

- `cargo test --release`: capacities measured in explore/sim2 under far too much supply never exceed those above.
- `lim10 fits`: 44 working prints with k = 1 to 10 satisfy all rows.
- `lim10 static W H < list`, with the lists that explore/sat/small (another author's program) writes with LIST=1. With SIM=1 each refused print
  runs in sim2. In 17,478 listed prints (4x2, 6x2, 4x3 and 9x2; the last two only the first 7000 each) the rows refuse 5,874; none of
  them makes full speed at exact supply. A row that is too strict would show here.
