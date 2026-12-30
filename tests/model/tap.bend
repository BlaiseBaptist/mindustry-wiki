import Base
import ../../model/Blocks.bend as B
import ../../model/Flow.bend as Flow
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as Rate
import ../../model/SharedSize.bend as S
import ../../model/Tap.bend as Tap
import ../../model/TapGiven.bend as Gi
import ../../model/Yield.bend as Y

# The tap law said again in full, and used on a print of four smelters in 11 x 2: coal and sand enter by two
# routers in the middle, unloaders spread them, and silicon would leave by a junction and an unloader.

law tap:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +want: Y.Wants(q)
  for +pn: M.Yes(Nat.is_lt(0n, n))
  for +al: Flow.All_needed(q, d, n)
  for w: L.works(q, d, n)
  for t: M.Yes(Gi.tapped(d))
  Empty

def tap(q, d, n, want, pn, al, w, t):
  Tap.no_tapped(q, d, n, want, pn, al, w, t)

# set: what the unloader on the outlet is set to.
def strip(+set: Maybe<&2, M.Item>, +a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
    B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Junction{}, 2n, 1n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Router{}, 5n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Router{}, 5n, 1n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Node{}, 8n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}]},
    B.Tile{B.Unloader{}, 8n, 1n, Game.East{}, set, None{}, []},
    B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{5n, 0n, Game.South{}, M.Coal{}, a}, P.Inlet{5n, 1n, Game.North{}, M.Sand{}, b}],
    [P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 1n, Game.North{}}], [Game.Link{8n, 0n}]}

def on_list(+a: Rate.Rate, +b: Rate.Rate) -> M.Yes(S.listed(S.left_22(), S.drawing_of(strip(None{}, a, b)))):
  {==}

def may_stand(+a: Rate.Rate, +b: Rate.Rate) -> {Gi.tapped(strip(None{}, a, b)) == True{} : Bool}:
  {==}

# Set to silicon it doesn't leak, and the law says nothing.
def set_right(+a: Rate.Rate, +b: Rate.Rate) -> {Gi.tapped(strip(Some{M.Silicon{}}, a, b)) == False{} : Bool}:
  {==}

def fails(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Flow.All_needed(q, strip(None{}, a, b), n), w: L.works(q, strip(None{}, a, b), n)) -> Empty:
  Tap.no_tapped(q, strip(None{}, a, b), n, want, pn, al, w, {==})
