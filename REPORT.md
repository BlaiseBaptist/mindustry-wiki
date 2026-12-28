INTERIM - branch claude/bend-fable-whole. Law.works is NOT proved for any print yet (neither legal, runs nor keeps).
Proved so far: one tick of model/Blocks.bend on the 4x2 equals a short machine, and P8 on the model follows from P8
on that machine. Law snapshot 4020251 is merged; FourRuns.bend is adapted to its Blocks.bend and checks.
(No "Model:" line: my standing rules forbid model identifiers in pushed files.)

## Verdicts seen
`$BEND model/FourRuns.bend --verdict` -> `ALL PROOFS CHECK` (12 s); same for model/Four.bend, model/Whole.bend,
model/Blocks.bend, model/Law.bend, model/Timing.bend. No @unsafe, no holes, no assumed lemmas.
Blocks.bend, Law.bend, Timing.bend, Ports.bend are the snapshot's, unchanged. FourRuns.bend is generated:
explore/fable-whole/fourruns/gen.py.

## Proved: model/FourRuns.bend (4x2, one smelter; every Luck, both timings, every supply, every state)
    def compiled(+t: M.Timing, +l: B.Luck, +cn, +cd, +sn, +sd: Nat) ->
        {B.compile(B.Job{p4x2(cn, cd, sn, sd), t, l}) == plant(t, near_of(l), feeds(cn, cd, sn, sd)) : B.Plant}
    def tick_eq(u: U, +ks: +List<Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate) ->
        {B.tick(B.Plant{parts(g, fu, ways(ks)), feeds2(r1, r2)}, state(u)) == after_of(mtick(ks, g, fu, r1, r2, u)) : B.After}
    def step_eq(+x: Run) -> {B.step(emb(x)) == emb(mstep(x)) : B.Live}
    def init_eq(+t: M.Timing, +l: B.Luck, +cn, +cd, +sn, +sd: Nat) ->
        {B.init(B.Job{p4x2(cn, cd, sn, sd), t, l}) == emb(run0(t, l, cn, cd, sn, sd)) : B.Live}
    def order_has3(l: B.Luck) -> M.Yes(has3(order_of(l)))
    def scan_some(+ks: +List<Which>, +turn: Nat, h: M.Yes(has3(ks))) -> M.Yes(is_some(mscan(ks, turn, True{})))
    def tireless_4x2(+l: B.Luck, +cn, +cd, +sn, +sd: Nat,
        claim: T.tireless(~Run, ~mstep, ~mdial, run0(M.Float{}, l, cn, cd, sn, sd), 1n)) ->
        T.tireless(~B.Live, ~B.step, ~dial, B.init(B.Job{p4x2(cn, cd, sn, sd), M.Float{}, l}), 1n)
`Run` is the short machine: Z holds the smelter's coal, sand, silicon, progress and search start, the items and
positions of the two inlet belts and the outlet belt, and idle counters; U adds the update order, the two feed
backlogs, the clock and the fault flag. `mstep` is written without lists of blocks: feeds (mfill), the update loop
(mrun, any order, with belts that fall asleep and wake), the belts (mv1..mv3, ev1..ev3) and the smelter (mcook,
mdump, mscan over any neighbour order). `dial` (mine, for B.Live) reads the fault flag and every smelter's progress.
So the model's 4x2 never does anything the short machine does not, tick for tick, for ever.

## Not proved (what remains), for Law.works(q, p4x2(..), n) and then the 4x3
- legal: not proved (expected to be a computation). runs and keeps: not proved. Both need the lost-tick bound
  `T.tireless(~Run, ~mstep, ~mdial, run0(t, l, cn, cd, sn, sd), 1n)` for every supply at or above the use, plus, under
  Nominal, the silicon and budget counts. explore/fable-whole/fourruns/INVARIANT.md states the invariant (deadlines
  per belt item against craft progress, at most 68 lost ticks). Tested, not proved: sim/ghost.py on runs, and
  sim/induct.py, which checks on 2.6 million abstract states that one tick keeps it.
- The 4x3 on the tick model (gate, armored belt): not started. No algorithm, no optimality proof for every request.

## Proved earlier: model/Four.bend (4x3 "AG22 / 1122 / 11ON", own block rules, no ticks)
dump_s1, dump_s2, seek_good, coal_way, sand_way, silicon_way_s1/s2, armored_sources, outlet_sources: for every
state, flip bit and neighbour order a smelter's silicon goes to the outlet or stays; the gate sends coal to
smelter 1 else 2 else leaves it outside, sand to smelter 2 else 1 else leaves it on the armored belt, and refuses
silicon; the armored belt takes items only from the sand pusher, the outlet only from the smelters.
Assumption: the block rules there are my restatement of v160.9, not replayed against traces.

## Proved earlier: model/Whole.bend
`fewer_copies_win_f`: if every print needs f*k tiles (hypothesis `floor`) and the answer's total area is at most
1.2*f*K, more copies never score lower.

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
