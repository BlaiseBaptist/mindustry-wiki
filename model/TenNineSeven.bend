import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

# Ten smelters in 9x7, for over 13.5 up to 14.7 silicon a second: 63 tiles, cost
# 1064. Two of the table's 7x4 take 67.2 there, counted with the 1.2 a copy.
#
# Proved here: it is placed as it says, its inlets carry what ten smelters use,
# all ten have power, and it has one coal inlet and then one sand inlet. That it
# keeps up isn't proved here. Computer tests found no failure at 14.7 a second.
# At 14.8 it loses a little for ever in some building orders, so ten smelters'
# full 15 a second isn't for this print.
# explore/designs/k10-9x7.json is the same print.

def ten() -> Tb.Print:
  Tb.Print{63n, 1064n, B.Design{B.Layout{9n, 7n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 3n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Underflow{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 8n, 0n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Junction{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 4n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 3n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Router{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Router{}, 0n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 6n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 6n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Sorter{}, 7n, 6n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Overflow{}, 8n, 6n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 6n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 3n}, Game.Link{5n, 2n}, Game.Link{2n, 1n}, Game.Link{5n, 5n}, Game.Link{3n, 4n}]},
      B.Tile{B.Node{}, 6n, 4n, Game.East{}, None{}, None{}, [Game.Link{7n, 1n}, Game.Link{5n, 0n}]}]},
    [P.Inlet{3n, 6n, Game.North{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{2n, 0n, Game.South{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{3n, 0n, Game.South{}},
     P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{8n, 3n, Game.East{}},
     P.Outlet{0n, 5n, Game.West{}},
     P.Outlet{4n, 6n, Game.North{}},
     P.Outlet{7n, 6n, Game.North{}}],
    [Game.Link{0n, 6n}]}}

# ---- Good ----
# The kernel's fuel is per def, so each check has its own.

def tiles() -> Tb.Tiles(10n, ten()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit() -> Tb.Lit(10n, ten()):
  coal => sand => ({==}, {==})

def sound() -> Tb.Sound(ten()):
  w => c => s => e => e

def apart() -> Tb.Apart(ten()):
  coal => sand => {==}

law good:
  Tb.Good(10n, ten())

def good():
  (tiles(), (lit(), (sound(), apart())))

law core:
  Tb.Core(300n, 10n, ten())

def core():
  Tb.core_of(10n, ten(), good())

# ---- The ports ----

law ports:
  K.TwoPorts(ten())

def ports():
  ({==}, c => s => {==})
