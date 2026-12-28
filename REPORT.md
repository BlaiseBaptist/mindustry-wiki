INTERIM (handed over unfinished) — merged coal/sand belts, branch claude/bend-mixed
Only explore/mixed/ (Rust) and this file. No Bend proofs were written: nothing below is kernel-proved.
Setup checked: `$BEND model/Runs.bend --verdict` printed ALL PROOFS CHECK (bend 2.0.41, lean 4.34.0, sha256 ok).

## Tools (explore/mixed, `cargo build --release`)
- src/model.rs: Rust port of model/Machine.bend (Float+Nominal), plus `compile_ports` for THE PORT RULES
  (many inlets, own rate num/den, fed from behind or side per P2; many outlets = Sink; feeder belt per inlet
  and counter per outlet appended to the update order, as Sim.java would).
- bin/validate: identical raw state lines to Machine.bend on 26 runs (13 layouts of tests/model-traces.mjs,
  both timings, incl. the 4 "shared belt" orders), 400–900 ticks each. Movement code is shared with port mode;
  port-mode compile itself is NOT checked against Bend (Bend has no port-rule model yet).
- src/cycle.rs `decide`: steps until the full state repeats; full rate = silicon/period = k*period/40 and
  each inlet's intake = its rate.
- bin/search `<k> <w> <h> <any|sep|mix> [orders] [all]` (env CLEAN, EXTRA): enumerates every grid
  (belt 4 dirs / node / empty), sound filters: tight box, >=2k+2 non-smelter tiles, >=1 node, every smelter's
  tree has >=2 edge belts usable as inlets, every smelter touches a non-feeding belt whose chain leaves the box,
  inlet purity; then a simplified power check (range/link count — an approximation of P5) and simulation
  of each labelling under 2+N tile orders x {conveyor, titanium outlets, titanium}.
- bin/study: all merged labellings of a box, all tile orders (<=6 tiles) or samples, outcome tallies.
- bin/shared: legacy "shared belt" print, 2000 orders.

## Results
Exact by cycle (Nominal): merged belts CAN run for ever at full rate, and CAN jam for ever; tile order decides.
- Legacy shared belt (tests' `mixing` print): 1056/2000 orders full rate (period 80, 2 Si), 944 jam
  (period-5 dead state: belt full of sand, smelter sand 10 coal 0, coal stuck at the side entry).
  Mechanism: the merge belt takes from behind at low>=0.4 but from the side only at low>0.7; the
  faster stream starves the other, and because inlet rates equal consumption exactly there is no slack,
  so a start-up surplus never drains; a 10-buffer of one item with the other queued behind = deadlock.
- Port rules k=1, box 5x2: 392 merged labellings; 360 run in some order/belt choice, 212 jam in some,
  180 do both (results/study1_5x2.txt). Box 3x3: merged prints only fault or run, never jam (old run).
PHASE LOCK (important for everyone): many "running" prints have a smelter touching a belt that feeds an
inlet path (even another smelter's inlet) yet never fault, because under exact Nominal timing that belt is
never open on the ticks silicon is offered. They pass P1–P7 as modelled but would likely fail under Float
drift. I call a labelling CLEAN if no belt a smelter can unload into has a chain meeting any inlet chain.

Tile lower bound (argument, formalizable; not yet in Bend): a print meeting P4 for k has
>= 4k + 2k + m + 1 + 1 tiles, m = smelters fed through a belt carrying both coal and sand.
(Belts have one exit, so each inlet's chain ends at one smelter; each crafting smelter needs a coal and a
sand inlet; >=k smelters craft; a mixed belt is not an inlet (purity fault) and lies in one smelter's tree;
outlet chains end at Sink so differ from inlets/merges; >=1 node.) Also silicon can never share a belt with
inputs for ever: on a chain to a smelter it blocks it (smelters refuse silicon), on a chain to a sink inputs fault.

Area, single print (exhaustive = all grids of that box with the sound filters; "found" = simulated):
- k=1: separate 8 (4x2, cycle from 108 period 40, clean). Merged >= 9 by the bound. Merged found: 9 (3x3,
  unclean); clean merged found: 10 (5x2 `ss^vN/Ss<<<`, reversed order). Merging never helps.
- k=2: separate 14 = bound (7x2 `>ssNss</>SsvSs<`, clean). Merged >= 15; found 15 (5x3, unclean); no clean
  merged in 5x3, 8x2, 4x4 (exhaustive grids, sampled orders irrelevant: 0 clean candidates). Never helps.
- k=3: area 20 impossible (10x2, 5x4: no candidate even before the power check; exhaustive).
  21 = 7x3: 512 pure labellings, 64 run (separate, all unclean/phase-locked), ZERO merged labellings exist,
  zero clean labellings exist (exhaustive, structural). 22 = 11x2: separate found
  `>ss^ss<Nss</>Ss>Ss<>Ss>` (cost 182; I believe it clean — the CLEAN=1 run was unfinished).
  So merging never saves area for k=1,2,3 (model-as-specified; also in the clean sense, pending 11x2 check).

## Gaps / unfinished / next
- Tile-order claims are sampled, not exhaustive (n! orders); "none runs" for orders is not a proof.
- Power check is approximate (node range/slots), used only as a filter; it removed nothing in the k=3 claims.
- Labellings use 1 coal + 1 sand inlet per smelter by default; EXTRA=1 allows more (equal or 1:2 splits only).
- Belt types tried: all conveyor, titanium outlets, all titanium — not every mix.
- Was about to: finish `CLEAN=1 search 3 11 2 any 4`; tally k=1 studies for 4x3, 6x2; write the tile bound
  as a Bend lemma over Machine.Exit chains; check port-mode compile against a Bend port model when one exists.
