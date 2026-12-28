INTERIM (branch claude/bend-fable-flow). By rule P9 the Flow proof is stopped; the work is the Bend tick model
of the full block list, `model/Blocks.bend`. Game source: v160.9 tarball by plain curl, kept outside the repo.

## model/Blocks.bend (the earlier signatures are unchanged; the last eight lines are new)
```
type Block   Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router
             Distributor Overflow Underflow Unloader Driver Void           type Tile{block, x, y, rot, item, to, links}
type Design{layout, inlets, outlets, grid}  type Luck{orders, used: +List<Row>}  type Job{design, timing, luck}
def size / cost (b: Block) -> Nat  def site(d: Design) -> Site     def compile(j: Job) -> Plant
def init(+j: Job) -> Live          def step(x: Live) -> Live       def beat(x: Live) -> Service.Tally<Live>
def silicon / coal / sand (x: Live) -> Nat                         def job(+d: Design) -> Job
def legal(+d: Design, q: Rate.Request) -> Bool                     def same_live(x: Live, y: Live) -> Bool
def serves(+j: Job, q: Rate.Request, +n: Nat) -> Type              (Service.serves on init(j))
def runs(+q, +d, +n) -> Type        = M.Yes(legal(d, M.split(q, n - 1))) & serves(job(d), q, n)
def runs_always(+q, +d, +n) -> Type = legal & (@t:M.Timing -> @l:Luck -> serves(Job{d, t, l}, q, n))   (P8, P12)
law beats: beat(x) == Service.Tally{silicon(x), coal(x), sand(x), step(x)}
def live_sound(x, y, +ok: M.Yes(same_live(x, y))) -> {x == y : Live}       law live_complete (the converse)
def loop_at(+j, +i, +p, e: M.Yes(same_live(run i, run (i + p + 1)))) -> Rep.cycle(~Live, ~step, init(j))
def decide_from(+q, +d, +n, loop: Rep.cycle(~Live, ~step, init(job(d)))) -> runs(q, d, n) | (runs(q, d, n) -> Empty)
def decide(+k, +q, +d, +n) -> (runs(q, d, n) | (runs(q, d, n) -> Empty)) | Unit       (Unit: no repeat in 2^k ticks)
def room(m: Plant) -> Nat          def fits(x: Live) -> Bool       def code(j: Job, x: Live) -> Nat
def guarded(x: Live) -> Live       def guarded_init(+j: Job) -> Live       def bits / bound (+j: Job) -> Nat
def Safe(j: Job, x: Live) -> Data  def init_safe(+j) -> Safe(j, guarded_init(j))
def guarded_safe(+j, +x, ok: Safe(j, x)) -> Safe(j, guarded(x))    def coded(+j, +x, ok) -> I.covers(1n+code(j, x), bound(j))
def code_inj(+j, +x, +y, a: Safe(j, x), b: Safe(j, y), e: {code(j, x) == code(j, y) : Nat}) -> {x == y : Live}
def guarded_repeat(+j: Job) -> Rep.cycle(~Live, ~guarded, guarded_init(j))
def calm(n: Nat, +x: Live) -> Bool          def Wild(d) -> Type = (@n:Nat -> M.Yes(calm(n, init(job(d))))) -> Empty
def decide_all(+q, +d, +n) -> (runs(q, d, n) | (runs(q, d, n) -> Empty)) | Wild(d)
```
PROVED (kernel): all of the above. A state is written as bits (text from codegen.py, with the proof that
bits read back to one state; the equality is from eqgen.py). `guarded` is `step` plus one rule: a state whose
bits exceed `room` (6 + (n+1)(4096 + 32n) for n blocks, + 2 + 5 den per feed) becomes a broken state. So its
safe states are fewer than 2^bits and EVERY job repeats (`guarded_repeat`). While the plain run fits its room
(`calm`) both runs are equal, so `decide_all` is TOTAL: runs, or does not, or `Wild` (the plain run outgrows
its room). NOT proved: that no print is Wild; measured: the fullest state took 3.4% of its room (11 prints of
2400 ticks, 197 random sites). `legal`: placed, box at most 128, a smelter, an outlet, each port a distribution
block facing out of the tight box, inlet rate at most 30/s on a phase conveyor, 4/s on a plain one, else 11/s,
per item within the budget and at most ceil(budget / 30) inlets (P10 as I read it).
Verdict seen, each file alone: `$BEND model/Blocks.bend --verdict`, `$BEND tests/model/blocks.bend --verdict`
-> `ALL PROOFS CHECK`.

## What is tested (evidence, not proof)
Against explore/sim2 of t3/bend-laws-snapshot at 9ee9d02, exact feed, with explore/fable-flow/fixture.py,
fuzz.py, peak.py. "Equal": what EVERY BUILDING HOLDS is the same after EVERY tick.
- All 44 prints of tests/fixtures/banks (the best for k = 1..8 among them), 2400 ticks, Nominal and Float,
  neighbours in placement order, reversed and two shuffles: 352 runs, all equal.
- Random starting counters of the unloaders with shuffled orders (P12): 15 runs of 2000 ticks, all equal.
- Random sites of sim2's generator: 583 without and 302 with plastanium conveyors (900-1500 ticks, both
  timings, shuffled orders; items ride the plastanium in 103): all equal. Every block but the mass driver.
One bug was found this way and fixed (node links stored twice; wrong only from 5 links on a node).
Computed (run, not kernel-evaluated): the 4x3 repeats from tick 352 with period 40; `decide` and `decide_all`
say it runs 3/s, not 3.5/s, two copies run 6/s. `loop_at(job(k2_4x3()), 352n, 39n, {==})` passes the plain
check but `--verdict` says "out of fuel"; 40 ticks in one `{==}` pass: cut a kernel run into pieces.

## Gaps and assumptions (every one)
- Not modelled: the mass driver (a print with one faults from tick 0). Its bolts fly by float trigonometry
  on absolute positions; sim2 has it, the Bend model does not.
- `decide` and `decide_all` take one Timing and Luck (`job`: Nominal, placement order, counters 0). Nothing is
  proved about `runs_always` (P8, P12); no repeat is to be expected under Float timing. P11 is not stated.
- Fuel: the update loop (4 per block), a handover (3) and the plastanium replay (64 per block and step) fault
  when they run out, so a "runs" never rests on them; that they never run out is not proved.
- Unloader counters are kept as ranks (only their order matters); one that wraps at 2^31 - 1 is left out.
- A plastanium conveyor as an inlet counts as 11/s (my choice). Mass driver cost: source 375, rule text 425.
  A sorter set to an item other than sand, coal, silicon cannot be written.
- Flow (the first task) is stopped: `model/Flow.bend`, `tests/model/flow.bend` print `ALL PROOFS CHECK`, but
  `tick_paid`, `made_le`, `enough` hold for the old Ports model only, not the new blocks.
