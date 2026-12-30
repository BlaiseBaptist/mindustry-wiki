import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

# Six smelters on 7x5 = 35 tiles, for up to 9 silicon a second. Coal comes in at P from
# below, sand at Q from above, both ends of phase conveyors.
#
#     E E i Q F F v     A to F: the smelters 0 to 5 (2x2 each)
#     E E D D F F s     s: unloaders set to sand: of A, B, D and of C, F
#     u c D D c C C     c: unloaders set to coal: of A, D, E and of B, C, D, F
#     A A s B B C C     u, v: unloaders set to silicon: of A, E and of F
#     A A P B B g N     i: inverted sorter for coal: sand goes left to E, silicon of D up
#                       g: underflow gate: silicon of B and C down. N: power node
# Sand: Q feeds D, E, F. Coal: P feeds A, B.

def six() -> Tb.Print:
  Tb.Print{35n, 742n, B.Design{B.Layout{7n, 5n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 2n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 2n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 0n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 4n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 4n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Underflow{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{2n, 2n}, Game.Link{0n, 3n}, Game.Link{4n, 3n}]}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{3n, 4n, Game.North{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{5n, 0n, Game.South{}},
     P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{2n, 4n, Game.North{}},
     P.Outlet{6n, 4n, Game.North{}}],
    [Game.Link{6n, 0n}]}}

def tiles() -> Tb.Tiles(6n, six()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit() -> Tb.Lit(6n, six()):
  coal => sand => ({==}, {==})

def sound() -> Tb.Sound(six()):
  w => c => s => e => e

def apart() -> Tb.Apart(six()):
  coal => sand => {==}

def good() -> Tb.Good(6n, six()):
  (tiles(), (lit(), (sound(), apart())))

def ports() -> K.TwoPorts(six()):
  ({==}, c => s => {==})
