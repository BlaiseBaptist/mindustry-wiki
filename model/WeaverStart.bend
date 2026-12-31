import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Ports.bend as P
import ./WeaverOne.bend as On
import ./WeaverBeat.bend as Be
import ./WeaverRuns.bend as Ru
import ./PyraLine.bend as Li
import ./WeaverWhole.bend as Wh
import ./WeaverSteps.bend as Se
import ./Rate.bend as R

# The print of WeaverOne.bend as a design, and that the official model of it, for every
# timing, luck and supply, is the machine of WeaverRuns.bend. Written by explore/phase/gen_start.py.

def p4x2(+r0: R.Rate, +r1: R.Rate) -> G.Design:
  G.Design{G.Layout{4n, 2n, [
      G.Tile{G.Factory{Rs.phase_weaver()}, 1n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Titanium{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [G.Inlet{0n, 1n, Game.West{}, 0n, r0},
     G.Inlet{0n, 0n, Game.West{}, 1n, r1}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

def places() -> +List<G.Tile>:
  [G.Tile{G.Factory{Rs.phase_weaver()}, 5n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 4n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Titanium{}, 4n, 5n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 7n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Node{}, 7n, 5n, Game.East{}, None{}, None{}, [Game.Link{5n, 4n}]},
   G.Tile{G.Conveyor{}, 3n, 5n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 3n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Void{}, 8n, 4n, Game.East{}, None{}, None{}, []}]

def raw(oven: G.Part, +w1: B.Four, +w2: B.Four, +w3: B.Four, +w5: B.Four, +w6: B.Four, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{[oven, G.track(18790482, False{}, Game.East{}, B.pick4(w1, Game.East{}), places()),
   G.track(43003360, False{}, Game.East{}, B.pick4(w2, Game.East{}), places()),
   G.track(18790482, False{}, Game.East{}, B.pick4(w3, Game.East{}), places()), G.Fixed{},
   G.track(18790482, False{}, Game.East{}, B.pick4(w5, Game.East{}), places()),
   G.track(18790482, False{}, Game.East{}, B.pick4(w6, Game.East{}), places()), G.Sink{2n}], fs, 0n}

def feeds(+r0: R.Rate, +r1: R.Rate) -> +List<G.Feed>:
  [G.Feed{Some{2n}, Game.East{}, 5n, 0n, r0}, G.Feed{Some{1n}, Game.East{}, 6n, 1n, r1}]

def timed(t: M.Timing, +o: +List<B.Row>, +a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {raw(G.oven(t, Rs.phase_weaver(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{6n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{7n, Game.East{}}]), B.four([B.Way{2n, Game.East{}}, B.Way{6n, Game.South{}}]), B.four([B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}]), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}:
  match t:
    case M.Nominal{}:
      {==}
    case M.Float{}:
      {==}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +a: Nat, +b: Nat, +c: Nat, +d: Nat) ->
    {G.compile(G.Job{Rs.phase_fabric(), p4x2(R.Rate{a, b}, R.Rate{c, d}), t, B.Luck{o, u}}) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 1n), [B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{6n, Game.West{}}])), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{6n, Game.West{}}]), Lu.sides_same(B.row_at(o, 1n), [B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{6n, Game.West{}}], {==})) :
    {raw(G.oven(t, Rs.phase_weaver(), True{}, Se.near(B.row_at(o, 0n))), _, B.four(B.permute(B.row_at(o, 2n), [B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}])), B.four(B.permute(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{7n, Game.East{}}])), B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{6n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 2n), [B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}])), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}]), Lu.sides_same(B.row_at(o, 2n), [B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}], {==})) :
    {raw(G.oven(t, Rs.phase_weaver(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{6n, Game.West{}}]), _, B.four(B.permute(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{7n, Game.East{}}])), B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{6n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{7n, Game.East{}}])), B.four([B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{7n, Game.East{}}]), Lu.sides_same(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{7n, Game.East{}}], {==})) :
    {raw(G.oven(t, Rs.phase_weaver(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{6n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}]), _, B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{6n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{6n, Game.South{}}])), B.four([B.Way{2n, Game.East{}}, B.Way{6n, Game.South{}}]), Lu.sides_same(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{6n, Game.South{}}], {==})) :
    {raw(G.oven(t, Rs.phase_weaver(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{6n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{7n, Game.East{}}]), _, B.four(B.permute(B.row_at(o, 6n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 6n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}])), B.four([B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}]), Lu.sides_same(B.row_at(o, 6n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}], {==})) :
    {raw(G.oven(t, Rs.phase_weaver(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{6n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{7n, Game.East{}}]), B.four([B.Way{2n, Game.East{}}, B.Way{6n, Game.South{}}]), _, feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}
  timed(t, o, a, b, c, d)

# The weaver's neighbours in the order of the luck.
def codes_of(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{o, u}:
      B.row_at(o, 0n)

# The print at the start: nothing in it yet.
def fresh() -> Wh.Id:
  Wh.Id{0n, 0n, 0, 0n, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, 0n, 0n, [0n, 1n, 2n, 3n, 5n, 6n, 7n], 119n, 0n, 0n, 0n, 0n}

def begin_eq(+t: M.Timing, l: B.Luck, +a: Nat, +b: Nat, +c: Nat, +d: Nat) ->
    {G.init(G.Job{Rs.phase_fabric(), p4x2(R.Rate{a, b}, R.Rate{c, d}), t, l}) == G.Live{Ru.plant(t, True{}, codes_of(l), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n), Wh.state_of(fresh(), 0n, False{})} : G.Live}:
  match l:
    case B.Luck{+o, +u}:
      %Equal.sym(G.Plant, G.compile(G.Job{Rs.phase_fabric(), p4x2(R.Rate{a, b}, R.Rate{c, d}), t, B.Luck{o, u}}), Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n), compiled(t, o, u, a, b, c, d)) :
        {G.Live{_, G.start(Rs.phase_fabric(), G.site(p4x2(R.Rate{a, b}, R.Rate{c, d})), B.Luck{o, u}, Bool.not(G.placed(p4x2(R.Rate{a, b}, R.Rate{c, d}))) || G.dock_short(G.site(p4x2(R.Rate{a, b}, R.Rate{c, d})), B.Luck{o, u}))} == G.Live{Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n), Wh.state_of(fresh(), 0n, False{})} : G.Live}
      {==}
