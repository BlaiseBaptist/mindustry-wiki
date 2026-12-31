import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

# The 7x4 of model/FiveSmelters.bend with a plain belt in place of the unloader
# w: 28 tiles, cost 440, five smelters. The same coal and sand, another way out
# for the silicon of R and E:
#
#     L L i g P E E     c is a conveyor that points out. R hands to it from
#     L L H H 8 E E     behind and E from the side, and an item from the side
#     A A H H R R c     lies too far on to block the entry behind. So R's
#     A A j 6 R R N     silicon is gone when it is made, and 6 finds none in R.
#
# With w, R's silicon waits while E's blocks the belt outside, and 6 puts it on
# the belt that A needs (explore/three/FIVE.md).
#
# Proved here: it is placed as it says, its inlets carry what five smelters
# use, all five have power, and it has one coal inlet and then one sand inlet.
# That it keeps up isn't proved here.

def five() -> Tb.Print:
  Tb.Print{28n, 440n, B.Design{B.Layout{7n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 1n}, Game.Link{0n, 2n}, Game.Link{5n, 2n}]},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 6n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 4n, 3n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{3n, 3n, Game.North{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{4n, 3n, Game.North{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{6n, 1n, Game.East{}},
     P.Outlet{2n, 3n, Game.North{}}],
    [Game.Link{6n, 0n}]}}

# ---- Good ----
# The kernel's fuel is per def, so each check has its own.

def tiles() -> Tb.Tiles(5n, five()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit() -> Tb.Lit(5n, five()):
  coal => sand => ({==}, {==})

def sound() -> Tb.Sound(five()):
  w => c => s => e => e

def apart() -> Tb.Apart(five()):
  coal => sand => {==}

law good:
  Tb.Good(5n, five())

def good():
  (tiles(), (lit(), (sound(), apart())))

law core:
  Tb.Core(150n, 5n, five())

def core():
  Tb.core_of(5n, five(), good())

# ---- The ports ----

law ports:
  K.TwoPorts(five())

def ports():
  ({==}, c => s => {==})
