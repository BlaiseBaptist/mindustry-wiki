INTERIM (branch claude/bend-fable-flow). Task changed by rule P9: the Flow proof is stopped, the work is now
the Bend tick model for the full block list, `model/Blocks.bend`. Game source: v160.9 tarball by plain curl
from codeload.github.com (59,738,123 bytes), kept outside the repo.

## model/Blocks.bend (definitions; proofs not started)

```
type Block   Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router
             Distributor Overflow Underflow Unloader Driver Void
type Tile    Tile{block, x, y, rot: Game.Rot, item: Maybe<&2, M.Item>, to: Maybe<&2, Game.Link>, links}
type Layout  Layout{width, height, tiles}
type Design  Design{layout, inlets: +List<P.Inlet>, outlets: +List<P.Outlet>, grid: +List<Game.Link>}
type Luck    Luck{orders: +List<Row>, used: +List<Row>}        type Job  Job{design, timing: M.Timing, luck}
def size(b: Block) -> Nat          def cost(b: Block) -> Nat
def site(d: Design) -> Site        def power(+places, nodes, own) -> +List<Bool>
def compile(j: Job) -> Plant       def init(+j: Job) -> Live       def step(x: Live) -> Live
def tick(+m: Plant, s: State) -> After                             def beat(x: Live) -> Service.Tally<Live>
def report(x: Live) -> M.Report    def silicon / coal / sand (x: Live) -> Nat
def job(+d: Design) -> Job         def no_luck() -> Luck           def placed(+d: Design) -> Bool
def serves(+j: Job, q: Rate.Request, +n: Nat) -> Type   (Service.serves on init(j), as Ports.serves)
```
Reuses Machine (items, belt arithmetic, Report, Timing) and Ports (Inlet, Outlet). The ports are blocks of the
print: `site` adds what stands outside, as tests/model-banks.mjs and explore/sim2 do (a belt pointing away from
the supply is fed directly; any other inlet block from a belt just outside; a phase inlet above 11/s from an
outside phase conveyor; an outlet that is not a belt pointing out hands to a conveyor outside; then the sinks).

Verdict output seen, each file alone:
`$BEND model/Blocks.bend --verdict` -> `ALL PROOFS CHECK`; `$BEND tests/model/blocks.bend --verdict` ->
`ALL PROOFS CHECK`. (These files hold definitions and the old block-table laws; no new theorem yet.)

## What is tested, and how (evidence, not proof)

`tests/model/blocks.bend` main (run it: `$BEND tests/model/blocks.bend`) and, tick by tick,
`explore/fable-flow/fixture.py --trace`. Reference: explore/sim2 of t3/bend-laws-snapshot (equal to the game
on 2,000 random prints), exact feed. The running totals of silicon out, coal in and sand in are EQUAL AT EVERY
ONE of 2400 ticks, under Nominal and under Float timing, for: the 4x3 for two smelters (ports on its own
blocks, and as the fixture has it), 4x2, k2-6x2, k3-6x3, k3-9x2, k4-6x4, unloader chain2, chain3, chain3-extra.
Blocks exercised: smelter, plain, titanium and armored conveyor, sorter, inverted sorter, overflow and
underflow gate, unloader, phase conveyor, node, sink. Written from the source but NOT yet run against
anything: junction, router, distributor, bridge. k6-7x5.json: sim2 itself refuses the file, not compared.

## Gaps and assumptions (every one)

- Not modelled: plastanium conveyor, mass driver (a print with one faults from tick 0, `placed`).
- No `legal`, `runs`, `decide`, codes, equality or safety proofs yet; they come after the definitions.
- P12: `Luck` carries, per building, a code for the order of its neighbours (any code gives an order, every
  order has a code) and the unloaders' starting counters; the model is a function of it, `job` uses placement
  order and zeros. Unloader counters are kept as ranks (only their order matters), so states stay finite.
  The intended theorem quantifies over Luck; nothing is proved for it yet. Other orders are untested.
- The update loop takes fuel 4 * (number of buildings); running out sets the fault flag. Not yet proved enough.
- Mass driver cost: the source gives 125+75+125+50 = 375, the rule text says 425. `cost` uses 375.
- A sorter set to an item other than sand, coal, silicon cannot be written (items are Machine's three).
- Distributor is modelled as a router with 2x2 footprint (same class in the source); untested.

## Flow (the first task), as it stands

`model/Flow.bend` and `tests/model/flow.bend` each print `ALL PROOFS CHECK` with `--verdict`. Proved for the old
Ports model only (smelter, conveyor, titanium conveyor, node): `tick_paid`, `made_le`, and
`enough(j, infos, num, den, snd, s) : I.covers(40 * num, den * lawake(infos, P.init(j)))`. Steps S and F of that
task were not done. With the new blocks those facts are false in general, so nothing here may be used for
prints that contain them.
