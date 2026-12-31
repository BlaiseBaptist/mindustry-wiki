import Base
import ../../model/Blocks.bend as B
import ../../model/CheapTest.bend as Test
import ../../model/Game.bend as Game
import ../../model/Last.bend as Last
import ../../model/LastGiven.bend as G
import ../../model/LastSplit.bend as S
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule

# Law test for the evidence `Escapes` (model/CheapTest.bend). Written by explore/cheap/trail_test.py.
# Sand comes over a titanium conveyor to a router at the outlet, and leaves before there is any silicon.

def tile(b: B.Block, x: Nat, y: Nat, rot: Game.Rot) -> B.Tile:
  B.Tile{b, x, y, rot, None{}, None{}, []}

def inlet(x: Nat, y: Nat, from: Game.Rot, i: M.Item) -> P.Inlet:
  P.Inlet{x, y, from, i, R.Rate{0n, 0n}}

# The tiles stand in no special order.
def d() -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      tile(B.Router{}, 1n, 2n, Game.East{}),
      tile(B.Smelter{}, 2n, 1n, Game.East{}),
      B.Tile{B.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 1n}]},
      tile(B.Titanium{}, 0n, 2n, Game.East{}),
      tile(B.Smelter{}, 0n, 0n, Game.East{})]},
    [inlet(0n, 2n, Game.West{}, M.Sand{}), inlet(0n, 2n, Game.North{}, M.Coal{})],
    [P.Outlet{1n, 2n, Game.North{}}],
    [Game.Link{3n, 0n}]}

# The luck puts the outlet first at the router. Then the titanium conveyor, the router, the conveyor outside the outlet.
def trail() -> S.Trail:
  S.Trail{B.Luck{[B.Row{[3n]}], []}, 0n, [3n, 0n, 6n]}

def full() -> B.Design:
  B.Design{B.Layout{4n, 3n, [B.Tile{B.Router{}, 1n, 2n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 1n}]}, B.Tile{B.Titanium{}, 0n, 2n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}]}, [P.Inlet{0n, 2n, Game.West{}, M.Sand{}, R.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.North{}, M.Coal{}, R.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.North{}}], [Game.Link{3n, 0n}]}

def site() -> B.Site:
  B.Site{[B.Tile{B.Router{}, 5n, 6n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 6n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 7n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{6n, 5n}]}, B.Tile{B.Titanium{}, 4n, 6n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 4n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 5n, 7n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 3n, 6n, Game.East{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 4n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Void{}, 5n, 8n, Game.North{}, None{}, None{}, []}], [B.Feed{Some{3n}, Game.East{}, 7n, M.Sand{}, R.Rate{11n, 59n}}, B.Feed{Some{5n}, Game.South{}, 8n, M.Coal{}, R.Rate{11n, 59n}}], [2n], []}

def plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{6n, Game.North{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.East{}, Some{0n}, False{}}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.North{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}]}, B.Track{43003360, False{}, Game.South{}, Some{3n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{9n}, False{}}, B.Track{18790482, False{}, Game.East{}, Some{3n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{5n}, True{}}, B.Sink{}], [B.Feed{Some{3n}, Game.East{}, 7n, M.Sand{}, R.Rate{11n, 59n}}, B.Feed{Some{5n}, Game.South{}, 8n, M.Coal{}, R.Rate{11n, 59n}}]}

def is_full() -> {full() == Last.filled(d()) : B.Design}:
  {==}

def is_site() -> {site() == B.site(full()) : B.Site}:
  {==}

def is_plant() -> {plant() == B.plant_of(site(), M.Nominal{}, S.luck_of(trail())) : B.Plant}:
  {==}

def runs() -> M.Yes(S.rushes(60n, S.parts_of(plant()), S.feeds_of(plant()), trail())):
  {==}

def three() -> R.Rate:
  R.Rate{3n, 0n}

# Over variables, so that the kernel doesn't run anything here.
def by_trail(+q: R.Request, +d: B.Design, +t: S.Trail, +two: Test.Needs_two(q), +u: Test.Upto(q, three()), +f: B.Design, +s: B.Site, +p: B.Plant, a: {f == Last.filled(d) : B.Design}, b: {s == B.site(f) : B.Site},
    c: {p == B.plant_of(s, M.Nominal{}, S.luck_of(t)) : B.Plant}, +r: M.Yes(S.rushes(60n, S.parts_of(p), S.feeds_of(p), t)), w: Rule.works(q, d, 1n)) -> Empty:
  Test.shown_fails(Test.Escapes{t}, q, d, three(), two, u, G.given(d, t, f, s, p, a, b, c, r), w)

def never(+q: R.Request, +two: Test.Needs_two(q), +u: Test.Upto(q, three()), +e: B.Design, +same: {e == d() : B.Design}, w: Rule.works(q, e, 1n)) -> Empty:
  by_trail(q, e, trail(), two, u, full(), site(), plant(), (%Equal.sym(B.Design, e, d(), same) : {full() == Last.filled(_) : B.Design}; is_full()), is_site(), is_plant(), runs(), w)
