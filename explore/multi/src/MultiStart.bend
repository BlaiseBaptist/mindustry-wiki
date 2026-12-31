import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenWetRecipes.bend as Ws
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./MultiOne.bend as On
import ./MultiRuns.bend as Ru
import ./MultiSteps.bend as Se
import ./MultiTick.bend as Tk
import ./Ports.bend as P
import ./PyraLine.bend as Li
import ./Rate.bend as R

# The 3x4 for one multi-press as a design (without its conduit, which is not in
# the item model), and that the official model of it, for every timing, luck and
# supply, is the machine of MultiRuns.bend. Written by explore/multi/fill.py.

def tile(b: G.Block, x: Nat, y: Nat, it: Maybe<&2, Nat>, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, Game.East{}, it, None{}, links}

def p3x4(+r0: R.Rate) -> G.Design:
  G.Design{G.Layout{3n, 4n, [tile(G.Factory{Ws.multi_press()}, 0n, 0n, None{}, []), tile(G.Sorter{}, 0n, 3n, Some{1n}, []), tile(G.Node{}, 1n, 3n, None{}, [Game.Link{1n, 1n}])]},
    [G.Inlet{0n, 3n, Game.North{}, 1n, r0}], [P.Outlet{0n, 3n, Game.West{}}], [Game.Link{1n, 3n}]}

def places() -> +List<G.Tile>:
  [tile(G.Factory{Ws.multi_press()}, 4n, 4n, None{}, []), tile(G.Sorter{}, 4n, 7n, Some{1n}, []), tile(G.Node{}, 5n, 7n, None{}, [Game.Link{5n, 5n}]),
   G.Tile{G.Titanium{}, 4n, 8n, Game.South{}, None{}, None{}, []}, G.Tile{G.Conveyor{}, 3n, 7n, Game.West{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 4n, 9n, Game.South{}, None{}, None{}, []}, G.Tile{G.Void{}, 2n, 7n, Game.West{}, None{}, None{}, []}]

def raw(oven: G.Part, +w1: B.Four, +w3: B.Four, +w4: B.Four, +w5: B.Four, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{[oven, G.Gate{B.Sort{}, Some{1n}, w1}, G.Fixed{},
    G.track(43003360, False{}, Game.South{}, B.pick4(w3, Game.South{}), places()),
    G.track(18790482, False{}, Game.West{}, B.pick4(w4, Game.West{}), places()),
    G.track(18790482, False{}, Game.South{}, B.pick4(w5, Game.South{}), places()), G.Sink{0n}], fs, 0n}

def timed(t: M.Timing, +o: +List<B.Row>, +a: Nat, +b: Nat) -> {raw(G.oven(t, Ws.multi_press(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.South{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.West{}}]), B.four([B.Way{1n, Game.South{}}, B.Way{5n, Game.North{}}]), B.four([B.Way{1n, Game.East{}}, B.Way{6n, Game.West{}}]), B.four([B.Way{3n, Game.South{}}]), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{a, b})}]) == Ru.plant(t, True{}, B.row_at(o, 0n), 0n, R.per_tick(R.Rate{a, b})) : G.Plant}:
  match t:
    case M.Nominal{}:
      {==}
    case M.Float{}:
      {==}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +a: Nat, +b: Nat) ->
    {G.compile(G.Job{Ws.graphite_with_water(), p3x4(R.Rate{a, b}), t, B.Luck{o, u}}) == Ru.plant(t, True{}, B.row_at(o, 0n), 0n, R.per_tick(R.Rate{a, b})) : G.Plant}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 1n), [B.Way{0n, Game.South{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.West{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.West{}}]), Lu.sides_same(B.row_at(o, 1n), [B.Way{0n, Game.South{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.West{}}], {==})) :
    {raw(G.oven(t, Ws.multi_press(), True{}, Se.near(B.row_at(o, 0n))), _, B.four(B.permute(B.row_at(o, 3n), [B.Way{1n, Game.South{}}, B.Way{5n, Game.North{}}])), B.four(B.permute(B.row_at(o, 4n), [B.Way{1n, Game.East{}}, B.Way{6n, Game.West{}}])), B.four(B.permute(B.row_at(o, 5n), [B.Way{3n, Game.South{}}])), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{a, b})}]) == Ru.plant(t, True{}, B.row_at(o, 0n), 0n, R.per_tick(R.Rate{a, b})) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 3n), [B.Way{1n, Game.South{}}, B.Way{5n, Game.North{}}])), B.four([B.Way{1n, Game.South{}}, B.Way{5n, Game.North{}}]), Lu.sides_same(B.row_at(o, 3n), [B.Way{1n, Game.South{}}, B.Way{5n, Game.North{}}], {==})) :
    {raw(G.oven(t, Ws.multi_press(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.South{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.West{}}]), _, B.four(B.permute(B.row_at(o, 4n), [B.Way{1n, Game.East{}}, B.Way{6n, Game.West{}}])), B.four(B.permute(B.row_at(o, 5n), [B.Way{3n, Game.South{}}])), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{a, b})}]) == Ru.plant(t, True{}, B.row_at(o, 0n), 0n, R.per_tick(R.Rate{a, b})) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 4n), [B.Way{1n, Game.East{}}, B.Way{6n, Game.West{}}])), B.four([B.Way{1n, Game.East{}}, B.Way{6n, Game.West{}}]), Lu.sides_same(B.row_at(o, 4n), [B.Way{1n, Game.East{}}, B.Way{6n, Game.West{}}], {==})) :
    {raw(G.oven(t, Ws.multi_press(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.South{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.West{}}]), B.four([B.Way{1n, Game.South{}}, B.Way{5n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 5n), [B.Way{3n, Game.South{}}])), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{a, b})}]) == Ru.plant(t, True{}, B.row_at(o, 0n), 0n, R.per_tick(R.Rate{a, b})) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 5n), [B.Way{3n, Game.South{}}])), B.four([B.Way{3n, Game.South{}}]), Lu.sides_same(B.row_at(o, 5n), [B.Way{3n, Game.South{}}], {==})) :
    {raw(G.oven(t, Ws.multi_press(), True{}, Se.near(B.row_at(o, 0n))), B.four([B.Way{0n, Game.South{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.West{}}]), B.four([B.Way{1n, Game.South{}}, B.Way{5n, Game.North{}}]), B.four([B.Way{1n, Game.East{}}, B.Way{6n, Game.West{}}]), _, [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{a, b})}]) == Ru.plant(t, True{}, B.row_at(o, 0n), 0n, R.per_tick(R.Rate{a, b})) : G.Plant}
  timed(t, o, a, b)

# The press's neighbours in the order of the luck.
def codes_of(l: B.Luck) -> +List<Nat>:
  match l:
    case B.Luck{o, u}:
      B.row_at(o, 0n)

# The print at the start: nothing in it yet, a whole craft to do.
def fresh() -> Tk.Id:
  Tk.Id{0n, 0, 0n, On.Bt{Li.P0{}, M.one(), 0n}, On.Bt{Li.P0{}, M.one(), 0n}, 0n, [3n, 4n, 5n, 6n], 0n, 29n, 0n, 0n}

def begin_eq(+t: M.Timing, l: B.Luck, +a: Nat, +b: Nat) ->
    {G.init(G.Job{Ws.graphite_with_water(), p3x4(R.Rate{a, b}), t, l}) == G.Live{Ru.plant(t, True{}, codes_of(l), 0n, R.per_tick(R.Rate{a, b})), Tk.state_of(fresh(), 0n, False{})} : G.Live}:
  match l:
    case B.Luck{+o, +u}:
      %Equal.sym(G.Plant, G.compile(G.Job{Ws.graphite_with_water(), p3x4(R.Rate{a, b}), t, B.Luck{o, u}}), Ru.plant(t, True{}, B.row_at(o, 0n), 0n, R.per_tick(R.Rate{a, b})), compiled(t, o, u, a, b)) :
        {G.Live{_, G.start(Ws.graphite_with_water(), G.site(p3x4(R.Rate{a, b})), B.Luck{o, u}, Bool.not(G.placed(p3x4(R.Rate{a, b}))) || G.dock_short(G.site(p3x4(R.Rate{a, b})), B.Luck{o, u}))} == G.Live{Ru.plant(t, True{}, B.row_at(o, 0n), 0n, R.per_tick(R.Rate{a, b})), Tk.state_of(fresh(), 0n, False{})} : G.Live}
      {==}
