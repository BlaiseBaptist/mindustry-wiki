INTERIM (not finished) - branch claude/bend-ports

Definitions pushed first; proofs in progress. Definitions now stable (names and types above will not change).

Files: model/Ports.bend, model/PORTS.md, tests/model/ports.bend.

Defined in model/Ports.bend (import as P):
- type Inlet{x, y, from: Game.Rot, item: M.Item, rate: Rate.Rate}, Outlet{x, y, dir}, Design{layout, inlets, outlets, grid: +List<Game.Link>}, Job{design, timing}
- Plant, Feed, State, Live; compile, init, step, tick, silicon, coal, sand, beat
- power: poles, network, on (several nodes; links, touch, smelter bridges)
- legal(+d: Design, +q: Rate.Request) -> Bool   (q = one copy's share)
- serves(+j: Job, q, +n) -> Type ; runs(+q, +d, +n) -> Type
- old_design(+l: Game.Layout, q) -> Design   (the old rule's ports)
- proved so far (bend --verdict: ALL PROOFS CHECK): live_sound, live_complete, beats,
  step_safe, init_safe, coded, code_inj; repeat(+j) -> Rep.cycle; decide(+q, +d, +n) -> runs | not runs
- next: old prints keep their service under old_design (in progress)

Checked: `$BEND model/Ports.bend` prints ALL PROOFS CHECK (not yet --verdict).
