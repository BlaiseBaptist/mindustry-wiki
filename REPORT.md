FINISHED - branch claude/bend-ports

Files: model/Ports.bend (import as P), model/PORTS.md, tests/model/ports.bend.
Definitions stable since commit 6ec3746: later commits keep every name and type and only restate two bodies (joins/reached, pure_all) to the same values.

Public signatures (model/Ports.bend):
- type Inlet{x: Nat, y: Nat, from: Game.Rot, item: M.Item, rate: Rate.Rate}  (rate per second; from = direction items move)
- type Outlet{x: Nat, y: Nat, dir: Game.Rot};  type Job{design: Design, timing: M.Timing}
- type Design{layout: Game.Layout, inlets: +List<Inlet>, outlets: +List<Outlet>, grid: +List<Game.Link>}
- def legal(+d: Design, +q: Rate.Request) -> Bool            (q = one copy's share)
- def init(+j: Job) -> Live;  def step(x: Live) -> Live;  def silicon/coal/sand(x: Live) -> Nat
- def serves(+j: Job, q: Rate.Request, +n: Nat) -> Type      (Service.serves over init(j))
- def runs(+q: Rate.Request, +d: Design, +n: Nat) -> Type =
    M.Yes(legal(d, M.split(q, Nat.sub(n, 1n)))) & serves(job(d), q, n)
- def decide(+q: Rate.Request, +d: Design, +n: Nat) -> runs(q, d, n) | (runs(q, d, n) -> Empty)
- def repeat(+j: Job) -> Rep.cycle(~Live, ~step, init(j))
- def old_design(+l: Game.Layout, q: Rate.Request) -> Design  (old ports: coal (left,bottom), sand (left,bottom+1), out (right,bottom))
- law live_sound, live_complete (same_live is equality); law beats
- law init_safe: Safe(j, init(j));  law step_safe: Safe(j, x) -> Safe(j, step(x))
- law coded: Safe(j, x) -> I.covers(1n+code(j, x), bound(j));  law code_inj
- law step_lift: {step(lift(x)) == lift(M.step(x))};  law init_same (needs M.Yes(M.trial(l)))
- law keeps_service(+q, +l, +n, +ok: M.Yes(M.trial(l)), claim: Runs.runs(q, l, n))
    -> serves(job(old_design(l, M.split(q, Nat.sub(n, 1n)))), q, n)
- law loses_nothing: the converse.

Verdicts seen (bend 2.0.41, checksum as given):
- `$BEND model/Ports.bend --verdict` -> ALL PROOFS CHECK
- `$BEND tests/model/ports.bend --verdict` -> ALL PROOFS CHECK (legal facts below)
- `$BEND tests/model/ports.bend` runs 17 expectations, all pass.

Proved (kernel): everything listed under laws above; decide is a total
decision procedure for runs. Exhaustively computed (tests, by running decide):
old 4x2 print runs 1.5/s (not 2/s; 2 copies run 3/s; first repeat tick 108,
period 40, as the old model); sand fed from the north side runs; head-on sand
does not; 4x4 two-row print runs 3/s with one node (link) and with two nodes
linked both ways, not with two unlinked nodes (legal, half the silicon);
node with 9 links + grid runs, 10 links does not (and is illegal); a coal
belt straight into an outlet faults. Kernel-checked: legal/illegal of these
designs. Best found: nothing searched here (no optimality claim).

Gaps and assumptions:
- A model, not the game. Nominal timing; Machine's update order, with one
  feeder per inlet and one sink per outlet after the tiles.
- Multi-node power (touch, both-sided links, smelter bridges, 10-link limit
  incl. grid, range 6) follows the measurements sent to me; only legal designs
  are claimed. Beyond the limits the model's refusal order is not the game's.
- An inlet belt that ever holds another item (e.g. silicon offered by an
  adjacent smelter, P6) faults: my reading of P3. A wrong item at an outlet faults.
- Belt capacity uses displayed speeds 5/s and 10/s (P4 check in legal only).
- The first state faults only if the layout is not placeable; all other port
  rules are in legal, outside the ticks.
- "Keep up within a constant" is Service.serves (wanted rate, up to a constant).
- legal(old_design(l, share)) is NOT proved and is false when the share
  exceeds a belt's capacity; keeps_service carries over service only, and
  assumes the old rule's M.trial(l) (Runs.runs itself does not include it).
