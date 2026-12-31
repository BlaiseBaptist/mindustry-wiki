import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule

# What the official law leaves out. explore/audit/README.md has the runs.

def full() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

# ---- The print must hold its own power node ----

#   S U      S: sorter set to sand, coal from the west and sand from the north
#   A A      U: unloader set to silicon, out to the east
#   A A      The smelter is powered by a node outside.
# It makes 1.5 silicon a second in 6 tiles in the game's rules (sim2, all orders),
# but the law calls it illegal: the grid has to join a node of the print.
def bare(grid: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{2n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []}]},
    [P.Inlet{0n, 2n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 2n, Game.North{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{1n, 2n, Game.East{}}], grid}

def bare_placed() -> {B.placed(bare([])) == True{} : Bool}:
  {==}

# The port rules without the three about the node all hold.
def bare_ports() -> {B.inlets_ok(L.inlets(bare([])), B.tiles_of(bare([])), B.bounds(B.tiles_of(bare([])))) == True{} : Bool}:
  {==}

def bare_supply() -> {(L.enough(L.inlets(bare([])), M.Coal{}, R.Rate{3n, 1n}) && L.enough(L.inlets(bare([])), M.Sand{}, R.Rate{3n, 0n})) == True{} : Bool}:
  {==}

def bare_refused() -> {L.legal(bare([]), full()) == False{} : Bool}:
  {==}

# Naming the smelter as the way in for power is refused too.
def lasered_refused() -> {L.legal(bare([Game.Link{0n, 0n}]), full()) == False{} : Bool}:
  {==}

# The same print beside a node of its own, 3x3, is legal: nothing but the node was missing.
def noded() -> B.Design:
  B.Design{B.Layout{3n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Node{}, 2n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{0n, 2n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 2n, Game.North{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{1n, 2n, Game.North{}}], [Game.Link{2n, 0n}]}

def noded_legal() -> {L.legal(noded(), full()) == True{} : Bool}:
  {==}

def main() -> Unit:
  Unit{}
