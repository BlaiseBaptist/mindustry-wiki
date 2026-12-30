import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

# A 7x4 of 28 tiles and cost 491 for five smelters, as a print for row 5 of the
# table. It stands beside the table's 7x4 of cost 442, whose two unloaders
# bring items to one smelter on two ways. Here each smelter has one way only:
#
#     N D D E E V I     A and B get coal at gate O and sand at P and O.
#     T D D E E B B     U takes from A for C and D, V takes from B for E.
#     C C U A A B B     W takes the silicon of C and A, T that of D, V and I
#     C C W A A O P     that of B and E. O serves A first, so U can rely on A.
#
# Proved here: it is placed as it says, its inlets carry what five smelters
# use, all five have power, and it has one coal inlet and then one sand inlet.
# That it keeps up isn't proved here.

def five() -> Tb.Print:
  Tb.Print{28n, 491n, B.Design{B.Layout{7n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 1n}, Game.Link{3n, 2n}]},
      B.Tile{B.Unloader{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 6n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []}]},
    [P.Inlet{5n, 0n, Game.South{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{6n, 0n, Game.East{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{6n, 3n, Game.North{}}],
    [Game.Link{0n, 3n}]}}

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

# ---- The ports ----

law ports:
  K.TwoPorts(five())

def ports():
  ({==}, c => s => {==})
