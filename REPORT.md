INTERIM - branch claude/bend-fable-whole. Rules P9-P11 (more blocks, minimal inlets, oversupply) arrived; work on them is in progress.
(No "Model:" line: my standing rules forbid model identifiers in pushed files.)

## Part 1: OLD BLOCK LIST (smelter, conveyor, titanium conveyor, node; rules P1-P8). Superseded by P9-P11.
Everything in this part holds only for prints of those four blocks with any number of inlets.

Proved (model/Whole.bend, `$BEND model/Whole.bend --verdict` printed `ALL PROOFS CHECK`; a copy with one constant
changed printed `SOME PROOFS FAIL`). `$BEND model/Runs.bend --verdict` printed `ALL PROOFS CHECK`.
    def fewer_copies_win(+c: Nat, +a: Nat, +t: Nat, +K: Nat, +k: Nat, +b: Nat,
        +floor: {Nat.is_le(Nat.mul(6n, k), b) == True{} : Bool},
        +enough: {Nat.is_le(K, Nat.mul(Nat.add(c, 1n+t), k)) == True{} : Bool},
        small: {Nat.is_le(Nat.mul(5n, Nat.mul(c, a)), Nat.mul(36n, K)) == True{} : Bool}) ->
        {Nat.is_le(Nat.mul(Nat.mul(c, a), pow5(1n+t)), Nat.mul(Nat.mul(Nat.add(c, 1n+t), b), pow6(1n+t))) == True{} : Bool}
c copies of area a against c+1+t copies of area b with k smelters each: if a rival print needs 6k tiles and the
answer's total area is at most 7.2 K, more copies never score lower. `floor` is a hypothesis, not derived from the tick model.

Simulator (explore/fable-whole, Rust): replays all 18 traces of tests/fixtures/traces/silicon.json; 17 match every
tick, "powered by the source" differs as MACHINE.md says it must.

Exhaustively computed (SAT over static conditions, every candidate simulated; results/scan-pure.txt):
smallest area of a print with no belt beside a smelter and no merged belt, k = 1..12:
8, 14, 22, 28, 36, 42, 48, 56, 64, 70, 78, 84; k = 13: none up to 91, 92 found. Every smaller box: no candidate at all.
The static conditions are argued, not proved from the tick model.
Float timing for ever (P8): the saved print for each k = 1..12 reaches an exactly repeating state at full speed
with 25% oversupply (results/float-pure.txt; the 16x4 print for k = 9 did not repeat within 600M ticks, 32x2 did).

Side belts (P8), exhaustively over the static model that allows them (results/side-belts.txt):
k = 3: 7x3 = 21 runs for ever under Float timing, but only with inlets offered 4x the use or more (fails at 1x..3x);
no print of area 20 exists. k = 4: 9x3 = 27 and k = 5: 7x5 = 35 run with 6x supply. k = 6, 7, 8: nothing below 42, 48, 56.
So under P8 the best area depends on how rich the supply is: 22 / 28 / 36 at tight supply, 21 / 27 / 35 with full belts.
Nominal timing alone accepts a 7x3 print (prints/trick-k3-7x3.txt) that drops to 1/3 speed under Float timing.

Best found only: 2-high strips of pairs, 7k tiles (k even) or 7k+1 (k odd) up to k = 36; endless-strip patterns of
7.14 tiles a smelter (5 high) and 7.2 (6 high) exist in the torus search but were not grown to full prints.
Not done for the old list: prints for k > 36, the copy-count table, a derivation of `floor` from the tick model.
