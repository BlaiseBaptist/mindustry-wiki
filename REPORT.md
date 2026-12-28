FINISHED - branch claude/bend-fable-whole. The "3 silicon/s for ever" theorem for the 4x3 is NOT proved; see "Not proved".
Files: model/Whole.bend, model/Four.bend, explore/fable-whole/ (NEWRULES.md is the full analysis), REPORT.md.
(No "Model:" line: my standing rules forbid model identifiers in pushed files.)

## Verdicts seen
`$BEND model/Four.bend --verdict` -> `ALL PROOFS CHECK`; `$BEND model/Whole.bend --verdict` -> `ALL PROOFS CHECK`;
`$BEND model/Runs.bend --verdict` -> `ALL PROOFS CHECK`. A copy of each new file with one constant changed
printed `SOME PROOFS FAIL`. No @unsafe, no holes, no assumed lemmas.

## Proved: model/Four.bend, the 4x3 print "AG22 / 1122 / 11ON" (two smelters, 12 tiles)
For every state (flags c1 a1 c2 a2 = smelters have room for coal/sand, ra ro = belts have room), every flip
bit of the gate and every order of a block's neighbours (the list `ns` is arbitrary):
    def dump_s1(+ns: +List<Place>, +c1, +a1, +c2, +a2, +ra, +ro, +bit: Bool) ->
        {dump(S1{}, Silicon{}, ns, c1, a1, c2, a2, ra, ro, bit) == seek_o(ns, ro) : Hit}        (dump_s2 alike)
    def seek_good(+ns: +List<Place>, +ro: Bool) -> {good(seek_o(ns, ro)) == True{} : Bool}
    def coal_way(...) -> {gate_way(PC{}, Coal{}, c1, a1, c2, a2, ra, ro, bit) == coal_plan(c1, c2) : Way}
    def sand_way(...) -> {gate_way(A{}, Sand{}, c1, a1, c2, a2, ra, ro, bit) == sand_plan(a2, a1) : Way}
    def silicon_way_s1(...) -> {gate_way(S1{}, Silicon{}, c1, a1, c2, a2, ra, ro, bit) == Stay{} : Way}   (s2 alike)
    def armored_sources(+src: Place, +i: Item, ...) -> {takes(src, A{}, i, ...) == from_ps(src, ra) : Bool}
    def outlet_sources(+src: Place, +i: Item, ...) -> {takes(src, O{}, i, ...) == from_smelter_or_node(src, ro) : Bool}
In words: a smelter's silicon goes to the outlet or stays, in any neighbour order ("no choice", P12); the gate
sends coal to smelter 1 else smelter 2 else leaves it outside, sand to smelter 2 else smelter 1 else leaves it
on the armored belt, never reads its flip bit and refuses silicon; the armored belt takes items only from
the sand pusher; the outlet takes items only from the smelters. So spare coal and sand wait on their own
inlet path (the structural half of P11) and only silicon can leave.
Assumptions: the block rules are my restatement of v160.9 (OverflowGate.getTileTarget, ArmoredConveyor.acceptItem,
Conveyor.acceptItem, Building.acceptItem/dump). They were NOT replayed against tests/fixtures/traces/blocks.json.

## Not proved
- That the 4x3 makes 3 silicon/s for ever under Float timing for every supply at or above its use. That needs
  the tick model of gate, armored belt and feed (model/Blocks.bend was not there) and a "monotone supply"
  lemma about buffer counts; Four.bend has no ticks at all. Evidence instead: sim2, 300 s, 5 orders, 4 supplies.
- No algorithm and no optimality proof for every request.

## Proved: model/Whole.bend
    def fewer_copies_win_f(+f: Nat, +c: Nat, +a: Nat, +t: Nat, +K: Nat, +k: Nat, +b: Nat,
        +floor: {Nat.is_le(Nat.mul(f, k), b) == True{} : Bool},
        +enough: {Nat.is_le(K, Nat.mul(Nat.add(c, 1n+t), k)) == True{} : Bool},
        small: {Nat.is_le(Nat.mul(5n, Nat.mul(c, a)), Nat.mul(6n, Nat.mul(f, K))) == True{} : Bool}) ->
        {Nat.is_le(Nat.mul(Nat.mul(c, a), pow5(1n+t)), Nat.mul(Nat.mul(Nat.add(c, 1n+t), b), pow6(1n+t))) == True{} : Bool}
If every print needs f*k tiles and the answer's total area is at most 1.2*f*K, more copies never score lower.
`floor` is a hypothesis. (`fewer_copies_win` is the case f = 6.)

## Exhaustively computed on explore/sim2 (new rules P9-P12; program blocksearch, results/blocks-*.txt)
Every print of exactly 4k+4 tiles (one node, one coal inlet, one sand inlet, one outlet; any 1x1 block,
rotation and setting on the three item tiles), Float timing, 5 neighbour orders, supply 1x and 2x:
k = 2: 268 prints pass in 6x2 and 1992 in 4x3. k = 3: none in 8x2 or 4x4 (3.3 million candidates).
k = 4: none in 10x2 or 5x4. k >= 5: no placement fits. So A(1) = 8, A(2) = 12, A(3) = 18 (17 is prime),
A(4) is 22 or 24, as far as sim2 with those orders is the game. Not searched: distributor, mass driver, 11x2.
Best found: 9x2 = 18 for k = 3 (prints/new/k3-tight.json: an unset unloader under a silicon unloader;
600 s, 10 orders, 4 supplies, all ok). My 12x2 for k = 4 passes in sim2 but breaks P10 (sorter inlet at 12/s).
Retraction: my earlier paper arguments (6x2 impossible; A(3) >= 18 by argument) were wrong or unsupported;
NEWRULES.md now rests on the search. Counting floor (program newfloor): about 4.42k tiles for large k.

## Old block list (P1-P8, superseded): simulator replays 17 of 18 silicon.json traces tick for tick (the 18th
differs as MACHINE.md says). Clean prints, exhaustive SAT + simulation, k = 1..12: 8, 14, 22, 28, 36, 42, 48,
56, 64, 70, 78, 84. Side belts allow 21 / 27 / 35 for k = 3 / 4 / 5 only with 4x to 6x supply. Details: git history.
