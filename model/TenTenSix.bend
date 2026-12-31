import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

# Ten smelters in 10x6, for over 13.5 up to 14 silicon a second: 60 tiles, cost
# 1092. Two of the table's 7x4 take 67.2 there, counted with the 1.2 a copy.
#
# Proved here: it is placed as it says, its inlets carry what ten smelters use,
# all ten have power, and it has one coal inlet and then one sand inlet. That it
# keeps up isn't proved here. Computer tests found no failure up to 14 a second.
# At 15 it can stay stuck at 14 for ever, also with its tiles built in this order.
# explore/designs/k10-10x6.json is the same print.

def ten() -> Tb.Print:
  Tb.Print{60n, 1092n, B.Design{B.Layout{10n, 6n, [
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 8n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 5n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Phase{}, 3n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 6n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 7n, 5n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 3n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 9n, 3n, Game.East{}, None{}, None{}, [Game.Link{6n, 3n}, Game.Link{4n, 4n}, Game.Link{4n, 1n}, Game.Link{6n, 0n}]},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Junction{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 0n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{0n, 4n}, Game.Link{2n, 3n}, Game.Link{2n, 0n}]},
      B.Tile{B.Conveyor{}, 1n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Phase{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 8n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 9n, 0n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{3n, 5n, Game.North{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{5n, 0n, Game.South{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{9n, 0n, Game.South{}},
     P.Outlet{2n, 5n, Game.North{}},
     P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{7n, 5n, Game.North{}},
     P.Outlet{1n, 0n, Game.South{}},
     P.Outlet{8n, 0n, Game.South{}}],
    [Game.Link{9n, 3n}]}}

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
