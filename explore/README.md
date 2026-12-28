# Banks of smelters: search and patterns

`cargo build --release` (no dependencies). Binary: `target/release/banks`.

- `banks trace` replays prints under the current rules (used by `node explore/validate.mjs`,
  run from the repo root: 17 of 18 recorded game traces match bit for bit on every tick, the
  18th is the known "powered by the source" difference).
- `banks search K [from to]` exhaustive search, area by area from `from` (default 6K+2).
  `BANKS_CLEAN=1` adds the clean rule below.
- `banks check FILE [float_ticks]` simulates a hand-made print (rows from the top:
  `> ^ < v` conveyor, `r u l D` titanium, `S` smelter lower left, `s` its other tiles,
  `N` node, `.` empty) and optionally runs it under Float timing.
- `banks survey K AREA TICKS` runs each structure's cheapest working print under Float.
- `gen/six.py K`, `gen/ring.py SIZE GROUP` write the large patterns; `layouts/` holds results.

## The simulator

`src/sim.rs` is model/Machine.bend's tick, unchanged except that there may be any number of
feeds and sinks. `src/layout.rs` builds a machine. New rules, as given in the task:
- an outlet is any belt whose front is outside the tight box (a Sink);
- an inlet is a belt on the box edge fed from outside across its back (enters at 0) or across a
  side (enters at the middle, the model's side entry). Each coal inlet gets 1.5/s and each sand
  inlet 3/s (num 3, den 120 / den 60, capped backlog of 5 items, as the model's feed);
- a fault if a non-silicon item reaches a sink or an inlet belt holds another item (as `pure`);
- power: graph of nodes and smelters; a node touching a smelter or node is joined for free;
  laser links (range test of the model, < 6 tiles centre to edge) use a slot on the node, on
  both nodes for node-node; the grid uses one slot of one node; at most 10 slots;
- the parts list keeps the model's two dummy feeder belts and its sink after the tiles, so
  update order bookkeeping is the model's. Tile order: smelters (by row), belts, nodes.
- timing Nominal (40 ticks a craft). Works = the full state repeats (checked every 40 ticks;
  feeds and clock have period 40) with no fault and k silicon per 40 ticks over the cycle.

## The search and what each prune assumes

Every tile of a W x H box (both orientations, every area from the bound up) is a smelter,
empty, a node or a belt in 4 directions; then conveyor/titanium per belt, the inlet choice,
coal/sand per inlet, feed side, and 4 tile orders (row-major, reversed, downstream-first,
upstream-first) are simulated. Prunes:
1. Sound (follows from the rules): items follow a belt's front only, so each inlet's path ends at
   one block; all coal and sand must be consumed (rates sum exactly to the request), so every
   inlet path ends at a smelter; each smelter needs a coal and a sand inlet; each smelter needs an
   exit (adjacent belt not facing it) whose path reaches an outlet; at least one node; power
   reachable; tight box.
2. Sound by domination (a cheaper print with the same dynamics and no larger box exists): no
   silicon belt that can never receive an item; no node whose removal keeps every smelter powered.
3. A4, sound: an input-path belt with no inlet upstream is empty, hence always open, and if it is
   a smelter's exit the round robin eventually hands it silicon, which jams its smelter.
4. ASSUMED A1: exactly one coal inlet and one sand inlet per smelter (forces the rates).
5. ASSUMED A2: every belt's path ends at a smelter or an outlet (no dead ends, no loops). A
   dead end can only absorb a few silicon and then refuse; excluded, not proved useless.
6. ASSUMED: tile order is one of the 4 above; a print is only called failing if all 4 fail.
7. Clean rule (only with BANKS_CLEAN): no smelter has an exit leading to another smelter's
   input. Without it, prints exist that work only through an exact phase lock (see REPORT.md).
