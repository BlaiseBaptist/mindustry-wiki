import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Ports.bend as P
import ./PyraLine.bend as Li
import ./Rate.bend as R
import ./SurgeBeat.bend as Be
import ./SurgeOne.bend as On
import ./SurgeRuns.bend as Ru
import ./SurgeSteps.bend as Se
import ./SurgeWhole.bend as Wh

# The print of SurgeOne.bend as a design, and that the official model of it, for every
# timing, luck and supply, is the machine of SurgeRuns.bend.
# Written by explore/surge/gen/gen_start.py and fill.py.

def p5x3(+ra1: R.Rate, +ra2: R.Rate, +ra3: R.Rate, +ra4: R.Rate) -> G.Design:
  G.Design{G.Layout{5n, 3n, [
      G.Tile{G.Factory{Rs.surge_smelter()}, 1n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 4n, 2n, Game.West{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 4n, 0n, Game.West{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Node{}, 0n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [G.Inlet{0n, 0n, Game.West{}, 0n, ra1},
     G.Inlet{0n, 2n, Game.West{}, 1n, ra2},
     G.Inlet{4n, 2n, Game.East{}, 2n, ra3},
     G.Inlet{4n, 0n, Game.East{}, 3n, ra4}],
    [P.Outlet{4n, 1n, Game.East{}}],
    [Game.Link{0n, 1n}]}

def places() -> +List<G.Tile>:
  [G.Tile{G.Factory{Rs.surge_smelter()}, 5n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 4n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 4n, 6n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 8n, 6n, Game.West{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 8n, 4n, Game.West{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 8n, 5n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Node{}, 4n, 5n, Game.East{}, None{}, None{}, [Game.Link{5n, 4n}]},
   G.Tile{G.Conveyor{}, 3n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 3n, 6n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 9n, 6n, Game.West{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 9n, 4n, Game.West{}, None{}, None{}, []},
   G.Tile{G.Void{}, 9n, 5n, Game.East{}, None{}, None{}, []}]

def raw(oven: G.Part, +w1: B.Four, +w2: B.Four, +w3: B.Four, +w4: B.Four, +w5: B.Four, +w7: B.Four, +w8: B.Four, +w9: B.Four, +w10: B.Four, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{[oven, G.track(18790482, False{}, Game.East{}, B.pick4(w1, Game.East{}), places()),
   G.track(18790482, False{}, Game.East{}, B.pick4(w2, Game.East{}), places()),
   G.track(18790482, False{}, Game.West{}, B.pick4(w3, Game.West{}), places()),
   G.track(18790482, False{}, Game.West{}, B.pick4(w4, Game.West{}), places()),
   G.track(18790482, False{}, Game.East{}, B.pick4(w5, Game.East{}), places()), G.Fixed{},
   G.track(18790482, False{}, Game.East{}, B.pick4(w7, Game.East{}), places()),
   G.track(18790482, False{}, Game.East{}, B.pick4(w8, Game.East{}), places()),
   G.track(18790482, False{}, Game.West{}, B.pick4(w9, Game.West{}), places()),
   G.track(18790482, False{}, Game.West{}, B.pick4(w10, Game.West{}), places()), G.Sink{4n}], fs, 0n}

def feeds(+ra1: R.Rate, +ra2: R.Rate, +ra3: R.Rate, +ra4: R.Rate) -> +List<G.Feed>:
  [G.Feed{Some{1n}, Game.East{}, 7n, 0n, ra1}, G.Feed{Some{2n}, Game.East{}, 8n, 1n, ra2}, G.Feed{Some{3n}, Game.West{}, 9n, 2n, ra3}, G.Feed{Some{4n}, Game.West{}, 10n, 3n, ra4}]

def timed(t: M.Timing, +o: +List<B.Row>, +c1: Nat, +d1: Nat, +c2: Nat, +d2: Nat, +c3: Nat, +d3: Nat, +c4: Nat, +d4: Nat) -> {raw(G.oven(t, Rs.surge_smelter(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{10n, Game.East{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.East{}}]), B.four([B.Way{1n, Game.East{}}]), B.four([B.Way{2n, Game.East{}}]), B.four([B.Way{3n, Game.West{}}, B.Way{11n, Game.South{}}]), B.four([B.Way{4n, Game.West{}}, B.Way{11n, Game.North{}}]), feeds(R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n) : G.Plant}:
  match t:
    case M.Nominal{}:
      {==}
    case M.Float{}:
      {==}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c1: Nat, +d1: Nat, +c2: Nat, +d2: Nat, +c3: Nat, +d3: Nat, +c4: Nat, +d4: Nat) ->
    {G.compile(G.Job{Rs.surge_alloy(), p5x3(R.Rate{c1, d1}, R.Rate{c2, d2}, R.Rate{c3, d3}, R.Rate{c4, d4}), t, B.Luck{o, u}}) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n) : G.Plant}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 1n), [B.Way{0n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{7n, Game.West{}}])), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{7n, Game.West{}}]), Lu.sides_same(B.row_at(o, 1n), [B.Way{0n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{7n, Game.West{}}], {==})) :
    {raw(G.oven(t, Rs.surge_smelter(), True{}, Se.near(B.row_at(o, 0n))), _, B.four(B.permute(B.row_at(o, 2n), [B.Way{0n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}])), B.four(B.permute(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}])), B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{10n, Game.East{}}])), B.four(B.permute(B.row_at(o, 5n), [B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.East{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{1n, Game.East{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.East{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{3n, Game.West{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{4n, Game.West{}}, B.Way{11n, Game.North{}}])), feeds(R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 2n), [B.Way{0n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}])), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}]), Lu.sides_same(B.row_at(o, 2n), [B.Way{0n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}], {==})) :
    {raw(G.oven(t, Rs.surge_smelter(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{7n, Game.West{}}]), _, B.four(B.permute(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}])), B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{10n, Game.East{}}])), B.four(B.permute(B.row_at(o, 5n), [B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.East{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{1n, Game.East{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.East{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{3n, Game.West{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{4n, Game.West{}}, B.Way{11n, Game.North{}}])), feeds(R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}])), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}]), Lu.sides_same(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}], {==})) :
    {raw(G.oven(t, Rs.surge_smelter(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}]), _, B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{10n, Game.East{}}])), B.four(B.permute(B.row_at(o, 5n), [B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.East{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{1n, Game.East{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.East{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{3n, Game.West{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{4n, Game.West{}}, B.Way{11n, Game.North{}}])), feeds(R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{10n, Game.East{}}])), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{10n, Game.East{}}]), Lu.sides_same(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{10n, Game.East{}}], {==})) :
    {raw(G.oven(t, Rs.surge_smelter(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}]), _, B.four(B.permute(B.row_at(o, 5n), [B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.East{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{1n, Game.East{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.East{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{3n, Game.West{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{4n, Game.West{}}, B.Way{11n, Game.North{}}])), feeds(R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 5n), [B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.East{}}])), B.four([B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.East{}}]), Lu.sides_same(B.row_at(o, 5n), [B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.East{}}], {==})) :
    {raw(G.oven(t, Rs.surge_smelter(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{10n, Game.East{}}]), _, B.four(B.permute(B.row_at(o, 7n), [B.Way{1n, Game.East{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.East{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{3n, Game.West{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{4n, Game.West{}}, B.Way{11n, Game.North{}}])), feeds(R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 7n), [B.Way{1n, Game.East{}}])), B.four([B.Way{1n, Game.East{}}]), Lu.sides_same(B.row_at(o, 7n), [B.Way{1n, Game.East{}}], {==})) :
    {raw(G.oven(t, Rs.surge_smelter(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{10n, Game.East{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.East{}}]), _, B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.East{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{3n, Game.West{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{4n, Game.West{}}, B.Way{11n, Game.North{}}])), feeds(R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.East{}}])), B.four([B.Way{2n, Game.East{}}]), Lu.sides_same(B.row_at(o, 8n), [B.Way{2n, Game.East{}}], {==})) :
    {raw(G.oven(t, Rs.surge_smelter(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{10n, Game.East{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.East{}}]), B.four([B.Way{1n, Game.East{}}]), _, B.four(B.permute(B.row_at(o, 9n), [B.Way{3n, Game.West{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{4n, Game.West{}}, B.Way{11n, Game.North{}}])), feeds(R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 9n), [B.Way{3n, Game.West{}}, B.Way{11n, Game.South{}}])), B.four([B.Way{3n, Game.West{}}, B.Way{11n, Game.South{}}]), Lu.sides_same(B.row_at(o, 9n), [B.Way{3n, Game.West{}}, B.Way{11n, Game.South{}}], {==})) :
    {raw(G.oven(t, Rs.surge_smelter(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{10n, Game.East{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.East{}}]), B.four([B.Way{1n, Game.East{}}]), B.four([B.Way{2n, Game.East{}}]), _, B.four(B.permute(B.row_at(o, 10n), [B.Way{4n, Game.West{}}, B.Way{11n, Game.North{}}])), feeds(R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 10n), [B.Way{4n, Game.West{}}, B.Way{11n, Game.North{}}])), B.four([B.Way{4n, Game.West{}}, B.Way{11n, Game.North{}}]), Lu.sides_same(B.row_at(o, 10n), [B.Way{4n, Game.West{}}, B.Way{11n, Game.North{}}], {==})) :
    {raw(G.oven(t, Rs.surge_smelter(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{7n, Game.West{}}]), B.four([B.Way{0n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{10n, Game.East{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.East{}}]), B.four([B.Way{1n, Game.East{}}]), B.four([B.Way{2n, Game.East{}}]), B.four([B.Way{3n, Game.West{}}, B.Way{11n, Game.South{}}]), _, feeds(R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}))) == Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n) : G.Plant}
  timed(t, o, c1, d1, c2, d2, c3, d3, c4, d4)

# The smelter's neighbours in the order of the luck.
def codes_of(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{o, u}:
      B.row_at(o, 0n)

# The print at the start: nothing in it yet.
def fresh() -> Wh.Id:
  Wh.Id{0n, 0n, 0n, 0n, 0, 0n, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, 0n, 0n, 0n, 0n, [0n, 1n, 2n, 3n, 4n, 5n, 7n, 8n, 9n, 10n, 11n], 74n, 0n, 0n, 0n, 0n, 0n, 0n}

def begin_eq(+t: M.Timing, l: B.Luck, +c1: Nat, +d1: Nat, +c2: Nat, +d2: Nat, +c3: Nat, +d3: Nat, +c4: Nat, +d4: Nat) ->
    {G.init(G.Job{Rs.surge_alloy(), p5x3(R.Rate{c1, d1}, R.Rate{c2, d2}, R.Rate{c3, d3}, R.Rate{c4, d4}), t, l}) == G.Live{Ru.plant(t, True{}, codes_of(l), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n), Wh.state_of(fresh(), 0n, False{})} : G.Live}:
  match l:
    case B.Luck{+o, +u}:
      %Equal.sym(G.Plant, G.compile(G.Job{Rs.surge_alloy(), p5x3(R.Rate{c1, d1}, R.Rate{c2, d2}, R.Rate{c3, d3}, R.Rate{c4, d4}), t, B.Luck{o, u}}), Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n), compiled(t, o, u, c1, d1, c2, d2, c3, d3, c4, d4)) :
        {G.Live{_, G.start(Rs.surge_alloy(), G.site(p5x3(R.Rate{c1, d1}, R.Rate{c2, d2}, R.Rate{c3, d3}, R.Rate{c4, d4})), B.Luck{o, u}, Bool.not(G.placed(p5x3(R.Rate{c1, d1}, R.Rate{c2, d2}, R.Rate{c3, d3}, R.Rate{c4, d4}))) || G.dock_short(G.site(p5x3(R.Rate{c1, d1}, R.Rate{c2, d2}, R.Rate{c3, d3}, R.Rate{c4, d4})), B.Luck{o, u}))} == G.Live{Ru.plant(t, True{}, B.row_at(o, 0n), R.per_tick(R.Rate{c1, d1}), R.per_tick(R.Rate{c2, d2}), R.per_tick(R.Rate{c3, d3}), R.per_tick(R.Rate{c4, d4}), 0n), Wh.state_of(fresh(), 0n, False{})} : G.Live}
      {==}
