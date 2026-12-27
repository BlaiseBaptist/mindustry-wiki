INTERIM (not finished) - branch claude/bend-ports

Definitions pushed first; proofs in progress. Not stable yet: names may still change.

Files: model/Ports.bend, model/PORTS.md, tests/model/ports.bend.

Defined in model/Ports.bend (import as P):
- type Inlet{x, y, from: Game.Rot, item: M.Item, rate: Rate.Rate}, Outlet{x, y, dir}, Design{layout, inlets, outlets, grid: +List<Game.Link>}, Job{design, timing}
- Plant, Feed, State, Live; compile, init, step, tick, silicon, coal, sand, beat
- power: poles, network, on (several nodes; links, touch, smelter bridges)
- legal(+d: Design, +q: Rate.Request) -> Bool   (q = one copy's share)
- serves(+j: Job, q, +n) -> Type ; runs(+q, +d, +n) -> Type
- old_design(+l: Game.Layout, q) -> Design   (the old rule's ports)
- proved so far: live_sound, live_complete, beats

Checked: `$BEND model/Ports.bend` prints ALL PROOFS CHECK (not yet --verdict).
