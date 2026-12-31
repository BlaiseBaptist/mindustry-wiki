import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Ports.bend as P
import ./PyraOne.bend as On
import ./PyraBeat.bend as Be
import ./PyraRuns.bend as Ru
import ./PyraLine.bend as Li
import ./PyraWhole.bend as Wh
import ./PyraSteps.bend as Se
import ./Rate.bend as R

# The print of PyraOne.bend as a design, and that the official model of it, for every
# timing, luck and supply, is the machine of PyraRuns.bend. Written by explore/pyratite/gen_start.py.

def p4x2(+r0: R.Rate, +r1: R.Rate, +r2: R.Rate) -> G.Design:
  G.Design{G.Layout{4n, 2n, [
      G.Tile{G.Factory{Rs.pyratite_mixer()}, 1n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Inverted{}, 0n, 1n, Game.East{}, Some{2n}, None{}, []},
      G.Tile{G.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [G.Inlet{0n, 1n, Game.West{}, 0n, r0},
     G.Inlet{0n, 0n, Game.West{}, 1n, r1},
     G.Inlet{0n, 1n, Game.North{}, 2n, r2}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

def places() -> +List<G.Tile>:
  [G.Tile{G.Factory{Rs.pyratite_mixer()}, 5n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 4n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Inverted{}, 4n, 5n, Game.East{}, Some{2n}, None{}, []},
   G.Tile{G.Conveyor{}, 7n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Node{}, 7n, 5n, Game.East{}, None{}, None{}, [Game.Link{5n, 4n}]},
   G.Tile{G.Titanium{}, 3n, 5n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Titanium{}, 4n, 6n, Game.South{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 2n, 5n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 3n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 4n, 7n, Game.South{}, None{}, None{}, []},
   G.Tile{G.Void{}, 8n, 4n, Game.East{}, None{}, None{}, []}]

def raw(oven: G.Part, +w1: B.Four, +w2: B.Four, +w3: B.Four, +w5: B.Four, +w6: B.Four, +w7: B.Four, +w8: B.Four, +w9: B.Four, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{[oven, G.track(18790482, False{}, Game.East{}, B.pick4(w1, Game.East{}), places()),
   G.Gate{B.Invert{}, Some{2n}, w2},
   G.track(18790482, False{}, Game.East{}, B.pick4(w3, Game.East{}), places()), G.Fixed{},
   G.track(43003360, False{}, Game.East{}, B.pick4(w5, Game.East{}), places()),
   G.track(43003360, False{}, Game.South{}, B.pick4(w6, Game.South{}), places()),
   G.track(18790482, False{}, Game.East{}, B.pick4(w7, Game.East{}), places()),
   G.track(18790482, False{}, Game.East{}, B.pick4(w8, Game.East{}), places()),
   G.track(18790482, False{}, Game.South{}, B.pick4(w9, Game.South{}), places()), G.Sink{3n}], fs, 0n}

def feeds(+r0: R.Rate, +r1: R.Rate, +r2: R.Rate) -> +List<G.Feed>:
  [G.Feed{Some{5n}, Game.East{}, 7n, 0n, r0}, G.Feed{Some{1n}, Game.East{}, 8n, 1n, r1}, G.Feed{Some{6n}, Game.South{}, 9n, 2n, r2}]

def timed(t: M.Timing, +o: +List<B.Row>, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat) -> {raw(G.oven(t, Rs.pyratite_mixer(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{10n, Game.East{}}]), B.four([B.Way{2n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{2n, Game.South{}}, B.Way{9n, Game.North{}}]), B.four([B.Way{5n, Game.East{}}]), B.four([B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}]), B.four([B.Way{6n, Game.South{}}]), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}), 0n) : G.Plant}:
  match t:
    case M.Nominal{}:
      {==}
    case M.Float{}:
      {==}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat) ->
    {G.compile(G.Job{Rs.pyratite(), p4x2(R.Rate{a, b}, R.Rate{c, d}, R.Rate{e, f}), t, B.Luck{o, u}}) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}), 0n) : G.Plant}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 1n), [B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}])), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}]), Lu.sides_same(B.row_at(o, 1n), [B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}], {==})) :
    {raw(G.oven(t, Rs.pyratite_mixer(), True{}, Se.near(B.row_at(o, 0n))), _, B.four(B.permute(B.row_at(o, 2n), [B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.North{}}])), B.four(B.permute(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{10n, Game.East{}}])), B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{2n, Game.South{}}, B.Way{9n, Game.North{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{5n, Game.East{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 2n), [B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.North{}}])), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.North{}}]), Lu.sides_same(B.row_at(o, 2n), [B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.North{}}], {==})) :
    {raw(G.oven(t, Rs.pyratite_mixer(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}]), _, B.four(B.permute(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{10n, Game.East{}}])), B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{2n, Game.South{}}, B.Way{9n, Game.North{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{5n, Game.East{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{10n, Game.East{}}])), B.four([B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{10n, Game.East{}}]), Lu.sides_same(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{10n, Game.East{}}], {==})) :
    {raw(G.oven(t, Rs.pyratite_mixer(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{2n, Game.South{}}, B.Way{9n, Game.North{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{5n, Game.East{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.South{}}])), B.four([B.Way{2n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.South{}}]), Lu.sides_same(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.South{}}], {==})) :
    {raw(G.oven(t, Rs.pyratite_mixer(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{10n, Game.East{}}]), _, B.four(B.permute(B.row_at(o, 6n), [B.Way{2n, Game.South{}}, B.Way{9n, Game.North{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{5n, Game.East{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 6n), [B.Way{2n, Game.South{}}, B.Way{9n, Game.North{}}])), B.four([B.Way{2n, Game.South{}}, B.Way{9n, Game.North{}}]), Lu.sides_same(B.row_at(o, 6n), [B.Way{2n, Game.South{}}, B.Way{9n, Game.North{}}], {==})) :
    {raw(G.oven(t, Rs.pyratite_mixer(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{10n, Game.East{}}]), B.four([B.Way{2n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 7n), [B.Way{5n, Game.East{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 7n), [B.Way{5n, Game.East{}}])), B.four([B.Way{5n, Game.East{}}]), Lu.sides_same(B.row_at(o, 7n), [B.Way{5n, Game.East{}}], {==})) :
    {raw(G.oven(t, Rs.pyratite_mixer(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{10n, Game.East{}}]), B.four([B.Way{2n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{2n, Game.South{}}, B.Way{9n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 8n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 8n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}])), B.four([B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}]), Lu.sides_same(B.row_at(o, 8n), [B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}], {==})) :
    {raw(G.oven(t, Rs.pyratite_mixer(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{10n, Game.East{}}]), B.four([B.Way{2n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{2n, Game.South{}}, B.Way{9n, Game.North{}}]), B.four([B.Way{5n, Game.East{}}]), _, B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}])), B.four([B.Way{6n, Game.South{}}]), Lu.sides_same(B.row_at(o, 9n), [B.Way{6n, Game.South{}}], {==})) :
    {raw(G.oven(t, Rs.pyratite_mixer(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{10n, Game.East{}}]), B.four([B.Way{2n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{2n, Game.South{}}, B.Way{9n, Game.North{}}]), B.four([B.Way{5n, Game.East{}}]), B.four([B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}]), _, feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}), 0n) : G.Plant}
  timed(t, o, a, b, c, d, e, f)

# The mixer's neighbours in the order of the luck.
def codes_of(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{o, u}:
      B.row_at(o, 0n)

# The print at the start: nothing in it yet.
def fresh() -> Wh.Id:
  Wh.Id{0n, 0n, 0n, 0, 0n, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, 0n, 0n, 0n, [0n, 1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n], 79n, 0n, 0n, 0n, 0n, 0n}

def begin_eq(+t: M.Timing, l: B.Luck, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat) ->
    {G.init(G.Job{Rs.pyratite(), p4x2(R.Rate{a, b}, R.Rate{c, d}, R.Rate{e, f}), t, l}) == G.Live{Ru.plant(t, True{}, codes_of(l), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}), 0n), Wh.state_of(fresh(), 0n, False{})} : G.Live}:
  match l:
    case B.Luck{+o, +u}:
      %Equal.sym(G.Plant, G.compile(G.Job{Rs.pyratite(), p4x2(R.Rate{a, b}, R.Rate{c, d}, R.Rate{e, f}), t, B.Luck{o, u}}), Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}), 0n), compiled(t, o, u, a, b, c, d, e, f)) :
        {G.Live{_, G.start(Rs.pyratite(), G.site(p4x2(R.Rate{a, b}, R.Rate{c, d}, R.Rate{e, f})), B.Luck{o, u}, Bool.not(G.placed(p4x2(R.Rate{a, b}, R.Rate{c, d}, R.Rate{e, f}))) || G.dock_short(G.site(p4x2(R.Rate{a, b}, R.Rate{c, d}, R.Rate{e, f})), B.Luck{o, u}))} == G.Live{Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), R.per_tick(R.Rate{e, f}), 0n), Wh.state_of(fresh(), 0n, False{})} : G.Live}
      {==}
