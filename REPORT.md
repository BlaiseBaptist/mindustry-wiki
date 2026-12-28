INTERIM (branch claude/bend-fable-flow). By rule P9 the Flow proof is stopped; the work is the Bend tick model
of the full block list, `model/Blocks.bend`. Game source: v160.9 tarball by plain curl, kept outside the repo.

## model/Blocks.bend

```
type Block   Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router
             Distributor Overflow Underflow Unloader Driver Void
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
PROVED (kernel): `beats`, the equality (`live_sound`, `live_complete`; text written by explore/fable-flow/
eqgen.py, checked like the rest), `loop_at`, `decide_from`, `decide`. `decide` answers when the run repeats
within 2^k ticks and says Unit otherwise: it is NOT total. That every run repeats needs the safety invariant
and the state codes, which are not written. The ports are blocks of the print; `site` adds what stands
outside, as tests/model-banks.mjs and explore/sim2 do. `legal`: placed, box at most 128, a smelter, an outlet,
each port a distribution block facing out of the tight box, a belt outlet pointing out, inlet rate at most
30/s on a phase conveyor, 4/s on a plain one, 11/s otherwise, per item within the copy's budget and at most
ceil(budget / 30) inlets (P10 as I read it), grid on nodes of the print.

Verdict output seen, each file alone: `$BEND model/Blocks.bend --verdict` and
`$BEND tests/model/blocks.bend --verdict` -> `ALL PROOFS CHECK`.

## What is tested (evidence, not proof)

`tests/model/blocks.bend` main (`$BEND tests/model/blocks.bend`) and, tick by tick, `explore/fable-flow/
fixture.py --trace`. Reference: explore/sim2 of t3/bend-laws-snapshot at 975e802, exact feed. The running
totals of silicon out, coal in and sand in are EQUAL AT EVERY ONE of 2400 ticks, under Nominal and under Float
timing, placement order, for: the 4x3 for two smelters (ports on its own blocks, and as the fixture has it),
4x2, k2-6x2, k3-6x3, k3-9x2, k4-6x4, unloader chain2, chain3, chain3-extra. Blocks exercised: smelter, plain,
titanium and armored conveyor, sorter, inverted sorter, overflow and underflow gate, unloader, phase conveyor,
node, sink. NOT yet run against anything: junction, router, distributor, bridge; other neighbour orders.
Computed by `decide` (run, not kernel-checked): the 4x3 repeats from tick 352 with period 40; it runs 3/s,
does not run 3.5/s, two copies run 6/s. As a fact, `loop_at(job(k2_4x3()), 352n, 39n, {==})` passes the plain
check (11 s) but `--verdict` answers "out of fuel": a kernel proof must cut the run into shorter pieces.

## Gaps and assumptions (every one)

- Not modelled: plastanium conveyor, mass driver (a print with one faults from tick 0, `placed`).
- No safety invariant, no codes, so no total `decide`; nothing proved about `runs_always` (P12 is only stated:
  Luck gives every building's neighbour order and the unloaders' starting counters, kept as ranks).
- P11 (richer supply) is not stated in Bend. The update loop's fuel (4 per building) is not proved enough.
- Mass driver cost: the source gives 125+75+125+50 = 375, the rule text says 425. `cost` uses 375.
- A sorter set to an item other than sand, coal, silicon cannot be written (items are Machine's three).
## Flow (the first task), stopped

`model/Flow.bend` and `tests/model/flow.bend` each print `ALL PROOFS CHECK` with `--verdict`. Proved for the old
Ports model only: `tick_paid`, `made_le`, `enough`. Its facts are false with the new blocks; don't use them there.
