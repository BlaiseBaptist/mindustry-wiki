> **Warning: `ends` in `small/src/main.rs` is wrong.** It forgets that an open tile may become a bridge linked to an end, so the
> filter can drop good prints. The repair is `ends` in `explore/search-lim9/small/src/bin/lim.rs` on branch `claude/bend-search-lim9`
> (commit 4d89ff7). The exclusions below count only where another program repeats them.

# SAT search for minimum-area silicon prints (port rules P1-P7)

An independent check on the exhaustive search: for each box w x h (w <= h;
the rules are symmetric under rotation and reflection) in increasing area,
the solver either refutes the box or lists every solution of a static
encoding. The solutions are then run in a tick simulator.

| File | What it does |
| --- | --- |
| `encode.py` | CNF of the static necessary conditions (python-sat) |
| `proofs.py` | refutes the boxes below a bound with CaDiCaL, checks each DRAT proof with drat-trim |
| `search.py` | per box: refute or enumerate all solutions (up to symmetry), simulate them |
| `sim.py` | tick simulator transcribed from `model/Machine.bend`, generalised to P1-P7 |
| `check_trace.py` | compares `sim.py` with the kernel-checked trace in `tests/model/machine.bend` |
| `replay.py` | re-runs the working prints: tile orders, Float timing, drift stress test |
| `proofs/k*.tsv`, `proofs/files/` | refuted boxes, with xz-compressed CNF and DRAT proof |
| `results/k*.json` | every box tried, every static solution, simulation outcome and witness |

## The encoding (every clause is necessary)

Each cell is exactly one of: covered by a smelter (2x2, by its lower left
origin, no overlap), node, belt facing E/N/W/S, empty. Belt speed is not in
the encoding (it changes no static fact). The box is tight: each border row
and column has a block.

Chains. A belt moves items only to the tile it faces. The next tile takes
them if it is a smelter, or a belt not facing back (head-on is refused); a
node, an empty tile or a head-on belt is a dead end; a tile outside the box is
an outlet (P2). So each belt has one deterministic chain. Reachability is
encoded in layers 0..D (D = number of cells - 4k - 1 >= chain length), so a
belt loop cannot support itself.

1. **Ports.** At least one coal inlet, one sand inlet, one outlet (P1). An
   inlet is an edge belt; it may not point out of the box, or its coal or
   sand would leave at once (P4). An inlet is coal or sand, not both (P3).
   WLOG every inlet has a positive rate (a zero-rate inlet is just a belt).
2. **Every inlet's chain ends in a running smelter.** If it ends at an
   outlet, coal or sand leaves (P4). If it ends at a dead end, a loop, or a
   smelter that does not consume for ever, the chain fills, the inlet stops
   accepting, its feed is lost and the inputs fall short of k * (1.5, 3)/s,
   so silicon cannot keep up with k * 1.5/s (each silicon needs 1 coal, 2 sand).
3. **A running smelter** gets coal (a belt facing it lies on a coal inlet's
   chain), gets sand (likewise), has silicon able to leave (an adjacent belt
   not facing it whose chain ends at an outlet: silicon leaves only through
   outlets, and only belts take it from a smelter), and has power: a node
   that touches it or is within laser range (Machine.bend `in_range`). This
   power condition is a relaxation of P5 (the grid may connect to any node,
   so node-to-node links and the 10-link limit are left out; they only
   remove prints).
4. **At least k running smelters.** A smelter makes at most 1.5 silicon/s.

Nothing else is assumed. In particular silicon entering a belt that leads
into a smelter is NOT excluded statically (it can be avoided by timing), and
throughput is left to the simulator.

## The simulator

`sim.py` follows `Machine.bend` rule for rule (float units, rounding, belt
movement, minitem, side and rear entry, sleep and wake, update order with
swap-on-sleep, smelter buffers, unload turn, 5-tick clock, feeds that wait at
most 5 items). `check_trace.py` shows it equals the kernel-checked Float
states of the 4x2 print at ticks 8, 16, ..., 136, 137 (cells, order, tallies),
and the Nominal first repeat at tick 108 with period 40.

Generalised for P1-P7 (choices of this folder, not of Machine.bend):
- every belt pointing out of the box is an outlet; any non-silicon reaching
  one is a fault (P4);
- each inlet has its own feed with its own rational rate, entering from
  behind or from the side according to the outside edge it is fed across
  (both tried at corners);
- the update order appends one idle belt per inlet and one fixed block per
  outlet, as Machine.bend appends the trial's feeders and sink;
- a smelter is powered if a node touches it or links to it; links go to the
  first node in range with a free slot (9 each, the grid takes the tenth);
- inlets are not required to stay pure (an `--strict` check exists in `sim.Machine`).

A run goes to the first repeated state (Nominal). It works if it never
faults and makes exactly k silicon per 40 ticks over the cycle.

Tried per print: every static inlet choice, feed sides, integer rate splits
(units of 1/40 coal or sand per tick, most even first), all-titanium,
all-conveyor and (for at most 6 belts) every mixed speed set, and 4 fixed plus
2 random tile orders, up to `--max-tries` runs (200 by default). So a print
marked as failing is "failed every try", not "cannot work".

# Redo under P8 (old blocks: smelter, plain and titanium conveyor, node)

| File | What it does |
| --- | --- |
| `fast/` | Rust simulator (`trace`, `fixtures`), all-configs search (`search`), long runs (`verify`), DRAT checker (`rupcheck`); `compare.py` checks it against `sim.py`, `fixtures.py` turns bank JSON into configs |
| `gap.py` | lists the static solutions of a box under the extra rules below |
| `refute.py` | refutes boxes: CaDiCaL proof, checked by `rupcheck`; kept in `proofs/p8` |
| `tojson.py`, `prints/` | witnesses in the format of tests/fixtures/banks |
| `results/p8` | solution lists of the boxes between the old bound and the answer |

## Rules for P8, and why they are necessary

Take as inlets only those whose flow never stops; the others are plain belts.

- `rear` (every supply): no belt b on an inlet's chain has a running smelter S behind it. Items then
  enter b only from the sides, at 0.5, and never move back below 0.5, and b never holds three. So b
  always accepts from behind (minitem at least 0.4). S offers to each neighbour in turn, so b gets
  silicon, which reaches a smelter's input, is refused, and stops the chain for good.
- `coal`, `sand` (exact supply only): the same for a belt b *beside* S that carries one item. Coal
  passes at most once in 40 ticks on average, sand once in 20. An item keeps b closed (minitem at most
  0.7f) for at most 19 updates: on a plain conveyor, 20 additions give 375809696 > 0.7f = 375809632.
  So b is open for part of every cycle. Under Float a craft takes 41 ticks once in 2796201, so S's
  offers slide past every phase of the feed before the surplus is one item, and b takes silicon. The
  one way out is a queue that is there from the start: it needs a smelter that gets 10 items of one kind
  before the first of the other, that is a chain about 14 belts longer. This is an argument on paper.
- `unmixed` is not necessary. It only finds witnesses.

# New blocks (P9-P12): exhaustive search of small boxes, `small/`

`small K W H` goes through every print of K smelters in the W x H box: every tiling by smelters, every split
of the other tiles into blocks that move items and inert ones (node or empty), every choice of the two inlet
blocks and sides, and every type and setting of each moving block: conveyor, titanium, armored and plastanium
conveyor (4 rotations each), junction, bridge and phase conveyor (unlinked or linked to any tile in range),
sorter and inverted sorter (sand, coal, silicon, none), router, overflow and underflow gate, unloader (sand,
coal, silicon, none). Plain blocks: `T` in `small/src/main.rs`. `check.py` turns real-game prints into the
text that `small check` reads; the six prints for k = 2, 3, 4 and 6 in tests/fixtures/banks/tricks pass the filter (`results/new/check.txt`),
the k = 6 one after its unlinked bridge is taken out, which nothing can enter: it runs the same without it (cost 505, not 517),
and with its sorter(sand), where only coal and silicon come, written as an empty sorter.

**Static filter (`feasible`).** For each item it floods the places the item can get to, a superset of what the
source allows; blocks not chosen yet pass everything everywhere. A print is dropped only when some smelter
can't get coal, can't get sand, or has no way for its silicon to an outlet. Block rules, from the v160.9 source:
- `Conveyor.acceptItem`: not from the front; gives only to the front. `ArmoredConveyor`: from a side only from a
  conveyor. Plastanium: accepted from any side but the front, given to any side but the back (more than the game).
- `Junction`: straight on. `Router`: every side. `OverflowGate`: straight on or sideways. `Sorter`: its item straight
  on, others sideways (inverted: the reverse). Gates and sorters pass to at most one more such block (`instantTransfer`).
- `ItemBridge`: a linked one accepts from every side but the link's and sends along the link; an unlinked one
  accepts only from links (`checkAccept`) and gives to every side.
- `Unloader`: accepts nothing; takes its item, or any, from smelters and plastanium; gives to every side.
- `GenericCrafter`: accepts coal and sand, never silicon; `offload` and `dump` give silicon to any neighbour.
- An outlet that coal or sand surely gets to is not an outlet (`leaks`, `pumps`, `supplied`). The belt outside always
  takes. `leaks` asks for each outlet alone: which movers never stay full because everything that can get into
  them finds a way on to it (`free`)? "One of S surely comes to j" starts with S = coal at the coal inlet and sand at the sand
  inlet (a print whose inlet stops taking starves) and goes on from j to a neighbour when j serves its neighbours in turn,
  hands it all of S, and can't be stuck with another item: only one item can get into j, or j is free, or j holds nothing
  (sorter, gate). At the next block other givers may take the turns, so there S is all the coal and sand that can
  come. It also starts at an unset unloader beside a smelter, or one set to coal or sand: `Unloader.comparator` serves
  blocks that can't be unloaded before smelters. ASSUMED: silicon alone never keeps such a block full for ever. Check: k = 2 in
  6x2 has the same 118 working prints with this rule and without it (`NOLEAK=1`).
- Equal prints are counted once: a mover no item can enter is inert; a sorter set to an item that can't get to it is
  a sorter set to nothing; an armored conveyor with nothing at its sides that it would refuse is a titanium one.

**Fail first.** Before each choice the search drops every type that the filter refuses while the open tiles may still
be anything, then fills the tile with the fewest types left. That needs a monotone filter: opening tiles
again must never turn "possible" into "refused". The first version broke this in one place (an open tile may become
plastanium, which an unloader beside it empties), so it could lose prints. Fixed, every exclusion rerun, none changed.
`MONO=1` tests it: every 97th static solution with every set of its movers opened again.

**Assumptions of an impossibility result.**
1. The ports are blocks of the print (corrected P9). Each inlet brings one item type, one inlet per item (P10, k <= 10). One
   block may be coal inlet, sand inlet and outlet at once (from different sides), so a print needs 4k + 2 tiles at
   least: one block and a node. Silicon may pass over an inlet block. Until 28 December the search wanted three different blocks;
   that was wrong under model/Law.bend, and all boxes are redone (`SHARED=1` runs only what was left out).
2. What an inlet may bring is `Blocks.carries`: 4/s a conveyor, 30/s a phase conveyor with or without a link, 11/s any other
   block, bridge ends included. The outside is built as in Blocks.bend (`Print::site` of explore/sim2).
3. Distributors (4 tiles, up to two) are in the search. Mass drivers (9 tiles) are left out by size: no box searched
   has 9 tiles besides the smelters. A mover that no item can enter counts as inert: it changes nothing.
4. Exactly k smelters. k + 1 or more working smelters don't fit either: at every area excluded here that has room for
   them and 4 more tiles, no tiling lets all of them touch a mover (rows with k + 1 in floor-boxes.txt). NOT covered:
   a print with an extra smelter that never works and serves as a store for an unloader.
5. Power is granted to every consumer, so no result rests on node placement.
6. Rates. The static filter asks that each of the k smelters can get coal and sand and get rid of silicon, so it rules a box out for
   every request above 1.5(k - 1)/s (`RATE=r` sets the inlet rules for r). The simulation asks for FULL SPEED of all k, which the law
   does not: a box excluded that way may still serve a lower request. `MEASURE=1` measures the rate instead.
7. Only where the static list isn't empty: explore/sim2 decides (Float; supply as much as the inlet block may bring; warm-up up
   to 40000 ticks). P12 asks for every neighbour order, so one failing order is enough. Placement orders are sampled.
   Unloader counters start at 0 in placement order; other start values are not tried, neither for failures nor for winners.

**Witness for k = 5 at 28**, `prints/new-k5-4x7.json` (4 wide, 7 high, cost 492), found by `small 5 4 7`:

```
y=6  S5 S5 P  C     S smelter, P phase conveyor (sand inlet, from north), C sorter(coal): coal inlet from north, silicon out east
y=5  S5 S5 S4 S4    U unloader(silicon), O outlet sorter(silicon) west, I inverted sorter(silicon), outlet south
y=4  O  U  S4 S4    N power node
y=3  S3 S3 N  U
y=2  S3 S3 S2 S2
y=1  S1 S1 S2 S2
y=0  S1 S1 I  U
```

`small/stress.py SECONDS ORDERS FILE...` runs a print in explore/sim2 with shuffled placement and neighbour orders at
five supplies (exact, +2%, +50%, coal x3, sand x1.8). Results in `results/new/k5-4x7.txt`. This is simulation, not the real game.

# Excluded boxes under model/Law.bend
The law asks for the request's rate, not for full speed, and a request needs k smelters as soon as it is above 1.5(k - 1) silicon/s.
STATIC, ANY RATE: the filter alone leaves no candidate for any request above 1.5(k - 1)/s; no simulation. Rerun with the inlet rules of the lowest such rate.
FULL SPEED ONLY: static candidates remain, and each failed when ALL k smelters had to run at full speed. This does NOT exclude the box:
nothing follows for requests above 1.5(k - 1) and below 1.5k. NO RATES WERE MEASURED there, so I have no highest rate to give.
| k | static, any rate | full speed only (candidates) | not searched to the end | best at full speed |
| --- | --- | --- | --- | --- |
| 1 | 3x2 | | | 8 |
| 2 | 5x2 | | | 12 |
| 3 | 7x2, 8x2, 4x4 | | | 18 |
| 4 | 9x2, 10x2, 5x4 | 11x2, but MEASURED: highest rate 0, see below | | 24 |
| 5 | 11x2, 12x2, 6x4, 13x2 | | | 28 |
| 6 | 13x2, 14x2, 7x4, 15x2, 6x5, 16x2 | 8x4 = 32 (582947 + 244550); a print there serves up to 7.95/s, 8.0/s in sim2 | 17x2 = 34 | 35 |
| 7 | 15x2, 16x2, 8x4, 17x2, 18x2 | 9x4 (9390), 6x6 (9048), 19x2 (55814 + 408) | | 40 |
| 8 | 17x2, 18x2, 9x4, 6x6, 19x2, 20x2, 10x4, 8x5, 21x2 | 7x6 = 42 (11262900; old port rule, one order, short warm-up: weak) | 22x2, 11x4 = 44 | 45 |

- So as least areas for EVERY request that needs k smelters: 8, 12, 18, 24, 28 for k = 1..5 stand. k = 6: at least 32, reached up to 7.95/s.
  k = 7: at least 36; 40 only at full speed. k = 8: at least 42. 
- 11x2 for k = 4: all candidates (1680 for requests above 4.5/s, 172 at 6/s) with every choice of outlets, full inlets, 60000 ticks, 3 placement
  orders: each lets coal or sand out or ends up making no silicon in at least one order. Highest rate for ever found: 0. Sampled orders.
- "Full speed only" means full inlets, 3 placement orders. In 8x4 and 19x2 the first count is the old port rule with titanium belts behind the outlets, the
  second is what that rule left out. Numbers: explore/sat/results/new/law-boxes.txt and floor-boxes.txt.
- Boxes not listed can't hold k smelters, and none listed as static has room for k + 1 that all touch a moving block.
- The filter did not assume the three false things (unloaders and plastanium, bridge ends as inlets, linked phase conveyors as inlets). It did assume
  that coal inlet, sand inlet and outlet are different blocks; that was wrong and is fixed.
- Assumptions: 1 to 7 above. NOT covered: a print with an extra smelter that never works but stores items for an unloader. All
  static rows hold without the rule `leaks`. The program is not kernel-checked; its block rules were read from the source.
