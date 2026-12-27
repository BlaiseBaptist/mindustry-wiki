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
