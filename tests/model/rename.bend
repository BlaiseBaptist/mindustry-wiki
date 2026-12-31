import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# Does the order of the tiles in the file matter? In two places it does, so
# "every reordering of the file works" asks more than Law.works_built.

# ---- Two nodes ----
# The 4x2 with one smelter, and a second node above its left end, which the grid
# is linked to. That node links the first one, which touches the smelter. A node's
# configuration drops the links other nodes made to it (Blocks.wire), and the first
# node names none.

def far_node() -> B.Tile:
  B.Tile{B.Node{}, 0n, 2n, Game.East{}, None{}, None{}, [Game.Link{3n, 1n}]}

def near_node() -> B.Tile:
  B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, []}

def two_nodes(a: B.Tile, b: B.Tile) -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []}, a, b]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}}, P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{0n, 2n}]}

def share() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

def powered_at(ps: +List<B.Part>, k: Nat) -> Bool:
  match ps k:
    case Con{B.Oven{on, gain, full, ws}, rest} 0n:
      on
    case Con{p, rest} 1n+j:
      powered_at(rest, j)
    case _ _:
      False{}

def smelter_in(m: B.Plant) -> Bool:
  match m:
    case B.Plant{ps, fs}:
      powered_at(ps, 0n)

def smelter_on(d: B.Design) -> Bool:
  smelter_in(B.compile(B.job(d)))

def both_legal() -> {(L.legal(two_nodes(near_node(), far_node()), share()) && L.legal(two_nodes(far_node(), near_node()), share())) == True{} : Bool}:
  {==}

def near_first() -> {smelter_on(two_nodes(near_node(), far_node())) == True{} : Bool}:
  {==}

def far_first() -> {smelter_on(two_nodes(far_node(), near_node())) == False{} : Bool}:
  {==}
