import Base
import ./BlockFile.bend as File
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as X

# A print for four smelters without an unloader, 24 tiles, cost 277.
#
# Coal comes up an armored conveyor, sand out of a phase conveyor beside it. Behind each is an underflow gate, and the
# gates pass items on to each other: every item at either inlet can go into any of the four smelters.

def four() -> X.Print:
  X.Print{24n, 277n, B.Design{B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 2n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}]}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{5n, 2n, Game.East{}}],
    [Game.Link{0n, 3n}]}}

# ---- The row checks ----

def tiles() -> X.Tiles(4n, four()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit() -> X.Lit(4n, four()):
  coal => sand => ({==}, {==})

def sound() -> X.Sound(four()):
  w => c => s => e => e

def apart() -> X.Apart(four()):
  coal => sand => {==}

def good() -> X.Good(4n, four()):
  (tiles(), (lit(), (sound(), apart())))
