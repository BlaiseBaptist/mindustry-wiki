import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenWetRecipes.bend as Ws
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./MultiOne.bend as On
import ./MultiPairOne.bend as D
import ./MultiPairRuns.bend as Ru
import ./MultiPairTick.bend as Tc
import ./Ports.bend as P
import ./PyraLine.bend as Li
import ./Rate.bend as R

# The 6x4 for two multi-presses as a design (without its liquid router, which is not
# in the item model), and that the official model of it, for every timing, luck and
# supply, is the machine of MultiPairRuns.bend. Written by explore/multi/gen_pair_close.py.

def tile(b: G.Block, x: Nat, y: Nat, d: Game.Rot, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, d, None{}, None{}, links}

# Coal comes in over (2, 3) from the north; graphite leaves (0, 3) to the north and
# (4, 0) to the south.
def p6x4(+r0: R.Rate) -> G.Design:
  G.Design{G.Layout{6n, 4n, [tile(G.Factory{Ws.multi_press()}, 0n, 0n, Game.East{}, []), tile(G.Factory{Ws.multi_press()}, 3n, 1n, Game.East{}, []), tile(G.Overflow{}, 2n, 3n, Game.East{}, []),
     tile(G.Node{}, 1n, 3n, Game.East{}, [Game.Link{1n, 1n}, Game.Link{4n, 2n}]), tile(G.Conveyor{}, 0n, 3n, Game.North{}, []), tile(G.Conveyor{}, 4n, 0n, Game.South{}, [])]},
    [G.Inlet{2n, 3n, Game.North{}, 1n, r0}], [P.Outlet{0n, 3n, Game.North{}}, P.Outlet{4n, 0n, Game.South{}}], [Game.Link{1n, 3n}]}

def places() -> +List<G.Tile>:
  [tile(G.Factory{Ws.multi_press()}, 4n, 4n, Game.East{}, []), tile(G.Factory{Ws.multi_press()}, 7n, 5n, Game.East{}, []), tile(G.Overflow{}, 6n, 7n, Game.East{}, []),
     tile(G.Node{}, 5n, 7n, Game.East{}, [Game.Link{5n, 5n}, Game.Link{8n, 6n}]), tile(G.Conveyor{}, 4n, 7n, Game.North{}, []), tile(G.Conveyor{}, 8n, 4n, Game.South{}, []),
   tile(G.Titanium{}, 6n, 8n, Game.South{}, []), tile(G.Conveyor{}, 6n, 9n, Game.South{}, []), tile(G.Void{}, 4n, 8n, Game.North{}, []), tile(G.Void{}, 8n, 3n, Game.South{}, [])]

def raw(oven_a: G.Part, oven_b: G.Part, +w2: B.Four, +w4: B.Four, +w5: B.Four, +w6: B.Four, +w7: B.Four, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{[oven_a, oven_b, G.Gate{B.Over{}, None{}, w2}, G.Fixed{}, G.track(18790482, False{}, Game.North{}, B.pick4(w4, Game.North{}), places()), G.track(18790482, False{}, Game.South{}, B.pick4(w5, Game.South{}), places()), G.track(43003360, False{}, Game.South{}, B.pick4(w6, Game.South{}), places()), G.track(18790482, False{}, Game.South{}, B.pick4(w7, Game.South{}), places()), G.Sink{0n}, G.Sink{0n}], fs, 0n}

def timed(t: M.Timing, +o: +List<B.Row>, +a: Nat, +b: Nat) -> {raw(G.oven(t, Ws.multi_press(), True{}, B.permute(B.row_at(o, 0n), D.sides_a())), G.oven(t, Ws.multi_press(), True{}, B.permute(B.row_at(o, 1n), D.sides_b())), B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.North{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{2n, Game.South{}}, B.Way{7n, Game.North{}}]), B.four([B.Way{6n, Game.South{}}]), [G.Feed{Some{6n}, Game.South{}, 7n, 1n, R.per_tick(R.Rate{a, b})}]) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), 0n, R.per_tick(R.Rate{a, b})) : G.Plant}:
  match t:
    case M.Nominal{}:
      {==}
    case M.Float{}:
      {==}

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +a: Nat, +b: Nat) -> {G.compile(G.Job{Ws.graphite_with_water(), p6x4(R.Rate{a, b}), t, B.Luck{o, u}}) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), 0n, R.per_tick(R.Rate{a, b})) : G.Plant}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 2n), [B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.North{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.North{}}]), Lu.sides_same(B.row_at(o, 2n), [B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.North{}}], {==})) :
    {raw(G.oven(t, Ws.multi_press(), True{}, B.permute(B.row_at(o, 0n), D.sides_a())), G.oven(t, Ws.multi_press(), True{}, B.permute(B.row_at(o, 1n), D.sides_b())), _, B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.North{}}])), B.four(B.permute(B.row_at(o, 5n), [B.Way{1n, Game.North{}}, B.Way{9n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{2n, Game.South{}}, B.Way{7n, Game.North{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{6n, Game.South{}}])), [G.Feed{Some{6n}, Game.South{}, 7n, 1n, R.per_tick(R.Rate{a, b})}]) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), 0n, R.per_tick(R.Rate{a, b})) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.North{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.North{}}]), Lu.sides_same(B.row_at(o, 4n), [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.North{}}], {==})) :
    {raw(G.oven(t, Ws.multi_press(), True{}, B.permute(B.row_at(o, 0n), D.sides_a())), G.oven(t, Ws.multi_press(), True{}, B.permute(B.row_at(o, 1n), D.sides_b())), B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 5n), [B.Way{1n, Game.North{}}, B.Way{9n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{2n, Game.South{}}, B.Way{7n, Game.North{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{6n, Game.South{}}])), [G.Feed{Some{6n}, Game.South{}, 7n, 1n, R.per_tick(R.Rate{a, b})}]) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), 0n, R.per_tick(R.Rate{a, b})) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 5n), [B.Way{1n, Game.North{}}, B.Way{9n, Game.South{}}])), B.four([B.Way{1n, Game.North{}}, B.Way{9n, Game.South{}}]), Lu.sides_same(B.row_at(o, 5n), [B.Way{1n, Game.North{}}, B.Way{9n, Game.South{}}], {==})) :
    {raw(G.oven(t, Ws.multi_press(), True{}, B.permute(B.row_at(o, 0n), D.sides_a())), G.oven(t, Ws.multi_press(), True{}, B.permute(B.row_at(o, 1n), D.sides_b())), B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 6n), [B.Way{2n, Game.South{}}, B.Way{7n, Game.North{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{6n, Game.South{}}])), [G.Feed{Some{6n}, Game.South{}, 7n, 1n, R.per_tick(R.Rate{a, b})}]) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), 0n, R.per_tick(R.Rate{a, b})) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 6n), [B.Way{2n, Game.South{}}, B.Way{7n, Game.North{}}])), B.four([B.Way{2n, Game.South{}}, B.Way{7n, Game.North{}}]), Lu.sides_same(B.row_at(o, 6n), [B.Way{2n, Game.South{}}, B.Way{7n, Game.North{}}], {==})) :
    {raw(G.oven(t, Ws.multi_press(), True{}, B.permute(B.row_at(o, 0n), D.sides_a())), G.oven(t, Ws.multi_press(), True{}, B.permute(B.row_at(o, 1n), D.sides_b())), B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.North{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{9n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 7n), [B.Way{6n, Game.South{}}])), [G.Feed{Some{6n}, Game.South{}, 7n, 1n, R.per_tick(R.Rate{a, b})}]) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), 0n, R.per_tick(R.Rate{a, b})) : G.Plant}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 7n), [B.Way{6n, Game.South{}}])), B.four([B.Way{6n, Game.South{}}]), Lu.sides_same(B.row_at(o, 7n), [B.Way{6n, Game.South{}}], {==})) :
    {raw(G.oven(t, Ws.multi_press(), True{}, B.permute(B.row_at(o, 0n), D.sides_a())), G.oven(t, Ws.multi_press(), True{}, B.permute(B.row_at(o, 1n), D.sides_b())), B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.North{}}]), B.four([B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.North{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{2n, Game.South{}}, B.Way{7n, Game.North{}}]), _, [G.Feed{Some{6n}, Game.South{}, 7n, 1n, R.per_tick(R.Rate{a, b})}]) == Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), 0n, R.per_tick(R.Rate{a, b})) : G.Plant}
  timed(t, o, a, b)

# A press's neighbours in the order of the luck.
def codes_of(l: B.Luck, +i: Nat) -> +List<Nat>:
  match l:
    case B.Luck{o, u}:
      B.row_at(o, i)

def belt() -> On.Bt:
  On.Bt{Li.P0{}, M.one(), 0n}

# The print at the start: nothing in it yet, a whole craft to do.
def fresh() -> Tc.Id:
  Tc.Id{0n, 0, 0n, 0n, 0, 0n, belt(), belt(), belt(), 0n, [4n, 5n, 6n, 7n, 8n, 9n], 0n, 29n, 0n, 29n, 0n, 0n}

def begin_eq(+t: M.Timing, l: B.Luck, +a: Nat, +b: Nat) ->
    {G.init(G.Job{Ws.graphite_with_water(), p6x4(R.Rate{a, b}), t, l}) == G.Live{Ru.plant(t, True{}, codes_of(l, 0n), codes_of(l, 1n), 0n, R.per_tick(R.Rate{a, b})), Tc.state_of(fresh(), 0n, False{})} : G.Live}:
  match l:
    case B.Luck{+o, +u}:
      %Equal.sym(G.Plant, G.compile(G.Job{Ws.graphite_with_water(), p6x4(R.Rate{a, b}), t, B.Luck{o, u}}), Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), 0n, R.per_tick(R.Rate{a, b})), compiled(t, o, u, a, b)) :
        {G.Live{_, G.start(Ws.graphite_with_water(), G.site(p6x4(R.Rate{a, b})), B.Luck{o, u}, Bool.not(G.placed(p6x4(R.Rate{a, b}))) || G.dock_short(G.site(p6x4(R.Rate{a, b})), B.Luck{o, u}))} == G.Live{Ru.plant(t, True{}, B.row_at(o, 0n), B.row_at(o, 1n), 0n, R.per_tick(R.Rate{a, b})), Tc.state_of(fresh(), 0n, False{})} : G.Live}
      {==}
