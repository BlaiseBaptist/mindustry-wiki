import Base
import ./Blocks.bend as B
import ./ChainGlassRuns.bend as Ru
import ./ChainGlassSteps.bend as Cs
import ./ChainGlassWhole.bend as Wh
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Ports.bend as P
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./Rate.bend as R

# The 4x2 as a design with any rates, and that the official model of it, for every timing, luck and supply, is the
# machine of ChainGlassRuns.bend. Written by explore/chains2/gen/gen_start.py.

def print(+r0: R.Rate, +r1: R.Rate) -> G.Design:
  G.Design{G.Layout{4n, 2n, [
      G.Tile{G.Factory{Rs.pulverizer_in_metaglass_from_scrap()}, 0n, 1n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Factory{Rs.kiln_in_metaglass_from_scrap()}, 1n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Inverted{}, 0n, 0n, Game.East{}, Some{0n}, None{}, []},
      G.Tile{G.Sorter{}, 3n, 0n, Game.East{}, Some{0n}, None{}, []},
      G.Tile{G.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{0n, 1n}, Game.Link{1n, 0n}]}]},
    [G.Inlet{0n, 0n, Game.South{}, 3n, r0},
     G.Inlet{3n, 0n, Game.East{}, 0n, r1}],
    [P.Outlet{0n, 0n, Game.West{}}],
    [Game.Link{3n, 1n}]}

def places() -> +List<G.Tile>:
  [G.Tile{G.Factory{Rs.pulverizer_in_metaglass_from_scrap()}, 4n, 5n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Factory{Rs.kiln_in_metaglass_from_scrap()}, 5n, 4n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Inverted{}, 4n, 4n, Game.East{}, Some{0n}, None{}, []},
      G.Tile{G.Sorter{}, 7n, 4n, Game.East{}, Some{0n}, None{}, []},
      G.Tile{G.Node{}, 7n, 5n, Game.East{}, None{}, None{}, [Game.Link{4n, 5n}, Game.Link{5n, 4n}]},
      G.Tile{G.Titanium{}, 4n, 3n, Game.North{}, None{}, None{}, []},
      G.Tile{G.Titanium{}, 8n, 4n, Game.West{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 3n, 4n, Game.West{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 4n, 2n, Game.North{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 9n, 4n, Game.West{}, None{}, None{}, []},
      G.Tile{G.Void{}, 2n, 4n, Game.West{}, None{}, None{}, []}]

def raw(oven0: G.Part, oven1: G.Part, +w2: B.Four, +w3: B.Four, +w5: B.Four, +w6: B.Four, +w7: B.Four, +w8: B.Four, +w9: B.Four, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{[oven0,
      oven1,
      G.Gate{B.Invert{}, Some{0n}, w2},
      G.Gate{B.Sort{}, Some{0n}, w3},
      G.Fixed{},
      G.track(43003360, False{}, Game.North{}, B.pick4(w5, Game.North{}), places()),
      G.track(43003360, False{}, Game.West{}, B.pick4(w6, Game.West{}), places()),
      G.track(18790482, False{}, Game.West{}, B.pick4(w7, Game.West{}), places()),
      G.track(18790482, False{}, Game.North{}, B.pick4(w8, Game.North{}), places()),
      G.track(18790482, False{}, Game.West{}, B.pick4(w9, Game.West{}), places()),
      G.Sink{1n}], fs, 0n}

def feeds(+r0: R.Rate, +r1: R.Rate) -> +List<G.Feed>:
  [G.Feed{Some{5n}, Game.North{}, 8n, 3n, r0}, G.Feed{Some{6n}, Game.West{}, 9n, 0n, r1}]

def timed(t: M.Timing, +o: +List<B.Row>, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat) -> {raw(G.oven(t, Rs.pulverizer_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 0n), Cs.sides_p())), G.oven(t, Rs.kiln_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 1n), Cs.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}]), B.four([B.Way{2n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{3n, Game.West{}}, B.Way{9n, Game.East{}}]), B.four([B.Way{2n, Game.East{}}, B.Way{10n, Game.West{}}]), B.four([B.Way{5n, Game.North{}}]), B.four([B.Way{6n, Game.West{}}]), feeds(R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n) : G.Plant}:
  match t:
    case M.Nominal{}:
      {==}
    case M.Float{}:
      {==}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat) -> {G.compile(G.Job{Rs.metaglass_from_scrap(), print(R.Rate{c0, b0}, R.Rate{c1, b1}), t, B.Luck{o, u}}) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n) : G.Plant}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 2n), [B.Way{0n, Game.North{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{7n, Game.West{}}])), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{7n, Game.West{}}]), Lu.sides_same(B.row_at(o, 2n), [B.Way{0n, Game.North{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{7n, Game.West{}}], {==})) :
    {raw(G.oven(t, Rs.pulverizer_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 0n), Cs.sides_p())), G.oven(t, Rs.kiln_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 1n), Cs.sides_b())), _, B.four(B.permute(B.row_at(o, 3n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}])), B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.North{}}, B.Way{8n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{3n, Game.West{}}, B.Way{9n, Game.East{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{2n, Game.East{}}, B.Way{10n, Game.West{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{5n, Game.North{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.West{}}])), feeds(R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 3n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}])), B.four([B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}]), Lu.sides_same(B.row_at(o, 3n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}], {==})) :
    {raw(G.oven(t, Rs.pulverizer_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 0n), Cs.sides_p())), G.oven(t, Rs.kiln_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 1n), Cs.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{7n, Game.West{}}]), _, B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.North{}}, B.Way{8n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{3n, Game.West{}}, B.Way{9n, Game.East{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{2n, Game.East{}}, B.Way{10n, Game.West{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{5n, Game.North{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.West{}}])), feeds(R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.North{}}, B.Way{8n, Game.South{}}])), B.four([B.Way{2n, Game.North{}}, B.Way{8n, Game.South{}}]), Lu.sides_same(B.row_at(o, 5n), [B.Way{2n, Game.North{}}, B.Way{8n, Game.South{}}], {==})) :
    {raw(G.oven(t, Rs.pulverizer_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 0n), Cs.sides_p())), G.oven(t, Rs.kiln_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 1n), Cs.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}]), _, B.four(B.permute(B.row_at(o, 6n), [B.Way{3n, Game.West{}}, B.Way{9n, Game.East{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{2n, Game.East{}}, B.Way{10n, Game.West{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{5n, Game.North{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.West{}}])), feeds(R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 6n), [B.Way{3n, Game.West{}}, B.Way{9n, Game.East{}}])), B.four([B.Way{3n, Game.West{}}, B.Way{9n, Game.East{}}]), Lu.sides_same(B.row_at(o, 6n), [B.Way{3n, Game.West{}}, B.Way{9n, Game.East{}}], {==})) :
    {raw(G.oven(t, Rs.pulverizer_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 0n), Cs.sides_p())), G.oven(t, Rs.kiln_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 1n), Cs.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}]), B.four([B.Way{2n, Game.North{}}, B.Way{8n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 7n), [B.Way{2n, Game.East{}}, B.Way{10n, Game.West{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{5n, Game.North{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.West{}}])), feeds(R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 7n), [B.Way{2n, Game.East{}}, B.Way{10n, Game.West{}}])), B.four([B.Way{2n, Game.East{}}, B.Way{10n, Game.West{}}]), Lu.sides_same(B.row_at(o, 7n), [B.Way{2n, Game.East{}}, B.Way{10n, Game.West{}}], {==})) :
    {raw(G.oven(t, Rs.pulverizer_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 0n), Cs.sides_p())), G.oven(t, Rs.kiln_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 1n), Cs.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}]), B.four([B.Way{2n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{3n, Game.West{}}, B.Way{9n, Game.East{}}]), _, B.four(B.permute(B.row_at(o, 8n), [B.Way{5n, Game.North{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.West{}}])), feeds(R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 8n), [B.Way{5n, Game.North{}}])), B.four([B.Way{5n, Game.North{}}]), Lu.sides_same(B.row_at(o, 8n), [B.Way{5n, Game.North{}}], {==})) :
    {raw(G.oven(t, Rs.pulverizer_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 0n), Cs.sides_p())), G.oven(t, Rs.kiln_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 1n), Cs.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}]), B.four([B.Way{2n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{3n, Game.West{}}, B.Way{9n, Game.East{}}]), B.four([B.Way{2n, Game.East{}}, B.Way{10n, Game.West{}}]), _, B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.West{}}])), feeds(R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.West{}}])), B.four([B.Way{6n, Game.West{}}]), Lu.sides_same(B.row_at(o, 9n), [B.Way{6n, Game.West{}}], {==})) :
    {raw(G.oven(t, Rs.pulverizer_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 0n), Cs.sides_p())), G.oven(t, Rs.kiln_in_metaglass_from_scrap(), True{}, B.permute(B.row_at(o, 1n), Cs.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}]), B.four([B.Way{2n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{3n, Game.West{}}, B.Way{9n, Game.East{}}]), B.four([B.Way{2n, Game.East{}}, B.Way{10n, Game.West{}}]), B.four([B.Way{5n, Game.North{}}]), _, feeds(R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n) : G.Plant}
  timed(t, o, c0, b0, c1, b1)

# The machines' neighbours in the order of the luck.
def codes_P(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{o, u}:
      B.row_at(o, 0n)

def codes_B(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{o, u}:
      B.row_at(o, 1n)

# The print at the start: nothing in it yet.
def fresh() -> Wh.Id:
  Wh.Id{0n, 0n, 0, 0n, 0n, 0n, 0, 0n, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, 0n, 0n, [0n, 1n, 5n, 6n, 7n, 8n, 9n, 10n], 0n, 39n, 0n, 28n, 30n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}

def begin_eq(+t: M.Timing, l: B.Luck, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat) ->
    {G.init(G.Job{Rs.metaglass_from_scrap(), print(R.Rate{c0, b0}, R.Rate{c1, b1}), t, l}) == G.Live{Ru.plant(t, True{}, codes_P(l), codes_B(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(fresh(), 0n, False{})} : G.Live}:
  match l:
    case B.Luck{+o, +u}:
      %Equal.sym(G.Plant, G.compile(G.Job{Rs.metaglass_from_scrap(), print(R.Rate{c0, b0}, R.Rate{c1, b1}), t, B.Luck{o, u}}), Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), compiled(t, o, u, c0, b0, c1, b1)) :
        {G.Live{_, G.start(Rs.metaglass_from_scrap(), G.site(print(R.Rate{c0, b0}, R.Rate{c1, b1})), B.Luck{o, u}, Bool.not(G.placed(print(R.Rate{c0, b0}, R.Rate{c1, b1}))) || G.dock_short(G.site(print(R.Rate{c0, b0}, R.Rate{c1, b1})), B.Luck{o, u}))} == G.Live{Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(fresh(), 0n, False{})} : G.Live}
      {==}
