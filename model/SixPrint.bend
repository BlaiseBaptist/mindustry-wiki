import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

# Six smelters on 7x5 = 35 tiles, for up to 9 silicon a second. Coal comes on a belt from
# the right into g, sand from below into Q, the end of a phase conveyor.
#
#     A A u B B c N     A to F: the smelters 0 to 5 (2x2 each)
#     A A c B B C C     g: underflow gate, t: sorter for silicon
#     c s D D s C C     s: unloaders set to sand: of A, D, E and of B, C, D, F
#     E E D D F F g     c: unloaders set to coal: of A, E; of A, B, D; of B, C
#     E E u Q F F t     u: unloaders set to silicon: of A, B; of D, E. N: power node

def six() -> Tb.Print:
  Tb.Print{35n, 765n, B.Design{B.Layout{7n, 5n, [
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 6n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 6n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Unloader{}, 0n, 2n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 3n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 4n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 4n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Node{}, 6n, 4n, Game.East{}, None{}, None{}, [Game.Link{0n, 3n}, Game.Link{3n, 3n}, Game.Link{2n, 1n}, Game.Link{0n, 0n}, Game.Link{4n, 0n}]}]},
    [P.Inlet{6n, 1n, Game.East{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{2n, 4n, Game.North{}},
     P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{6n, 0n, Game.South{}}],
    [Game.Link{6n, 4n}]}}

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
