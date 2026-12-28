FINISHED - branch claude/bend-fable-whole. Files: model/Whole.bend, explore/fable-whole/, REPORT.md.
(No "Model:" line: my standing rules forbid model identifiers in pushed files.)
The goal is NOT reached: no algorithm and no optimality proof for every request. What exists is below.

## Proved (kernel-checked)
`$BEND model/Whole.bend --verdict` printed `ALL PROOFS CHECK`; a copy with one constant changed printed
`SOME PROOFS FAIL`. `$BEND model/Runs.bend --verdict` printed `ALL PROOFS CHECK`. No @unsafe, no holes.
    def fewer_copies_win_f(+f: Nat, +c: Nat, +a: Nat, +t: Nat, +K: Nat, +k: Nat, +b: Nat,
        +floor: {Nat.is_le(Nat.mul(f, k), b) == True{} : Bool},
        +enough: {Nat.is_le(K, Nat.mul(Nat.add(c, 1n+t), k)) == True{} : Bool},
        small: {Nat.is_le(Nat.mul(5n, Nat.mul(c, a)), Nat.mul(6n, Nat.mul(f, K))) == True{} : Bool}) ->
        {Nat.is_le(Nat.mul(Nat.mul(c, a), pow5(1n+t)), Nat.mul(Nat.mul(Nat.add(c, 1n+t), b), pow6(1n+t))) == True{} : Bool}
    def fewer_copies_win(+c, +a, +t, +K, +k, +b, +floor: 6k <= b, +enough, small: 5*(c*a) <= 36*K) -> same conclusion
Meaning: c copies of area a against c+1+t copies of area b with k smelters each. If every print needs f*k
tiles and the answer's total area is at most 1.2*f*K, more copies never score lower.
Assumption: `floor` is a hypothesis. It is not derived from the tick model here.

## New rules P9-P12 (all Distribution blocks, ports as edge tiles, minimal inlets): explore/fable-whole/NEWRULES.md
- Counted (on paper, program `newfloor`, results/newfloor.txt): tiles >= 4k + ceil((k+1)/14) + p +
  max(0, ceil((k-2p)/4)), p = port tiles. Smallest boxes for k = 1..10: 8, 12, 16, 20, 24, 28, 34, 38, 42, 46.
- A(1) = 8: floor by counting, print = the old 4x2, simulated for ever under Float timing with oversupply.
  This is the only exact value.
- k = 2: a 4x3 = 12 print drawn from the source rules (overflow gate as coal inlet, armored conveyor as
  sand inlet). It equals the floor and no block in it ever has a choice, so neighbour order (P12) cannot
  matter. NOT simulated and not run in the game: best found on paper only.
- k = 3: 16 argued impossible, 18 drawn (uses an unloader), not simulated. k >= 4: nothing I trust;
  about 5k to 6k tiles on paper against a floor of about 4.42k.
- Copies: read strictly, P10 allows more than one copy only for prints with a multiple of 20 smelters.
  Argued, needs the rule-giver's confirmation.
- Exact optimum for every request: not provable by search. P11 (all supplies) and P12 (all orders) must
  be proved, not enumerated; boxes beyond about 20 tiles are out of reach. Lemma list in NEWRULES.md section 7.
- Gaps: this branch's simulator has none of the new blocks; the 46 new traces (blocks.json) were not
  replayed; model/DISTRIBUTION.md and the claude/bend-blocks simulator were not there to fetch.
- Source: Anuken/Mindustry v160.9 read by curl from raw.githubusercontent.com (not committed).

## Old block list (smelter, conveyor, titanium conveyor, node; P1-P8). Superseded by P9-P12.
- Simulator replays all 18 traces of tests/fixtures/traces/silicon.json: 17 match every tick, "powered
  by the source" differs as MACHINE.md says it must.
- Exhaustively computed (SAT over static conditions, every candidate simulated; results/scan-pure.txt):
  smallest print with no belt beside a smelter and no merged belt, k = 1..12:
  8, 14, 22, 28, 36, 42, 48, 56, 64, 70, 78, 84; k = 13: none up to 91, 92 found earlier.
  The static conditions are argued, not proved. These prints use 2k inlets, so P10 now excludes all but k = 1.
- Float timing for ever (P8), 25% oversupply: a saved print for each k = 1..12 reaches an exact repeat at
  full speed (results/float-pure.txt; the 16x4 print for k = 9 did not repeat in 600M ticks, 32x2 did).
- Side belts (results/side-belts.txt), exhaustive over the static model that allows them: k = 3: 7x3 = 21
  runs for ever, but only with inlets offered 4x the use or more (fails at 1x to 3x); no print of area 20.
  k = 4: 9x3 = 27 and k = 5: 7x5 = 35 run at 6x supply. k = 6, 7, 8: nothing below 42, 48, 56.
  So under P8 the best area depended on the supply: 22/28/36 tight, 21/27/35 with full belts.
- Nominal timing alone accepts a 7x3 print (prints/trick-k3-7x3.txt) that falls to 1/3 speed under Float.
- Best found only: 2-high strips of 7k (k even) or 7k+1 tiles up to k = 36. Endless-strip patterns of
  7.14 (5 high) and 7.2 (6 high) tiles a smelter exist in the torus search; not grown to full prints.
- Not done: prints for k > 36, the copy-count table, the frame construction for very large k.
