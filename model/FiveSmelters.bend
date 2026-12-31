import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

# A 7x4 of 28 tiles and cost 494 for five smelters, as a print for row 5 of the
# table. It stands beside the table's 7x4 of cost 442. Coal comes in at the gate
# g and sand at the phase conveyor's end P:
#
#     L L i g P E E     g gives coal to L first, then to H, and P's sand to H
#     L L H H 8 E E     first, then to L. P gives sand to E and to g.
#     A A H H R R w     8 (no item set) shares out among H, R and E, and 6
#     A A j 6 R R N     among H, R and, through the sorter j, A.
#
# The silicon of L leaves at the sorter i, that of R and E by the unloader w,
# that of A (and what 6 takes) at j. Each smelter that a gate or P doesn't reach
# has an unset unloader of its own for every item: 6 for A, 8 for R (and for E's
# coal).
#
# Proved here: it is placed as it says, its inlets carry what five smelters
# use, all five have power, and it has one coal inlet and then one sand inlet.
# That it keeps up isn't proved here.

def five() -> Tb.Print:
  Tb.Print{28n, 494n, B.Design{B.Layout{7n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 1n}, Game.Link{0n, 2n}, Game.Link{5n, 2n}]},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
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
