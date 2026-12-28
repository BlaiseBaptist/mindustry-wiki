import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/PortFacts.bend as F

# The filed 4x2 with two more smelters that have power and nothing else. It is
# legal for a request of one smelter, has three powered smelters and covers 16
# tiles, so no law may claim 18 tiles for every working design with three
# powered smelters: the request must need all three.
def idle_two() -> B.Design:
  B.Design{B.Layout{8n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}, Game.Link{4n, 0n}, Game.Link{6n, 0n}]},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, Game.South{}}],
    [Game.Link{3n, 1n}]}

def ask() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

def idle_legal() -> {L.legal(idle_two(), ask()) == True{} : Bool}:
  {==}

def idle_powered() -> {F.powered(idle_two()) == 3n : Nat}:
  {==}

def idle_area() -> {F.area(idle_two()) == 16n : Nat}:
  {==}
