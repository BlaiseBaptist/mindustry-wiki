import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Ports.bend as P
import ./WeaverOne.bend as On
import ./PyraLine.bend as Li
import ./WeaverPair.bend as Pa
import ./WeaverPairRuns.bend as Ru
import ./WeaverPairWhole.bend as Pw
import ./Rate.bend as R

# The 4x3 with two weavers as a design, and that the official model of it, for every
# timing, luck and supply, is the machine of WeaverPairRuns.bend.
# Written by explore/phase/gen_pairstart.py.

def p4x3(+r0: R.Rate, +r1: R.Rate) -> G.Design:
  G.Design{G.Layout{4n, 3n, [
      G.Tile{G.Factory{Rs.phase_weaver()}, 2n, 1n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Factory{Rs.phase_weaver()}, 0n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Overflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Sorter{}, 0n, 2n, Game.East{}, Some{2n}, None{}, []},
      G.Tile{G.Overflow{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [G.Inlet{0n, 2n, Game.North{}, 0n, r0},
     G.Inlet{1n, 2n, Game.North{}, 1n, r1}],
    [P.Outlet{2n, 0n, Game.South{}}],
    [Game.Link{3n, 0n}]}

def places() -> +List<G.Tile>:
  [G.Tile{G.Factory{Rs.phase_weaver()}, 6n, 5n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Factory{Rs.phase_weaver()}, 4n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Overflow{}, 6n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Sorter{}, 4n, 6n, Game.East{}, Some{2n}, None{}, []},
   G.Tile{G.Overflow{}, 5n, 6n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Node{}, 7n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}]},
   G.Tile{G.Titanium{}, 4n, 7n, Game.South{}, None{}, None{}, []},
   G.Tile{G.Titanium{}, 5n, 7n, Game.South{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 6n, 3n, Game.South{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 4n, 8n, Game.South{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 5n, 8n, Game.South{}, None{}, None{}, []},
   G.Tile{G.Void{}, 6n, 2n, Game.South{}, None{}, None{}, []}]

def raw(oa: G.Part, ob: G.Part, +w2: B.Four, +w3: B.Four, +w4: B.Four, +w6: B.Four, +w7: B.Four, +w8: B.Four, +w9: B.Four, +w10: B.Four, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{[oa, ob, G.Gate{B.Over{}, None{}, w2}, G.Gate{B.Sort{}, Some{2n}, w3}, G.Gate{B.Over{}, None{}, w4}, G.Fixed{},
   G.track(43003360, False{}, Game.South{}, B.pick4(w6, Game.South{}), places()),
   G.track(43003360, False{}, Game.South{}, B.pick4(w7, Game.South{}), places()),
   G.track(18790482, False{}, Game.South{}, B.pick4(w8, Game.South{}), places()),
   G.track(18790482, False{}, Game.South{}, B.pick4(w9, Game.South{}), places()),
   G.track(18790482, False{}, Game.South{}, B.pick4(w10, Game.South{}), places()), G.Sink{2n}], fs, 0n}

def feeds(+r0: R.Rate, +r1: R.Rate) -> +List<G.Feed>:
  [G.Feed{Some{6n}, Game.South{}, 9n, 0n, r0}, G.Feed{Some{7n}, Game.South{}, 10n, 1n, r1}]

def timed(t: M.Timing, +o: +List<B.Row>, +a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {raw(G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 0n), Pa.sides_a())), G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 1n), Pa.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.North{}}]), B.four([B.Way{3n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.North{}}]), B.four([B.Way{4n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{10n, Game.North{}}]), B.four([B.Way{2n, Game.North{}}, B.Way{11n, Game.South{}}]), B.four([B.Way{6n, Game.South{}}, B.Way{10n, Game.East{}}]), B.four([B.Way{7n, Game.South{}}, B.Way{9n, Game.West{}}]), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}:
  match t:
    case M.Nominal{}:
      {==}
    case M.Float{}:
      {==}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +a: Nat, +b: Nat, +c: Nat, +d: Nat) ->
    {G.compile(G.Job{Rs.phase_fabric(), p4x3(R.Rate{a, b}, R.Rate{c, d}), t, B.Luck{o, u}}) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 2n), [B.Way{0n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}])), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]), Lu.sides_same(B.row_at(o, 2n), [B.Way{0n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}], {==})) :
    {raw(G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 0n), Pa.sides_a())), G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 1n), Pa.sides_b())), _, B.four(B.permute(B.row_at(o, 3n), [B.Way{1n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.North{}}])), B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.North{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{3n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.North{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{4n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{10n, Game.North{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.North{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}, B.Way{10n, Game.East{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{9n, Game.West{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 3n), [B.Way{1n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.North{}}])), B.four([B.Way{1n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.North{}}]), Lu.sides_same(B.row_at(o, 3n), [B.Way{1n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.North{}}], {==})) :
    {raw(G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 0n), Pa.sides_a())), G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 1n), Pa.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.North{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{3n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.North{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{4n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{10n, Game.North{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.North{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}, B.Way{10n, Game.East{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{9n, Game.West{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.North{}}])), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.North{}}]), Lu.sides_same(B.row_at(o, 4n), [B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.North{}}], {==})) :
    {raw(G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 0n), Pa.sides_a())), G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 1n), Pa.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 6n), [B.Way{3n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.North{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{4n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{10n, Game.North{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.North{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}, B.Way{10n, Game.East{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{9n, Game.West{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 6n), [B.Way{3n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.North{}}])), B.four([B.Way{3n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.North{}}]), Lu.sides_same(B.row_at(o, 6n), [B.Way{3n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.North{}}], {==})) :
    {raw(G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 0n), Pa.sides_a())), G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 1n), Pa.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 7n), [B.Way{4n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{10n, Game.North{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.North{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}, B.Way{10n, Game.East{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{9n, Game.West{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 7n), [B.Way{4n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{10n, Game.North{}}])), B.four([B.Way{4n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{10n, Game.North{}}]), Lu.sides_same(B.row_at(o, 7n), [B.Way{4n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{10n, Game.North{}}], {==})) :
    {raw(G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 0n), Pa.sides_a())), G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 1n), Pa.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.North{}}]), B.four([B.Way{3n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.North{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}, B.Way{10n, Game.East{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{9n, Game.West{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.North{}}, B.Way{11n, Game.South{}}])), B.four([B.Way{2n, Game.North{}}, B.Way{11n, Game.South{}}]), Lu.sides_same(B.row_at(o, 8n), [B.Way{2n, Game.North{}}, B.Way{11n, Game.South{}}], {==})) :
    {raw(G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 0n), Pa.sides_a())), G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 1n), Pa.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.North{}}]), B.four([B.Way{3n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.North{}}]), B.four([B.Way{4n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{10n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}, B.Way{10n, Game.East{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{9n, Game.West{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 9n), [B.Way{6n, Game.South{}}, B.Way{10n, Game.East{}}])), B.four([B.Way{6n, Game.South{}}, B.Way{10n, Game.East{}}]), Lu.sides_same(B.row_at(o, 9n), [B.Way{6n, Game.South{}}, B.Way{10n, Game.East{}}], {==})) :
    {raw(G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 0n), Pa.sides_a())), G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 1n), Pa.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.North{}}]), B.four([B.Way{3n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.North{}}]), B.four([B.Way{4n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{10n, Game.North{}}]), B.four([B.Way{2n, Game.North{}}, B.Way{11n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{9n, Game.West{}}])), feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{9n, Game.West{}}])), B.four([B.Way{7n, Game.South{}}, B.Way{9n, Game.West{}}]), Lu.sides_same(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{9n, Game.West{}}], {==})) :
    {raw(G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 0n), Pa.sides_a())), G.oven(t, Rs.phase_weaver(), True{}, Pa.near(B.row_at(o, 1n), Pa.sides_b())), B.four([B.Way{0n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.North{}}]), B.four([B.Way{3n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.North{}}]), B.four([B.Way{4n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{10n, Game.North{}}]), B.four([B.Way{2n, Game.North{}}, B.Way{11n, Game.South{}}]), B.four([B.Way{6n, Game.South{}}, B.Way{10n, Game.East{}}]), _, feeds(R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}))) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n) : G.Plant}
  timed(t, o, a, b, c, d)

# The weavers' neighbours in the order of the luck.
def codes_0(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{o, u}:
      B.row_at(o, 0n)

def codes_1(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{o, u}:
      B.row_at(o, 1n)

# The print at the start: nothing in it yet.
def fresh() -> Pw.Id:
  Pw.Id{0n, 0n, 0n, 0, 0n, 0n, 0n, 0n, 0, 0n, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, 0n, 0n, [0n, 1n, 6n, 7n, 8n, 9n, 10n, 11n], 119n, 119n, 0n, 0n, 0n, 0n, 0n}

def begin_eq(+t: M.Timing, l: B.Luck, +a: Nat, +b: Nat, +c: Nat, +d: Nat) ->
    {G.init(G.Job{Rs.phase_fabric(), p4x3(R.Rate{a, b}, R.Rate{c, d}), t, l}) == G.Live{Ru.plant(t, True{}, codes_0(l), codes_1(l), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n), Pw.state_of(fresh(), 0n, False{})} : G.Live}:
  match l:
    case B.Luck{+o, +u}:
      %Equal.sym(G.Plant, G.compile(G.Job{Rs.phase_fabric(), p4x3(R.Rate{a, b}, R.Rate{c, d}), t, B.Luck{o, u}}), Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n), compiled(t, o, u, a, b, c, d)) :
        {G.Live{_, G.start(Rs.phase_fabric(), G.site(p4x3(R.Rate{a, b}, R.Rate{c, d})), B.Luck{o, u}, Bool.not(G.placed(p4x3(R.Rate{a, b}, R.Rate{c, d}))) || G.dock_short(G.site(p4x3(R.Rate{a, b}, R.Rate{c, d})), B.Luck{o, u}))} == G.Live{Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), R.per_tick(R.Rate{a, b}), R.per_tick(R.Rate{c, d}), 0n), Pw.state_of(fresh(), 0n, False{})} : G.Live}
      {==}
