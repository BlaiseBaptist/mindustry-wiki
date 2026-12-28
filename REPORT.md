INTERIM (branch claude/bend-fable-flow). By rule P9 the Flow proof is stopped; the work is the Bend tick model
of the full block list, `model/Blocks.bend`. Game source: v160.9 tarball by plain curl, kept outside the repo.

## model/Blocks.bend
```
type Block   Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void
type Tile    Tile{block, x, y, rot: Game.Rot, item: Maybe<&2, M.Item>, to: Maybe<&2, Game.Link>, links}
type Design  Design{layout: Layout{width, height, tiles}, inlets: +List<P.Inlet>, outlets: +List<P.Outlet>, grid}
type Luck    Luck{orders: +List<Row>, used: +List<Row>}        type Job  Job{design, timing: M.Timing, luck}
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
def decide(+k, +q, +d, +n) -> (runs(q, d, n) | (runs(q, d, n) -> Empty)) | Unit
```
PROVED (kernel): `beats`, the equality (`live_sound`, `live_complete`; text from eqgen.py, checked like the
rest), `loop_at`, `decide_from`, `decide`. `decide` answers when the run repeats within 2^k ticks and says
Unit otherwise: NOT total. That every run repeats needs a safety invariant and state codes, not written.
The ports are blocks of the print; `site` adds what stands outside, as tests/model-banks.mjs and sim2 do.
`legal`: placed, box at most 128, a smelter, an outlet, each port a distribution block facing out of the tight
box, a belt outlet pointing out, inlet rate at most 30/s on a phase conveyor, 4/s on a plain one, 11/s
otherwise, per item within the copy's budget and at most ceil(budget / 30) inlets (P10 as I read it), grid
on nodes of the print. Verdict output seen, each file alone: `$BEND model/Blocks.bend --verdict` and
`$BEND tests/model/blocks.bend --verdict` -> `ALL PROOFS CHECK`.

## What is tested (evidence, not proof)
Reference: explore/sim2 of t3/bend-laws-snapshot at 9ee9d02, exact feed. Tools: explore/fable-flow/fixture.py
(a fixture as a Bend design; lists totals or what every building holds each tick), fuzz.py, eqgen.py.
"Equal" below means: what EVERY BUILDING HOLDS is the same after EVERY tick.
- All 44 prints of tests/fixtures/banks (the best ones for k = 1..8 among them), 2400 ticks, Nominal and Float,
  neighbours in placement order, reversed and two shuffles: 352 runs, all equal.
- Random starting counters of the unloaders with shuffled orders (P12): 15 runs of 2000 ticks, all equal.
- Random sites of sim2's own generator: 583 without plastanium (1200-1500 ticks, both timings) and 302 with
  plastanium conveyors (900 ticks, both timings, shuffled orders; items ride the conveyors in 103): all equal.
Every block but the mass driver is exercised. One bug was found this way and fixed (node links were stored
twice; wrong only from 5 links on a node). `tests/model/blocks.bend` main keeps 15 of these runs as numbers.
Computed by `decide` (run, not kernel-checked): the 4x3 repeats from tick 352 with period 40; it runs 3/s,
not 3.5/s, two copies run 6/s. `loop_at(job(k2_4x3()), 352n, 39n, {==})` passes the plain check (11 s) but
`--verdict` says "out of fuel"; 40 ticks in one `{==}` pass it. A kernel proof must cut the run into pieces.
## Gaps and assumptions (every one)
- Not modelled: the mass driver (a print with one faults from tick 0, `placed`). Its bolts fly by float
  trigonometry on absolute positions; sim2 has it, the Bend model does not.
- Plastanium conveyors: which ones load, carry or unload is a replay of the placements with fuel 64 per block
  and step; not proved enough (a print that runs out faults). As an inlet one counts as 11/s (my choice).
- No safety invariant, no codes, so no total `decide`; nothing proved about `runs_always`. P12 is stated only:
  Luck gives every building's neighbour order and the unloaders' starting counters. Counters are kept as
  ranks (only their order matters); a counter that wraps at 2^31 - 1 is left out, as in sim2.
- P11 (richer supply) is not stated in Bend. The update loop's fuel (4 per building) is not proved enough.
- Mass driver cost: the source gives 125+75+125+50 = 375, the rule text says 425. `cost` uses 375.
- A sorter set to an item other than sand, coal, silicon cannot be written (items are Machine's three).
- Flow (the first task) is stopped: `model/Flow.bend` and `tests/model/flow.bend` each print `ALL PROOFS CHECK`
  with `--verdict`, but `tick_paid`, `made_le`, `enough` hold for the old Ports model only, not the new blocks.
